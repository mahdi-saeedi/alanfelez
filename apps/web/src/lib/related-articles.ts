/**
 * The `count` items that follow `slug` in the list, going round to the start. «The newest three» left older articles with
 * no link to them at all (SEO audit, 2026-12); taking the next ones gives every article a link from its neighbours.
 */
export function relatedAfter<T extends { slug: string }>(slug: string, items: T[], count: number): T[] {
  const at = items.findIndex((i) => i.slug === slug);
  const ordered = at < 0 ? items : [...items.slice(at + 1), ...items.slice(0, at)];
  return ordered.slice(0, count);
}
