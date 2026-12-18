// Bahía Sol · atlas de señales de tráfico dibujadas por código (catálogo de señales de la vía española)
// Cada señal ocupa una celda de 128 px en un lienzo de 2048×2048 (16×16 celdas).
import * as THREE from 'three';

const CELL = 128, COLS = 16, ROWS = 16;
const RED = '#d0021b', BLUE = '#1f6fd1', YEL = '#ffd400', BLK = '#111', WHT = '#fff', GRN = '#21a838';

export function makeSignAtlas() {
  const cv = document.createElement('canvas'); cv.width = CELL * COLS; cv.height = CELL * ROWS;
  const c = cv.getContext('2d'), keys = {}; let n = 0;
  const S = (k, fn) => { const i = n++; keys[k] = i; c.save(); c.translate((i % COLS) * CELL + 64, Math.floor(i / COLS) * CELL + 64); fn(); c.restore(); };
  // ---------- formas ----------
  const path = (pts) => { c.beginPath(); pts.forEach(([x, y], i) => i ? c.lineTo(x, y) : c.moveTo(x, y)); c.closePath(); };
  const fill = (col) => { c.fillStyle = col; c.fill(); };
  const tri = (r, col) => { path([[0, -r], [r * 1.12, r * .82], [-r * 1.12, r * .82]]); fill(col); };
  const warn = (bg = WHT) => { c.lineJoin = 'round'; tri(60, WHT); tri(57, RED); tri(40, bg); c.translate(0, 10); c.scale(.62, .62); };
  const circ = (r, col) => { c.beginPath(); c.arc(0, 0, r, 0, 7); fill(col); };
  const proh = (bg = WHT) => { circ(61, WHT); circ(58, RED); circ(45, bg); c.scale(.68, .68); };
  const obl = () => { circ(61, WHT); circ(58, BLUE); c.scale(.78, .78); };
  const endS = () => { circ(61, '#8a8a8a'); circ(59, WHT); };
  const endStripes = () => { c.save(); c.beginPath(); c.arc(0, 0, 59, 0, 7); c.clip(); c.strokeStyle = '#333'; c.lineWidth = 3.2; for (let k = -2; k <= 2; k++) { c.beginPath(); c.moveTo(-60 + k * 7, 60 + k * 7); c.lineTo(60 + k * 7, -60 + k * 7); c.stroke(); } c.restore(); };
  const sq = (col = BLUE, inner = null) => { c.fillStyle = WHT; rr(-61, -61, 122, 122, 10); c.fill(); c.fillStyle = col; rr(-57, -57, 114, 114, 8); c.fill(); if (inner) { c.fillStyle = inner; rr(-40, -40, 80, 80, 3); c.fill(); } };
  const tall = (col = BLUE) => { c.fillStyle = WHT; rr(-44, -62, 88, 124, 8); c.fill(); c.fillStyle = col; rr(-40, -58, 80, 116, 6); c.fill(); c.fillStyle = WHT; rr(-31, -50, 62, 62, 2); c.fill(); c.translate(0, -19); c.scale(.46, .46); };
  const tsY = () => { c.fillStyle = BLK; rr(-46, -62, 92, 124, 8); c.fill(); c.fillStyle = YEL; rr(-42, -58, 84, 116, 6); c.fill(); };
  function rr(x, y, w, h, r) { c.beginPath(); c.moveTo(x + r, y); c.arcTo(x + w, y, x + w, y + h, r); c.arcTo(x + w, y + h, x, y + h, r); c.arcTo(x, y + h, x, y, r); c.arcTo(x, y, x + w, y, r); c.closePath(); }
  const txt = (t, sz, col = BLK, y = 4, w = 'bold') => { c.fillStyle = col; c.font = `${w} ${sz}px Arial,Helvetica,sans-serif`; c.textAlign = 'center'; c.textBaseline = 'middle'; c.fillText(t, 0, y, 116); };
  const ln = (pts, w, col = BLK, cap = 'butt') => { c.strokeStyle = col; c.lineWidth = w; c.lineCap = cap; c.lineJoin = 'round'; c.beginPath(); pts.forEach(([x, y], i) => i ? c.lineTo(x, y) : c.moveTo(x, y)); c.stroke(); };
  const arrowHead = (x, y, ang, s, col) => { c.save(); c.translate(x, y); c.rotate(ang); path([[s, 0], [-s * .6, -s * .8], [-s * .6, s * .8]]); fill(col); c.restore(); };
  const arrow = (pts, w, col) => { const a = pts.at(-2), b = pts.at(-1), ang = Math.atan2(b[1] - a[1], b[0] - a[0]); ln(pts.slice(0, -1).concat([[b[0] - Math.cos(ang) * w * .9, b[1] - Math.sin(ang) * w * .9]]), w, col); arrowHead(b[0] - Math.cos(ang) * w * .4, b[1] - Math.sin(ang) * w * .4, ang, w * 1.25, col); };
  // ---------- pictogramas ----------
  const car = (col = BLK, x = 0, y = 0, s = 1) => { c.save(); c.translate(x, y); c.scale(s, s); c.fillStyle = col; rr(-34, -6, 68, 20, 5); c.fill(); path([[-20, -6], [-13, -22], [13, -22], [22, -6]]); fill(col); c.fillStyle = col === BLK ? WHT : BLK; c.globalAlpha = col === BLK ? 1 : .0; rr(-12, -18, 10, 10, 2); c.fill(); rr(2, -18, 10, 10, 2); c.fill(); c.globalAlpha = 1; c.fillStyle = col; c.beginPath(); c.arc(-20, 16, 7, 0, 7); c.arc(20, 16, 7, 0, 7); c.fill(); c.restore(); };
  const carFront = (col = BLK, x = 0, y = 0, s = 1) => { c.save(); c.translate(x, y); c.scale(s, s); c.fillStyle = col; path([[-24, -4], [-17, -22], [17, -22], [24, -4]]); c.fill(); rr(-30, -6, 60, 24, 5); c.fill(); rr(-28, 14, 12, 12, 2); c.fill(); rr(16, 14, 12, 12, 2); c.fill(); c.fillStyle = WHT; rr(-13, -18, 26, 10, 2); c.fill(); c.beginPath(); c.arc(-19, 4, 5, 0, 7); c.arc(19, 4, 5, 0, 7); c.fill(); c.restore(); };
  const truck = (col = BLK, x = 0, y = 0, s = 1) => { c.save(); c.translate(x, y); c.scale(s, s); c.fillStyle = col; c.fillRect(-40, -24, 56, 34); path([[18, -14], [32, -14], [40, -2], [40, 10], [18, 10]]); fill(col); c.beginPath(); c.arc(-26, 14, 7, 0, 7); c.arc(-10, 14, 7, 0, 7); c.arc(28, 14, 7, 0, 7); c.fill(); c.restore(); };
  const wheel = (x, y, r, w = 4, col = BLK) => { c.strokeStyle = col; c.lineWidth = w; c.beginPath(); c.arc(x, y, r, 0, 7); c.stroke(); };
  const bicycle = (col = BLK) => { wheel(-22, 14, 15, 5, col); wheel(22, 14, 15, 5, col); ln([[-22, 14], [-6, -10], [16, -10], [22, 14]], 5, col); ln([[-6, -10], [2, 14], [16, -10]], 5, col); ln([[-10, -16], [0, -16]], 5, col, 'round'); ln([[14, -10], [12, -20], [20, -22]], 5, col, 'round'); };
  const moto = (col = BLK) => { wheel(-24, 16, 14, 6, col); wheel(26, 16, 14, 6, col); c.fillStyle = col; path([[-16, 0], [-4, -10], [18, -10], [26, 6], [4, 10]]); c.fill(); c.beginPath(); c.arc(6, -38, 8, 0, 7); c.fill(); ln([[2, -28], [-4, -8], [12, 2]], 10, col, 'round'); ln([[4, -26], [20, -16]], 7, col, 'round'); };
  const person = (col = BLK, x = 0, y = 0, s = 1) => { c.save(); c.translate(x, y); c.scale(s, s); c.fillStyle = col; c.beginPath(); c.arc(4, -40, 9, 0, 7); c.fill(); ln([[2, -28], [-2, 6]], 13, col, 'round'); ln([[-2, 6], [-12, 26], [-16, 42]], 9, col, 'round'); ln([[-2, 6], [8, 24], [16, 40]], 9, col, 'round'); ln([[0, -24], [-14, -6]], 7, col, 'round'); ln([[2, -24], [16, -8]], 7, col, 'round'); c.restore(); };
  const cow = (col = BLK) => { c.fillStyle = col; rr(-34, -18, 58, 28, 8); c.fill(); path([[22, -16], [40, -22], [44, -10], [30, 2]]); c.fill(); for (const x of [-30, -20, 8, 18]) c.fillRect(x, 6, 7, 26); ln([[-34, -14], [-40, 8]], 3, col); };
  const deer = (col = BLK) => { ln([[-28, 0], [10, -14]], 14, col, 'round'); ln([[8, -14], [22, -34]], 8, col, 'round'); c.fillStyle = col; c.beginPath(); c.arc(25, -36, 7, 0, 7); c.fill(); ln([[22, -40], [16, -54], [8, -58]], 3, col); ln([[18, -50], [26, -58]], 3, col); ln([[-24, 2], [-38, 24], [-46, 30]], 5, col, 'round'); ln([[-20, 2], [-22, 30]], 5, col, 'round'); ln([[4, -10], [24, 8], [36, 4]], 5, col, 'round'); ln([[6, -8], [8, 24]], 5, col, 'round'); };
  const train = (col = BLK) => { c.fillStyle = col; c.fillRect(-36, -14, 60, 26); c.fillRect(8, -30, 18, 16); c.fillRect(-30, -32, 10, 18); c.beginPath(); c.arc(-25, -40, 8, 0, 7); c.arc(-14, -46, 6, 0, 7); c.fill(); for (const x of [-26, -8, 12]) { c.beginPath(); c.arc(x, 16, 8, 0, 7); c.fill(); } c.fillRect(-44, 26, 88, 4); };
  const tram = (col = BLK) => { c.fillStyle = col; rr(-42, -24, 84, 40, 6); c.fill(); c.fillStyle = WHT; for (let x = -34; x < 34; x += 16) c.fillRect(x, -16, 11, 12); c.fillStyle = col; ln([[0, -24], [-10, -40], [10, -40]], 4, col); c.fillRect(-44, 22, 88, 4); };
  const worker = (col = BLK) => { c.fillStyle = col; c.beginPath(); c.arc(-8, -38, 9, 0, 7); c.fill(); ln([[-10, -26], [-2, 4]], 13, col, 'round'); ln([[-2, 4], [-16, 36]], 9, col, 'round'); ln([[-2, 4], [12, 36]], 9, col, 'round'); ln([[-8, -20], [18, -6]], 7, col, 'round'); ln([[18, -16], [20, 26]], 4, col); path([[8, 26], [32, 26], [26, 38], [12, 38]]); fill(col); path([[22, 36], [48, 36], [40, 22]]); fill(col); };
  const curveR = (col = BLK, mir = 1) => { c.save(); c.scale(mir, 1); ln([[-10, 40], [-10, 0], [-6, -16], [6, -26], [20, -28]], 13, col); arrowHead(30, -28, 0, 16, col); c.restore(); };
  const curves = (col = BLK, mir = 1) => { c.save(); c.scale(mir, 1); ln([[-12, 42], [-12, 24], [12, 6], [12, -6], [-10, -24], [-10, -34]], 12, col); arrowHead(-10, -42, -Math.PI / 2, 15, col); c.restore(); };
  const bumps = (col = BLK, kind) => { c.fillStyle = col; if (kind === 'irr') { c.beginPath(); c.moveTo(-48, 20); c.quadraticCurveTo(-36, -10, -22, 6); c.quadraticCurveTo(-8, 20, 6, 0); c.quadraticCurveTo(22, -14, 34, 8); c.quadraticCurveTo(42, 14, 48, 20); c.closePath(); c.fill(); }
    else if (kind === 'res') { c.fillRect(-48, 14, 96, 8); c.beginPath(); c.ellipse(0, 14, 26, 18, 0, Math.PI, 0); c.fill(); }
    else { c.fillRect(-48, -2, 26, 24); c.fillRect(22, -2, 26, 24); c.beginPath(); c.moveTo(-22, -2); c.quadraticCurveTo(0, 40, 22, -2); c.lineTo(22, 22); c.lineTo(-22, 22); c.fill(); } };
  const narrow = (col = BLK, kind = 'both') => { const L = kind === 'right' ? 0 : 1, R = kind === 'left' ? 0 : 1; ln([[-22, 42], [-22, 8], [-22 + 10 * L, -8], [-22 + 10 * L, -42]], 9, col); ln([[22, 42], [22, 8], [22 - 10 * R, -8], [22 - 10 * R, -42]], 9, col); };
  const slip = (col = BLK) => { car(col, 6, -18, .7); ln([[-30, 40], [-14, 26], [-30, 14], [-12, 4], [-26, -8]], 4, col); ln([[-6, 40], [10, 26], [-6, 14], [12, 4], [-2, -6]], 4, col); };
  const rocks = (col = BLK) => { path([[48, -46], [48, 40], [-10, 40], [10, 20], [18, -10]]); fill(col); c.fillStyle = col; for (const [x, y, r] of [[-6, -2, 6], [-16, 12, 5], [-24, 28, 7], [-4, 24, 4]]) { c.beginPath(); c.arc(x, y, r, 0, 7); c.fill(); } c.fillRect(-48, 38, 96, 6); };
  const gravel = (col = BLK) => { car(col, -14, 8, .75); c.fillStyle = col; for (const [x, y] of [[16, -6], [24, -16], [30, -4], [22, 4], [36, -12], [28, 10]]) { c.beginPath(); c.arc(x, y, 3.5, 0, 7); c.fill(); } c.fillRect(-48, 30, 96, 5); };
  const wind = (col = BLK) => { ln([[-40, 40], [-40, -30]], 5, col); c.fillStyle = col; path([[-40, -30], [36, -18], [36, 2], [-40, -6]]); c.fill(); c.fillStyle = WHT; for (const x of [-22, 4]) { path([[x, -26], [x + 10, -24], [x + 10, -5], [x, -6]]); c.fill(); } };
  const queue = (col = BLK) => { car(col, 18, -14, .55); car(col, 2, 0, .6); carFront(col, -8, 20, .65); };
  const snow = (col = BLK) => { for (let k = 0; k < 6; k++) { const a = k / 6 * Math.PI * 2; ln([[0, 0], [Math.cos(a) * 34, Math.sin(a) * 34]], 5, col); ln([[Math.cos(a) * 20, Math.sin(a) * 20], [Math.cos(a + .4) * 30, Math.sin(a + .4) * 30]], 4, col); ln([[Math.cos(a) * 20, Math.sin(a) * 20], [Math.cos(a - .4) * 30, Math.sin(a - .4) * 30]], 4, col); } };
  const excl = (col = BLK) => { path([[-7, -40], [7, -40], [4, 18], [-4, 18]]); fill(col); c.beginPath(); c.arc(0, 32, 7, 0, 7); fill(col); };
  const tlight = () => { c.fillStyle = '#e01b1b'; c.beginPath(); c.arc(0, -32, 13, 0, 7); c.fill(); c.fillStyle = '#ff9d00'; c.beginPath(); c.arc(0, 0, 13, 0, 7); c.fill(); c.fillStyle = '#20b84a'; c.beginPath(); c.arc(0, 32, 13, 0, 7); c.fill(); };
  const round = (col) => { for (let k = 0; k < 3; k++) { const a0 = k / 3 * Math.PI * 2 + .35, a1 = a0 + 1.45; c.strokeStyle = col; c.lineWidth = 9; c.beginPath(); c.arc(0, 0, 30, a0, a1); c.stroke(); arrowHead(Math.cos(a1) * 30, Math.sin(a1) * 30, a1 + Math.PI / 2, 12, col); } };
  const xing = (col = BLK) => { ln([[0, 42], [0, -40]], 13, col); ln([[-34, 0], [34, 0]], 13, col); };
  const fence = (col = BLK) => { c.fillStyle = col; for (const x of [-30, -10, 10, 30]) c.fillRect(x - 5, -34, 10, 72); c.fillRect(-44, -20, 88, 9); c.fillRect(-44, 14, 88, 9); };
  const plane = (col = BLK) => { c.fillStyle = col; rr(-44, -6, 88, 12, 6); c.fill(); path([[-6, -4], [10, -40], [18, -40], [12, -4]]); c.fill(); path([[-6, 4], [10, 40], [18, 40], [12, 4]]); c.fill(); path([[-40, -2], [-46, -18], [-38, -18], [-30, -2]]); c.fill(); };
  const kids = (col = BLK) => { person(col, -14, 4, .75); person(col, 18, 10, .6); };
  const slope = (col = BLK, up) => { c.save(); if (up) c.scale(-1, 1); path([[-50, -16], [50, 40], [-50, 40]]); fill(col); c.restore(); c.save(); c.rotate(up ? -.5 : .5); txt('10%', 24, col, -20); c.restore(); };
  const twoWay = (col = BLK) => { arrow([[-14, -40], [-14, 40]], 9, col); arrow([[14, 40], [14, -40]], 9, col); };
  const quayCar = (col = BLK) => { car(col, -6, -10, .7); c.save(); c.rotate(.35); c.restore(); c.fillStyle = col; c.fillRect(-48, 4, 40, 40); ln([[-8, 30], [6, 24], [20, 30], [34, 24], [48, 30]], 4, col); ln([[-8, 42], [6, 36], [20, 42], [34, 36], [48, 42]], 4, col); };
  const lowVis = (col = BLK) => { car(col, 0, 16, .85); c.fillStyle = col; for (let k = 0; k < 18; k++) { c.beginPath(); c.arc(((k * 37) % 80) - 40, ((k * 53) % 40) - 40, 2.6, 0, 7); c.fill(); } };
  const P_ = (col = WHT, sz = 96) => txt('P', sz, col, 6, '900');

  // ===== peligro (triángulo con borde rojo) =====
  S('P1', () => { warn(); xing(); });
  S('P1a', () => { warn(); ln([[0, 44], [0, -40]], 14); ln([[4, 0], [32, 0]], 9); });
  S('P1b', () => { warn(); ln([[0, 44], [0, -40]], 14); ln([[-4, 0], [-32, 0]], 9); });
  S('P2', () => { warn(); ln([[-28, -28], [28, 28]], 14); ln([[28, -28], [-28, 28]], 14); });
  S('P3', () => { warn(); tlight(); });
  S('P4', () => { warn(); round(BLK); });
  S('P7', () => { warn(); fence(); });
  S('P8', () => { warn(); train(); });
  S('P6', () => { warn(); tram(); });
  S('P12', () => { warn(); plane(); });
  S('P13a', () => { warn(); curveR(BLK, 1); });
  S('P13b', () => { warn(); curveR(BLK, -1); });
  S('P14a', () => { warn(); curves(BLK, 1); });
  S('P14b', () => { warn(); curves(BLK, -1); });
  S('P15', () => { warn(); bumps(BLK, 'irr'); });
  S('P15a', () => { warn(); bumps(BLK, 'res'); });
  S('P15b', () => { warn(); bumps(BLK, 'bad'); });
  S('P16a', () => { warn(); slope(BLK, false); });
  S('P16b', () => { warn(); slope(BLK, true); });
  S('P17', () => { warn(); narrow(BLK, 'both'); });
  S('P17a', () => { warn(); narrow(BLK, 'right'); });
  S('P17b', () => { warn(); narrow(BLK, 'left'); });
  S('P18', () => { warn(); worker(); });
  S('P19', () => { warn(); slip(); });
  S('P20', () => { warn(); person(); });
  S('P21', () => { warn(); kids(); });
  S('P22', () => { warn(); bicycle(); });
  S('P23', () => { warn(); cow(); });
  S('P24', () => { warn(); deer(); });
  S('P25', () => { warn(); twoWay(); });
  S('P26', () => { warn(); rocks(); });
  S('P27', () => { warn(); quayCar(); });
  S('P28', () => { warn(); gravel(); });
  S('P30', () => { warn(); wind(); });
  S('P31', () => { warn(); queue(); });
  S('P33', () => { warn(); lowVis(); });
  S('P34', () => { warn(); snow(); });
  S('P50', () => { warn(); excl(); });
  S('P11', () => { c.rotate(.55); for (const a of [0, 1]) { c.save(); c.rotate(a ? -1.1 : 0); c.fillStyle = RED; rr(-60, -11, 120, 22, 3); c.fill(); c.fillStyle = WHT; rr(-55, -6, 110, 12, 2); c.fill(); c.restore(); } });
  S('P11a', () => { c.translate(0, -12); c.rotate(.55); for (const a of [0, 1]) { c.save(); c.rotate(a ? -1.1 : 0); c.fillStyle = RED; rr(-60, -10, 120, 20, 3); c.fill(); c.fillStyle = WHT; rr(-55, -5, 110, 10, 2); c.fill(); c.restore(); } c.rotate(-.55); c.translate(0, 40); c.fillStyle = RED; c.beginPath(); c.moveTo(-58, 8); c.lineTo(0, -22); c.lineTo(58, 8); c.lineTo(58, 22); c.lineTo(0, -8); c.lineTo(-58, 22); c.closePath(); c.fill(); });
  // semáforos de tranvía: franjas blancas sobre disco negro (detente, de frente, izquierda, derecha)
  for (const [k, ang] of [['TRAM_S', Math.PI / 2], ['TRAM_F', 0], ['TRAM_I', -Math.PI / 4], ['TRAM_D', Math.PI / 4]]) S(k, () => { circ(60, '#111'); c.rotate(ang); c.fillStyle = WHT; c.fillRect(-7, -44, 14, 88); });
  // obras (fondo amarillo)
  S('TP18', () => { warn(YEL); worker(); });
  S('TP17', () => { warn(YEL); narrow(BLK, 'both'); });
  S('TP17a', () => { warn(YEL); narrow(BLK, 'right'); });
  S('TP50', () => { warn(YEL); excl(); });
  S('TP15', () => { warn(YEL); bumps(BLK, 'irr'); });
  S('TP3', () => { warn(YEL); tlight(); });
  S('TP28', () => { warn(YEL); gravel(); });
  S('TP19', () => { warn(YEL); slip(); });
  S('TS54', () => { tsY(); arrow([[-14, 50], [-14, -46]], 7, BLK); ln([[20, 50], [20, 14], [-14, -16]], 6); });
  S('TS55', () => { tsY(); arrow([[14, 50], [14, -46]], 7, BLK); ln([[-20, 50], [-20, 14], [14, -16]], 6); });
  S('TS52', () => { tsY(); arrow([[-26, 50], [-26, -46]], 6, BLK); arrow([[0, 50], [0, -46]], 6, BLK); ln([[26, 50], [26, 14], [0, -14]], 5); });
  S('TS60', () => { tsY(); c.fillStyle = BLK; for (let y = -40; y <= 40; y += 9) { c.beginPath(); c.arc(-24 + Math.sin(y / 30) * 14, y, 3, 0, 7); c.fill(); } arrow([[8, 50], [8, 20], [-12, -10], [-12, -46]], 7, BLK); c.fillRect(20, -54, 7, 14); c.fillRect(2, 38, 7, 14); });
  // ===== prioridad =====
  S('R1', () => { path([[0, 58], [-64, -54], [64, -54]]); fill(RED); path([[0, 34], [-38, -38], [38, -38]]); fill(WHT); });
  S('R2', () => { const oct = (r, col) => { c.beginPath(); for (let k = 0; k < 8; k++) { const a = (k + .5) / 8 * Math.PI * 2; c.lineTo(Math.cos(a) * r, Math.sin(a) * r); } c.closePath(); fill(col); }; oct(62, WHT); oct(57, RED); txt('STOP', 38, WHT, 4, '900'); });
  S('R3', () => { c.rotate(Math.PI / 4); c.fillStyle = BLK; c.fillRect(-44, -44, 88, 88); c.fillStyle = WHT; c.fillRect(-40, -40, 80, 80); c.fillStyle = YEL; c.fillRect(-24, -24, 48, 48); });
  S('R4', () => { c.save(); c.rotate(Math.PI / 4); c.fillStyle = BLK; c.fillRect(-44, -44, 88, 88); c.fillStyle = WHT; c.fillRect(-40, -40, 80, 80); c.fillStyle = YEL; c.fillRect(-24, -24, 48, 48); c.restore(); ln([[-34, 34], [34, -34]], 12, BLK); });
  S('R5', () => { proh(); arrow([[16, -40], [16, 40]], 9, BLK); arrow([[-16, 40], [-16, -40]], 9, RED); });
  S('R6', () => { sq(); arrow([[-18, -42], [-18, 42]], 10, RED); arrow([[18, 42], [18, -42]], 10, WHT); });
  // ===== prohibición =====
  S('R100', () => { proh(); });
  S('R101', () => { circ(61, WHT); circ(58, RED); c.fillStyle = WHT; c.fillRect(-42, -10, 84, 20); });
  S('R102', () => { circ(61, WHT); circ(58, RED); circ(45, WHT); c.fillStyle = RED; c.fillRect(-46, -4, 92, 8); c.save(); c.translate(0, -22); c.scale(.42, .42); carFront(BLK); c.restore(); c.save(); c.translate(0, 24); c.scale(.36, .36); moto(); c.restore(); });
  S('R103', () => { proh(); car(BLK, 0, 0, 1.05); });
  S('R104', () => { proh(); moto(); });
  S('R106', () => { proh(); truck(BLK, 0, 0, 1); });
  S('R107', () => { proh(); truck(BLK, 0, 0, 1); txt('3,5t', 16, WHT, -8); });
  S('R111', () => { proh(); c.fillStyle = BLK; rr(-30, -20, 44, 26, 4); c.fill(); c.beginPath(); c.arc(-20, 14, 16, 0, 7); c.arc(22, 18, 10, 0, 7); c.fill(); });
  S('R114', () => { proh(); bicycle(); });
  S('R116', () => { proh(); person(); });
  S('R117', () => { proh(); deer(); });
  S('R200', () => { circ(61, WHT); circ(58, RED); circ(45, WHT); c.fillStyle = BLK; c.fillRect(-38, -8, 76, 16); });
  S('R201', () => { proh(); txt('3,5t', 52, BLK, 4, '900'); });
  S('R203', () => { proh(); truck(BLK, 0, -10, .8); arrow([[-10, 34], [-44, 34]], 4, BLK); arrow([[10, 34], [44, 34]], 4, BLK); txt('6 m', 18, BLK, 34); });
  S('R204', () => { proh(); txt('2,4', 54, BLK, 6, '900'); arrowHead(-50, 4, 0, 12, BLK); arrowHead(50, 4, Math.PI, 12, BLK); });
  S('R205', () => { proh(); txt('3,5m', 46, BLK, 6, '900'); arrowHead(0, -48, Math.PI / 2, 12, BLK); arrowHead(0, 50, -Math.PI / 2, 12, BLK); });
  for (const v of [20, 30, 40, 50, 60, 70, 80, 90, 100, 120]) S('R301_' + v, () => { circ(61, WHT); circ(58, RED); circ(46, WHT); txt(String(v), v >= 100 ? 44 : 58, BLK, 5, '900'); });
  S('R302', () => { c.save(); proh(); ln([[-16, 42], [-16, -16], [24, -16]], 12); arrowHead(32, -16, 0, 16, BLK); c.restore(); ln([[-40, 40], [40, -40]], 8, RED); });
  S('R303', () => { c.save(); proh(); ln([[16, 42], [16, -16], [-24, -16]], 12); arrowHead(-32, -16, Math.PI, 16, BLK); c.restore(); ln([[-40, 40], [40, -40]], 8, RED); });
  S('R304', () => { c.save(); proh(); ln([[18, 42], [18, -8], [16, -22], [0, -32], [-16, -22], [-18, -8], [-18, 18]], 11); arrowHead(-18, 30, Math.PI / 2, 15, BLK); c.restore(); ln([[-40, 40], [40, -40]], 8, RED); });
  S('R305', () => { proh(); car(RED, -24, 0, .62); car(BLK, 24, 0, .62); });
  S('R306', () => { proh(); truck(RED, -24, 0, .5); car(BLK, 26, 0, .6); });
  S('R307', () => { circ(61, WHT); circ(58, RED); circ(44, BLUE); ln([[-31, -31], [31, 31]], 12, RED); ln([[31, -31], [-31, 31]], 12, RED); });
  S('R308', () => { circ(61, WHT); circ(58, RED); circ(44, BLUE); ln([[-31, -31], [31, 31]], 12, RED); });
  S('R308a', () => { circ(61, WHT); circ(58, RED); circ(44, BLUE); c.fillStyle = WHT; c.fillRect(-5, -40, 10, 80); ln([[-31, -31], [31, 31]], 12, RED); });
  S('R309', () => { c.fillStyle = BLK; rr(-62, -62, 124, 124, 12); c.fill(); c.fillStyle = WHT; rr(-56, -56, 112, 112, 8); c.fill(); c.scale(.8, .8); circ(61, RED); circ(46, BLUE); ln([[-33, -33], [33, 33]], 12, RED); });
  S('R310', () => { c.save(); proh(); c.fillStyle = BLK; path([[-40, -8], [-6, -8], [26, -26], [26, 26], [-6, 8], [-40, 8]]); c.fill(); c.beginPath(); c.arc(34, 0, 8, 0, 7); c.fill(); c.restore(); ln([[-40, 40], [40, -40]], 8, RED); });
  // ===== obligación (círculo azul) =====
  S('R400a', () => { obl(); arrow([[-40, 0], [44, 0]], 16, WHT); });
  S('R400b', () => { obl(); arrow([[40, 0], [-44, 0]], 16, WHT); });
  S('R400c', () => { obl(); arrow([[0, 46], [0, -48]], 16, WHT); });
  S('R400d', () => { obl(); ln([[-12, 46], [-12, -6], [-6, -16], [10, -16]], 15, WHT); arrowHead(24, -16, 0, 20, WHT); });
  S('R400e', () => { obl(); ln([[12, 46], [12, -6], [6, -16], [-10, -16]], 15, WHT); arrowHead(-24, -16, Math.PI, 20, WHT); });
  S('R401a', () => { obl(); arrow([[-30, -30], [30, 30]], 16, WHT); });
  S('R401b', () => { obl(); arrow([[30, -30], [-30, 30]], 16, WHT); });
  S('R402', () => { obl(); round(WHT); });
  S('R403a', () => { obl(); arrow([[-10, 46], [-10, -46]], 12, WHT); ln([[-10, 10], [0, -4], [20, -4]], 10, WHT); arrowHead(30, -4, 0, 15, WHT); });
  S('R403b', () => { obl(); arrow([[10, 46], [10, -46]], 12, WHT); ln([[10, 10], [0, -4], [-20, -4]], 10, WHT); arrowHead(-30, -4, Math.PI, 15, WHT); });
  S('R403c', () => { obl(); ln([[0, 46], [0, 0]], 12, WHT); ln([[0, 4], [-10, -10], [-30, -10]], 11, WHT); arrowHead(-40, -10, Math.PI, 15, WHT); ln([[0, 4], [10, -10], [30, -10]], 11, WHT); arrowHead(40, -10, 0, 15, WHT); });
  S('R404', () => { obl(); carFront(WHT, 0, 0, 1.2); });
  S('R405', () => { obl(); moto(WHT); });
  S('R406', () => { obl(); truck(WHT, 0, 0, 1.05); });
  S('R407', () => { obl(); bicycle(WHT); });
  S('R410', () => { obl(); person(WHT); });
  S('R411', () => { obl(); txt('30', 60, WHT, 5, '900'); });
  S('R417', () => { obl(); c.fillStyle = BLK; c.beginPath(); c.arc(0, -36, 9, 0, 7); c.fill(); ln([[-2, -24], [-6, 10], [22, 12], [22, 40]], 12, BLK, 'round'); ln([[-24, -20], [24, 22]], 6, WHT); });
  // ===== fin de prohibición =====
  S('R500', () => { endS(); endStripes(); });
  for (const v of [30, 40, 50, 60, 70, 80, 90]) S('R501_' + v, () => { endS(); txt(String(v), 58, '#9a9a9a', 5, '900'); endStripes(); });
  S('R502', () => { endS(); car('#9a9a9a', -24, 0, .62); car('#9a9a9a', 24, 0, .62); endStripes(); });
  S('R505', () => { endS(); c.fillStyle = '#9a9a9a'; path([[-40, -8], [-6, -8], [26, -26], [26, 26], [-6, 8], [-40, 8]]); c.fill(); endStripes(); });
  S('R506', () => { circ(61, WHT); circ(58, BLUE); txt('30', 60, WHT, 5, '900'); ln([[-40, 40], [40, -40]], 12, RED); });
  // ===== indicación (azul) =====
  S('S11', () => { sq(); arrow([[0, 46], [0, -46]], 18, WHT); });
  S('S11a', () => { sq(); arrow([[-18, 46], [-18, -46]], 12, WHT); arrow([[18, 46], [18, -46]], 12, WHT); });
  S('S12', () => { sq(); arrow([[-44, 0], [46, 0]], 18, WHT); });
  S('S13', () => { sq(); c.fillStyle = WHT; path([[0, -48], [48, 40], [-48, 40]]); c.fill(); c.fillStyle = BLK; for (let k = -3; k <= 3; k++) c.fillRect(k * 10 - 3, 26, 6, 8); person(BLK, 0, -2, .55); });
  S('S15a', () => { sq(); c.fillStyle = WHT; c.fillRect(-10, -20, 20, 66); c.fillStyle = RED; c.fillRect(-32, -36, 64, 20); });
  S('S17', () => { sq(); P_(); });
  S('S18', () => { sq(); txt('TAXI', 44, WHT, 6, '900'); });
  S('S19', () => { sq(); c.fillStyle = WHT; rr(-36, -36, 72, 72, 4); c.fill(); c.fillStyle = BLK; rr(-30, -18, 60, 30, 5); c.fill(); c.fillStyle = WHT; for (let x = -24; x < 24; x += 13) c.fillRect(x, -12, 9, 9); c.fillStyle = BLK; c.beginPath(); c.arc(-16, 14, 6, 0, 7); c.arc(16, 14, 6, 0, 7); c.fill(); });
  S('S20', () => { sq(); c.fillStyle = WHT; rr(-36, -36, 72, 72, 4); c.fill(); c.scale(.7, .7); tram(BLK); });
  S('S23', () => { sq(); c.fillStyle = WHT; c.fillRect(-40, 4, 80, 10); c.fillRect(-40, -10, 10, 32); c.fillRect(30, 4, 10, 18); rr(-24, -12, 36, 12, 4); c.fill(); c.fillStyle = RED; c.fillRect(10, -46, 30, 10); c.fillRect(20, -56, 10, 30); });
  S('S28', () => { sq(); person(WHT, -28, 0, .55); c.fillStyle = WHT; path([[4, -12], [24, -30], [44, -12], [44, 14], [4, 14]]); c.fill(); kids(WHT); });
  S('S30', () => { c.fillStyle = BLK; rr(-62, -62, 124, 124, 10); c.fill(); c.fillStyle = WHT; rr(-58, -58, 116, 116, 8); c.fill(); txt('ZONA', 20, BLK, -40, '900'); c.translate(0, 12); c.scale(.62, .62); circ(61, RED); circ(46, WHT); txt('30', 60, BLK, 5, '900'); });
  S('S31', () => { c.fillStyle = BLK; rr(-62, -62, 124, 124, 10); c.fill(); c.fillStyle = WHT; rr(-58, -58, 116, 116, 8); c.fill(); txt('ZONA', 20, '#888', -40, '900'); c.translate(0, 12); c.scale(.62, .62); circ(61, '#999'); circ(46, WHT); txt('30', 60, '#999', 5, '900'); ln([[-50, 50], [50, -50]], 8, BLK); });
  S('S33', () => { sq(GRN); bicycle(WHT); });
  S('S5', () => { sq(); c.fillStyle = WHT; rr(-36, -36, 72, 72, 4); c.fill(); c.fillStyle = BLK; c.beginPath(); c.arc(0, 8, 28, Math.PI, 0); c.lineTo(28, 30); c.lineTo(-28, 30); c.fill(); c.fillStyle = WHT; c.beginPath(); c.arc(0, 12, 16, Math.PI, 0); c.lineTo(16, 30); c.lineTo(-16, 30); c.fill(); });
  S('S7_70', () => { sq(); txt('70', 76, WHT, 6, '900'); });
  S('S22', () => { sq(); ln([[16, 44], [16, -12], [12, -26], [0, -32], [-12, -26], [-16, -12], [-16, 10]], 12, WHT); arrowHead(-16, 24, Math.PI / 2, 18, WHT); });
  S('S27', () => { sq(); txt('SOS', 46, WHT, -18, '900'); arrow([[40, 22], [-44, 22]], 12, WHT); });
  S('S50', () => { sq(); arrow([[-26, 46], [-26, -46]], 10, WHT); arrow([[2, 46], [2, -46]], 10, WHT); arrow([[30, 46], [30, -46]], 10, WHT); });
  S('S60a', () => { sq(); arrow([[16, 46], [16, -46]], 10, WHT); ln([[16, 20], [-20, -12]], 9, WHT); arrowHead(-20, -24, -Math.PI / 2 - .3, 14, WHT); });
  S('S124', () => { sq(); c.fillStyle = WHT; rr(-48, -26, 96, 52, 4); c.fill(); c.fillStyle = BLUE; c.fillRect(-44, -22, 36, 44); c.save(); c.translate(-26, 0); txt('P', 38, WHT, 3, '900'); c.restore(); txt('+', 26, BLK, 0, '900'); c.save(); c.translate(26, 2); c.scale(.4, .4); train(BLK); c.restore(); });
  S('S126', () => { sq(); c.fillStyle = WHT; rr(-48, -26, 96, 52, 4); c.fill(); c.fillStyle = BLUE; c.fillRect(-44, -22, 36, 44); c.save(); c.translate(-26, 0); txt('P', 38, WHT, 3, '900'); c.restore(); txt('+', 26, BLK, 0, '900'); c.save(); c.translate(26, 0); c.fillStyle = BLK; rr(-22, -14, 44, 26, 5); c.fill(); c.fillStyle = WHT; for (let x = -17; x < 17; x += 10) c.fillRect(x, -10, 7, 7); c.restore(); });
  // servicios (rectángulo azul con recuadro blanco)
  S('S100', () => { c.save(); tall(); c.fillStyle = RED; c.fillRect(-14, -46, 28, 92); c.fillRect(-46, -14, 92, 28); c.restore(); txt('S.O.S.', 20, WHT, 36, '900'); });
  S('S101', () => { tall(); c.fillStyle = RED; c.fillRect(-14, -46, 28, 92); c.fillRect(-46, -14, 92, 28); });
  S('S102', () => { tall(); txt('itv', 80, BLK, 0, '900'); });
  S('S103', () => { tall(); c.fillStyle = BLK; c.fillRect(-10, -20, 20, 66); c.fillRect(-30, -46, 60, 22); c.fillRect(-30, -46, 14, 36); c.fillRect(16, -46, 14, 36); });
  S('S104', () => { tall(); c.fillStyle = BLK; c.beginPath(); c.arc(10, 0, 40, 1.9, 4.4); c.lineWidth = 22; c.strokeStyle = BLK; c.stroke(); });
  S('S105', () => { tall(); c.fillStyle = BLK; rr(-34, -40, 44, 84, 6); c.fill(); c.fillStyle = WHT; c.fillRect(-26, -30, 28, 18); ln([[10, -20], [30, -10], [30, 30], [16, 30]], 6); });
  S('S106', () => { tall(); c.fillStyle = BLK; rr(-34, -40, 44, 84, 6); c.fill(); c.fillStyle = WHT; c.fillRect(-26, -30, 28, 18); ln([[10, -20], [30, -10], [30, 30], [16, 30]], 6); });
  S('S107', () => { tall(); c.fillStyle = BLK; path([[0, -40], [44, 36], [-44, 36]]); c.fill(); c.fillStyle = WHT; path([[0, 0], [14, 36], [-14, 36]]); c.fill(); });
  S('S108', () => { tall(); c.fillStyle = BLK; c.fillRect(-40, 22, 80, 10); c.fillRect(10, -40, 12, 64); c.fillRect(-12, -40, 26, 10); c.fillRect(-14, -36, 8, 18); });
  S('S110', () => { tall(); c.fillStyle = BLK; c.fillRect(-44, -4, 88, 22); c.fillRect(-44, -30, 10, 56); c.fillRect(34, -4, 10, 30); rr(-30, -24, 30, 18, 6); c.fill(); });
  S('S111', () => { tall(); ln([[-26, -40], [26, 40]], 14, BLK, 'round'); ln([[26, -40], [-26, 40]], 14, BLK, 'round'); });
  S('S112', () => { tall(); c.fillStyle = BLK; rr(-30, -14, 50, 36, 10); c.fill(); ln([[20, -6], [36, 0], [22, 12]], 7); c.fillRect(-44, 26, 88, 8); });
  S('S113', () => { tall(); c.fillStyle = BLK; rr(-40, -26, 66, 44, 10); c.fill(); c.beginPath(); c.arc(-14, 22, 12, 0, 7); c.fill(); c.fillRect(26, 6, 18, 6); });
  S('S114', () => { tall(); c.fillStyle = BLK; path([[-26, -46], [-6, 0], [-46, 0]]); c.fill(); c.fillRect(-30, 0, 8, 22); c.fillRect(-10, 6, 56, 8); c.fillRect(0, 14, 6, 26); c.fillRect(34, 14, 6, 26); c.fillRect(-4, 24, 48, 6); });
  S('S115', () => { tall(); person(BLK, -14, 2, .8); person(BLK, 22, 4, .7); });
  S('S116', () => { tall(); c.fillStyle = BLK; path([[0, -46], [30, -6], [-30, -6]]); c.fill(); rr(-36, 0, 60, 36, 8); c.fill(); });
  S('S117', () => { tall(); c.fillStyle = BLK; path([[-28, -46], [-10, -6], [-46, -6]]); c.fill(); c.fillRect(-32, -6, 8, 46); path([[0, -14], [24, -40], [48, -14], [48, 40], [0, 40]]); c.fill(); });
  S('S118', () => { tall(); c.fillStyle = BLK; c.beginPath(); c.arc(4, -36, 10, 0, 7); c.fill(); path([[-14, -16], [12, -16], [2, 30], [12, 30], [10, 40], [-18, 40], [-14, 30], [-8, 30], [-2, -6], [-16, -6]]); c.fill(); });
  S('S119', () => { tall(); c.fillStyle = BLK; c.beginPath(); c.ellipse(-4, 16, 34, 16, 0, 0, 7); c.fill(); path([[26, 16], [46, 0], [46, 32]]); c.fill(); ln([[0, -46], [0, -4]], 3); });
  S('S120', () => { tall(); deer(BLK); });
  S('S121', () => { tall(); c.fillStyle = BLK; c.fillRect(-46, -30, 92, 14); for (const x of [-40, -12, 16]) c.fillRect(x, -16, 22, 56); c.fillStyle = WHT; c.beginPath(); c.arc(0, 40, 14, Math.PI, 0); c.fill(); });
  S('S122', () => { tall(); car(BLK, 0, 10, 1.1); c.fillStyle = BLK; for (let x = -36; x <= 36; x += 12) c.fillRect(x - 3, -40, 6, 16); });
  S('S123', () => { tall(); txt('P', 84, BLK, 6, '900'); });
  // ===== ampliación del catálogo =====
  const stripe = (col = RED, w = 9) => ln([[-50, 50], [50, -50]], w, col);
  const horse = (col = BLK, x = 0, y = 0, s = 1) => { c.save(); c.translate(x, y); c.scale(s, s); c.fillStyle = col; rr(-30, -8, 50, 20, 9); c.fill(); path([[14, -6], [26, -30], [36, -26], [24, 2]]); c.fill(); path([[30, -30], [40, -24], [38, -18], [28, -22]]); c.fill(); for (const x2 of [-26, -16, 6, 14]) c.fillRect(x2, 8, 6, 26); ln([[-30, -4], [-40, 14]], 4, col); c.restore(); };
  const rider = (col = BLK) => { horse(col, -4, 12, .9); c.fillStyle = col; c.beginPath(); c.arc(-6, -40, 7, 0, 7); c.fill(); ln([[-6, -32], [-8, -10]], 9, col, 'round'); ln([[-8, -12], [2, 0]], 6, col, 'round'); };
  const lowBeam = (col = WHT) => { c.fillStyle = col; c.beginPath(); c.moveTo(4, -26); c.quadraticCurveTo(40, -26, 40, 0); c.quadraticCurveTo(40, 26, 4, 26); c.closePath(); c.fill(); ln([[-2, -18], [-40, -8]], 6, col); ln([[-2, -2], [-40, 8]], 6, col); ln([[-2, 14], [-40, 24]], 6, col); };
  const tyreChain = (col = WHT) => { c.strokeStyle = col; c.lineWidth = 12; c.beginPath(); c.arc(0, 0, 32, 0, 7); c.stroke(); c.lineWidth = 4; for (let k = 0; k < 8; k++) { const a = k / 8 * Math.PI * 2; ln([[Math.cos(a) * 20, Math.sin(a) * 20], [Math.cos(a + .4) * 44, Math.sin(a + .4) * 44]], 4, col); } };
  const hazTruck = (col = BLK) => { truck(col, 0, 0, .9); c.fillStyle = '#ff8a00'; c.fillRect(-26, -18, 26, 16); c.strokeStyle = BLK; c.lineWidth = 2; c.strokeRect(-26, -18, 26, 16); ln([[-26, -10], [0, -10]], 2); };
  const motorway = (col = WHT) => { c.fillStyle = col; path([[-44, 46], [-12, -30], [-4, -30], [-26, 46]]); c.fill(); path([[44, 46], [12, -30], [4, -30], [26, 46]]); c.fill(); c.fillRect(-48, -16, 96, 12); c.fillRect(-48, -4, 8, 14); c.fillRect(40, -4, 8, 14); };
  const dualway = (col = WHT) => { c.fillStyle = col; path([[-46, 46], [-16, -40], [-8, -40], [-28, 46]]); c.fill(); path([[46, 46], [16, -40], [8, -40], [28, 46]]); c.fill(); path([[-6, 46], [-2, -40], [2, -40], [6, 46]]); c.fill(); };
  const bars = (n, mir = 1) => { c.fillStyle = WHT; rr(-26, -62, 52, 124, 6); c.fill(); c.strokeStyle = '#333'; c.lineWidth = 2; rr(-26, -62, 52, 124, 6); c.stroke(); c.save(); rr(-24, -60, 48, 120, 5); c.clip(); c.fillStyle = RED; for (let k = 0; k < n; k++) { const y0 = -46 + k * 34; c.save(); c.translate(0, y0 + 10); c.scale(mir, 1); path([[-30, -2], [30, -22], [30, -8], [-30, 12]]); c.fill(); c.restore(); } c.restore(); };
  const appr = (n) => { c.fillStyle = WHT; rr(-30, -62, 60, 124, 6); c.fill(); c.fillStyle = BLUE; rr(-27, -59, 54, 118, 5); c.fill(); c.save(); rr(-27, -59, 54, 118, 5); c.clip(); c.fillStyle = WHT; for (let k = 0; k < n; k++) { const y0 = -40 + k * 34; path([[-30, y0 + 8], [30, y0 - 12], [30, y0 - 2], [-30, y0 + 18]]); c.fill(); } c.restore(); };
  // peligro
  S('P5', () => { warn(); c.fillStyle = BLK; c.save(); c.translate(-6, 6); c.rotate(-.5); c.fillRect(-36, -5, 36, 9); c.restore(); c.save(); c.translate(6, 6); c.rotate(.5); c.fillRect(0, -5, 36, 9); c.restore(); c.fillRect(-46, 8, 12, 26); c.fillRect(34, 8, 12, 26); ln([[-34, 36], [-20, 30], [-6, 36], [8, 30], [22, 36], [34, 30]], 4); });
  S('P9a', () => bars(3)); S('P9b', () => bars(2)); S('P9c', () => bars(1));
  S('P10a', () => bars(3, -1)); S('P10b', () => bars(2, -1)); S('P10c', () => bars(1, -1));
  S('P29', () => { warn(); c.fillStyle = BLK; for (const y of [-22, 0, 22]) { ln([[-40, y], [24, y]], 6); } path([[24, -32], [44, -22], [24, -12]]); c.fill(); path([[24, 10], [44, 22], [24, 32]]); c.fill(); });
  S('P32', () => { warn(); c.fillStyle = BLK; rr(-18, -10, 36, 36, 4); c.fill(); arrow([[-20, 40], [-38, 0], [-20, -36]], 7, BLK); arrow([[20, 40], [38, 0], [20, -36]], 7, BLK); });
  S('P1c', () => { warn(); ln([[0, 44], [0, -40]], 14); ln([[2, 4], [32, -26]], 9); });
  S('P1d', () => { warn(); ln([[0, 44], [0, -40]], 14); ln([[-2, 4], [-32, -26]], 9); });
  S('P14c', () => { warn(); curves(BLK, -1); });
  // obras (fondo amarillo)
  S('TP1', () => { warn(YEL); xing(); });
  S('TP13a', () => { warn(YEL); curveR(BLK, 1); });
  S('TP13b', () => { warn(YEL); curveR(BLK, -1); });
  S('TP25', () => { warn(YEL); twoWay(); });
  S('TP26', () => { warn(YEL); rocks(); });
  S('TP30', () => { warn(YEL); c.fillStyle = BLK; c.fillRect(-40, -10, 44, 50); c.fillRect(4, 10, 36, 30); car(BLK, -16, -26, .5); });
  S('TS53', () => { tsY(); arrow([[-22, 50], [-22, -46]], 6, BLK); ln([[22, 50], [22, 10], [-2, -16]], 6); c.fillStyle = RED; c.fillRect(14, -40, 18, 18); });
  S('TS61', () => { tsY(); arrow([[-20, 50], [-20, 0], [20, -20], [20, -46]], 7, BLK); arrow([[20, 50], [20, 20]], 7, BLK); });
  S('TS62', () => { tsY(); arrow([[20, 50], [20, 0], [-20, -20], [-20, -46]], 7, BLK); arrow([[-20, 50], [-20, 20]], 7, BLK); });
  // prohibición
  S('R105', () => { proh(); moto(); c.fillStyle = WHT; c.fillRect(-6, -48, 20, 20); });
  S('R108', () => { proh(); hazTruck(); });
  S('R109', () => { proh(); truck(BLK, 0, 6, .85); c.fillStyle = '#ff8a00'; path([[-10, -26], [0, -50], [6, -36], [14, -52], [18, -26]]); c.fill(); });
  S('R110', () => { proh(); truck(BLK, 0, 0, .85); c.fillStyle = '#1f6fd1'; for (const x of [-22, -4, 14]) { c.beginPath(); c.moveTo(x, 18); c.quadraticCurveTo(x + 8, 32, x, 36); c.quadraticCurveTo(x - 8, 32, x, 18); c.fill(); } });
  S('R113', () => { proh(); horse(BLK, 16, -4, .7); c.fillStyle = BLK; c.fillRect(-46, -8, 36, 14); wheel(-30, 12, 10, 5); ln([[-10, -2], [6, -2]], 3); });
  S('R115', () => { proh(); c.fillStyle = BLK; c.fillRect(-30, -12, 46, 22); wheel(-14, 18, 10, 5); ln([[16, -10], [40, -30]], 5); });
  S('R202', () => { proh(); txt('5,5t', 34, BLK, -6, '900'); ln([[-30, 22], [30, 22]], 5); wheel(-22, 28, 6, 4); wheel(22, 28, 6, 4); });
  S('R300', () => { proh(); car(BLK, -6, -18, .55); car(BLK, -6, 24, .55); txt('70 m', 22, BLK, 4, '900'); });
  // obligación
  S('R401c', () => { obl(); arrow([[0, -40], [-32, 30]], 13, WHT); arrow([[0, -40], [32, 30]], 13, WHT); });
  S('R408', () => { obl(); rider(WHT); });
  S('R409', () => { obl(); person(WHT, 0, 2, .9); });
  S('R412', () => { obl(); tyreChain(WHT); });
  S('R413', () => { obl(); lowBeam(WHT); });
  S('R414', () => { obl(); c.save(); c.scale(.9, .9); truck(WHT, 0, 4, 1); c.restore(); c.fillStyle = '#ff8a00'; c.fillRect(-26, -16, 24, 14); });
  // fin de prohibición
  S('R503', () => { endS(); truck('#9a9a9a', -22, 0, .45); car('#9a9a9a', 26, 0, .55); endStripes(); });
  S('R504', () => { c.fillStyle = WHT; rr(-50, -62, 100, 124, 8); c.fill(); c.fillStyle = BLUE; rr(-46, -58, 92, 116, 6); c.fill(); txt('P', 60, WHT, -14, '900'); txt('ZONA', 16, WHT, 30, '900'); stripe(BLK, 8); });
  // indicación
  S('S1', () => { sq(); motorway(); });
  S('S1a', () => { sq(); dualway(); });
  S('S2', () => { sq(); motorway(); stripe(); });
  S('S2a', () => { sq(); dualway(); stripe(); });
  S('S3', () => { sq(); car(WHT, 0, 6, 1.2); });
  S('S4', () => { sq(); car(WHT, 0, 6, 1.2); stripe(); });
  S('S6', () => { sq(); c.fillStyle = WHT; rr(-36, -36, 72, 72, 4); c.fill(); c.fillStyle = BLK; c.beginPath(); c.arc(0, 8, 28, Math.PI, 0); c.lineTo(28, 30); c.lineTo(-28, 30); c.fill(); c.fillStyle = WHT; c.beginPath(); c.arc(0, 12, 16, Math.PI, 0); c.lineTo(16, 30); c.lineTo(-16, 30); c.fill(); stripe(); });
  S('S8_70', () => { sq(); txt('70', 76, WHT, 6, '900'); stripe(); });
  S('S9', () => { sq(); txt('60', 44, WHT, -22, '900'); txt('90', 44, WHT, 26, '900'); });
  S('S14a', () => { sq(); c.fillStyle = WHT; c.fillRect(-46, 24, 92, 8); c.fillRect(-46, -10, 92, 8); path([[-46, 24], [-20, -2], [-12, -2], [-38, 24]]); c.fill(); person(WHT, 10, -14, .42); });
  S('S14b', () => { sq(); c.fillStyle = WHT; c.fillRect(-46, -22, 92, 8); path([[-46, -14], [-20, 30], [-12, 30], [-38, -14]]); c.fill(); c.fillRect(-14, 30, 60, 6); person(WHT, 16, 12, .36); });
  S('S16', () => { sq(); c.fillStyle = WHT; path([[-46, 40], [46, 40], [46, 0]]); c.fill(); car(WHT, -4, -14, .7); c.fillStyle = BLUE; for (const [x, y] of [[14, 30], [26, 24], [34, 32], [22, 36]]) { c.beginPath(); c.arc(x, y, 3, 0, 7); c.fill(); } });
  S('S21', () => { sq(); txt('PUERTO', 18, WHT, -38, '900'); c.fillStyle = '#21a838'; rr(-42, -24, 84, 30, 4); c.fill(); txt('ABIERTO', 20, WHT, -9, '900'); c.fillStyle = WHT; rr(-42, 14, 84, 30, 4); c.fill(); txt('CADENAS NO', 13, BLK, 29, '900'); });
  S('S25', () => { sq(); ln([[-20, 46], [-20, -10], [-12, -30], [8, -34], [20, -20], [20, 10]], 11, WHT); arrowHead(20, 22, Math.PI / 2, 15, WHT); c.fillStyle = WHT; c.fillRect(-46, 0, 92, 8); });
  S('S26a', () => appr(3)); S('S26b', () => appr(2)); S('S26c', () => appr(1));
  S('S29', () => { sq(); person(WHT, -28, 0, .55); c.fillStyle = WHT; path([[4, -12], [24, -30], [44, -12], [44, 14], [4, 14]]); c.fill(); kids(WHT); stripe(); });
  S('S51', () => { sq(); txt('BUS', 34, WHT, -24, '900'); arrow([[0, 46], [0, -4]], 12, WHT); c.fillStyle = WHT; c.fillRect(-48, -46, 6, 92); c.fillRect(42, -46, 6, 92); });
  S('S52', () => { sq(); arrow([[-24, 46], [-24, -46]], 10, WHT); arrow([[4, 46], [4, -46]], 10, WHT); ln([[30, 46], [30, 0]], 10, WHT); c.fillStyle = RED; c.fillRect(20, -16, 20, 16); });
  S('S53', () => { sq(); arrow([[-16, 46], [-16, -46]], 10, WHT); arrow([[18, 46], [18, 14], [-10, -12]], 10, WHT); });
  S('S61', () => { sq(); arrow([[0, 46], [0, 0], [-26, -40]], 10, WHT); arrow([[0, 4], [26, -40]], 10, WHT); });
  S('S62', () => { sq(); arrow([[-18, 46], [-18, -46]], 10, WHT); arrow([[18, 30], [18, -46]], 10, WHT); txt('+', 26, WHT, 42, '900'); });
  S('S63', () => { sq(); arrow([[-24, 46], [-24, -46]], 10, WHT); arrow([[4, 46], [4, -46]], 10, WHT); arrow([[30, 46], [30, -10], [46, -40]], 8, WHT); });
  S('S64', () => { sq(); arrow([[-24, 46], [-24, -46]], 10, WHT); arrow([[24, 46], [24, -46]], 10, WHT); c.fillStyle = WHT; for (let y = -40; y < 46; y += 16) c.fillRect(-2, y, 4, 9); });
  // panel de zona de radar: fondo azul, cámara blanca y texto
  S('S990', () => { sq(); c.fillStyle = WHT; rr(-34, -40, 50, 34, 5); c.fill(); c.fillStyle = BLUE; c.beginPath(); c.arc(-9, -23, 10, 0, 7); c.fill(); c.fillStyle = WHT; c.fillRect(16, -32, 14, 18); txt('ZONA DE', 19, WHT, 18, '900'); txt('RADAR', 27, WHT, 42, '900'); });
  // ===== obras: panel de desvío de amarillo y luces =====
  S('BACK', () => { circ(60, '#8a8f96'); });
  S('BACKSQ', () => { c.fillStyle = '#8a8f96'; c.fillRect(-60, -60, 120, 120); });
  S('RADAR', () => { c.fillStyle = '#2a2e33'; rr(-58, -58, 116, 116, 8); c.fill(); c.fillStyle = '#0b0d10'; c.beginPath(); c.arc(-18, 0, 26, 0, 7); c.fill(); c.fillStyle = '#5a7aa0'; c.beginPath(); c.arc(-18, 0, 12, 0, 7); c.fill(); c.fillStyle = '#ffcf33'; c.fillRect(20, -40, 24, 80); });
  const tex = new THREE.CanvasTexture(cv); tex.colorSpace = THREE.SRGBColorSpace; tex.anisotropy = 4; tex.generateMipmaps = true;
  const uv = (k) => { const i = keys[k] ?? keys.P50, col = i % COLS, row = Math.floor(i / COLS), p = 1.5 / (CELL * COLS), q = 1.5 / (CELL * ROWS);
    return [col / COLS + p, (col + 1) / COLS - p, 1 - (row + 1) / ROWS + q, 1 - row / ROWS - q]; };
  return { tex, uv, keys, count: n };
}

