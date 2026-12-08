import { createHash } from "node:crypto";
import { NextRequest, type NextResponse } from "next/server";
import { encode, getToken, type JWT } from "next-auth/jwt";
import { keycloak, tokenEndpoint } from "./keycloak";

/**
 * Keeps the Keycloak access token in the Auth.js session cookie fresh.
 *
 * Why here (the proxy) and not in the Auth.js jwt callback: server components can't write cookies, and Keycloak
 * rotates refresh tokens (each one works once), so a refreshed token that isn't saved breaks the session. The proxy
 * refreshes shortly before expiry, writes the new cookie on the response AND on the forwarded request, so the page
 * rendered in the same request already sees the new token.
 *
 * Tokens stay in the encrypted, httpOnly cookie. They are never exposed to browser JavaScript.
 */

export const SESSION_MAX_AGE = 30 * 24 * 60 * 60; // Auth.js default
/** Renew this long before the token ends. With 30 s tokens (staging) that is every 15-25 s of use; an ended Keycloak session shows up at the renewal. */
export const REFRESH_BEFORE_S = 15;
const CHUNK_SIZE = 3936; // Auth.js: 4096 bytes minus the cookie's own overhead

const secure = (process.env.AUTH_URL ?? "").startsWith("https://");
export const sessionCookie = `${secure ? "__Secure-" : ""}authjs.session-token`;

export type SessionTokens = {
  accessToken?: string;
  refreshToken?: string;
  idToken?: string;
  expiresAt?: number;
  error?: string;
  /** Why the last renewal failed (Keycloak's error code and text, no secrets), for /api/session/ping. */
  errorDetail?: string;
};

/** Reads the decrypted session JWT from a request (handles chunked cookies). */
export function readSession(headers: Headers): Promise<(JWT & SessionTokens) | null> {
  return getToken({ req: { headers }, secret: process.env.AUTH_SECRET, secureCookie: secure, salt: sessionCookie }) as Promise<
    (JWT & SessionTokens) | null
  >;
}

export function needsRefresh(t: SessionTokens | null, nowS = Date.now() / 1000): boolean {
  return !!t?.refreshToken && !t.error && (t.expiresAt ?? 0) - REFRESH_BEFORE_S < nowS;
}

/**
 * What a refresh attempt gave: new tokens; "ended" when Keycloak says the session is over (idle or max time, sign-out,
 * revoked); "retry" when the refresh token was already used by a parallel request, or Keycloak couldn't be reached.
 */
export type RefreshResult = SessionTokens | { fail: "ended" | "retry"; detail: string };

/**
 * Keycloak's answers to a refresh token that a parallel request of the same browser already exchanged (refresh tokens
 * rotate and work once): the session itself is still alive, that request's response carries the new cookie.
 */
const REUSED = /refresh token reuse|stale token/i;

/**
 * One renewal per refresh token on this server, shared by every request that arrives with it (owner, 2026-12-08: after ~5 minutes of
 * browsing the header still said Gold but the pages showed the locked view, until a reload). When a token ends, a page's requests
 * (the page, its prefetches, the 10-second ping) reach the proxy together, all with the same cookie. Keycloak lets a refresh token work
 * once, so only the first got new tokens and the others rendered without a token (the guest view) and wrote nothing. Now they all
 * wait for the one renewal and write the same new cookie; a request that comes in after it, still carrying the old cookie
 * (a prefetch that was queued), gets the same answer from memory for a minute.
 * This is per server process: with several web pods, requests that land on different pods still race (see docs/TODO.md).
 */
const inflight = new Map<string, Promise<RefreshResult>>();
const recent = new Map<string, { at: number; result: RefreshResult }>();
const SHARE_FOR_MS = 60_000;

export function refreshTokens(refreshToken: string, renew: (t: string) => Promise<RefreshResult> = renewAtKeycloak, now = Date.now()): Promise<RefreshResult> {
  for (const [k, v] of recent) if (now - v.at > SHARE_FOR_MS) recent.delete(k);
  const key = createHash("sha256").update(refreshToken).digest("hex");
  const done = recent.get(key);
  if (done) return Promise.resolve(done.result);
  const running = inflight.get(key);
  if (running) return running;
  const p = renew(refreshToken)
    .then((result) => {
      // Only a real answer is remembered; "retry" (Keycloak unreachable, or the token was used elsewhere) must be tried again.
      if (!("fail" in result) || result.fail === "ended") recent.set(key, { at: Date.now(), result });
      return result;
    })
    .finally(() => inflight.delete(key));
  inflight.set(key, p);
  return p;
}

