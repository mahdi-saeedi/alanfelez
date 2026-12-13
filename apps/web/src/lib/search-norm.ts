/** Persian and Arabic letters compare the same (ی/ي, ک/ك), case and half-spaces don't matter: «كابل» finds «کابل». */
export function norm(s: string) {
  return s.toLowerCase().replace(/ي/g, "ی").replace(/ك/g, "ک").replace(/‌/g, " ").replace(/\s+/g, " ").trim();
}
