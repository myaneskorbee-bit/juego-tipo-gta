// Bahía Sol · modelos 3D originales (coches y personajes), compartidos por el juego y el garaje.
import * as THREE from 'three';

let ENV = null;
const MC = new Map();
export function setEnvMap(t) { ENV = t; MC.clear(); }
const M = (k, f) => { if (!MC.has(k)) MC.set(k, f()); return MC.get(k); };

// ---------- geometry helpers ----------
const TC = new THREE.Color();
export function colorize(geo, c) {
  const g = geo.index ? geo.toNonIndexed() : geo;
  const n = g.attributes.position.count, a = new Float32Array(n * 3);
  TC.set(c);
  for (let i = 0; i < n; i++) { a[i * 3] = TC.r; a[i * 3 + 1] = TC.g; a[i * 3 + 2] = TC.b; }
  g.setAttribute('color', new THREE.BufferAttribute(a, 3));
  for (const k of Object.keys(g.attributes)) if (k !== 'position' && k !== 'normal' && k !== 'color') g.deleteAttribute(k);
  return g;
}
export function part(geo, col, { p = [0, 0, 0], r = [0, 0, 0], s = [1, 1, 1] } = {}) {
  const g = geo.clone();
  g.scale(s[0], s[1], s[2]);
  if (r[0]) g.rotateX(r[0]);
  if (r[1]) g.rotateY(r[1]);
  if (r[2]) g.rotateZ(r[2]);
  g.translate(p[0], p[1], p[2]);
  return colorize(g, col);
}
export function mergeG(list) {
  let n = 0; for (const g of list) n += g.attributes.position.count;
  const P = new Float32Array(n * 3), N = new Float32Array(n * 3), C = new Float32Array(n * 3);
  let o = 0;
  for (const g of list) {
    P.set(g.attributes.position.array, o * 3); N.set(g.attributes.normal.array, o * 3); C.set(g.attributes.color.array, o * 3);
    o += g.attributes.position.count;
  }
  const r = new THREE.BufferGeometry();
  r.setAttribute('position', new THREE.BufferAttribute(P, 3));
  r.setAttribute('normal', new THREE.BufferAttribute(N, 3));
  r.setAttribute('color', new THREE.BufferAttribute(C, 3));
  r.computeBoundingSphere();
  return r;
}
function herm(pts) {
  return x => {
    if (x <= pts[0][0]) return pts[0][1];
    if (x >= pts[pts.length - 1][0]) return pts[pts.length - 1][1];
    let i = 0; while (x > pts[i + 1][0]) i++;
    const p0 = pts[Math.max(0, i - 1)], p1 = pts[i], p2 = pts[i + 1], p3 = pts[Math.min(pts.length - 1, i + 2)];
    const h = p2[0] - p1[0], t = (x - p1[0]) / h;
    const m1 = (p2[1] - p0[1]) / (p2[0] - p0[0]) * h, m2 = (p3[1] - p1[1]) / (p3[0] - p1[0]) * h;
    const t2 = t * t, t3 = t2 * t;
    return (2 * t3 - 3 * t2 + 1) * p1[1] + (t3 - 2 * t2 + t) * m1 + (-2 * t3 + 3 * t2) * p2[1] + (t3 - t2) * m2;
  };
}
function linF(pts) {
  return x => {
    if (x <= pts[0][0]) return pts[0][1];
    if (x >= pts[pts.length - 1][0]) return pts[pts.length - 1][1];
    let i = 0; while (x > pts[i + 1][0]) i++;
    const t = (x - pts[i][0]) / (pts[i + 1][0] - pts[i][0]);
    return pts[i][1] + (pts[i + 1][1] - pts[i][1]) * t;
  };
}
// loft: stations along x, ring(x) -> [[z,y],...] counter-clockwise seen from +x
function loft(xs, ring, colorFn) {
  const R = ring(xs[0]).length, P = [], C = [], I = [];
  for (const x of xs) for (const [z, y] of ring(x)) { P.push(x, y, z); C.push(...(colorFn ? colorFn(x, y, z) : [1, 1, 1])); }
  for (let i = 0; i < xs.length - 1; i++) for (let k = 0; k < R; k++) {
    const a = i * R + k, b = i * R + (k + 1) % R, c = (i + 1) * R + k, d = (i + 1) * R + (k + 1) % R;
    I.push(a, c, b, b, c, d);
  }
  for (const [i, flip] of [[0, false], [xs.length - 1, true]]) {
    const pts = ring(xs[i]); let cz = 0, cy = 0; pts.forEach(p => { cz += p[0]; cy += p[1]; });
    const base = P.length / 3; P.push(xs[i], cy / R, cz / R); C.push(...(colorFn ? colorFn(xs[i], cy / R, cz / R) : [1, 1, 1]));
    for (let k = 0; k < R; k++) { const a = i * R + k, b = i * R + (k + 1) % R; flip ? I.push(base, b, a) : I.push(base, a, b); }
  }
  const g = new THREE.BufferGeometry();
  g.setAttribute('position', new THREE.Float32BufferAttribute(P, 3));
  g.setAttribute('color', new THREE.Float32BufferAttribute(C, 3));
  g.setIndex(I); g.computeVertexNormals(); g.computeBoundingSphere();
  return g;
}

// ---------- materials ----------
function carMats(q) {
  return {
    glass: M('glass' + q, () => new THREE.MeshStandardMaterial({ color: '#0a0e14', metalness: .9, roughness: .05, envMap: ENV, envMapIntensity: 1.3 })),
    chrome: M('chrome' + q, () => new THREE.MeshStandardMaterial({ color: '#f1f1f3', metalness: 1, roughness: .1, envMap: ENV, envMapIntensity: 1.2 })),
    trim: M('trim' + q, () => new THREE.MeshStandardMaterial({ color: '#0c0c0e', metalness: .3, roughness: .5, envMap: ENV, envMapIntensity: .5, vertexColors: true })),
    light: M('light', () => new THREE.MeshBasicMaterial({ vertexColors: true })),
    wheel: M('wheel' + q, () => new THREE.MeshStandardMaterial({ vertexColors: true, metalness: .6, roughness: .32, envMap: ENV })),
    red: M('lred', () => new THREE.MeshBasicMaterial({ color: '#ff1a3a' })),
    blue: M('lblue', () => new THREE.MeshBasicMaterial({ color: '#1f5bff' })),
  };
}
export function makePaint(color, q) {
  return q
    ? new THREE.MeshPhysicalMaterial({ color, metalness: .55, roughness: .3, clearcoat: 1, clearcoatRoughness: .04, vertexColors: true, envMap: ENV, envMapIntensity: 1.1 })
    : new THREE.MeshStandardMaterial({ color, metalness: .5, roughness: .3, vertexColors: true, envMap: ENV });
}

