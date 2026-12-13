"use client";

import { useEffect, useId, useMemo, useRef, useState } from "react";
import { norm } from "@/lib/search-norm";

type Group = { group: string; options: { slug: string; label: string }[] };

// One request for all the slots of a page (and for a later visit within a minute).
const loading = new Map<string, Promise<Group[]>>();
function loadGroups(locale: string): Promise<Group[]> {
  let p = loading.get(locale);
  if (!p) {
    p = fetch(`/api/chart-options?locale=${locale}`)
      .then((r) => (r.ok ? r.json() : Promise.reject(new Error(String(r.status)))))
      .then((j: { groups: Group[] }) => j.groups);
    p.catch(() => loading.delete(locale));
    setTimeout(() => loading.delete(locale), 60_000);
    loading.set(locale, p);
  }
  return p;
}

type Row = { slug: string; label: string; group: string };

/**
 * A compare slot with a search box (owner, 2026-12-13: a metal has hundreds of products, a plain list is too long to scroll).
 * A button shows the chosen product (or the «add» text); it opens a search box over every product, grouped like the old list,
 * and a pick sets the hidden field `name` and submits the GET form. The page renders it with only the chosen product (four slots
 * listing every product made the chart page 3 MB); the full list arrives right after the page is up, or when the button is touched.
 * `exclude` hides the products the other slots already show.
 */
export function SlotSelect({ name, value, selectedLabel, noneLabel, label, hideLabel = false, locale, exclude = [], searchLabel, emptyLabel }: {
  name: string; value: string; selectedLabel: string; noneLabel: string; label: string; hideLabel?: boolean; locale: string; exclude?: string[];
  searchLabel: string; emptyLabel: string;
}) {
  const [groups, setGroups] = useState<Group[] | null>(null);
  const [open, setOpen] = useState(false);
  const [q, setQ] = useState("");
  const [active, setActive] = useState(0);
  const box = useRef<HTMLDivElement>(null);
  const input = useRef<HTMLInputElement>(null);
  const hidden = useRef<HTMLInputElement>(null);
  const listId = useId();
  const load = () => { if (!groups) loadGroups(locale).then(setGroups).catch(() => {}); };
  useEffect(() => {
    const id = window.setTimeout(load, 800); // after the page has painted
    return () => window.clearTimeout(id);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);
  useEffect(() => {
    if (!open) return;
    input.current?.focus();
    const close = (e: MouseEvent) => { if (!box.current?.contains(e.target as Node)) setOpen(false); };
    document.addEventListener("mousedown", close);
    return () => document.removeEventListener("mousedown", close);
  }, [open]);

  const rows = useMemo<Row[]>(
    () => (groups ?? []).flatMap((g) => g.options.filter((o) => o.slug === value || !exclude.includes(o.slug)).map((o) => ({ slug: o.slug, label: o.label, group: g.group }))),
    // eslint-disable-next-line react-hooks/exhaustive-deps
    [groups, value, exclude.join(",")],
  );
  const shown = useMemo(() => {
    const words = norm(q).split(" ").filter(Boolean);
    return words.length ? rows.filter((o) => words.every((w) => norm(`${o.label} ${o.group}`).includes(w))) : rows;
  }, [q, rows]);

  const pick = (slug: string) => {
    const form = hidden.current?.form;
    if (!form || !hidden.current) return;
    hidden.current.value = slug;
    setOpen(false);
    form.requestSubmit();
  };
  const shownLabel = value ? (rows.find((o) => o.slug === value)?.label ?? selectedLabel) : noneLabel;

  return (
    <div ref={box} className="relative flex min-w-0 max-w-full flex-col gap-1 text-xs text-text-2">
      <span id={`${listId}-label`} className={hideLabel ? "sr-only" : undefined}>{label}</span>
      <input ref={hidden} type="hidden" name={name} defaultValue={value} />
      <button
        type="button"
        aria-haspopup="listbox"
        aria-expanded={open}
        aria-labelledby={`${listId}-label`}
        onPointerEnter={load}
        onClick={() => { load(); setOpen((o) => !o); setQ(""); setActive(0); }}
        className="flex w-full min-w-0 max-w-full items-center justify-between gap-2 rounded-control border border-border bg-surface px-3 py-2 text-start text-sm text-text sm:w-auto sm:max-w-xs"
      >
        <span className="truncate">{shownLabel}</span>
        <svg viewBox="0 0 16 16" className="h-3.5 w-3.5 shrink-0 text-text-3" fill="none" stroke="currentColor" strokeWidth="2" aria-hidden><path d="M3.5 6l4.5 4.5L12.5 6" /></svg>
      </button>
      {open && (
        <div className="absolute start-0 top-full z-30 mt-1 w-80 max-w-[85vw] rounded-card border border-border bg-surface shadow-soft">
          <input
            ref={input}
            type="search"
            value={q}
            onChange={(e) => { setQ(e.target.value); setActive(0); }}
            onKeyDown={(e) => {
              if (e.key === "ArrowDown") { e.preventDefault(); setActive((i) => Math.min(i + 1, shown.length - 1)); }
              else if (e.key === "ArrowUp") { e.preventDefault(); setActive((i) => Math.max(i - 1, 0)); }
              else if (e.key === "Enter") { e.preventDefault(); if (shown[active]) pick(shown[active]!.slug); }
              else if (e.key === "Escape") setOpen(false);
            }}
            placeholder={searchLabel}
            aria-label={searchLabel}
            aria-controls={listId}
            aria-activedescendant={shown[active] ? `${listId}-${active}` : undefined}
            className="w-full rounded-t-card border-b border-border bg-surface-2 px-3 py-2.5 text-sm text-text outline-none focus:border-gold"
          />
          <ul id={listId} role="listbox" aria-labelledby={`${listId}-label`} className="max-h-72 overflow-y-auto py-1">
            {value && (
              <li role="option" aria-selected={false} onClick={() => pick("")} className="cursor-pointer px-3 py-2 text-sm text-text-2 hover:bg-gold/10">{noneLabel}</li>
            )}
            {!groups && <li className="px-3 py-3 text-center text-sm text-text-3">…</li>}
            {groups && shown.length === 0 && <li className="px-3 py-3 text-center text-sm text-text-3">{emptyLabel}</li>}
            {shown.map((o, i) => (
              <li
                key={o.slug}
                id={`${listId}-${i}`}
                role="option"
                aria-selected={o.slug === value}
                onMouseEnter={() => setActive(i)}
                onClick={() => pick(o.slug)}
                className={`cursor-pointer px-3 py-2 text-sm ${i === active ? "bg-gold/10" : ""} ${o.slug === value ? "font-bold text-gold-dark" : "text-text"}`}
              >
                <span className="block">{o.label}</span>
                <span className="block text-[11px] text-text-3">{o.group}</span>
              </li>
            ))}
          </ul>
        </div>
      )}
    </div>
  );
}