/** Exchanges a refresh token at Keycloak. */
async function renewAtKeycloak(refreshToken: string): Promise<RefreshResult> {
  const res = await fetch(tokenEndpoint, {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({
      grant_type: "refresh_token",
      refresh_token: refreshToken,
      client_id: keycloak.clientId,
      client_secret: keycloak.clientSecret,
    }),
    cache: "no-store",
  });
  if (!res.ok) {
    const err = (await res.json().catch(() => ({}))) as { error?: string; error_description?: string };
    const detail = `${res.status} ${err.error ?? ""} | ${err.error_description ?? ""}`.slice(0, 200);
    if (res.status >= 500) return { fail: "retry", detail };
    return { fail: err.error === "invalid_grant" && !REUSED.test(err.error_description ?? "") ? "ended" : "retry", detail };
  }
  const body = (await res.json()) as { access_token: string; refresh_token?: string; id_token?: string; expires_in: number };
  return {
    accessToken: body.access_token,
    refreshToken: body.refresh_token ?? refreshToken,
    ...(body.id_token ? { idToken: body.id_token } : {}),
    expiresAt: Math.floor(Date.now() / 1000) + body.expires_in,
  };
}

type CookieWrite = { name: string; value: string; maxAge: number };

/**
 * Refreshes the session when needed. Returns the request to forward (with the new cookie) and a function that
 * copies the cookie changes onto the response; both are no-ops when nothing changed.
 */
export async function refreshSession(req: NextRequest): Promise<{ request: NextRequest; apply: (res: NextResponse) => NextResponse }> {
  const noop = { request: req, apply: (res: NextResponse) => res };
  const token = await readSession(req.headers).catch(() => null);
  if (!token || !needsRefresh(token)) return noop;

  const fresh = await refreshTokens(token.refreshToken as string).catch((e: unknown): RefreshResult => ({ fail: "retry", detail: `unreachable | ${e instanceof Error ? e.message : ""}`.slice(0, 200) }));
  // Several requests of one page often refresh at the same moment (client, 2026-11-18: signed out after ~30 minutes
  // instead of 3 hours). Only one of them wins; the others must not save a "signed out" cookie over the winner's, so
  // they render this one request without the expired token and leave the cookie alone (the next request retries).
  if ("fail" in fresh) console.warn(`session refresh ${fresh.fail}: ${fresh.detail}`); // server log: why a sign-in ended or a renewal was retried
  if ("fail" in fresh && fresh.fail === "retry") {
    const value = await encode({ token: { ...token, accessToken: undefined, errorDetail: fresh.detail }, secret: process.env.AUTH_SECRET as string, salt: sessionCookie, maxAge: SESSION_MAX_AGE });
    return { request: withSessionCookie(req, chunk(value)).request, apply: (res: NextResponse) => res };
  }
  // A real end (Keycloak session over, token revoked) keeps the user signed in to the site but anonymous for the API:
  // the error flag stops further attempts and the header says so and offers «ورود دوباره» (Header.tsx).
  const next: JWT = "fail" in fresh ? { ...token, accessToken: undefined, error: "RefreshFailed", errorDetail: fresh.detail } : { ...token, ...fresh, error: undefined, errorDetail: undefined };
  const value = await encode({ token: next, secret: process.env.AUTH_SECRET as string, salt: sessionCookie, maxAge: SESSION_MAX_AGE });
  const { request, writes, deletes } = withSessionCookie(req, chunk(value));
  return {
    request,
    apply: (res) => {
      for (const w of writes) {
        res.cookies.set(w.name, w.value, { httpOnly: true, sameSite: "lax", path: "/", secure, maxAge: w.maxAge });
      }
      for (const n of deletes) res.cookies.delete(n);
      return res;
    },
  };
}

/** The request with the session cookie replaced by `writes` (for the page rendered in this same request). */
function withSessionCookie(req: NextRequest, writes: CookieWrite[]): { request: NextRequest; writes: CookieWrite[]; deletes: string[] } {
  const existing = req.cookies.getAll().filter((c) => c.name === sessionCookie || c.name.startsWith(`${sessionCookie}.`));
  const deletes = existing.map((c) => c.name).filter((n) => !writes.some((w) => w.name === n));

  const headers = new Headers(req.headers);
  const jar = new Map(req.cookies.getAll().map((c) => [c.name, c.value]));
  deletes.forEach((n) => jar.delete(n));
  writes.forEach((w) => jar.set(w.name, w.value));
  headers.set("cookie", [...jar].map(([k, v]) => `${k}=${v}`).join("; "));
  return { request: new NextRequest(req, { headers }), writes, deletes };
}

function chunk(value: string): CookieWrite[] {
  if (value.length <= CHUNK_SIZE) return [{ name: sessionCookie, value, maxAge: SESSION_MAX_AGE }];
  const out: CookieWrite[] = [];
  for (let i = 0; i * CHUNK_SIZE < value.length; i++) {
    out.push({ name: `${sessionCookie}.${i}`, value: value.slice(i * CHUNK_SIZE, (i + 1) * CHUNK_SIZE), maxAge: SESSION_MAX_AGE });
  }
  return out;
}