// ---------- car specs (original designs) ----------
const HEAD = '#fffaf0', TAIL = '#ff1f2d', AMBER = '#ffa227', DRL = '#e8f4ff';
export const CAR_SPECS = {
  veloce: {
    name: 'Veloce Rossa', cls: 'Gran turismo italiano', tag: 'Motor V12 delantero, capó larguísimo y cuatro pilotos redondos.',
    paint: '#c8102e', paints: ['#c8102e', '#f2c200', '#111214', '#f4f4f2', '#1b4fa0', '#5a5f66'],
    stats: { cv: 790, acc: 2.9, vmax: 340 }, phys: { acc: 17, max: 62 }, luxury: 1,
    L: 4.65, W: 1.98, clear: .12, n: 2.4, tumble: .26, pf: 1.8, pr: 2.2, rf: .95, rr: .75,
    top: [[-2.325, .66], [-2.2, .86], [-1.75, .98], [-1.2, 1.0], [-.6, .96], [0, .88], [.6, .84], [1.4, .85], [1.95, .75], [2.325, .46]],
    cab: { xs: .62, xf: 0, xr: -.45, xe: -1.65, y: 1.2, w: .82, top: .68 },
    wh: { r: .35, w: .29, xf: 1.43, xr: -1.36, track: .82, style: '5', rim: '#cfd3d8', cal: '#f2c200' },
    details(d) {
      d.lamp('light', 1.97, .68, .012, [.42, .045, .25], HEAD);
      d.lamp('trim', 1.97, .68, .03, [.46, .05, .3], '#111');
      d.box('trim', [.08, .14, d.W * .55], [d.hl - .05, .3, 0], '#0b0b0c');
      d.box('chrome', [.04, .015, d.W * .55], [d.hl - .02, .38, 0], '#fff');
      d.sym(s => { d.cylX('light', .058, .05, [-d.hl + .1, .74, s * .62], TAIL); d.cylX('light', .058, .05, [-d.hl + .1, .74, s * .42], TAIL);
        d.cylX('trim', .072, .04, [-d.hl + .12, .74, s * .62], '#111'); d.cylX('trim', .072, .04, [-d.hl + .12, .74, s * .42], '#111');
        d.cylX('chrome', .045, .2, [-d.hl + .06, .26, s * .3], '#fff'); d.cylX('chrome', .045, .2, [-d.hl + .06, .26, s * .42], '#fff');
        d.side('trim', .75, .62, [.34, .085, .02], '#0c0c0e', s); d.mirror(s); });
      d.box('trim', [.3, .1, d.W * .55], [-d.hl + .2, .22, 0], '#0f0f10');
    },
  },
  saetta: {
    name: 'Saetta V12', cls: 'Superdeportivo en cuña', tag: 'Motor central, aristas afiladas, tomas de aire laterales y alerón trasero.',
    paint: '#93c13b', paints: ['#93c13b', '#ff7a00', '#f2d000', '#e9e9ea', '#1a1a1c', '#7a2bd6'],
    stats: { cv: 1015, acc: 2.5, vmax: 355 }, phys: { acc: 19, max: 66 }, luxury: 1, linear: true,
    L: 4.8, W: 2.06, clear: .11, n: 5, tumble: .3, pf: 1.4, pr: 6, rf: 1.1, rr: .35,
    top: [[-2.4, .9], [-2.3, 1.0], [-1.6, 1.03], [-.9, 1.02], [-.3, .96], [.6, .84], [1.5, .78], [2.1, .62], [2.4, .38]],
    cab: { xs: 1.05, xf: .05, xr: -.45, xe: -1.9, y: 1.13, w: .8, top: .62 },
    wh: { r: .36, w: .32, xf: 1.48, xr: -1.42, track: .84, style: 'y', rim: '#1d1e21', cal: '#ff6a00' },
    details(d) {
      d.lamp('light', 2.03, .68, .01, [.5, .03, .2], DRL);
      d.lamp('trim', 2.03, .68, .025, [.54, .05, .26], '#111');
      d.sym(s => { d.side('trim', -.75, .64, [.8, .26, .05], '#0a0a0b', s);
        d.box('light', [.04, .035, .62], [-d.hl + .03, .86, s * .52], TAIL, s * .25);
        d.box('trim', [.06, .22, .05], [-2.0, 1.1, s * .55], '#111'); d.mirror(s); });
      d.box('trim', [.16, .05, d.W * .82], [d.hl - .06, .17, 0], '#0b0b0c');
      d.box('trim', [.42, .2, d.W * .78], [-d.hl + .22, .3, 0], '#0d0d0f');
      d.box('trim', [.38, .035, 1.86], [-2.02, 1.23, 0], '#101012');
      for (let k = 0; k < 3; k++) d.cylX('chrome', .05, .14, [-d.hl + .04, .52, (k - 1) * .13], '#fff', 6);
      for (let k = 0; k < 5; k++) d.box('trim', [.05, .02, .76], [-1.15 - k * .14, d.T(-1.15 - k * .14) + .008, 0], '#111');
    },
  },
  brighton: {
    name: 'Brighton GT', cls: 'Gran turismo británico', tag: 'Silueta clásica de capó largo, parrilla ovalada y ruedas de radios finos.',
    paint: '#1e4d3b', paints: ['#1e4d3b', '#0f1a33', '#8c1c22', '#c9c4b6', '#2b2b2e', '#6b7b8c'],
    stats: { cv: 575, acc: 3.6, vmax: 320 }, phys: { acc: 15, max: 58 }, luxury: 1,
    L: 4.75, W: 1.92, clear: .13, n: 2.3, tumble: .22, pf: 2.2, pr: 2.4, rf: .9, rr: .9,
    top: [[-2.375, .7], [-2.25, .86], [-1.8, .92], [-1.3, .94], [-.7, .92], [0, .88], [.8, .86], [1.5, .87], [2.05, .77], [2.375, .5]],
    cab: { xs: .3, xf: -.3, xr: -.85, xe: -1.7, y: 1.3, w: .84, top: .72 },
    wh: { r: .35, w: .27, xf: 1.5, xr: -1.38, track: .8, style: 'wire', rim: '#d7dade', cal: '#a3121f' },
    details(d) {
      d.add('trim', new THREE.SphereGeometry(.2, 20, 10), '#0b0b0c', { p: [d.hl - .07, .47, 0], s: [.25, .62, 1.55] });
      d.add('chrome', new THREE.TorusGeometry(.2, .022, 8, 28), '#fff', { p: [d.hl - .045, .47, 0], s: [1.55, .62, 1], r: [0, Math.PI / 2, 0] });
      for (let k = -1; k <= 1; k++) d.box('chrome', [.03, .012, .5 - Math.abs(k) * .12], [d.hl - .04, .47 + k * .05, 0], '#fff');
      d.sym(s => { d.add('light', new THREE.SphereGeometry(.1, 16, 10), HEAD, { p: [2.12, d.surf(2.12, .66) - .045, s * d.Wf(2.12) * .66], s: [.4, .62, 1], r: [0, -s * .5, 0] });
        d.box('light', [.04, .05, .46], [-d.hl + .07, .78, s * .5], TAIL, s * .55);
        d.side('chrome', .95, .6, [.26, .05, .02], '#fff', s);
        d.cylX('chrome', .05, .2, [-d.hl + .1, .26, s * .42], '#fff'); d.mirror(s); });
      d.box('chrome', [.05, .03, d.W * .7], [d.hl - .1, .3, 0], '#fff');
    },
  },
  sovereign: {
    name: 'Sovereign', cls: 'Limusina de ultralujo', tag: 'Morro alto, gran parrilla cromada, carrocería bicolor y ruedas de disco.',
    paint: '#c9ccd2', paints: ['#c9ccd2', '#1c1f2a', '#f3efe6', '#3d1220', '#1e3a2f', '#8a6a3a'],
    stats: { cv: 563, acc: 5.0, vmax: 250 }, phys: { acc: 12, max: 52 }, luxury: 1, twoTone: true,
    L: 5.65, W: 2.0, clear: .17, n: 4.5, tumble: .14, pf: 5, pr: 4, rf: .45, rr: .55,
    top: [[-2.825, .98], [-2.7, 1.07], [-2.0, 1.1], [0, 1.09], [2.0, 1.08], [2.65, 1.04], [2.825, .94]],
    cab: { xs: .85, xf: .25, xr: -1.45, xe: -2.0, y: 1.6, w: .86, top: .8 },
    wh: { r: .42, w: .3, xf: 1.75, xr: -1.7, track: .83, style: 'disc', rim: '#e3e5e8', cal: '#2a2b2e' },
    details(d) {
      const hx = d.hl;
      d.box('chrome', [.07, .54, .64], [hx - .05, .72, 0], '#fff');
      d.box('trim', [.06, .46, .56], [hx - .02, .72, 0], '#0b0b0c');
      for (let k = 0; k < 11; k++) d.box('chrome', [.07, .46, .012], [hx - .015, .72, -.26 + k * .052], '#fff');
      d.box('chrome', [.06, .05, d.W * .82], [hx - .03, .4, 0], '#fff');
      d.sym(s => { d.box('chrome', [.05, .13, .34], [hx - .06, .8, s * .64], '#fff'); d.box('light', [.03, .09, .3], [hx - .035, .8, s * .64], HEAD);
        d.box('light', [.02, .025, .3], [hx - .03, .52, s * .66], AMBER);
        d.box('light', [.04, .3, .13], [-hx + .05, .84, s * .78], TAIL);
        const mid = (d.S.cab.xs + d.S.cab.xe) / 2, len = d.S.cab.xs - d.S.cab.xe + .2;
        d.box('chrome', [len, .025, .02], [mid, d.T(mid) - .02, s * (d.Wf(mid) * d.S.cab.w + .005)], '#fff');
        d.side('chrome', (S0 => (S0.wh.xf + S0.wh.xr) / 2)(d.S), .46, [d.S.wh.xf - d.S.wh.xr - d.S.wh.r * 2.6, .03, .02], '#fff', s);
        d.cylX('chrome', .04, .14, [-hx + .05, .3, s * .55], '#fff'); d.mirror(s); });
      d.box('chrome', [.04, .03, .95], [-hx + .03, .62, 0], '#fff');
    },
  },
  // ---- tráfico corriente ----
  sedan: {
    name: 'Berlina', paint: '#8e9399', phys: { acc: 11, max: 46 },
    L: 4.7, W: 1.84, clear: .16, n: 3, tumble: .16, pf: 2.4, pr: 3, rf: .6, rr: .5,
    top: [[-2.35, .8], [-2.2, .96], [-1.6, .99], [-.9, .98], [.9, .94], [1.7, .9], [2.15, .8], [2.35, .62]],
    cab: { xs: .95, xf: .3, xr: -.8, xe: -1.55, y: 1.46, w: .86, top: .76 },
    wh: { r: .33, w: .24, xf: 1.42, xr: -1.38, track: .78, style: '6', rim: '#aeb2b8', cal: '#333' },
    details: generic,
  },
  suv: {
    name: 'Todoterreno', paint: '#1d1f24', phys: { acc: 10, max: 42 },
    L: 4.8, W: 1.94, clear: .26, n: 4, tumble: .1, pf: 3, pr: 5, rf: .6, rr: .35,
    top: [[-2.4, .98], [-2.32, 1.1], [-1.5, 1.13], [1.0, 1.12], [1.9, 1.06], [2.4, .86]],
    cab: { xs: 1.15, xf: .55, xr: -1.95, xe: -2.3, y: 1.84, w: .88, top: .82 },
    wh: { r: .41, w: .27, xf: 1.48, xr: -1.45, track: .82, style: '5', rim: '#8d9096', cal: '#333' },
    details: generic,
  },
  hatch: {
    name: 'Compacto', paint: '#1f4e8c', phys: { acc: 12, max: 44 },
    L: 4.1, W: 1.78, clear: .15, n: 3, tumble: .16, pf: 2.4, pr: 4, rf: .55, rr: .3,
    top: [[-2.05, .88], [-1.95, 1.0], [-1.3, 1.02], [.8, .96], [1.6, .86], [2.05, .6]],
    cab: { xs: .85, xf: .2, xr: -1.45, xe: -1.95, y: 1.47, w: .86, top: .78 },
    wh: { r: .31, w: .22, xf: 1.27, xr: -1.25, track: .75, style: '6', rim: '#b7bbc0', cal: '#333' },
    details: generic,
  },
  police: {
    name: 'Patrulla', paint: '#f4f6fb', phys: { acc: 14, max: 48 }, police: 1, sirens: 1,
    L: 4.7, W: 1.84, clear: .16, n: 3, tumble: .16, pf: 2.4, pr: 3, rf: .6, rr: .5,
    top: [[-2.35, .8], [-2.2, .96], [-1.6, .99], [-.9, .98], [.9, .94], [1.7, .9], [2.15, .8], [2.35, .62]],
    cab: { xs: .95, xf: .3, xr: -.8, xe: -1.55, y: 1.46, w: .86, top: .76 },
    wh: { r: .33, w: .24, xf: 1.42, xr: -1.38, track: .78, style: '6', rim: '#1d1d20', cal: '#333' },
    details: generic,
  },
};
CAR_SPECS.policeSuv = { ...CAR_SPECS.suv, name: 'Patrulla todoterreno', paint: '#f4f6fb', phys: { acc: 13, max: 46 }, police: 1, sirens: 1 };
CAR_SPECS.fire = {
  name: 'Camión de bomberos', paint: '#c8141e', phys: { acc: 8, max: 36 }, sirens: 1, barX: 3.0, barY: 3.12, siren: 'red', service: 1, decal: 'fire',
  L: 8.2, W: 2.45, clear: .36, n: 8, tumble: .03, pf: 6, pr: 8, rf: .45, rr: .2,
  top: [[-4.1, 2.85], [-4.0, 2.95], [1.8, 2.95], [2.0, 3.06], [3.85, 3.0], [4.1, 2.3]],
  cab: { xs: -3.92, xf: -3.95, xr: -3.98, xe: -4.0, y: 2.97, w: .3, top: .5 },
  wh: { r: .5, w: .36, xf: 2.75, xr: -2.3, track: .98, style: '6', rim: '#c9ccd1', cal: '#333' },
  details(d) {
    const hx = d.hl;
    d.box('trim', [.05, .85, 2.1], [hx - .02, 2.35, 0], '#111', 0, .12);
    d.sym(s => { d.box('trim', [1.3, .8, .04], [3.05, 2.4, s * (d.W / 2 + .005)], '#111');
      d.box('chrome', [5.2, 1.4, .03], [-1.1, 1.75, s * (d.W / 2 + .01)], '#d8d8d8');
      for (let k = 0; k < 6; k++) d.box('trim', [.02, 1.36, .035], [-3.5 + k * .9, 1.75, s * (d.W / 2 + .012)], '#555');
      d.box('light', [7.9, .1, .03], [0, .95, s * (d.W / 2 + .012)], '#ffffff');
      d.box('light', [.05, .14, .3], [-hx + .02, 1.0, s * .85], TAIL); d.box('light', [.05, .16, .34], [hx - .02, 1.2, s * .85], HEAD); });
    d.box('chrome', [5.6, .06, .08], [-.8, 3.25, .45], '#fff'); d.box('chrome', [5.6, .06, .08], [-.8, 3.25, -.45], '#fff');
    for (let k = 0; k < 14; k++) d.box('chrome', [.05, .05, .9], [-3.4 + k * .4, 3.25, 0], '#fff');
    d.box('chrome', [.08, .6, d.W * .8], [hx - .04, .7, 0], '#e0e0e0');
  },
};
CAR_SPECS.ambu = {
  name: 'Ambulancia', paint: '#f4f6f2', phys: { acc: 11, max: 42 }, sirens: 1, barX: 1.35, barY: 2.6, service: 1, decal: 'amb',
  L: 5.7, W: 2.05, clear: .2, n: 6, tumble: .05, pf: 3, pr: 8, rf: .9, rr: .2,
  top: [[-2.85, 2.45], [-2.8, 2.55], [1.2, 2.55], [1.55, 2.42], [2.45, 1.25], [2.85, .98]],
  cab: { xs: -2.7, xf: -2.72, xr: -2.74, xe: -2.76, y: 2.56, w: .3, top: .5 },
  wh: { r: .38, w: .26, xf: 1.85, xr: -1.75, track: .85, style: '6', rim: '#aeb2b8', cal: '#333' },
  details(d) {
    d.box('trim', [.95, .03, 1.7], [2.0, d.T(2.0) + .01, 0], '#111', 0, d.slope(2.0));
    d.sym(s => { d.box('trim', [.75, .55, .03], [1.35, 1.85, s * (d.sideZ(1.35, 1.85) + .01)], '#111');
      d.box('light', [.06, .12, .3], [d.hl - .25, 1.0, s * .7], HEAD); d.box('light', [.05, .3, .14], [-d.hl + .03, 1.9, s * .85], TAIL);
      d.box('light', [4.2, .07, .02], [-.3, 1.25, s * (d.W / 2 + .01)], '#1d8a3c'); });
    d.box('trim', [.06, .12, d.W * .45], [d.hl - .04, .7, 0], '#111');
  },
};
// grúa de plataforma (diseño original)
CAR_SPECS.tow = {
  name: 'Grúa', paint: '#f2b705', phys: { acc: 10, max: 36 }, sirens: 1, barX: 1.45, barY: 2.36, siren: 'amber', service: 1, decal: 'tow', decalY: 1.05, decalLen: 2.4, decalX: -1.2,
  L: 6.2, W: 2.1, clear: .26, n: 6, tumble: .04, pf: 3, pr: 8, rf: .9, rr: .2,
  top: [[-3.1, 1.15], [-3.05, 1.25], [.85, 1.25], [.95, 2.3], [1.9, 2.35], [2.35, 1.45], [3.1, 1.2]],
  cab: { xs: -2.95, xf: -2.97, xr: -2.99, xe: -3.0, y: 1.26, w: .3, top: .3 },
  wh: { r: .42, w: .28, xf: 1.95, xr: -1.85, track: .88, style: '6', rim: '#aeb2b8', cal: '#333' },
  details(d) {
    d.box('trim', [.7, .03, 1.7], [2.12, d.T(2.12) + .01, 0], '#111', 0, d.slope(2.12));
    d.sym(s => { d.box('trim', [.7, .5, .03], [1.4, 1.95, s * (d.sideZ(1.4, 1.95) + .01)], '#111');
      d.box('chrome', [3.9, .12, .06], [-1.1, 1.42, s * .98], '#c9ccd1');
      d.box('light', [.05, .12, .3], [d.hl - .03, 1.05, s * .72], HEAD); d.box('light', [.05, .14, .2], [-d.hl + .03, 1.0, s * .8], TAIL); });
    d.box('chrome', [2.8, .16, .16], [-1.6, 1.95, 0], '#2b2b2e', 0, .32);
    d.box('chrome', [.1, .7, .1], [-2.95, 1.75, 0], '#2b2b2e');
    d.box('trim', [.06, .12, d.W * .45], [d.hl - .04, .7, 0], '#111');
  },
};
// ---- rotulación de patrullas (originales, sin escudos oficiales) ----
export const LIVERIES = {
  pn: { name: 'Policía Nacional', text: 'POLICÍA', band: '#163a8a', fg: '#ffffff' },
  gc: { name: 'Guardia Civil', text: 'GUARDIA CIVIL', band: '#0e6b3b', fg: '#ffffff' },
  pl: { name: 'Policía Local', text: 'POLICÍA LOCAL', band: '#1f4fa8', fg: '#ffffff', check: '#f2c200' },
  fire: { text: 'BOMBEROS', band: '#ffffff', fg: '#c8141e' },
  amb: { text: 'AMBULANCIA', band: '#d0021b', fg: '#ffffff' },
  tow: { text: 'GRÚAS BAHÍA SOL', band: '#1d1d1f', fg: '#f2b705' },
};
const DECAL = {};
function decalMat(k) {
  if (DECAL[k]) return DECAL[k];
  const L = LIVERIES[k], c = document.createElement('canvas'); c.width = 512; c.height = 64; const x = c.getContext('2d');
  x.fillStyle = L.band; x.fillRect(0, 0, 512, 64);
  if (L.check) { for (let i = 0; i < 32; i++) { x.fillStyle = i % 2 ? L.check : L.band; x.fillRect(i * 16, 0, 16, 10); x.fillStyle = i % 2 ? L.band : L.check; x.fillRect(i * 16, 54, 16, 10); } }
  x.fillStyle = L.fg; x.font = '800 38px Rubik, Arial, sans-serif'; x.textAlign = 'center'; x.textBaseline = 'middle'; x.fillText(L.text, 256, 34);
  const t = new THREE.CanvasTexture(c); t.colorSpace = THREE.SRGBColorSpace;
  return DECAL[k] = new THREE.MeshStandardMaterial({ map: t, roughness: .4, metalness: .1 });
}
function generic(d) {
  d.lamp('light', d.hl - .3, .7, .03, [.3, .07, .3], HEAD);
  d.box('trim', [.06, .12, d.W * .45], [d.hl - .04, d.T(d.hl - .04) - .15, 0], '#111');
  d.sym(s => { d.box('light', [.04, .08, .3], [-d.hl + .06, d.T(-d.hl + .1) - .1, s * d.W * .36], TAIL); d.mirror(s); });
}

