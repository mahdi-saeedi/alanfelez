import { readSession } from "@/lib/session-refresh";

/**
 * «Is this sign-in still alive?» for a page that stays open (SessionWatch). The proxy has already run on this request and renewed
 * the Keycloak token if it was due; that is where an ended Keycloak session shows up (another device took its place under the
 * 2-device limit, a sign-out elsewhere): the session then carries `error`. Nothing secret leaves here, only two booleans.
 */
export const dynamic = "force-dynamic";

export async function GET(req: Request) {
  const t = await readSession(req.headers).catch(() => null);
  // Only the proxy's real «ended» answer sets `error`. A missing accessToken alone can be a parallel renewal that lost the race
  // (the proxy then hides the token from that one request), which is not an ended session.
  // `detail` and the two times say why a renewal failed (Keycloak's error text, no tokens), so a sign-in that ends too early can be
  // diagnosed by opening this address after it happened.
  const now = Math.floor(Date.now() / 1000);
  return Response.json(
    { signedIn: !!t, ended: !!t?.error, detail: t?.errorDetail, tokenSecondsLeft: t?.expiresAt ? t.expiresAt - now : undefined },
    { headers: { "Cache-Control": "no-store" } },
  );
}
