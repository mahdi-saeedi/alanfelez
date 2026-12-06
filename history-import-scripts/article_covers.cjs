// Draws the 20 cover pictures of config/seed/reference/66-articles-metals.yaml (original drawings, no text, so they read the same in fa and en).
// 1200x675 JPG like the first two articles. Usage: node article_covers.cjs <path to sharp> <outdir (apps/web/public/articles)>
const sharp = require(process.argv[2]);
const fs = require("fs");
const path = require("path");
const out = process.argv[3];
const W = 1200, H = 675, CX = 600, CY = 337;
const TONE = { aluminum: "#9ca3af", copper: "#b87333", brass: "#d4a017", zinc: "#a5a7c8", lead: "#7d8da6", iron: "#8294ad", "cast-iron": "#8a96a8" };
const LIGHT = "#e8ecf2";
const poly = (pts, fill, extra = "") => `<polygon points="${pts.map((p) => p.join(",")).join(" ")}" fill="${fill}" ${extra}/>`;
const rect = (x, y, w, h, fill, r = 0, extra = "") => `<rect x="${x}" y="${y}" width="${w}" height="${h}" rx="${r}" fill="${fill}" ${extra}/>`;
const circ = (x, y, r, fill, extra = "") => `<circle cx="${x}" cy="${y}" r="${r}" fill="${fill}" ${extra}/>`;
const line = (x1, y1, x2, y2, c, w = 8, extra = "") => `<line x1="${x1}" y1="${y1}" x2="${x2}" y2="${y2}" stroke="${c}" stroke-width="${w}" stroke-linecap="round" ${extra}/>`;
const pth = (d, stroke, w = 8, fill = "none", extra = "") => `<path d="${d}" stroke="${stroke}" stroke-width="${w}" fill="${fill}" stroke-linecap="round" stroke-linejoin="round" ${extra}/>`;
const ingot = (x, y, w, h, c) => poly([[x + w * 0.12, y], [x + w * 0.88, y], [x + w, y + h], [x, y + h]], c) + poly([[x + w * 0.12, y], [x + w * 0.88, y], [x + w * 0.8, y + h * 0.22], [x + w * 0.2, y + h * 0.22]], "#ffffff", 'opacity="0.28"');
const hexPts = (cx, cy, r) => Array.from({ length: 6 }, (_, i) => [cx + r * Math.cos((Math.PI / 3) * i + Math.PI / 6), cy + r * Math.sin((Math.PI / 3) * i + Math.PI / 6)]);
const chartLine = (c, pts) => pth("M" + pts.map((p) => p.join(",")).join(" L"), c, 12);
const gear = (cx, cy, r, c) => {
  let s = circ(cx, cy, r, c);
  for (let i = 0; i < 10; i++) { const a = (Math.PI * 2 * i) / 10; s += `<rect x="${cx - 24}" y="${cy - r - 26}" width="48" height="50" rx="8" fill="${c}" transform="rotate(${(a * 180) / Math.PI} ${cx} ${cy})"/>`; }
  return s + circ(cx, cy, r * 0.42, "#1c2331");
};