// ---------- wheels ----------
function spoke(len, wid, dep, rad, ang, z, col) {
  const g = new THREE.BoxGeometry(wid, len, dep); g.translate(0, rad, 0); g.rotateZ(ang); g.translate(0, 0, z); return colorize(g, col);
}
function wheelGeo(wh, q) {
  const r = wh.r, w = wh.w, sg = q ? 40 : 14, L = [];
  const tire = new THREE.CylinderGeometry(r, r, w, sg, 1, true); tire.rotateX(Math.PI / 2); L.push(colorize(tire, '#141416'));
  const ro = new THREE.RingGeometry(r * .69, r, sg, 1); ro.translate(0, 0, w / 2); L.push(colorize(ro, '#1c1c1f'));
  const ri = new THREE.RingGeometry(r * .5, r, sg, 1); ri.rotateY(Math.PI); ri.translate(0, 0, -w / 2); L.push(colorize(ri, '#101012'));
  if (q) { const tb = new THREE.TorusGeometry(r - .028, .028, 6, sg); tb.translate(0, 0, w / 2 - .028); L.push(colorize(tb, '#19191c')); }
  const back = new THREE.CircleGeometry(r * .69, sg); back.translate(0, 0, -.04); L.push(colorize(back, '#1f2023'));
  if (q) { const disc = new THREE.CylinderGeometry(r * .55, r * .55, .028, sg); disc.rotateX(Math.PI / 2); L.push(colorize(disc, '#7a7d82')); }
  const zf = w / 2 - .035, rim = wh.rim, st = wh.style;
  const lip = new THREE.TorusGeometry(r * .69, .018, 6, sg); lip.translate(0, 0, zf + .012); L.push(colorize(lip, rim));
  if (st === 'disc') {
    const d = new THREE.CylinderGeometry(r * .68, r * .66, .03, sg); d.rotateX(Math.PI / 2); d.translate(0, 0, zf); L.push(colorize(d, rim));
    if (q) for (let k = 0; k < 24; k++) L.push(spoke(r * .34, .006, .006, r * .44, k / 24 * Math.PI * 2, zf + .017, '#9a9da2'));
  } else {
    const n = st === '5' ? 5 : st === 'y' ? 7 : st === 'wire' ? (q ? 24 : 10) : 6;
    for (let k = 0; k < n; k++) {
      const a = k / n * Math.PI * 2;
      if (st === 'y') { L.push(spoke(r * .36, .038, .035, r * .3, a, zf, rim)); L.push(spoke(r * .26, .026, .03, r * .54, a + .17, zf, rim)); L.push(spoke(r * .26, .026, .03, r * .54, a - .17, zf, rim)); }
      else if (st === 'wire') L.push(spoke(r * .58, .011, .011, r * .38, a, zf - (k % 2) * .03, rim));
      else if (st === '5') { L.push(spoke(r * .58, .05, .04, r * .37, a + .09, zf, rim)); L.push(spoke(r * .58, .05, .04, r * .37, a - .09, zf, rim)); }
      else L.push(spoke(r * .58, .08, .04, r * .37, a, zf, rim));
    }
  }
  const hub = new THREE.CylinderGeometry(r * .15, r * .15, .05, sg); hub.rotateX(Math.PI / 2); hub.translate(0, 0, zf + .01); L.push(colorize(hub, rim));
  const cap = new THREE.CylinderGeometry(r * .07, r * .07, .06, 12); cap.rotateX(Math.PI / 2); cap.translate(0, 0, zf + .016); L.push(colorize(cap, '#1a1a1d'));
  return mergeG(L);
}

// ---------- car builder ----------
const CAR_CACHE = new Map();
function carGeos(S, q) {
  const NS = q ? 40 : 16, NX = q ? 80 : 28, L = S.L, W = S.W, hl = L / 2;
  const Tf = (S.linear ? linF : herm)(S.top);
  const Wf = x => {
    let u = 0, p = 2;
    if (x > hl - S.rf) { u = (x - hl + S.rf) / S.rf; p = S.pf; } else if (x < -hl + S.rr) { u = (-hl + S.rr - x) / S.rr; p = S.pr; }
    u = Math.min(Math.max(u, 0), .999); return W / 2 * Math.pow(1 - Math.pow(u, p), 1 / p);
  };
  const wh = S.wh, ar = wh.r * 1.12;
  const Bf = x => { let y = S.clear; for (const xa of [wh.xf, wh.xr]) { const d = Math.abs(x - xa); if (d < ar) y = Math.max(y, wh.r + Math.sqrt(ar * ar - d * d) * .97); } return Math.min(y, Tf(x) - .07); };
  const n = S.n, tb = S.tumble;
  const ring = x => {
    const hw = Wf(x), y0 = Bf(x), y1 = Tf(x), yc = (y0 + y1) / 2, ry = Math.max(.004, (y1 - y0) / 2), pts = [];
    for (let k = 0; k < NS; k++) {
      const th = k / NS * Math.PI * 2, c = Math.cos(th), s = Math.sin(th);
      let z = hw * Math.sign(c) * Math.pow(Math.abs(c), 2 / n);
      const sy = Math.sign(s) * Math.pow(Math.abs(s), 2 / n);
      if (sy > 0) z *= 1 - tb * sy * sy;
      pts.push([z, yc + ry * sy]);
    }
    return pts;
  };
  const xs = []; for (let i = 0; i <= NX; i++) { const t = i / NX; xs.push(-hl + L * (.5 - .5 * Math.cos(Math.PI * t))); }
  const colFn = (x, y) => {
    const y0 = Bf(x); let k = y < y0 + .08 ? .2 : 1;
    if (S.twoTone && y < (y0 + Tf(x)) / 2 + .02) k = Math.min(k, .34);
    return [k, k, k];
  };
  const body = loft(xs, ring, colFn);
  const c = S.cab;
  const Rf = herm([[c.xe, Tf(c.xe) - .03], [c.xr, c.y], [c.xf, c.y], [c.xs, Tf(c.xs) - .03]]);
  const cring = x => {
    const yb = Tf(x) - .035, yt = Math.max(yb + .002, Rf(x)), bw = Wf(x) * c.w, tw = bw * c.top, rr = Math.min(.07, (yt - yb) * .35);
    return [[bw, yb], [tw, yt - rr], [tw * .9, yt], [-tw * .9, yt], [-tw, yt - rr], [-bw, yb], [-bw * .4, yb - .03], [bw * .4, yb - .03]];
  };
  const cx = []; const NC = q ? 36 : 14; for (let i = 0; i <= NC; i++) cx.push(c.xe + (c.xs - c.xe) * i / NC);
  const cab = loft(cx, cring);
  const rxs = []; const NR = q ? 20 : 8; for (let i = 0; i <= NR; i++) rxs.push(c.xr - .12 + (c.xf - c.xr + .16) * i / NR);
  const rring = x => { const yt = Rf(x), bw = Wf(x) * c.w, tw = bw * c.top; return [[tw * 1.015, yt - .045], [tw * .93, yt + .012], [-tw * .93, yt + .012], [-tw * 1.015, yt - .045], [-tw * .92, yt - .06], [tw * .92, yt - .06]]; };
  const roof = loft(rxs, rring);
  // details
  const D = { paint: [], trim: [], chrome: [], light: [] };
  const surf = (x, zf) => { const y0 = Bf(x), y1 = Tf(x), yc = (y0 + y1) / 2, ry = (y1 - y0) / 2, cc = Math.pow(Math.min(1, Math.abs(zf)), n / 2), ss = Math.sqrt(Math.max(0, 1 - cc * cc)); return yc + ry * Math.pow(ss, 2 / n); };
  const sideZ = (x, y) => { const y0 = Bf(x), y1 = Tf(x), yc = (y0 + y1) / 2, ry = Math.max(.01, (y1 - y0) / 2), sy = Math.max(-1, Math.min(1, (y - yc) / ry)), s = Math.pow(Math.abs(sy), n / 2), cc = Math.sqrt(Math.max(0, 1 - s * s)); return Wf(x) * Math.pow(cc, 2 / n) * (sy > 0 ? 1 - tb * sy * sy : 1); };
  const taper = x => Math.atan2(Wf(x + .01) - Wf(x - .01), .02);
  const slope = x => Math.atan2(Tf(x + .01) - Tf(x - .01), .02);
  const d = {
    S, hl, W, T: Tf, Wf, surf, slope, sideZ,
    add: (t, geo, col, o) => D[t].push(part(geo, col, o)),
    box: (t, sz, p, col, ry = 0, rz = 0, rx = 0) => D[t].push(part(new THREE.BoxGeometry(...sz), col, { p, r: [rx, ry, rz] })),
    cylX: (t, r, len, p, col, sg = 16) => D[t].push(part(new THREE.CylinderGeometry(r, r, len, sg), col, { p, r: [0, 0, Math.PI / 2] })),
    sym: f => { f(1); f(-1); },
    lamp: (t, x, zf, dy, sz, col) => d.sym(s => d.box(t, sz, [x, surf(x, zf) - dy, s * Wf(x) * zf], col, -s * taper(x), slope(x))),
    side: (t, x, y, sz, col, s) => d.box(t, sz, [x, y, s * (sideZ(x, y) + .004)], col, -s * taper(x)),
    mirror: s => { const x = c.xs - .18, y = Tf(x) + .07, z = s * (Wf(x) * c.w + .09); d.box('paint', [.12, .075, .13], [x, y, z], '#fff'); d.box('trim', [.05, .025, .08], [x, y - .035, s * (Wf(x) * c.w + .02)], '#111'); },
  };
  S.details(d);
  const out = { body, cab, roof };
  for (const k in D) out[k] = D[k].length ? mergeG(D[k]) : null;
  if (S.police || S.decal) {
    const dx = (wh.xf + wh.xr) / 2, y = S.decalY ?? (S.decal ? (S.decal === 'fire' ? 2.6 : 1.55) : (Bf(dx) + Tf(dx)) / 2 + .02), len = S.decalLen ?? (S.decal ? (S.decal === 'fire' ? 4.6 : 3.0) : wh.xf - wh.xr - ar * 2);
    out.decal = new THREE.BoxGeometry(len, S.decal ? .34 : .2, 2 * (sideZ(dx, y) + .012)); out.decal.translate(S.decalX ?? (S.decal === 'fire' ? -1.1 : dx - (S.decal ? .3 : 0)), y, 0);
  }
  out.wheel = wheelGeo(wh, q);
  out.caliper = colorize(new THREE.BoxGeometry(.13, .17, .05), wh.cal);
  return out;
}
export function buildCar(id, o = {}) {
  const S = CAR_SPECS[id], q = o.game ? 0 : 1, key = id + q;
  let G = CAR_CACHE.get(key); if (!G) { G = carGeos(S, q); CAR_CACHE.set(key, G); }
  const m = carMats(q), paint = makePaint(o.paint || S.paint, q), g = new THREE.Group();
  const add = (geo, mat, par = g) => { if (!geo) return null; const me = new THREE.Mesh(geo, mat); me.castShadow = true; me.receiveShadow = !!q; par.add(me); return me; };
  const body = add(G.body, paint), roof = add(G.roof, paint), px = add(G.paint, paint);
  add(G.cab, m.glass); add(G.trim, m.trim); add(G.chrome, m.chrome); add(G.light, m.light);
  const wheels = [];
  for (const [x, f] of [[S.wh.xf, 1], [S.wh.xr, 0]]) for (const sd of [1, -1]) {
    const piv = new THREE.Group(); piv.position.set(x, S.wh.r, sd * S.wh.track);
    const flip = new THREE.Group(); if (sd < 0) flip.rotation.y = Math.PI; piv.add(flip);
    const sp = new THREE.Group(); flip.add(sp); add(G.wheel, m.wheel, sp);
    if (q) { const cl = add(G.caliper, m.wheel, flip); cl.position.set(-S.wh.r * .28, S.wh.r * .3, S.wh.w / 2 - .085); }
    g.add(piv); wheels.push({ piv, sp, f, s: sd });
  }
  if (G.decal) add(G.decal, decalMat(S.decal || o.livery || 'pn'));
  let lr = null, lb = null;
  if (S.sirens) {
    const y = S.barY ?? S.cab.y + .02, x = S.barX ?? (S.cab.xr + S.cab.xf) / 2;
    const base = new THREE.Mesh(new THREE.BoxGeometry(.32, .06, 1.2), m.trim); base.position.set(x, y + .02, 0); g.add(base);
    lr = new THREE.Mesh(new THREE.BoxGeometry(.26, .1, .5), (S.siren === 'red' ? m.red : S.siren === 'amber' ? M('lamber', () => new THREE.MeshBasicMaterial({ color: '#ffa000' })) : m.blue)); lr.position.set(x, y + .09, -.3); g.add(lr);
    lb = new THREE.Mesh(new THREE.BoxGeometry(.26, .1, .5), (S.siren === 'red' ? m.red : S.siren === 'amber' ? M('lamber', () => new THREE.MeshBasicMaterial({ color: '#ffa000' })) : m.blue)); lb.position.set(x, y + .09, .3); g.add(lb);
  }
  g.rotation.order = 'YXZ';
  return { group: g, paint, bodyMeshes: [body, roof, px].filter(Boolean), wheels, spec: S, lr, lb };
}

