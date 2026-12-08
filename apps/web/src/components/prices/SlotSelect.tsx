"use client";

import { useEffect, useState } from "react";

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

/**
 * A compare slot's <select> that submits its GET form on change. The page renders it with only the chosen product (four slots listing
 * every product made the chart page 3 MB); the full list arrives right after the page is up, or when the select is touched first.
 * `exclude` hides the products the other slots already show.
 */
export function SlotSelect({ name, value, selectedLabel, noneLabel, label, hideLabel = false, locale, exclude = [] }: {
  name: string; value: string; selectedLabel: string; noneLabel: string; label: string; hideLabel?: boolean; locale: string; exclude?: string[];
}) {
  const [groups, setGroups] = useState<Group[] | null>(null);
  const [v, setV] = useState(value);
  const load = () => { if (!groups) loadGroups(locale).then(setGroups).catch(() => {}); };
  useEffect(() => {
    const id = window.setTimeout(load, 800); // after the page has painted
    return () => window.clearTimeout(id);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);
  return (
    <label className="flex min-w-0 max-w-full flex-col gap-1 text-xs text-text-2">
      <span className={hideLabel ? "sr-only" : undefined}>{label}</span>
      <select
        name={name}
        value={v}
        onFocus={load}
        onPointerEnter={load}
        onChange={(e) => { setV(e.target.value); e.currentTarget.form?.requestSubmit(); }}
        className="w-full min-w-0 max-w-full truncate rounded-control sm:w-auto sm:max-w-xs border border-border bg-surface px-3 py-2 text-sm text-text"
      >
        <option value="">{noneLabel}</option>
        {groups
          ? groups.map((g) => {
              const list = g.options.filter((o) => o.slug === value || !exclude.includes(o.slug));
              return list.length ? (
                <optgroup key={g.group} label={g.group}>
                  {list.map((o) => <option key={o.slug} value={o.slug}>{o.label}</option>)}
                </optgroup>
              ) : null;
            })
          : value && <option value={value}>{selectedLabel}</option>}
      </select>
    </label>
  );
}