// carteles de orientación: cada panel es una celda de 512×192 con fondo blanco (carretera convencional) o azul (ciudad/servicios)
export function makeDirAtlas(panels) {
  const SC = .75, CW2 = 384, CH2 = 144, W = 512, H = 192, COLS2 = 4, rows = Math.max(1, Math.ceil(panels.length / COLS2));
  const cv = document.createElement('canvas'); cv.width = CW2 * COLS2; cv.height = CH2 * rows; const c = cv.getContext('2d');
  const rr = (x, y, w, h, r) => { c.beginPath(); c.moveTo(x + r, y); c.arcTo(x + w, y, x + w, y + h, r); c.arcTo(x + w, y + h, x, y + h, r); c.arcTo(x, y + h, x, y, r); c.arcTo(x, y, x + w, y, r); c.closePath(); };
  const ARW = { up: -Math.PI / 2, right: 0, left: Math.PI, ur: -Math.PI / 4, ul: -3 * Math.PI / 4 };
  const arrow = (x, y, ang, col) => { c.save(); c.translate(x, y); c.rotate(ang); c.fillStyle = col; c.beginPath(); c.moveTo(26, 0); c.lineTo(4, -20); c.lineTo(4, -8); c.lineTo(-24, -8); c.lineTo(-24, 8); c.lineTo(4, 8); c.lineTo(4, 20); c.closePath(); c.fill(); c.restore(); };
  panels.forEach((p, i) => {
    c.save(); c.translate((i % COLS2) * CW2, Math.floor(i / COLS2) * CH2); c.scale(SC, SC); const x0 = 0, y0 = 0, blue = p.bg === 'blue', fg = blue ? '#fff' : '#111';
    if (p.bg === 'back') { c.fillStyle = '#8a8f96'; c.fillRect(0, 0, W, H); c.restore(); return; }
    c.fillStyle = blue ? '#fff' : '#111'; rr(x0 + 4, y0 + 4, W - 8, H - 8, 14); c.fill();
    c.fillStyle = blue ? '#1f5fbf' : '#fff'; rr(x0 + 9, y0 + 9, W - 18, H - 18, 11); c.fill();
    const n = p.rows.length, rh = (H - 30) / n;
    p.rows.forEach((row, k) => {
      const cy = y0 + 15 + rh * (k + .5), right = row.a === 'right' || row.a === 'ur';
      const ax = right ? x0 + W - 52 : x0 + 46;
      if (row.a) arrow(ax, cy, ARW[row.a], fg);
      let tx = right ? x0 + 22 : x0 + (row.a ? 88 : 24);
      if (row.ref) { c.font = '800 26px Arial,sans-serif'; const w = c.measureText(row.ref).width + 18; c.fillStyle = row.refc || '#f3c200'; rr(tx, cy - 19, w, 38, 5); c.fill(); c.strokeStyle = '#111'; c.lineWidth = 2; rr(tx, cy - 19, w, 38, 5); c.stroke(); c.fillStyle = '#111'; c.textAlign = 'left'; c.textBaseline = 'middle'; c.fillText(row.ref, tx + 9, cy + 1); tx += w + 12; }
      c.fillStyle = fg; c.textAlign = 'left'; c.textBaseline = 'middle'; c.font = `700 ${n > 2 ? 30 : 34}px Arial,sans-serif`;
      const maxW = (right ? x0 + W - 88 : x0 + W - 24) - tx - (row.km ? 70 : 0); c.fillText(row.t, tx, cy + 1, Math.max(60, maxW));
      if (row.km) { c.font = '700 28px Arial,sans-serif'; c.textAlign = 'right'; c.fillText(row.km, right ? x0 + W - 92 : x0 + W - 24, cy + 1); }
    });
    c.restore();
  });
  const tex = new THREE.CanvasTexture(cv); tex.colorSpace = THREE.SRGBColorSpace; tex.anisotropy = 4;
  const uv = (i) => { const col = i % COLS2, row = Math.floor(i / COLS2), p = 1 / (CW2 * COLS2), q = 1 / (CH2 * rows); return [col / COLS2 + p, (col + 1) / COLS2 - p, 1 - (row + 1) / rows + q, 1 - row / rows - q]; };
  return { tex, uv };
}