// ---------- characters (original) ----------
export const CHARACTERS = [
  { id: 'marco', name: 'Marco Ríos', role: 'Dueño de Bahía Sol', g: 'm', skin: '#d29a70', eyes: '#3a2414', hair: { style: 'curly', color: '#4a2c18' }, bag: '#2a2c31', capColor: '#141416',
    outfits: {
      calle: { top: ['tee', '#f6f6f4'], logo: ['M', '#1d2f6b'], bottom: ['cshorts', '#1b1b1d'], socks: '#f4f4f2', shoes: ['sneaker', '#f1f1ef', '#9a9ea4'], extras: ['watch'] },
      sudadera: { top: ['hoodie', '#151517'], bottom: ['jeans', '#7f9dc4'], shoes: ['sneaker', '#f1f1ef', '#9a9ea4'], extras: [] },
      chandal: { top: ['tee', '#f6f6f4'], jacket: ['track', '#151517'], bottom: ['cshorts', '#1b1b1d'], socks: '#f4f4f2', shoes: ['sneaker', '#f1f1ef', '#9a9ea4'], extras: ['cap', 'sunglasses'] } },
    inv: [['phone', 1], ['wallet', 1], ['keys', 1], ['sunglasses', 1], ['water', 2], ['map', 1]] },
  { id: 'leo', name: 'Leo Navarro', role: 'Piloto de carreras', g: 'm', skin: '#a8714c', eyes: '#24160c', hair: { style: 'curly', color: '#2e1c10' }, bag: '#1f2a3a', capColor: '#141416',
    outfits: {
      calle: { top: ['tee', '#141416'], logo: ['M', '#f4f4f2'], bottom: ['cargo', '#dcd2bf'], shoes: ['sneaker', '#f4f4f2', '#141416'], extras: ['chain', 'watch'] },
      abrigo: { top: ['tee', '#141416'], jacket: ['puffer', '#18181b'], bottom: ['cargo', '#dcd2bf'], shoes: ['sneaker', '#f4f4f2', '#141416'], extras: ['chain'] },
      universitaria: { top: ['tee', '#f4f4f2'], jacket: ['varsity', '#1d2a55', '#f2efe8'], bottom: ['cshorts', '#18181b'], socks: '#f4f4f2', shoes: ['sneaker', '#f4f4f2', '#141416'], extras: ['cap', 'chain'] } },
    inv: [['phone', 1], ['headphones', 1], ['snack', 3], ['toolkit', 1], ['firstaid', 1]] },
  { id: 'hugo', name: 'Hugo Serra', role: 'Chófer del puerto', g: 'm', skin: '#dcab84', eyes: '#3a2a1a', hair: { style: 'wavy', color: '#a07344' }, bag: '#3a3226', capColor: '#e9dfc9',
    outfits: {
      calle: { top: ['polo', '#efe7d4'], emblem: '#1d2a55', bottom: ['pants', '#1b2233'], shoes: ['sneaker', '#f4f4f2', '#1d2a55'], extras: ['watch'] },
      sudadera: { top: ['hoodie', '#1d2a55'], bottom: ['jeans', '#86a3c8'], shoes: ['sneaker', '#f4f4f2', '#1d2a55'], extras: ['cap'] },
      chandal: { top: ['polo', '#efe7d4'], jacket: ['track', '#151517'], bottom: ['cshorts', '#1b1b1d'], socks: '#f4f4f2', shoes: ['sneaker', '#f4f4f2', '#1d2a55'], extras: ['sunglasses', 'watch'] } },
    inv: [['phone', 1], ['wallet', 1], ['keys', 1], ['camera', 1], ['water', 1]] },
  { id: 'lucia', name: 'Lucía Marín', role: 'Experta en encargos', g: 'f', skin: '#c99468', eyes: '#3a2414', hair: { style: 'long', color: '#4a2c18' }, bag: '#7a4a2a', capColor: '#141416', hoops: '#d8d8dc',
    outfits: {
      calle: { top: ['crop', '#f6f6f4'], bottom: ['wide', '#86a3c8'], shoes: ['sneaker', '#f6f6f4', '#e2e2e0'], extras: ['earrings', 'necklace'] },
      sudadera: { top: ['hoodie', '#141416'], bottom: ['dshorts', '#86a3c8'], shoes: ['sneaker', '#f6f6f4', '#e2e2e0'], extras: ['earrings'] },
      fiesta: { top: ['tube', '#c8202c'], bottom: ['skirt', '#141416'], shoes: ['sneaker', '#f6f6f4', '#e2e2e0'], extras: ['earrings', 'necklace', 'sunglasses'] } },
    inv: [['phone', 1], ['notebook', 1], ['camera', 1], ['water', 1], ['firstaid', 2], ['map', 1]] },
  { id: 'sara', name: 'Sara Velasco', role: 'Mecánica del taller', g: 'f', skin: '#d8a57c', eyes: '#3a2a1a', hair: { style: 'highpony', color: '#c9a061' }, bag: '#2d3a4f', capColor: '#f2efe8', capStyle: 'bucket', hoops: '#d8d8dc',
    outfits: {
      calle: { top: ['crop', '#151517'], bottom: ['wcargo', '#ecebe7'], shoes: ['sneaker', '#f4f4f2', '#141416'], extras: ['earrings', 'necklace'] },
      sudadera: { top: ['hoodie', '#f2f1ee'], bottom: ['dshorts', '#86a3c8'], shoes: ['sneaker', '#f4f4f2', '#141416'], extras: ['earrings', 'cap'] },
      fiesta: { top: ['tube', '#ee6fa8'], bottom: ['skirt', '#f2f1ee'], shoes: ['sneaker', '#f4f4f2', '#141416'], extras: ['earrings', 'necklace', 'sunglasses'] } },
    inv: [['toolkit', 2], ['phone', 1], ['keys', 1], ['snack', 2], ['headphones', 1]] },
  { id: 'alba', name: 'Alba Ortega', role: 'Fotógrafa de la isla', g: 'f', skin: '#b27a50', eyes: '#2a1a10', hair: { style: 'bun', color: '#4a2a16' }, bag: '#1d2a55', capColor: '#1d2a55', hoops: '#d8d8dc',
    outfits: {
      calle: { top: ['tube', '#1d2a55'], bottom: ['wcargo', '#ecebe7'], shoes: ['sneaker', '#f4f4f2', '#1d2a55'], extras: ['earrings', 'necklace', 'watch'] },
      vaquera: { top: ['crop', '#f6f6f4'], jacket: ['denim', '#6f93c0'], bottom: ['wcargo', '#ecebe7'], shoes: ['sneaker', '#f4f4f2', '#1d2a55'], extras: ['earrings'] },
      fiesta: { top: ['hoodie', '#1d2a55'], bottom: ['skirt', '#141416'], shoes: ['sneaker', '#f4f4f2', '#1d2a55'], extras: ['earrings', 'cap'] } },
    inv: [['camera', 1], ['phone', 1], ['notebook', 1], ['water', 2], ['map', 1]] },
];
export const OUTFIT_NAMES = { calle: 'Calle', elegante: 'Elegante', sudadera: 'Sudadera', chandal: 'Chaqueta deportiva', abrigo: 'Plumífero', universitaria: 'Chaqueta universitaria', fiesta: 'Fiesta', vaquera: 'Chaqueta vaquera' };
export const EXTRA_NAMES = { cap: 'Gorra', sunglasses: 'Gafas de sol', backpack: 'Mochila', watch: 'Reloj', chain: 'Cadena', necklace: 'Collar', earrings: 'Pendientes', pocket: 'Pañuelo' };