// Each drawing is centered on (600, 337), about 420 px tall.
const ART = {
  "aluminum-alloy-series-guide": (t) => hexPts(600, 337, 90) && [[600, 337], [600 - 156, 337 - 90], [600 + 156, 337 - 90], [600 - 156, 337 + 90], [600 + 156, 337 + 90], [600, 337 - 180], [600, 337 + 180]].map(([x, y], i) => poly(hexPts(x, y, 84), i === 0 ? t : i % 2 ? LIGHT : t, `opacity="${i === 0 ? 1 : 0.5}"`)).join(""),
  "aluminum-ingot-purity-grades": (t) => ingot(420, 400, 360, 110, t) + ingot(440, 270, 320, 110, LIGHT) + ingot(500, 140, 200, 110, t),
  "aluminum-price-factors": (t) => chartLine(t, [[300, 480], [440, 400], [540, 440], [680, 300], [800, 330], [900, 200]]) + poly([[880, 180], [930, 190], [915, 235]], t) + poly([[640, 150], [700, 150], [662, 235], [716, 235], [620, 340], [646, 255], [596, 255]], LIGHT, 'opacity="0.9"'),
  "copper-price-factors": (t) => chartLine(t, [[290, 500], [430, 420], [540, 450], [690, 320], [800, 350], [910, 210]]) + [0, 1, 2].map((i) => `<ellipse cx="${360 + i * 0}" cy="${180 + i * 34}" rx="120" ry="34" fill="none" stroke="${LIGHT}" stroke-width="12" opacity="0.8"/>`).join("") + poly([[890, 190], [940, 200], [925, 245]], t),
  "copper-brass-bronze-difference": () => circ(500, 300, 170, "#b87333", 'opacity="0.85"') + circ(700, 300, 170, "#d4a017", 'opacity="0.75"') + circ(600, 440, 170, "#8c5a2b", 'opacity="0.75"'),
  "brass-scrap-types": (t) => [[430, 450], [520, 450], [610, 450], [700, 450], [770, 450], [480, 370], [570, 370], [660, 370], [740, 370], [525, 290], [615, 290], [700, 290], [570, 215], [655, 215]].map(([x, y], i) => rect(x - 38, y - 70, 76, 130, i % 2 ? t : "#e8c547", 18) + rect(x - 22, y - 70, 44, 22, "#1c2331", 6, 'opacity="0.35"')).join(""),
  "zinc-uses-and-galvanizing": (t) => poly([[600, 140], [830, 220], [800, 430], [600, 540], [400, 430], [370, 220]], t, 'opacity="0.35"') + poly([[600, 190], [780, 255], [758, 410], [600, 490], [442, 410], [420, 255]], t) + pth("M520 340 L580 405 L690 280", LIGHT, 22),
  "zinc-ingot-grades": (t) => [0, 1, 2, 3, 4].map((i) => rect(330 + i * 120, 480 - (i + 1) * 62, 90, (i + 1) * 62, i === 4 ? LIGHT : t, 10, `opacity="${0.55 + i * 0.11}"`)).join("") + line(300, 484, 910, 484, LIGHT, 8),
  "lead-uses-and-safety": () => poly([[600, 130], [850, 520], [350, 520]], "#e8c547") + poly([[600, 195], [790, 490], [410, 490]], "#1c2331") + rect(584, 270, 32, 130, "#e8c547", 14) + circ(600, 445, 20, "#e8c547"),
  "lead-battery-scrap-recycling": (t) => rect(390, 250, 340, 220, t, 24) + rect(450, 215, 60, 38, LIGHT, 8) + rect(610, 215, 60, 38, LIGHT, 8) + rect(425, 290, 270, 140, "#1c2331", 14, 'opacity="0.5"') + pth("M790 250 A140 140 0 0 1 800 440", LIGHT, 18) + poly([[780, 465], [840, 400], [860, 480]], LIGHT) + pth("M330 420 A140 140 0 0 1 320 230", LIGHT, 18) + poly([[340, 205], [280, 270], [262, 190]], LIGHT),
  "cast-iron-vs-steel": (t) => circ(420, 337, 160, t) + circ(780, 337, 160, LIGHT, 'opacity="0.9"') + [[370, 290], [450, 380], [400, 410], [470, 300], [360, 360], [430, 340]].map(([x, y]) => `<ellipse cx="${x}" cy="${y}" rx="22" ry="8" fill="#1c2331" transform="rotate(${(x * 7) % 90} ${x} ${y})"/>`).join("") + line(700, 337, 860, 337, "#6b7280", 6),
  "cast-iron-scrap-types": (t) => gear(470, 337, 140, t) + gear(760, 270, 90, LIGHT) + gear(740, 450, 60, t),
  "iron-scrap-types": (t) => [0, 1, 2].map((i) => { const y = 150 + i * 140, x = 330 + i * 30, c = i === 1 ? LIGHT : t; return rect(x, y, 540, 34, c, 6) + rect(x + 240, y + 34, 60, 52, c, 4) + rect(x, y + 86, 540, 34, c, 6); }).join(""),
  "rebar-types-iran": (t) => [0, 1, 2, 3].map((i) => rect(250, 190 + i * 80, 700, 46, t, 23) + Array.from({ length: 14 }, (_, k) => line(290 + k * 48, 195 + i * 80, 310 + k * 48, 231 + i * 80, "#1c2331", 6, 'opacity="0.55"')).join("")).join(""),
  "ime-how-it-works": (t) => poly([[600, 140], [860, 250], [340, 250]], t) + [0, 1, 2, 3].map((i) => rect(375 + i * 125, 270, 70, 200, LIGHT, 8)).join("") + rect(330, 485, 540, 40, t, 8) + rect(310, 525, 580, 26, LIGHT, 8, 'opacity="0.6"'),
  "dollar-effect-on-metal-prices": (t) => circ(430, 337, 150, "#e8c547") + circ(430, 337, 118, "none", 'stroke="#1c2331" stroke-width="10" opacity="0.35"') + pth("M470 275 C470 235 390 235 390 285 C390 335 470 335 470 390 C470 440 390 440 390 400", "#1c2331", 20) + line(430, 215, 430, 460, "#1c2331", 18) + pth("M640 337 L860 337", LIGHT, 16) + poly([[850, 295], [940, 337], [850, 380]], LIGHT) + ingot(740, 410, 180, 90, t),
  "how-to-read-metal-price-chart": (t) => [0, 1, 2, 3].map((i) => line(280, 190 + i * 100, 920, 190 + i * 100, "#3d4a5c", 3)).join("") + [0, 1, 2, 3, 4].map((i) => line(280 + i * 160, 170, 280 + i * 160, 480, "#3d4a5c", 3)).join("") + chartLine(t, [[290, 440], [390, 380], [470, 410], [570, 290], [670, 330], [780, 230], [900, 260]]) + [[390, 380], [570, 290], [780, 230]].map(([x, y]) => circ(x, y, 14, LIGHT)).join(""),
  "what-is-lme": (t) => circ(600, 337, 200, "none", `stroke="${t}" stroke-width="12"`) + `<ellipse cx="600" cy="337" rx="90" ry="200" fill="none" stroke="${LIGHT}" stroke-width="8" opacity="0.8"/>` + `<ellipse cx="600" cy="337" rx="200" ry="70" fill="none" stroke="${LIGHT}" stroke-width="8" opacity="0.8"/>` + line(600, 137, 600, 537, LIGHT, 8, 'opacity="0.8"') + circ(690, 250, 18, t) + circ(520, 400, 18, t),
  "scrap-trading-checklist": (t) => rect(420, 140, 360, 400, LIGHT, 28) + rect(520, 118, 160, 52, t, 14) + [0, 1, 2].map((i) => pth(`M470 ${250 + i * 95} l22 24 l44 -52`, t, 14) + line(570, 250 + i * 95, 730, 250 + i * 95, "#9ca3af", 14)).join(""),
  "metal-density-melting-point-table": (t) => line(600, 190, 600, 500, LIGHT, 14) + rect(440, 490, 320, 36, LIGHT, 10) + line(360, 215, 840, 215, LIGHT, 14) + poly([[360, 225], [270, 380], [450, 380]], t, 'opacity="0.9"') + poly([[840, 225], [750, 340], [930, 340]], "#e8c547", 'opacity="0.9"') + circ(600, 195, 26, t),
};

