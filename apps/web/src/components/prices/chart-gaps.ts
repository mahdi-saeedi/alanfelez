/** A price chart does not draw a line across a long hole in the data (client, 2026-11-30): a hole of up to 30 days is joined
 * from the last price before it to the first price after it, a longer one is left empty. */
export const MAX_GAP_DAYS = 30;

const DAY_MS = 86_400_000;

/**
 * Cuts the points (oldest first) wherever two neighbours are more than the allowed gap apart. A series that is normally
 * sparse (a typical spacing over about a week) is allowed four of its own spacings instead, so a weekly or monthly
 * series is not cut into dots. A point alone between two holes comes back as a segment of one.
 */
export function splitAtGaps<T extends { t: string }>(points: T[]): T[][] {
  if (points.length === 0) return [];
  const times = points.map((p) => Date.parse(p.t));
  const steps: number[] = [];
  for (let i = 1; i < times.length; i++) steps.push(times[i]! - times[i - 1]!);
  const sorted = [...steps].sort((a, b) => a - b);
  const median = sorted.length ? sorted[Math.floor(sorted.length / 2)]! : 0;
  const maxGap = Math.max(MAX_GAP_DAYS * DAY_MS, median > 7 * DAY_MS ? 4 * median : 0);
  const segments: T[][] = [[points[0]!]];
  for (let i = 1; i < points.length; i++) {
    if (steps[i - 1]! > maxGap) segments.push([]);
    segments[segments.length - 1]!.push(points[i]!);
  }
  return segments;
}