function charMat(lite) {
  return lite ? M('chL', () => new THREE.MeshLambertMaterial({ vertexColors: true, side: THREE.DoubleSide }))
    : M('chS', () => new THREE.MeshStandardMaterial({ vertexColors: true, roughness: .72, side: THREE.DoubleSide }));
}
const mix = (a, b, t) => new THREE.Color(a).lerp(new THREE.Color(b), t);
// personajes del jugador: las ilustraciones originales (delante y detrás) como figuras que miran a la cámara
for (const c of CHARACTERS) { c.img = c.id; c.h = c.g === 'f' ? 1.7 : 1.78; }
const IMGW = { marco: [189, 170], leo: [191, 175], hugo: [197, 174], lucia: [195, 195], sara: [198, 186], alba: [193, 185] };
const TEXC = {}; let TL = null;
const PIV = {"marco_f":[[0.5,0.0],[0.2474,0.7969],[0.7421,0.7988],[0.3373,0.4375],[0.6525,0.4375]],"marco_b":[[0.5,0.0],[0.2029,0.7969],[0.7772,0.7988],[0.322,0.4316],[0.6688,0.4316]],"leo_f":[[0.5,0.0],[0.2298,0.8105],[0.7128,0.8125],[0.3164,0.4492],[0.625,0.4492]],"leo_b":[[0.5,0.0],[0.1762,0.8047],[0.7479,0.8047],[0.3146,0.4375],[0.6525,0.4375]],"hugo_f":[[0.5,0.0],[0.244,0.8066],[0.7031,0.8066],[0.3376,0.457],[0.6107,0.457]],"hugo_b":[[0.5,0.0],[0.1854,0.8047],[0.759,0.8047],[0.3301,0.4395],[0.6437,0.4395]],"lucia_f":[[0.5,0.0],[0.1724,0.7891],[0.6005,0.7891],[0.259,0.4668],[0.534,0.4668]],"lucia_b":[[0.5,0.0],[0.1721,0.7852],[0.6786,0.7363],[0.2692,0.4473],[0.576,0.4473]],"sara_f":[[0.5,0.0],[0.3569,0.7852],[0.7788,0.7891],[0.4144,0.4199],[0.7491,0.4199]],"sara_b":[[0.5,0.0],[0.2116,0.7852],[0.6613,0.7891],[0.3105,0.4375],[0.6271,0.4375]],"alba_f":[[0.5,0.0],[0.3433,0.7891],[0.7342,0.7891],[0.3977,0.4277],[0.741,0.4277]],"alba_b":[[0.5,0.0],[0.2046,0.7812],[0.6584,0.7852],[0.2966,0.4492],[0.6146,0.4492]]};
function charTex(id, side) {
  const k = id + side; if (TEXC[k]) return TEXC[k];
  TL = TL || new THREE.TextureLoader();
  const t = TL.load(`chars/${id}_${side}.webp`); t.colorSpace = THREE.SRGBColorSpace; t.anisotropy = 4;
  return (TEXC[k] = t);
}
const _m = new THREE.Matrix4(), _p = new THREE.Vector3(), _x = new THREE.Vector3(), _y = new THREE.Vector3(), _q = new THREE.Quaternion(), _s = new THREE.Vector3(), _e = new THREE.Euler();
function buildSprite(def, outfitKey) {
  const root = new THREE.Group(), H = def.h || 1.75, [wf, wb] = IMGW[def.img] || [190, 180], limbs = [];
  for (let i = 0; i < 4; i++) { const l = new THREE.Object3D(); limbs.push(l); root.add(l); }
  // la ilustración viene recortada en 5 piezas (chars/*_p.webp, una al lado de otra): cabeza y tronco, brazo izq. y der.
  // (giran en el hombro) y pierna izq. y der. (giran en la cadera). PIV guarda el pivote de cada pieza (x, y desde abajo)
  const mk = (side, w, front) => {
    const W = H * w / 512, piv = PIV[def.img + '_' + side];
    const mat = new THREE.MeshLambertMaterial({ map: charTex(def.img, side + '_p'), alphaTest: .5, side: THREE.DoubleSide });
    return piv.map(([pu, pv], kind) => {
      const g = new THREE.PlaneGeometry(W, H), uv = g.attributes.uv;
      for (let k = 0; k < uv.count; k++) uv.setX(k, (kind + uv.getX(k)) / 5);
      // el pivote queda en el origen de la pieza; los brazos un pelín por delante del cuerpo
      g.translate((.5 - pu) * W, (.5 - pv) * H, kind === 1 || kind === 2 ? .015 : 0);
      const m = new THREE.Mesh(g, mat); m.frustumCulled = false; m.renderOrder = 1; m.userData = { kind, px: (pu - .5) * W, py: pv * H, front };
      return m;
    });
  };
  const F = mk('f', wf, true), Bk = mk('b', wb, false);
  const blob = new THREE.Mesh(new THREE.CircleGeometry(.32, 16), new THREE.MeshBasicMaterial({ color: 0, transparent: true, opacity: .28, depthWrite: false }));
  blob.rotation.x = -Math.PI / 2; blob.position.y = .015; blob.scale.set(1, .6, 1);
  root.add(...F, ...Bk, blob);
  const _r = new THREE.Matrix4(), _b = new THREE.Matrix4();
  // antes de pintar, cada pieza se orienta hacia la cámara y sólo se ve la cara que toca (delante o detrás)
  const face = mesh => (r, sc, cam) => {
    const par = mesh.parent; if (!par) return; const { kind, px, py, front } = mesh.userData;
    par.matrixWorld.decompose(_p, _q, _s);
    _x.set(1, 0, 0).applyQuaternion(_q); _y.set(0, 1, 0).applyQuaternion(_q);
    const cx = cam.matrixWorld.elements[12] - _p.x, cz = cam.matrixWorld.elements[14] - _p.z;
    const seesFront = _x.x * cx + _x.z * cz >= 0;
    const S = _s.y, lim = limbs[0].rotation.z, sit = limbs[1].rotation.z > 1.2, crouch = sit ? .64 : limbs[1].scale.y < .9 ? .78 : 1;
    if (_y.y < .6) { // tumbado: la figura se apoya sobre su eje
      if (!front) { mesh.matrixWorld.makeScale(0, 0, 0); return; }
      _m.makeRotationY(Math.PI / 2).multiply(_r.makeTranslation(px, py, 0)); mesh.matrixWorld.multiplyMatrices(par.matrixWorld, _m); return;
    }
    if (seesFront !== front) { mesh.matrixWorld.makeScale(0, 0, 0); return; }
    const yaw = Math.atan2(cx, cz), bob = Math.abs(Math.sin(lim * 3)) * .04 * S;
    // ángulo de cada pieza: piernas y brazos alternos (al revés si se ve de espaldas)
    const sg = front ? 1 : -1, ang = sit ? 0 : kind === 1 ? -lim * .45 * sg : kind === 2 ? lim * .45 * sg : kind === 3 ? lim * .55 * sg : kind === 4 ? -lim * .55 * sg : 0;
    _e.set(0, yaw, 0); _q.setFromEuler(_e);
    _b.compose(_p.set(_p.x, _p.y + bob, _p.z), _q, _s.set(S, S * crouch, S));
    _r.makeTranslation(px, py, 0); _b.multiply(_r); _r.makeRotationZ(ang); _b.multiply(_r);
    mesh.matrixWorld.copy(_b);
  };
  for (const m of [...F, ...Bk]) m.onBeforeRender = face(m);
  return { group: root, limbs, def, outfit: outfitKey, sprite: true };
}
export function buildCharacter(def, outfitKey = 'calle', extras = null, o = {}) {
  if (def.img) return buildSprite(def, outfitKey);
  const lite = !!o.lite, sg = lite ? 7 : o.game ? 12 : 22;
  const of = def.outfits[outfitKey] || Object.values(def.outfits)[0], ex = new Set(extras || of.extras || []), F = def.g === 'f';
  const B = [], skin = def.skin, hc = def.hair.color;
  const bt = of.bottom, topT = of.top[0], topC = of.top[1], jk = of.jacket;
  const dress = bt[0] === 'dress' || bt[0] === 'mini', bare = dress || bt[0] === 'skirt';
  const shZ = F ? .2 : .232, hipZ = F ? .095 : .097, DX = F ? .68 : .64, HY = 1.665;
  const TP = F ? [[0, .95], [.16, .95], [.165, 1.0], [.14, 1.07], [.15, 1.16], [.163, 1.25], [.158, 1.33], [.14, 1.39], [.066, 1.43], [0, 1.44]]
    : [[0, .95], [.16, .95], [.165, 1.02], [.158, 1.1], [.175, 1.22], [.188, 1.32], [.183, 1.39], [.15, 1.44], [.07, 1.48], [0, 1.49]];
  const tr = y => { for (let i = 0; i < TP.length - 1; i++) { const a = TP[i], b = TP[i + 1]; if (y >= a[1] && y <= b[1]) return a[0] + (b[0] - a[0]) * (y - a[1]) / ((b[1] - a[1]) || 1); } return .1; };
  const front = y => tr(y) * DX;
  const lathe = (pts, col, gap = 0, dx = DX) => { const g = new THREE.LatheGeometry(pts.map(p => new THREE.Vector2(p[0], p[1])), Math.max(8, sg), Math.PI / 2 + gap, Math.PI * 2 - 2 * gap); g.scale(dx, 1, 1); return colorize(g, col); };
  const sph = (r, col, p, s, a) => part(new THREE.SphereGeometry(r, Math.max(6, sg), Math.max(4, sg >> 1), ...(a || [])), col, { p, s });
  const upper = dress ? bt[1] : topC, crop = topT === 'crop' || topT === 'tube', bareSh = topT === 'tank' || crop;
  const band = (y0, y1, col) => { const pts = []; const yT = TP.at(-1)[1]; if (y0 <= .95) pts.push([0, .95]); pts.push([tr(Math.max(y0, .95)), Math.max(y0, .95)]); for (const p of TP) if (p[1] > y0 && p[1] < y1 && p[0] > 0) pts.push(p); pts.push([tr(Math.min(y1, yT)), Math.min(y1, yT)]); if (y1 >= yT) pts.push([0, yT]); B.push(lathe(pts, col)); };
  if (crop && !jk) { band(.9, 1.13, skin); if (topT === 'tube') { band(1.12, 1.34, upper); band(1.33, 2, skin); } else band(1.12, 2, upper); }
  else B.push(lathe(TP, crop ? (topT === 'tube' ? upper : upper) : upper));
  if (F) for (const sd of [-1, 1]) B.push(sph(.058, upper, [.075, 1.245, sd * .068], [.85, .85, 1]));
  const PP = F ? [[0, .8], [.15, .8], [.18, .88], [.172, .96], [.16, 1.0], [0, 1.0]] : [[0, .8], [.15, .8], [.168, .88], [.165, .96], [.16, 1.0], [0, 1.0]];
  B.push(lathe(PP, bt[1]));
  if (bt[0] === 'dress') B.push(lathe([[.16, 1.0], [.19, .85], [.24, .5], [.3, .12], [0, .12]], bt[1]));
  if (bt[0] === 'mini' || bt[0] === 'skirt') B.push(lathe([[.16, 1.0], [.19, .86], [.225, .64], [0, .64]], bt[1]));
  for (const sd of [-1, 1]) B.push(sph(.064, jk ? (jk[2] || jk[1]) : (bareSh ? skin : upper), [0, 1.395, sd * (shZ - .01)]));
  B.push(part(new THREE.CylinderGeometry(.05, .056, .16, Math.max(6, sg)), skin, { p: [0, 1.5, 0] }));
  B.push(sph(.1, skin, [0, HY, 0], [1, 1.16, .8]));
  B.push(sph(.066, skin, [.028, HY - .075, 0], [1, .85, 1.05]));
  if (!lite) {
    for (const sd of [-1, 1]) {
      B.push(sph(.026, skin, [-.005, HY - .005, sd * .079], [.6, 1, .45]));
      B.push(sph(.016, '#f4f1ec', [.083, HY + .012, sd * .034], [.7, 1, 1]));
      B.push(sph(.0095, def.eyes, [.094, HY + .012, sd * .034], [.6, 1, 1]));
      B.push(sph(.0042, '#050505', [.0995, HY + .012, sd * .034]));
      B.push(part(new THREE.BoxGeometry(.012, .009, .038), hc, { p: [.093, HY + .04, sd * .036], r: [sd * .12, 0, 0] }));
      if (F) B.push(part(new THREE.BoxGeometry(.006, .004, .03), '#120a06', { p: [.096, HY + .025, sd * .034] }));
    }
    B.push(part(new THREE.ConeGeometry(.017, .05, 10), mix(skin, '#000', .05), { p: [.1, HY - .018, 0], r: [0, 0, -Math.PI / 2] }));
    B.push(part(new THREE.BoxGeometry(.01, .012, .044), F ? '#b4505c' : mix(skin, '#5a2a20', .35), { p: [.092, HY - .057, 0] }));
    if (def.beard) B.push(sph(.071, mix(skin, hc, .55), [.03, HY - .07, 0], [1.04, .9, 1.08], [0, Math.PI * 2, Math.PI * .45, Math.PI * .55]));
  }
  // hair
  const hs = def.hair.style, capOn = ex.has('cap');
  const hcap = (th, rz) => part(new THREE.SphereGeometry(.104, Math.max(6, sg + 2), Math.max(4, sg >> 1), 0, Math.PI * 2, 0, th), hc, { p: [-.006, HY + .004, 0], s: [1.04, 1.14, .86], r: [0, 0, rz] });
  B.push(hcap(hs === 'short' ? 1.45 : 1.6, hs === 'short' ? .45 : .3));
  if (hs === 'curly' && !capOn) { let s2 = 7; const r2 = () => (s2 = s2 * 16807 % 2147483647) / 2147483647; for (let k = 0; k < (lite ? 6 : 26); k++) { const a = r2() * 6.28, b = r2() * 1.1; B.push(sph(.03, hc, [-.01 + Math.sin(b) * Math.cos(a) * .1, HY + .02 + Math.cos(b) * .11, Math.sin(b) * Math.sin(a) * .085])); } }
  if (hs === 'ponytail') { B.push(part(new THREE.CapsuleGeometry(.036, .2, 3, Math.max(6, sg)), hc, { p: [-.135, HY - .07, 0], r: [0, 0, .32] })); B.push(sph(.02, '#c23b5a', [-.112, HY + .025, 0])); }
  if (hs === 'wavy') { let s2 = 11; const r2 = () => (s2 = s2 * 16807 % 2147483647) / 2147483647; for (let k = 0; k < (lite ? 5 : 16); k++) { const a = r2() * 6.28, b = r2() * .9; B.push(sph(.042, hc, [-.02 + Math.sin(b) * Math.cos(a) * .09 + (Math.cos(a) > .5 ? .02 : 0), HY + .035 + Math.cos(b) * .1, Math.sin(b) * Math.sin(a) * .08], [1.1, .8, 1])); } }
  if (hs === 'highpony') { B.push(sph(.03, hc, [-.06, HY + .1, 0])); B.push(part(new THREE.CapsuleGeometry(.042, .36, 3, Math.max(6, sg)), hc, { p: [-.16, HY - .1, 0], r: [0, 0, .2] })); B.push(part(new THREE.TorusGeometry(.03, .008, 4, 10), '#1a1a1a', { p: [-.075, HY + .09, 0], r: [0, Math.PI / 2, .5] })); }
  if (hs === 'bun') { B.push(sph(.062, hc, [-.03, HY + .13, 0])); if (!lite) { let s2 = 5; const r2 = () => (s2 = s2 * 16807 % 2147483647) / 2147483647; for (let k = 0; k < 14; k++) { const a = r2() * 6.28; B.push(sph(.022, hc, [-.03 + Math.cos(a) * .055, HY + .13 + (r2() - .5) * .07, Math.sin(a) * .055])); } for (const sd of [-1, 1]) B.push(part(new THREE.CapsuleGeometry(.012, .08, 2, 6), hc, { p: [.07, HY - .02, sd * .085] })); } }
  if (hs === 'bob' || hs === 'long') { const lo = hs === 'bob' ? .12 : .45; B.push(lathe([[.1, HY + .05], [.114, HY - .03], [.112, HY - lo + .03], [.098, HY - lo]], hc, .95, .95)); }
  // clothing details
  if (topT === 'turtle') B.push(part(new THREE.CylinderGeometry(.06, .064, .1, Math.max(6, sg)), topC, { p: [0, 1.5, 0] }));
  if (topT === 'polo') { for (const sd of [-1, 1]) B.push(part(new THREE.BoxGeometry(.055, .03, .065), topC, { p: [front(1.44) - .012, 1.475, sd * .048], r: [sd * .6, 0, 0] })); B.push(part(new THREE.BoxGeometry(.008, .09, .022), mix(topC, '#000', .08), { p: [front(1.4) + .008, 1.4, 0] })); if (of.emblem && !lite) B.push(sph(.011, of.emblem, [front(1.33) + .006, 1.33, -.075])); }
  if (of.logo && !lite && !jk) { const lc = of.logo[1], fx = front(1.32) + .007, z0 = -.075, w = .016; for (const [dz, dy, h, rx] of [[-w, 0, .042, 0], [w, 0, .042, 0], [-w / 2, .006, .026, .55], [w / 2, .006, .026, -.55]]) B.push(part(new THREE.BoxGeometry(.004, h, .006), lc, { p: [fx, 1.32 + dy, z0 + dz], r: [rx, 0, 0] })); }
  if (topT === 'shirt') for (const sd of [-1, 1]) B.push(part(new THREE.BoxGeometry(.05, .035, .06), topC, { p: [front(1.44) - .01, 1.47, sd * .045], r: [sd * .5, 0, 0] }));
  if (topT === 'hoodie') {
    B.push(part(new THREE.TorusGeometry(.1, .045, 8, Math.max(8, sg), Math.PI * 1.3), topC, { p: [-.02, 1.46, 0], r: [Math.PI / 2, -.35 * Math.PI, 0] }));
    B.push(part(new THREE.BoxGeometry(.02, .13, .22), mix(topC, '#000', .12), { p: [front(1.06) + .006, 1.06, 0] }));
    if (!lite) for (const sd of [-1, 1]) B.push(part(new THREE.BoxGeometry(.006, .12, .008), '#f2f2f2', { p: [front(1.38) + .012, 1.34, sd * .035] }));
  }
  if (jk) {
    const hem = { bomber: .9, denim: .88, blazer: .78, tux: .78, track: .9, puffer: .86, varsity: .9 }[jk[0]] ?? .85, gap = { bomber: .14, denim: .32, blazer: .42, tux: .46, track: .1, puffer: .08, varsity: .22 }[jk[0]] ?? .3, puf = jk[0] === 'puffer' ? 1.2 : 1.09;
    const JP = [[.18 * (puf > 1.1 ? 1.12 : 1), hem], [.178 * (puf > 1.1 ? 1.12 : 1), .95], ...TP.filter(p => p[1] > .95 && p[1] < 1.47).map(([r, y]) => [r * puf + .004, y]), [.09, 1.47]];
    B.push(lathe(JP, jk[1], gap));
    if (jk[0] === 'blazer' || jk[0] === 'tux') for (const sd of [-1, 1]) B.push(part(new THREE.BoxGeometry(.012, .26, .075), jk[0] === 'tux' ? '#0d0d0f' : mix(jk[1], '#000', .2), { p: [front(1.28) + .014, 1.29, sd * .075], r: [sd * .3, 0, 0] }));
    if (jk[0] === 'bomber' || jk[0] === 'varsity') B.push(lathe([[.185, .875], [.185, .92]], jk[0] === 'varsity' ? '#f2efe8' : mix(jk[1], '#000', .3), gap));
    if (jk[0] === 'puffer') for (let y = 1.0; y < 1.42; y += .1) B.push(lathe([[tr(y) * 1.22 + .006, y - .012], [tr(y) * 1.22 + .012, y], [tr(y) * 1.22 + .006, y + .012]], mix(jk[1], '#fff', .06), gap));
    if (jk[0] === 'varsity' && !lite) B.push(part(new THREE.BoxGeometry(.008, .07, .055), '#f2efe8', { p: [front(1.3) + .03, 1.3, -.1] }));
    if (jk[0] === 'track' || jk[0] === 'varsity') B.push(part(new THREE.TorusGeometry(.075, .02, 6, Math.max(8, sg)), jk[0] === 'varsity' ? '#f2efe8' : jk[1], { p: [0, 1.47, 0], r: [Math.PI / 2, 0, 0], s: [1, 1, .9] }));
    if (jk[0] === 'denim' && !lite) for (const sd of [-1, 1]) B.push(part(new THREE.BoxGeometry(.012, .07, .08), mix(jk[1], '#000', .15), { p: [front(1.28) + .02, 1.28, sd * .1] }));
    if (ex.has('pocket')) B.push(part(new THREE.BoxGeometry(.012, .035, .055), '#ffffff', { p: [front(1.3) + .02, 1.32, -.12] }));
  }
  if (of.tie) {
    const tc = of.tie[1], fx = front(1.44) + .012;
    if (of.tie[0] === 'bow') { for (const sd of [-1, 1]) B.push(part(new THREE.ConeGeometry(.026, .05, 8), tc, { p: [fx, 1.445, sd * .025], r: [sd > 0 ? -Math.PI / 2 : Math.PI / 2, 0, 0] })); B.push(part(new THREE.BoxGeometry(.02, .022, .02), tc, { p: [fx + .004, 1.445, 0] })); }
    else { B.push(part(new THREE.BoxGeometry(.012, .34, .055), tc, { p: [front(1.25) + .012, 1.25, 0] })); }
  }
  if (['jeans', 'pants', 'cargo', 'cshorts', 'wide', 'wcargo', 'dshorts'].includes(bt[0]) && (!jk || jk[0] === 'bomber' || jk[0] === 'denim')) {
    B.push(part(new THREE.TorusGeometry(.163, .013, 4, Math.max(10, sg)), '#2a1d14', { s: [DX, 1, 1], r: [Math.PI / 2, 0, 0], p: [0, .99, 0] }));
    B.push(part(new THREE.BoxGeometry(.012, .03, .045), '#c9a227', { p: [.165 * DX + .01, .99, 0] }));
  }
  if (ex.has('chain')) B.push(part(new THREE.TorusGeometry(.078, .009, 5, 24), '#d8d8dc', { s: [.85, 1, 1], r: [Math.PI / 2, 0, -.3], p: [.012, 1.44, 0] }));
  if (ex.has('necklace')) B.push(part(new THREE.TorusGeometry(.072, .005, 4, 20), '#d4af37', { s: [.85, 1, 1], r: [Math.PI / 2, 0, -.35], p: [.015, 1.45, 0] }));
  if (ex.has('earrings') && !lite) for (const sd of [-1, 1]) { if (def.hoops) B.push(part(new THREE.TorusGeometry(.022, .004, 5, 14), def.hoops, { p: [0, HY - .06, sd * .086] })); else B.push(sph(.01, '#d4af37', [0, HY - .04, sd * .083])); }
  if (ex.has('sunglasses') && !lite) {
    for (const sd of [-1, 1]) { B.push(part(new THREE.BoxGeometry(.01, .034, .048), '#0b0b0d', { p: [.1, HY + .012, sd * .036] })); B.push(part(new THREE.BoxGeometry(.12, .006, .006), '#0b0b0d', { p: [.045, HY + .02, sd * .074] })); }
    B.push(part(new THREE.BoxGeometry(.008, .008, .024), '#0b0b0d', { p: [.103, HY + .02, 0] }));
  }
  if (capOn) {
    const cc = def.capColor || topC;
    B.push(part(new THREE.SphereGeometry(.113, Math.max(6, sg), Math.max(4, sg >> 1), 0, Math.PI * 2, 0, Math.PI / 2), cc, { p: [-.005, HY + .03, 0], s: [1.03, .82, .88] }));
    if (def.capStyle === 'bucket') B.push(part(new THREE.CylinderGeometry(.15, .165, .035, Math.max(8, sg)), cc, { p: [-.005, HY + .02, 0], s: [1, 1, .9] }));
    else { B.push(part(new THREE.BoxGeometry(.11, .012, .15), cc, { p: [.105, HY + .045, 0], r: [0, 0, -.12] })); if (!lite) B.push(sph(.014, '#ffd23f', [.098, HY + .1, 0])); }
  }
  if (ex.has('backpack')) {
    const bc = def.bag || '#2a2c31';
    B.push(part(new THREE.BoxGeometry(.15, .38, .3), bc, { p: [-.2, 1.18, 0] }));
    B.push(part(new THREE.BoxGeometry(.05, .16, .24), mix(bc, '#000', .2), { p: [-.29, 1.08, 0] }));
    for (const sd of [-1, 1]) { B.push(part(new THREE.BoxGeometry(.016, .3, .04), mix(bc, '#000', .3), { p: [front(1.26) + .012, 1.27, sd * .09] })); B.push(part(new THREE.BoxGeometry(.24, .016, .04), mix(bc, '#000', .3), { p: [-.02, 1.43, sd * .09] })); }
  }
  // limbs
  const longS = !!jk || ['shirt', 'turtle', 'hoodie'].includes(topT), ac = jk ? (jk[2] || jk[1]) : topC, aw = jk && jk[0] === 'puffer' ? 1.25 : 1;
  const cap = (r, l, col, y) => part(new THREE.CapsuleGeometry(r, l, 3, Math.max(6, sg)), col, { p: [0, y, 0] });
  const arm = sd => {
    const L = [];
    if (longS) { L.push(cap(.054 * aw, .2, ac, -.15)); L.push(cap(.047 * aw, .18, ac, -.4)); if (jk && jk[0] === 'track' && !lite) for (const o of [-.014, .014]) L.push(part(new THREE.BoxGeometry(.012, .44, .008), '#f4f4f2', { p: [o, -.28, sd * .052] })); if (jk && jk[0] === 'varsity') L.push(part(new THREE.CylinderGeometry(.05, .05, .04, Math.max(6, sg)), jk[1], { p: [0, -.5, 0] })); }
    else { L.push(cap(.046, .2, skin, -.15)); L.push(cap(.04, .19, skin, -.4)); if (topT === 'tee' || topT === 'polo') L.push(cap(.058, .08, topC, -.07)); }
    L.push(sph(.046, skin, [.005, -.585, 0], [.62, 1.25, .95]));
    if (sd < 0 && ex.has('watch')) L.push(part(new THREE.CylinderGeometry(.046, .046, .028, Math.max(6, sg)), '#cfd0d6', { p: [0, -.5, 0] }));
    return L;
  };
  const leg = sd => {
    const L = [], bk = bt[0], sh = bk === 'cshorts' || bk === 'dshorts', lc = bare ? skin : bt[1];
    if (sh) { L.push(cap(.072, .28, skin, -.2)); L.push(cap(.05, .36, skin, -.6)); if (bk === 'cshorts') { L.push(part(new THREE.CylinderGeometry(.09, .092, .42, Math.max(6, sg)), bt[1], { p: [0, -.21, 0] })); L.push(part(new THREE.BoxGeometry(.085, .12, .03), mix(bt[1], '#fff', .06), { p: [0, -.26, sd * .095] })); } else L.push(part(new THREE.CylinderGeometry(.088, .09, .14, Math.max(6, sg)), bt[1], { p: [0, -.07, 0] })); }
    else if (bk === 'wide' || bk === 'wcargo') { L.push(cap(.085, .28, lc, -.2)); L.push(part(new THREE.CylinderGeometry(.078, .105, .5, Math.max(6, sg)), lc, { p: [0, -.64, 0] })); if (bk === 'wcargo') for (const y of [-.3, -.6]) L.push(part(new THREE.BoxGeometry(.08, .12, .03), mix(bt[1], '#000', .06), { p: [0, y, sd * (y < -.5 ? .1 : .095)] })); }
    else { L.push(cap(bare ? .068 : .08, .28, lc, -.2)); L.push(cap(bare ? .05 : .062, .36, lc, -.6)); }
    if (of.socks && sh) L.push(part(new THREE.CylinderGeometry(.053, .053, .1, Math.max(6, sg)), of.socks, { p: [0, -.8, 0] }));
    if (bt[0] === 'joggers') L.push(part(new THREE.CylinderGeometry(.06, .06, .05, Math.max(6, sg)), mix(bt[1], '#000', .3), { p: [0, -.79, 0] }));
    if (bt[0] === 'cargo') L.push(part(new THREE.BoxGeometry(.08, .13, .03), mix(bt[1], '#000', .15), { p: [0, -.3, sd * .09] }));
    const [st, scol] = of.shoes;
    if (st === 'heel') { L.push(part(new THREE.BoxGeometry(.2, .05, .075), scol, { p: [.06, -.885, 0], r: [0, 0, -.2] })); L.push(part(new THREE.BoxGeometry(.025, .08, .025), scol, { p: [-.035, -.89, 0] })); }
    else if (st === 'dress') { L.push(part(new THREE.BoxGeometry(.27, .07, .095), scol, { p: [.045, -.895, 0] })); L.push(part(new THREE.BoxGeometry(.275, .02, .1), '#1a1a1a', { p: [.045, -.92, 0] })); }
    else { if (of.shoes[2] && !lite) { L.push(part(new THREE.BoxGeometry(.13, .05, .112), of.shoes[2], { p: [.01, -.875, 0] })); L.push(part(new THREE.BoxGeometry(.06, .07, .11), of.shoes[2], { p: [-.07, -.87, 0] })); } L.push(part(new THREE.BoxGeometry(.27, .085, .105), scol, { p: [.04, -.885, 0] })); L.push(part(new THREE.BoxGeometry(.28, .028, .112), scol === '#ffffff' || scol === '#f1f1ef' ? '#d7d7d2' : '#f4f4f2', { p: [.04, -.917, 0] })); }
    return L;
  };
  const mat = charMat(lite), root = new THREE.Group();
  const add = (geos, par) => { const me = new THREE.Mesh(mergeG(geos), mat); me.castShadow = !lite; par.add(me); return me; };
  add(B, root);
  const limbs = [];
  for (const sd of [1, -1]) {
    const ap = new THREE.Group(); ap.position.set(0, 1.415, sd * shZ); ap.rotation.x = -sd * .06; add(arm(sd), ap); root.add(ap);
    const lp = new THREE.Group(); lp.position.set(0, .93, sd * hipZ); add(leg(sd), lp); root.add(lp);
    limbs.push(ap, lp);
  }
  if (F) root.scale.setScalar(.95);
  root.rotation.order = 'YXZ';
  return { group: root, limbs, def, outfit: outfitKey };
}
export function animChar(c, ph, amt) {
  const s = Math.sin(ph) * amt, [a1, l1, a2, l2] = c.limbs;
  a1.rotation.z = -s; l1.rotation.z = s; a2.rotation.z = s; l2.rotation.z = -s;
}
export function disposeChar(c) { c.group.traverse(o => { if (o.isMesh) { o.geometry.dispose(); if (c.sprite) o.material.dispose(); } }); }