(async () => {
  const art = {};
  for (const k of Object.keys(ART)) art[k] = ART[k];
  const meta = JSON.parse(fs.readFileSync(path.join(__dirname, "article_covers_meta.json"), "utf8")); // slug -> metal slug
  let n = 0;
  for (const [slug, metal] of Object.entries(meta)) {
    const fn = art[slug];
    if (!fn) throw new Error("no art for " + slug);
    const tone = TONE[metal] || "#8294ad";
    const svg = `<svg xmlns="http://www.w3.org/2000/svg" width="${W}" height="${H}" viewBox="0 0 ${W} ${H}">
<defs><linearGradient id="g" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#1c2331"/><stop offset="1" stop-color="#282e3b"/></linearGradient>
<radialGradient id="r" cx="0.8" cy="0.1" r="0.9"><stop offset="0" stop-color="${tone}" stop-opacity="0.45"/><stop offset="0.6" stop-color="${tone}" stop-opacity="0"/></radialGradient></defs>
<rect width="${W}" height="${H}" fill="url(#g)"/><rect width="${W}" height="${H}" fill="url(#r)"/>
${fn(tone)}
</svg>`;
    const dir = path.join(out, slug);
    fs.mkdirSync(dir, { recursive: true });
    await sharp(Buffer.from(svg)).jpeg({ quality: 82, mozjpeg: true }).toFile(path.join(dir, "cover.jpg"));
    n++;
  }
  console.log("covers", n);
})();