// ---------- inventory ----------
export const ITEMS = {
  phone: { n: 'Teléfono', d: 'Mapa, contactos y la radio de la isla.', i: '<rect x="7" y="2.5" width="10" height="19" rx="2.2"/><path d="M10.5 18.5h3"/>' },
  wallet: { n: 'Cartera', d: 'Documentos y tarjetas.', i: '<rect x="3" y="6" width="18" height="13" rx="2"/><path d="M15 12.5h6M3 9h14"/>' },
  keys: { n: 'Llaves del coche', d: 'Abren tu coche favorito del garaje.', i: '<circle cx="8" cy="8" r="4.5"/><path d="M11.2 11.2 20 20M16.5 16.5l2-2M18.5 18.5l1.5-1.5"/>' },
  sunglasses: { n: 'Gafas de sol', d: 'Imprescindibles en Bahía Sol.', i: '<path d="M2 9h20"/><rect x="3" y="9" width="7" height="6" rx="2.5"/><rect x="14" y="9" width="7" height="6" rx="2.5"/>' },
  water: { n: 'Botella de agua', d: 'Recupera 15 puntos de vida.', use: { hp: 15 }, i: '<path d="M10 2.5h4v3l2 3v12a1 1 0 0 1-1 1H9a1 1 0 0 1-1-1v-12l2-3z"/><path d="M8 12h8"/>' },
  snack: { n: 'Bocadillo', d: 'Recupera 10 puntos de vida.', use: { hp: 10 }, i: '<path d="M3 13c0-4 4-7 9-7s9 3 9 7z"/><path d="M3 13h18v3a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/>' },
  firstaid: { n: 'Botiquín', d: 'Recupera 50 puntos de vida.', use: { hp: 50 }, i: '<rect x="3" y="6" width="18" height="14" rx="2"/><path d="M9 6V4h6v2M12 10v6M9 13h6"/>' },
  toolkit: { n: 'Caja de herramientas', d: 'Repara del todo el coche en el que vas.', use: { car: 100 }, i: '<rect x="3" y="9" width="18" height="11" rx="1.5"/><path d="M8 9V6h8v3M3 14h18"/>' },
  map: { n: 'Mapa de la isla', d: 'Ábrelo en el juego con la tecla M.', i: '<path d="M3 6l6-2 6 2 6-2v14l-6 2-6-2-6 2z"/><path d="M9 4v14M15 6v14"/>' },
  headphones: { n: 'Auriculares', d: 'Para escuchar Radio Sol FM.', i: '<path d="M4 15v-3a8 8 0 0 1 16 0v3"/><rect x="3" y="14" width="4" height="6" rx="1.5"/><rect x="17" y="14" width="4" height="6" rx="1.5"/>' },
  camera: { n: 'Cámara', d: 'Para fotografiar la isla.', i: '<rect x="3" y="7" width="18" height="13" rx="2"/><circle cx="12" cy="13.5" r="3.5"/><path d="M8 7l1.5-2.5h5L16 7"/>' },
  notebook: { n: 'Libreta', d: 'Direcciones de los encargos pendientes.', i: '<rect x="5" y="3" width="14" height="18" rx="1.5"/><path d="M9 8h6M9 12h6M9 16h4"/>' },
};
export const INV_SLOTS = 12;
export function loadInv(def) { try { const v = JSON.parse(localStorage.getItem('bs-inv-' + def.id)); if (Array.isArray(v)) return v.filter(x => ITEMS[x[0]]); } catch (e) { } return def.inv.map(x => [...x]); }
export function saveInv(def, inv) { try { localStorage.setItem('bs-inv-' + def.id, JSON.stringify(inv)); } catch (e) { } }
export function invGridHTML(inv, sel) {
  let h = '';
  for (let k = 0; k < INV_SLOTS; k++) {
    const it = inv[k];
    if (!it) { h += '<div class="slot empty"></div>'; continue; }
    const I = ITEMS[it[0]];
    h += `<button class="slot${sel === k ? ' sel' : ''}" data-k="${k}" aria-label="${I.n}"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">${I.i}</svg>${it[1] > 1 ? `<b>${it[1]}</b>` : ''}</button>`;
  }
  return h;
}
export function loadChoice() {
  try { const v = JSON.parse(localStorage.getItem('bs-char')); if (v && CHARACTERS.find(c => c.id === v.id)) return v; } catch (e) { }
  return { id: 'marco', outfit: 'calle', extras: null };
}
export function saveChoice(v) { try { localStorage.setItem('bs-char', JSON.stringify(v)); } catch (e) { } }

// ---------- motos (diseños originales) ----------
export const BIKE_SPECS = {
  rayo: { name: 'Rayo R1000', cls: 'Superdeportiva', tag: 'Carenado completo, postura de carreras y la más rápida de la isla.', style: 'sport',
    paint: '#e3001b', paints: ['#e3001b', '#1d1f24', '#f4f4f2', '#0f4fbf', '#ff7a00', '#7ac143'],
    stats: { cv: 210, acc: 2.9, vmax: 299 }, phys: { acc: 27, max: 83 }, wb: 1.42, r: .31, w: .19, rim: '#1d1e21', seat: [-.2, .86], lean: -.55, arm: 1.25, leg: 1.55 },
  tormenta: { name: 'Tormenta 900', cls: 'Naked deportiva', tag: 'Sin carenado, faro redondo y mucho par para la ciudad.', style: 'naked',
    paint: '#7ac143', paints: ['#7ac143', '#1d1f24', '#f2c200', '#c8102e', '#8a8f99', '#f4f4f2'],
    stats: { cv: 125, acc: 3.3, vmax: 245 }, phys: { acc: 23, max: 68 }, wb: 1.45, r: .31, w: .18, rim: '#f2c200', seat: [-.22, .84], lean: -.3, arm: 1.1, leg: 1.35 },
  nomada: { name: 'Nómada 1800', cls: 'Custom de carretera', tag: 'Baja, larga y cromada, para cruzar la isla sin prisa.', style: 'cruiser',
    paint: '#2b2b2e', paints: ['#2b2b2e', '#efe6d2', '#6e1420', '#1e3a5f', '#3d4a2f', '#9a6b2f'],
    stats: { cv: 95, acc: 4.6, vmax: 190 }, phys: { acc: 15, max: 53 }, wb: 1.68, r: .34, w: .2, rim: '#e3e5e8', seat: [-.32, .7], lean: .12, arm: .95, leg: 1.45 },
  duna: { name: 'Duna 700 X', cls: 'Trail aventurera', tag: 'Suspensiones largas y ruedas de tacos para el monte y la playa.', style: 'trail',
    paint: '#f4f4f2', paints: ['#f4f4f2', '#ff7a00', '#1d1f24', '#d6c08a', '#2e6b4a', '#c8102e'],
    stats: { cv: 74, acc: 4.1, vmax: 200 }, phys: { acc: 19, max: 57 }, wb: 1.5, r: .37, w: .14, rim: '#2a2b2e', seat: [-.17, .95], lean: -.12, arm: 1.0, leg: 1.2 },
};
const BIKE_CACHE = new Map();
function beam(a, b, r, col, sg = 8) {
  const A = new THREE.Vector3(...a), Bv = new THREE.Vector3(...b), dir = Bv.clone().sub(A), len = dir.length();
  const g = new THREE.CylinderGeometry(r, r, len, sg); g.applyQuaternion(new THREE.Quaternion().setFromUnitVectors(new THREE.Vector3(0, 1, 0), dir.normalize()));
  const m = A.add(Bv).multiplyScalar(.5); g.translate(m.x, m.y, m.z); return colorize(g, col);
}
function bikeGeos(S, q) {
  const r = S.r, xf = S.wb / 2, xr = -S.wb / 2, st = S.style;
  const H = st === 'cruiser' ? [xf - .42, r + .62] : st === 'trail' ? [xf - .3, r + .78] : [xf - .26, r + .6];
  const D = { paint: [], trim: [], chrome: [], light: [], glass: [] }, F = { paint: [], trim: [], chrome: [], light: [], glass: [] };
  const box = (T, t, sz, p, col, rz = 0) => T[t].push(part(new THREE.BoxGeometry(...sz), col, { p, r: [0, 0, rz] }));
  const sph = (T, t, rad, p, s, col) => T[t].push(part(new THREE.SphereGeometry(rad, q ? 20 : 10, q ? 12 : 6), col, { p, s }));
  // motor y chasis
  const ey = r + (st === 'cruiser' ? .08 : .14);
  box(D, 'trim', [st === 'cruiser' ? .55 : .46, .34, .26], [0, ey, 0], '#2a2b2f');
  if (st === 'cruiser') for (const a of [-.5, .5]) { const g = new THREE.CylinderGeometry(.08, .1, .34, 10); g.rotateZ(a); g.translate(a * .25, ey + .22, 0); D.chrome.push(colorize(g, '#fff')); }
  else box(D, 'chrome', [.3, .05, .28], [.02, ey - .12, 0], '#bbb');
  for (const s of [-1, 1]) { D.trim.push(beam([H[0], H[1], s * .05], [-.2, r + .22, s * .1], .03, '#333')); D.trim.push(beam([-.2, r + .15, s * .1], [xr, r, s * .09], .035, '#222')); }
  D.trim.push(beam([-.18, r + .25, 0], [xr + .12, r + .58, 0], .025, '#222'));
  // depósito y asiento
  const tank = st === 'cruiser' ? [H[0] - .4, H[1] - .02] : st === 'trail' ? [H[0] - .4, H[1] - .08] : [H[0] - .36, H[1] - .04];
  sph(D, 'paint', .2, [tank[0], tank[1], 0], [1.25, st === 'sport' ? .7 : .62, .78], '#fff');
  const se = S.seat;
  sph(D, 'trim', .2, [se[0], se[1] - .07, 0], [st === 'cruiser' ? 1.4 : 1.25, .3, .62], '#1b1b1d');
  // colín y faro trasero
  if (st === 'sport' || st === 'naked') {
    const tx = se[0] - .32, ty = se[1] + (st === 'sport' ? .04 : 0);
    box(D, 'paint', [.42, .14, .16], [tx, ty, 0], '#fff', .22);
    box(D, 'light', [.03, .05, .12], [tx - .21, ty + .03, 0], TAIL);
  } else if (st === 'trail') {
    box(D, 'paint', [.5, .04, .16], [se[0] - .35, se[1] - .02, 0], '#fff', .12); box(D, 'light', [.03, .05, .1], [se[0] - .6, se[1] - .04, 0], TAIL);
    box(D, 'trim', [.12, .3, .28], [se[0] - .25, se[1] - .28, 0], '#2d2d30');
  } else {
    const fg = new THREE.TorusGeometry(r + .06, .07, 6, 16, Math.PI * .55); fg.rotateZ(Math.PI * .25); fg.scale(1, 1, 1.3); fg.translate(xr, r, 0); D.paint.push(colorize(fg, '#fff'));
    box(D, 'light', [.03, .06, .1], [xr - .38, r + .32, 0], TAIL);
    for (const s of [-1, 1]) box(D, 'trim', [.36, .26, .13], [xr + .15, r + .3, s * .22], '#2a1d14');
  }
  // escape
  const ez = .16;
  if (st === 'sport') D.chrome.push(beam([-.05, r - .05, ez * .4], [xr + .05, r + .42, ez], .05, '#ccc'));
  else if (st === 'cruiser') for (const dy of [0, .1]) D.chrome.push(beam([.1, ey - .06 + dy, ez], [xr - .2, r + .02 + dy, ez], .045, '#fff'));
  else D.chrome.push(beam([0, r, ez], [xr + .1, r + .35, ez], .05, '#ccc'));
  // carenado (fijo al chasis)
  if (st === 'sport') {
    sph(D, 'paint', .3, [H[0] + .02, H[1] - .08, 0], [1.15, 1, .62], '#fff');
    box(D, 'paint', [.7, .3, .28], [.05, r + .32, 0], '#fff', -.1);
    D.glass.push(part(new THREE.SphereGeometry(.2, 12, 6, 0, Math.PI * 2, 0, Math.PI / 2), '#fff', { p: [H[0] - .02, H[1] + .12, 0], s: [1, .7, .7], r: [0, 0, .7] }));
    box(D, 'light', [.06, .06, .2], [H[0] + .34, H[1] - .08, 0], HEAD);
  }
  if (st === 'trail') { sph(D, 'paint', .2, [H[0] + .05, H[1] + .02, 0], [1, 1.1, .7], '#fff'); D.glass.push(part(new THREE.BoxGeometry(.03, .26, .24), '#fff', { p: [H[0] + .1, H[1] + .25, 0], r: [0, 0, .35] })); box(D, 'light', [.05, .08, .14], [H[0] + .24, H[1], 0], HEAD); }
  // horquilla delantera (gira con el manillar): coordenadas relativas al eje de dirección H
  const ax = [xf - H[0], r - H[1]];
  for (const s of [-1, 1]) F.chrome.push(beam([0, .05, s * .085], [ax[0], ax[1], s * .085], st === 'cruiser' ? .03 : .028, '#e6e6e6'));
  const bw = st === 'cruiser' ? .42 : st === 'trail' ? .4 : .34, by = st === 'cruiser' ? .2 : st === 'sport' ? .06 : .12;
  F.trim.push(beam([-.08, by, -bw], [-.08, by, bw], .018, '#111'));
  if (st === 'cruiser') for (const s of [-1, 1]) F.chrome.push(beam([0, .05, s * .1], [-.08, by, s * .2], .018, '#fff'));
  if (st === 'naked' || st === 'cruiser') { F.chrome.push(part(new THREE.SphereGeometry(.1, 14, 8), '#fff', { p: [.1, -.02, 0], s: [.8, 1, 1] })); F.light.push(part(new THREE.CircleGeometry(.085, 16), HEAD, { p: [.18, -.02, 0], r: [0, Math.PI / 2, 0] })); }
  const ff = new THREE.TorusGeometry(r + .05, st === 'trail' ? .05 : .06, 5, 12, Math.PI * (st === 'cruiser' ? .55 : .35)); ff.rotateZ(Math.PI * (st === 'cruiser' ? .25 : .35)); ff.scale(1, 1, st === 'cruiser' ? 1.2 : .9);
  ff.translate(ax[0], ax[1] + (st === 'trail' ? .14 : 0), 0); F.paint.push(colorize(ff, '#fff'));
  const out = { H, ax };
  for (const k in D) out[k] = D[k].length ? mergeG(D[k]) : null;
  for (const k in F) out['f' + k] = F[k].length ? mergeG(F[k]) : null;
  out.wheel = wheelGeo({ r, w: S.w, style: S.style === 'cruiser' ? 'wire' : S.style === 'trail' ? 'wire' : 'y', rim: S.rim }, q);
  out.wheelR = S.style === 'cruiser' ? wheelGeo({ r: r + .02, w: S.w * 1.3, style: 'disc', rim: S.rim }, q) : out.wheel;
  return out;
}
export function buildBike(id, o = {}) {
  const S = BIKE_SPECS[id], q = o.game ? 0 : 1, key = id + q;
  let G = BIKE_CACHE.get(key); if (!G) { G = bikeGeos(S, q); BIKE_CACHE.set(key, G); }
  const m = carMats(q), paint = makePaint(o.paint || S.paint, q), g = new THREE.Group();
  const add = (geo, mat, par = g) => { if (!geo) return null; const me = new THREE.Mesh(geo, mat); me.castShadow = true; me.receiveShadow = !!q; par.add(me); return me; };
  const body = add(G.paint, paint); add(G.trim, m.trim); add(G.chrome, m.chrome); add(G.light, m.light); add(G.glass, m.glass);
  const steer = new THREE.Group(); steer.position.set(G.H[0], G.H[1], 0); g.add(steer);
  const fbody = add(G.fpaint, paint, steer); add(G.ftrim, m.trim, steer); add(G.fchrome, m.chrome, steer); add(G.flight, m.light, steer);
  const wheel = (geo, par, x, y) => { const sp = new THREE.Group(); sp.position.set(x, y, 0); par.add(sp); add(geo, m.wheel, sp); const b = add(geo, m.wheel, sp); b.rotation.y = Math.PI; return sp; };
  const spF = wheel(G.wheel, steer, G.ax[0], G.ax[1]);
  const rear = new THREE.Group(); g.add(rear); const spR = wheel(G.wheelR, rear, -S.wb / 2, S.r);
  g.rotation.order = 'YXZ';
  return { group: g, paint, bodyMeshes: [body, fbody].filter(Boolean), wheels: [{ piv: steer, sp: spF, f: 1, s: 1 }, { piv: rear, sp: spR, f: 0, s: 1 }], spec: S, bike: true, lr: null, lb: null };
}
// sienta a un personaje en la moto (pose de conducción)
export function seatRider(b, c) {
  const S = b.spec, piv = new THREE.Group(); piv.position.set(S.seat[0], S.seat[1], 0); piv.rotation.z = S.lean;
  const sc = c.group.scale.y; c.group.position.set(0, -.93 * sc, 0); c.group.rotation.set(0, 0, 0); piv.add(c.group); b.group.add(piv);
  const [a1, l1, a2, l2] = c.limbs; a1.rotation.z = a2.rotation.z = S.arm; l1.rotation.z = l2.rotation.z = S.leg; a1.rotation.x = .12; a2.rotation.x = -.12;
  c.riding = piv; return piv;
}
export function unseatRider(c, scene) {
  if (!c.riding) return; c.riding.remove(c.group); c.riding.parent && c.riding.parent.remove(c.riding); c.riding = null;
  for (const l of c.limbs) l.rotation.z = 0; c.limbs[0].rotation.x = -.06; c.limbs[2].rotation.x = .06; scene.add(c.group);
}

// ---------- animales (low poly) ----------
const ANIMALS = {
  dog: { body: [.62, .26, .24], h: .3, col: '#9a6a3c', head: .13, ear: '#5a3a20', tail: 1, leg: .28 },
  dog2: { body: [.5, .22, .2], h: .24, col: '#e8e1d4', head: .11, ear: '#2a2420', tail: 1, leg: .23 },
  cat: { body: [.4, .16, .14], h: .17, col: '#d98a3a', head: .085, ear: '#d98a3a', tail: 2, leg: .17 },
  cow: { body: [1.6, .7, .62], h: .62, col: '#f2efe8', spots: '#1a1a1a', head: .25, horns: 1, tail: 1, leg: .62 },
  goat: { body: [.78, .36, .3], h: .42, col: '#cdb592', head: .14, horns: 1, beard: 1, tail: 1, leg: .42 },
};
export function buildAnimal(kind) {
  const g = new THREE.Group(), mat = M('anim', () => new THREE.MeshLambertMaterial({ vertexColors: true }));
  if (kind === 'gull') {
    const B = [part(new THREE.SphereGeometry(.14, 8, 6), '#f4f4f2', { s: [1.8, .8, .8] }), part(new THREE.SphereGeometry(.08, 8, 6), '#f4f4f2', { p: [.24, .05, 0] }),
      part(new THREE.ConeGeometry(.025, .12, 5), '#f2a51a', { p: [.34, .04, 0], r: [0, 0, -Math.PI / 2] }), part(new THREE.BoxGeometry(.16, .02, .12), '#9aa0a6', { p: [-.3, 0, 0] })];
    g.add(new THREE.Mesh(mergeG(B), mat)); const wings = [];
    for (const s of [-1, 1]) { const w = new THREE.Group(); w.position.z = s * .08; const wg = part(new THREE.BoxGeometry(.22, .015, .5), '#b8bec4', { p: [0, 0, s * .25] }); const tip = part(new THREE.BoxGeometry(.12, .016, .12), '#222', { p: [-.02, 0, s * .52] }); w.add(new THREE.Mesh(mergeG([wg, tip]), mat)); g.add(w); wings.push(w); }
    return { group: g, limbs: wings, kind, bird: true };
  }
  const A = ANIMALS[kind], [L, Hh, Wd] = A.body, y = A.leg + Hh * .4, B = [];
  B.push(part(new THREE.SphereGeometry(.5, 10, 7), A.col, { p: [0, y, 0], s: [L, Hh * 1.25, Wd * 1.1] }));
  if (A.spots) for (const [px, pz, sr] of [[.3, .2, .22], [-.35, -.18, .25], [-.05, .25, .18], [.1, -.22, .2]]) B.push(part(new THREE.SphereGeometry(sr, 6, 5), A.spots, { p: [px, y + .1, pz * 1.2], s: [1.2, .7, .5] }));
  const hx = L / 2 + A.head * .4, hy = y + Hh * .55;
  B.push(part(new THREE.BoxGeometry(A.head * 1.1, Hh * .15 + .02, Wd * .5), A.col, { p: [L / 2 - .02, y + Hh * .32, 0], r: [0, 0, .7] }));
  B.push(part(new THREE.SphereGeometry(A.head, 8, 6), A.col, { p: [hx, hy, 0] }));
  B.push(part(new THREE.BoxGeometry(A.head * 1.1, A.head * .8, A.head * .9), kind === 'cow' ? '#e8c0b0' : A.col, { p: [hx + A.head * .8, hy - A.head * .3, 0] }));
  B.push(part(new THREE.SphereGeometry(A.head * .18, 6, 4), '#111', { p: [hx + A.head * 1.35, hy - A.head * .2, 0] }));
  for (const s of [-1, 1]) {
    B.push(part(new THREE.SphereGeometry(A.head * .14, 6, 4), '#111', { p: [hx + A.head * .55, hy + A.head * .3, s * A.head * .55] }));
    if (A.horns) B.push(part(new THREE.ConeGeometry(A.head * .14, A.head * .9, 5), '#e8dcc0', { p: [hx - A.head * .2, hy + A.head * 1.0, s * A.head * .5], r: [s * .5, 0, -.4] }));
    if (kind !== 'goat') B.push(part(new THREE.ConeGeometry(A.head * .35, A.head * .7, 4), A.ear, { p: [hx - A.head * .2, hy + A.head * .85, s * A.head * .55], r: [s * .25, 0, kind === 'cow' ? Math.PI / 2 * s * 0 : 0] }));
  }
  if (A.beard) B.push(part(new THREE.ConeGeometry(.04, .14, 5), '#f2eee6', { p: [hx + A.head * .6, hy - A.head * 1.0, 0], r: [Math.PI, 0, 0] }));
  if (A.tail === 2) B.push(beam([-L / 2, y + .05, 0], [-L / 2 - .1, y + .35, 0], .025, A.col, 5));
  else B.push(beam([-L / 2, y + Hh * .3, 0], [-L / 2 - .12, y - Hh * .2, 0], .03, A.col, 5));
  g.add(new THREE.Mesh(mergeG(B), mat));
  const limbs = [];
  for (const [lx, lz] of [[L * .32, 1], [L * .32, -1], [-L * .32, 1], [-L * .32, -1]]) {
    const p = new THREE.Group(); p.position.set(lx, A.leg, lz * Wd * .32);
    const lg = part(new THREE.CylinderGeometry(A.leg * .11, A.leg * .09, A.leg, 5), A.col, { p: [0, -A.leg / 2, 0] });
    const hoof = part(new THREE.BoxGeometry(A.leg * .22, A.leg * .1, A.leg * .22), kind === 'cow' || kind === 'goat' ? '#2a2420' : A.col, { p: [.01, -A.leg + .02, 0] });
    p.add(new THREE.Mesh(mergeG([lg, hoof]), mat)); g.add(p); limbs.push(p);
  }
  g.rotation.order = 'YXZ';
  return { group: g, limbs, kind };
}
export function animAnimal(a, ph, amt) {
  if (a.bird) { const s = Math.sin(ph) * amt; a.limbs[0].rotation.x = s; a.limbs[1].rotation.x = -s; return; }
  const s = Math.sin(ph) * amt; a.limbs[0].rotation.z = s; a.limbs[3].rotation.z = s; a.limbs[1].rotation.z = -s; a.limbs[2].rotation.z = -s;
}

// coche eléctrico de 0 emisiones: el único que puede entrar en los pueblos de las islas (zona de bajas emisiones)
CAR_SPECS.voltio = { ...CAR_SPECS.hatch, name: 'Voltio (eléctrico)', paint: '#2ec27e', eco: true, phys: { ...CAR_SPECS.hatch.phys, acc: 11, max: 36 } };

// autobús urbano conducible (diseño original): ventanas corridas, letrero de destino y puertas
CAR_SPECS.bus = { ...CAR_SPECS.fire, name: 'Autobús urbano', paint: '#0b7a4b', phys: { acc: 7, max: 30 }, sirens: 0, siren: undefined, service: 0, decal: undefined, barX: undefined, barY: undefined,
  L: 11, W: 2.5, clear: .3, n: 8, tumble: .02, pf: 4.5, pr: 4.5, rf: .5, rr: .25,
  top: [[-5.5, 2.95], [-5.45, 3.05], [5.2, 3.05], [5.45, 2.9], [5.5, 1.0]],
  cab: { xs: 5.2, xf: 5.3, xr: 5.35, xe: 5.4, y: 2.9, w: .3, top: .5 },
  wh: { r: .5, w: .36, xf: 3.6, xr: -3.4, track: .98, style: '6', rim: '#c9ccd1', cal: '#333' },
  details(d) {
    const hx = d.hl;
    d.sym(s => {
      d.box('trim', [9.6, 1.05, .04], [-.3, 2.2, s * (d.W / 2 + .01)], '#1b2533');
      for (let k = 0; k < 8; k++) d.box('trim', [.08, 1.05, .05], [-4.8 + k * 1.3, 2.2, s * (d.W / 2 + .015)], '#e8e8e8');
      d.box('light', [.05, .18, .36], [hx - .02, .95, s * .92], HEAD); d.box('light', [.05, .26, .3], [-hx + .02, 1.05, s * .92], TAIL);
    });
    d.box('trim', [.04, 1.35, d.W * .88], [hx - .01, 2.05, 0], '#1b2533');
    d.box('light', [.04, .32, 1.6], [hx, 2.86, 0], '#ffb800');
    d.box('trim', [.04, 1.0, d.W * .8], [-hx + .01, 2.2, 0], '#1b2533');
    d.box('trim', [1.1, 2.0, .05], [4.2, 1.35, d.W / 2 + .02], '#2a2d33');
    d.box('trim', [1.1, 2.0, .05], [.2, 1.35, d.W / 2 + .02], '#2a2d33');
  },
};
