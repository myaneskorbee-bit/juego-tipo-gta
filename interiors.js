// Bahía Sol · interiores de casas y del banco (escena aparte, sin techo para la cámara cenital)
import * as THREE from 'three';
import { colorize, mergeG, part } from './models.js';

const LOOT = {
  house: [['Joyero', 120, 320, '#d4af37'], ['Portátil', 180, 300, '#2b2d33'], ['Hucha', 30, 90, '#f08aa8'], ['Reloj de oro', 150, 260, '#e6c25a'],
    ['Consola', 120, 200, '#1d1f24'], ['Sobre con dinero', 80, 220, '#e8e1c8'], ['Cámara de fotos', 90, 160, '#3a3a3a'], ['Colección de monedas', 60, 180, '#b08d57']],
  bank: [['Fajos de billetes', 700, 1200, '#3f9a5a'], ['Lingotes de oro', 900, 1600, '#e6c25a'], ['Bolsa de monedas', 300, 600, '#b08d57'], ['Caja de seguridad', 500, 1000, '#7d8794']],
};
function rng(seed) { let s = seed % 2147483646 + 1; return () => (s = s * 16807 % 2147483647) / 2147483647; }

export function createInterior(kind, seed) {
  const r = rng(seed), scene = new THREE.Scene(), bank = kind === 'bank';
  scene.background = new THREE.Color(bank ? '#151a22' : '#1c1410');
  scene.add(new THREE.HemisphereLight(0xfff4e6, 0x4a3a2a, 1.4));
  const lamp = new THREE.PointLight(0xffe2b0, 30, 30, 1.6); lamp.position.set(0, 4, 0); scene.add(lamp);
  const W = bank ? 22 : 14, D = bank ? 16 : 11, WH = 3.2, cols = [], P = [], solids = [];
  const box = (sz, p, col, solid = true, ry = 0) => { P.push(part(new THREE.BoxGeometry(...sz), col, { p, r: [0, ry, 0] })); if (solid) solids.push({ x0: p[0] - sz[0] / 2 - .2, x1: p[0] + sz[0] / 2 + .2, z0: p[2] - sz[2] / 2 - .2, z1: p[2] + sz[2] / 2 + .2 }); };
  // suelo y paredes (las paredes miran hacia dentro; vistas desde fuera desaparecen)
  const floorCol = bank ? '#d9d4c8' : pick(r, ['#9c6b3f', '#b7865a', '#8a5a34']), wallCol = bank ? '#e8e2d2' : pick(r, ['#efe4cf', '#dfe8e4', '#f0dcd2', '#e7e0f0']);
  P.push(part(new THREE.PlaneGeometry(W, D), floorCol, { r: [-Math.PI / 2, 0, 0] }));
  if (bank) for (let i = -W / 2 + 2; i < W / 2; i += 4) for (let j = -D / 2 + 2; j < D / 2; j += 4) P.push(part(new THREE.PlaneGeometry(1.9, 1.9), '#c9c2b2', { p: [i, .005, j], r: [-Math.PI / 2, 0, 0] }));
  const walls = new THREE.BoxGeometry(W, WH, D); walls.translate(0, WH / 2, 0);
  { const g = colorize(walls, wallCol); const n = g.attributes.normal.array; for (let i = 0; i < n.length; i++) n[i] = -n[i];
    const pos = g.attributes.position.array; for (let i = 0; i < pos.length; i += 9) { for (let k = 0; k < 3; k++) { const t = pos[i + 3 + k]; pos[i + 3 + k] = pos[i + 6 + k]; pos[i + 6 + k] = t; const u = n[i + 3 + k]; n[i + 3 + k] = n[i + 6 + k]; n[i + 6 + k] = u; } }
    const c = g.attributes.color.array; for (let i = 0; i < pos.length; i += 3) if (pos[i + 1] < .01) { c[i] *= .8; c[i + 1] *= .8; c[i + 2] *= .8; } P.push(g); }
  const door = { x: 0, z: D / 2 - .6 };
  box([1.4, 2.4, .08], [0, 1.2, D / 2 - .05], bank ? '#6b5a3a' : '#7a4f2e', false);
  P.push(part(new THREE.PlaneGeometry(1.6, 1), '#d0021b', { p: [0, .01, D / 2 - 1], r: [-Math.PI / 2, 0, 0] }));
  const spots = [];
  if (!bank) {
    // tabique con hueco: salón delante, dormitorio y cocina detrás
    box([W * .36, WH, .15], [-W * .32, WH / 2, -1], wallCol); box([W * .36, WH, .15], [W * .32, WH / 2, -1], wallCol);
    P.push(part(new THREE.PlaneGeometry(4.2, 3), pick(r, ['#8c3b3b', '#2f5a7a', '#5a6b3a']), { p: [-3, .01, 2.2], r: [-Math.PI / 2, 0, 0] }));
    const sc = pick(r, ['#5a6b8c', '#8c5a5a', '#5a7a5a', '#6b5a7a']);
    box([2.6, .5, 1], [-3, .45, 4.2], sc); box([2.6, .9, .3], [-3, .7, 4.65], sc, false); box([.3, .8, 1], [-4.25, .6, 4.2], sc, false); box([.3, .8, 1], [-1.75, .6, 4.2], sc, false);
    box([1.4, .4, .8], [-3, .25, 2.4], '#6b4a2e');
    box([1.8, .5, .45], [-3, .25, .2], '#2a2a2e'); box([1.6, .9, .06], [-3, 1.0, .15], '#0d0d10', false);
    box([.5, .7, .5], [W / 2 - .6, .35, D / 2 - 1.2], '#7a5a3a'); box([.5, .9, .5], [W / 2 - .6, 1.15, D / 2 - 1.2], '#3f7a3a', false);
    box([3.2, .9, .6], [3, .45, D / 2 - .5], '#c9c2b2'); box([3.2, .05, .62], [3, .92, D / 2 - .5], '#e8e8e8', false);
    box([1.2, .75, .8], [2.6, .38, 2.6], '#8a6a4a');
    for (const s of [-1, 1]) box([.45, .5, .45], [2.6 + s * .9, .25, 2.6], '#6b4a2e');
    box([2.2, .5, 2.8], [-W / 2 + 1.6, .3, -D / 2 + 1.8], '#e8e2f0'); box([2.2, .3, .6], [-W / 2 + 1.6, .6, -D / 2 + .4], '#ffffff', false);
    box([.6, .6, .6], [-W / 2 + 3.2, .3, -D / 2 + .5], '#7a5a3a');
    box([2.4, 2.2, .7], [W / 2 - 1.5, 1.1, -D / 2 + .4], '#8a6a4a');
    box([.9, 1.6, .7], [W / 2 - .5, .8, -D / 2 + 2.4], '#d8d8d8');
    const cand = [[-3, .75, 2.4], [-W / 2 + 3.2, .7, -D / 2 + .5], [W / 2 - 1.5, 2.35, -D / 2 + .4], [2.6, .85, 2.6], [W / 2 - .6, .75, D / 2 - 1.2], [-3, .6, .2], [-W / 2 + 1.6, .62, -D / 2 + 1.8], [3, 1.0, D / 2 - .5]];
    const n = 3 + Math.floor(r() * 2); for (let i = 0; i < n; i++) { const c = cand.splice(Math.floor(r() * cand.length), 1)[0]; const L = LOOT.house[Math.floor(r() * LOOT.house.length)]; spots.push({ x: c[0], y: c[1], z: c[2], name: L[0], v: Math.round((L[1] + r() * (L[2] - L[1])) / 10) * 10, col: L[3] }); }
  } else {
    for (let i = 0; i < 4; i++) { box([.9, WH, .9], [-W / 2 + 4 + i * 4.6, WH / 2, 2.5], '#f2ede0'); }
    box([W * .6, 1.1, .8], [0, .55, -1.5], '#6b5a3a'); box([W * .6, .06, .9], [0, 1.12, -1.5], '#2a2a2a', false);
    for (let i = 0; i < 4; i++) box([.06, .9, .7], [-W * .3 + 1.6 + i * 3, 1.6, -1.5], '#9fc7d9', false);
    box([W * .44, WH, .3], [-W * .28, WH / 2, -4.5], '#bfb8a8'); box([W * .44, WH, .3], [W * .28, WH / 2, -4.5], '#bfb8a8');
    const vd = new THREE.CylinderGeometry(1.4, 1.4, .35, 24); vd.rotateZ(Math.PI / 2); vd.translate(-2.6, 1.5, -4.2); vd.rotateY(.0); P.push(colorize(vd, '#8f969e'));
    P.push(part(new THREE.TorusGeometry(1.05, .08, 6, 20), '#c9ccd1', { p: [-2.3, 1.5, -4.0], r: [0, Math.PI / 2, 0] }));
    for (let i = 0; i < 6; i++) box([1.2, 2.2, .5], [-W / 2 + 1.4 + i * 1.5, 1.1, -D / 2 + .3], '#9aa3ad');
    box([.6, .6, .6], [W / 2 - 1, .3, D / 2 - 1.5], '#3f7a3a');
    const cand = [[-6, .5, -6.5], [-3.5, .5, -6.8], [-1, .5, -6.4], [1.6, .5, -6.8], [4.3, .5, -6.4], [6.8, .5, -6.8]];
    for (const c of cand) { box([1.1, .5, .7], [c[0], .25, c[2]], '#6b6f76'); const L = LOOT.bank[Math.floor(r() * LOOT.bank.length)]; spots.push({ x: c[0], y: c[1] + .2, z: c[2], name: L[0], v: Math.round((L[1] + r() * (L[2] - L[1])) / 10) * 10, col: L[3] }); }
  }
  const mesh = new THREE.Mesh(mergeG(P), new THREE.MeshLambertMaterial({ vertexColors: true })); scene.add(mesh);
  // objetos de botín: brillan y giran
  const glow = new THREE.MeshBasicMaterial({ color: '#ffd23f', transparent: true, opacity: .35, depthWrite: false });
  for (const s of spots) {
    const g = new THREE.Group(); g.position.set(s.x, s.y + .25, s.z);
    const m = new THREE.Mesh(new THREE.BoxGeometry(.38, .22, .3), new THREE.MeshLambertMaterial({ color: s.col, emissive: s.col, emissiveIntensity: .25 }));
    const h = new THREE.Mesh(new THREE.SphereGeometry(.42, 12, 8), glow); g.add(m, h); scene.add(g); s.g = g;
  }
  return {
    scene, kind, W, D, door, spots, solids,
    spawn: { x: 0, z: D / 2 - 1.6 },
    collide(o, rad) {
      o.x = Math.max(-W / 2 + rad + .1, Math.min(W / 2 - rad - .1, o.x)); o.z = Math.max(-D / 2 + rad + .1, Math.min(D / 2 - rad - .1, o.z));
      for (const q of solids) { if (o.x > q.x0 && o.x < q.x1 && o.z > q.z0 && o.z < q.z1) { const m = [o.x - q.x0, q.x1 - o.x, o.z - q.z0, q.z1 - o.z], i = m.indexOf(Math.min(...m)); if (i === 0) o.x = q.x0; else if (i === 1) o.x = q.x1; else if (i === 2) o.z = q.z0; else o.z = q.z1; } }
    },
    tick(t) { for (const s of spots) if (s.g) { s.g.rotation.y = t * 1.5; s.g.position.y = s.y + .25 + Math.sin(t * 3 + s.x) * .05; } },
  };
}
function pick(r, a) { return a[Math.floor(r() * a.length)]; }

// celda de la comisaría: el jugador solo puede moverse dentro; un agente vigila desde el pasillo
export function createCell() {
  const scene = new THREE.Scene(); scene.background = new THREE.Color('#12151b');
  scene.add(new THREE.HemisphereLight(0xe6eeff, 0x2a2e36, 1.25));
  const lamp = new THREE.PointLight(0xdfe8ff, 22, 22, 1.6); lamp.position.set(0, 3.6, -1); scene.add(lamp);
  const W = 12, D = 9, WH = 3.2, P = [];
  const box = (sz, p, col) => P.push(part(new THREE.BoxGeometry(...sz), col, { p }));
  P.push(part(new THREE.PlaneGeometry(W, D), '#7d8088', { r: [-Math.PI / 2, 0, 0] }));
  // paredes (sólo las del fondo y laterales, la cámara mira desde el pasillo)
  box([W, WH, .2], [0, WH / 2, -D / 2], '#b9bcb4'); box([.2, WH, D], [-W / 2, WH / 2, 0], '#aeb1a9'); box([.2, WH, D], [W / 2, WH / 2, 0], '#aeb1a9');
  // celda: x de -2.6 a 2.6, z de -4.5 a 0 · tabiques y barrotes
  box([.25, WH, 4.5], [-2.7, WH / 2, -2.25], '#9a9d95'); box([.25, WH, 4.5], [2.7, WH / 2, -2.25], '#9a9d95');
  for (let x = -2.5; x <= 2.51; x += .26) P.push(part(new THREE.CylinderGeometry(.03, .03, WH, 6), '#3a3d42', { p: [x, WH / 2, 0] }));
  box([5.4, .1, .1], [0, 1.1, 0], '#3a3d42'); box([5.4, .1, .1], [0, WH - .1, 0], '#3a3d42');
  // litera, váter, lavabo y ventanuco con rejas
  box([2.1, .45, .9], [-1.4, .35, -3.9], '#5d6470'); box([2, .14, .8], [-1.4, .64, -3.9], '#d8d4c8'); box([.5, .12, .7], [-2.2, .76, -3.9], '#f0eee8');
  box([2.1, .1, .9], [-1.4, 1.75, -3.9], '#5d6470'); box([2, .12, .8], [-1.4, 1.86, -3.9], '#c9c4b8');
  box([.5, .45, .6], [2.1, .23, -4], '#e8e8e8'); box([.55, .08, .65], [2.1, .48, -4], '#f4f4f4');
  box([.55, .2, .4], [2.15, .95, -4.25], '#e8e8e8');
  box([1.2, .6, .1], [0, 2.5, -4.38], '#5c7a9a'); for (let x = -.5; x <= .51; x += .25) box([.04, .6, .04], [x, 2.5, -4.32], '#2a2c30');
  // pasillo: mesa del agente, silla, archivador, luz y cartel
  box([1.6, .78, .8], [4.4, .39, 2.6], '#6b5a3a'); box([1.7, .05, .85], [4.4, .8, 2.6], '#3a3025');
  box([.5, .5, .5], [4.4, .25, 3.4], '#2a2c30'); box([.9, 1.4, .6], [-5.3, .7, 3.6], '#7d8794');
  box([3, .02, 1.8], [0, .011, 2.3], '#6f737b');
  // mesita con la bandeja de comida junto a la pared del fondo
  box([.8, .7, .5], [.75, .35, -4.15], '#6b5a3a');
  const mesh = new THREE.Mesh(mergeG(P), new THREE.MeshLambertMaterial({ vertexColors: true })); scene.add(mesh);
  const TP = []; const tb = (sz, p, col) => TP.push(part(new THREE.BoxGeometry(...sz), col, { p }));
  tb([.6, .04, .4], [.75, .72, -4.15], '#c9c2b0'); tb([.22, .1, .14], [.62, .79, -4.15], '#e0a85a'); tb([.08, .16, .08], [.95, .82, -4.2], '#ffb32b'); tb([.16, .03, .16], [.8, .755, -4.05], '#f4f4f4');
  const tray = new THREE.Mesh(mergeG(TP), new THREE.MeshLambertMaterial({ vertexColors: true })); scene.add(tray);
  const cv = document.createElement('canvas'); cv.width = 512; cv.height = 96; const g = cv.getContext('2d');
  g.fillStyle = '#1d3f8f'; g.fillRect(0, 0, 512, 96); g.fillStyle = '#fff'; g.font = '800 40px Arial,sans-serif'; g.textAlign = 'center'; g.textBaseline = 'middle'; g.fillText('CALABOZOS · COMISARÍA', 256, 50, 490);
  const t = new THREE.CanvasTexture(cv); t.colorSpace = THREE.SRGBColorSpace;
  const sign = new THREE.Mesh(new THREE.PlaneGeometry(3.4, .64), new THREE.MeshBasicMaterial({ map: t })); sign.position.set(-4, 2.6, -D / 2 + .12); scene.add(sign);
  return {
    scene, kind: 'cell', W, D, door: { x: 99, z: 99 }, spots: [], solids: [],
    spawn: { x: 0, z: -2 }, guard: { x: 3.2, z: 1.6 }, tray,
    acts: [{ id: 'sleep', x: -1.4, z: -3.05, name: 'Dormir en la litera' }, { id: 'eat', x: .75, z: -3.45, name: 'Comer (bocadillo y zumo)' }, { id: 'wc', x: 2.1, z: -3.25, name: 'Ir al baño' }, { id: 'talk', x: 2.1, z: -.45, name: 'Hablar con el agente' }],
    collide(o, rad) { o.x = Math.max(-2.55 + rad, Math.min(2.55 - rad, o.x)); o.z = Math.max(-4.4 + rad, Math.min(-.15 - rad, o.z));
      if (o.x < -.3 && o.z < -3.35) o.z = -3.35; if (o.x > 1.7 && o.z < -3.55) o.z = -3.55; if (o.x > .3 && o.x < 1.2 && o.z < -3.75) o.z = -3.75; },
    tick() { },
  };
}

// Estación Central · sala de control de trenes (CTC): pantalla gigante con la posición de los trenes,
// puestos de operadores con ordenadores, monitores de las cámaras de las estaciones y la taquilla
export function createControl() {
  const scene = new THREE.Scene(); scene.background = new THREE.Color('#0d1118');
  scene.add(new THREE.HemisphereLight(0xdfe8ff, 0x2a2e36, 1.15));
  for (const x of [-9, 0, 9]) { const l = new THREE.PointLight(0xcfe0ff, 22, 26, 1.6); l.position.set(x, 4.2, 0); scene.add(l); }
  const W = 30, D = 20, WH = 5, P = [], solids = [];
  const box = (sz, p, col, solid = true) => { P.push(part(new THREE.BoxGeometry(...sz), col, { p })); if (solid) solids.push({ x0: p[0] - sz[0] / 2 - .2, x1: p[0] + sz[0] / 2 + .2, z0: p[2] - sz[2] / 2 - .2, z1: p[2] + sz[2] / 2 + .2 }); };
  P.push(part(new THREE.PlaneGeometry(W, D), '#3a4150', { r: [-Math.PI / 2, 0, 0] }));
  for (let x = -W / 2 + 1; x < W / 2; x += 2) for (let z = -D / 2 + 1; z < D / 2; z += 2) if ((x + z) % 4 === 0) P.push(part(new THREE.PlaneGeometry(1.96, 1.96), '#434b5c', { p: [x, .004, z], r: [-Math.PI / 2, 0, 0] }));
  // paredes sólo al fondo y a los lados (la cámara mira desde la puerta)
  box([W, WH, .3], [0, WH / 2, -D / 2], '#c9ced6', false); box([.3, WH, D], [-W / 2, WH / 2, 0], '#bfc5ce', false); box([.3, WH, D], [W / 2, WH / 2, 0], '#bfc5ce', false);
  box([W, .25, .35], [0, .12, D / 2], '#9aa1ac', false);
  box([.35, .4, D], [W / 2 - .2, WH - .2, 0], '#d62828', false); // franja corporativa en los laterales
  // marco de la pantalla gigante
  box([17, 5.1, .2], [0, 2.75, -D / 2 + .25], '#15181f', false);
  // puestos de operadores: dos filas de tres mesas con dos pantallas cada una
  const seats = [], deskScr = [];
  for (const [z, row] of [[-4.2, 0], [.2, 1]]) for (const x of [-7, 0, 7]) {
    box([4.2, .78, 1.1], [x, .39, z], '#5b6270'); box([4.3, .05, 1.2], [x, .8, z], '#d8dce3', false);
    for (const s of [-1, 1]) { box([1.3, .8, .08], [x + s * .75, 1.3, z - .35], '#101218', false); box([.12, .35, .12], [x + s * .75, .97, z - .3], '#2a2d33', false); deskScr.push({ x: x + s * .75, y: 1.3, z: z - .3 }); }
    box([.9, .05, .3], [x, .84, z + .1], '#22252b', false);
    box([.6, .5, .6], [x, .25, z + 1.15], '#20324d', false); box([.6, .7, .1], [x, .85, z + 1.45], '#20324d', false);
    seats.push({ x, z: z + 1.15, row });
  }
  // monitores de cámaras en la pared izquierda (2 × 3)
  const mons = [];
  for (let i = 0; i < 6; i++) { const r = Math.floor(i / 3), c = i % 3, z = -6 + c * 4.3, y = 3.4 - r * 2.2; box([.08, 2.05, 4.05], [-W / 2 + .1, y, z], '#15181f', false); mons.push({ x: -W / 2 + .2, y, z, w: 3.9, h: 1.95 }); }
  for (const z of [-6, -2, 2]) box([.7, .45, .7], [-W / 2 + 4.2, .22, z + .8], '#20324d', false); // taburetes de vigilancia
  // taquilla a la derecha con mostrador y cristal
  box([1, 1.1, 6], [W / 2 - 3.5, .55, 5], '#7a5a3a'); box([1.1, .06, 6.1], [W / 2 - 3.5, 1.12, 5], '#2a2a2a', false);
  for (let k = 0; k < 3; k++) box([.05, 1.3, 1.8], [W / 2 - 3.5, 1.8, 3.2 + k * 1.95], '#9fc7d9', false);
  // plantas y bancos de espera
  for (const x of [-11, 11]) { box([.7, .7, .7], [x, .35, D / 2 - 1.4], '#7a5a3a'); box([.9, 1.1, .9], [x, 1.2, D / 2 - 1.4], '#3f7a3a', false); }
  box([5, .5, .8], [5, .3, 7.6], '#2f3a4d'); box([5, .5, .8], [-5, .3, 7.6], '#2f3a4d');
  scene.add(new THREE.Mesh(mergeG(P), new THREE.MeshLambertMaterial({ vertexColors: true })));
  // pantalla gigante (se dibuja desde el juego)
  const cv = document.createElement('canvas'); cv.width = 1600; cv.height = 480; const tex = new THREE.CanvasTexture(cv); tex.colorSpace = THREE.SRGBColorSpace;
  const big = new THREE.Mesh(new THREE.PlaneGeometry(16.5, 4.95), new THREE.MeshBasicMaterial({ map: tex })); big.position.set(0, 2.75, -D / 2 + .37); scene.add(big); const bigScreen = big;
  // pantallas de las mesas: esquema de vías verde (estático) y horarios
  const sc = document.createElement('canvas'); sc.width = 256; sc.height = 160; { const g = sc.getContext('2d'); g.fillStyle = '#071a12'; g.fillRect(0, 0, 256, 160); g.strokeStyle = '#3dff7a'; g.lineWidth = 3; g.beginPath(); g.moveTo(10, 80); g.lineTo(246, 80); g.moveTo(60, 80); g.lineTo(90, 40); g.lineTo(180, 40); g.lineTo(210, 80); g.stroke(); g.fillStyle = '#ffd23f'; g.fillRect(120, 74, 26, 12); g.fillStyle = '#3dff7a'; g.font = '14px monospace'; for (let i = 0; i < 3; i++) g.fillText('L' + (i + 1) + '  ' + ['VÍA LIBRE', 'OCUPADA', 'EN ANDÉN'][i], 12, 112 + i * 16); }
  const st = new THREE.CanvasTexture(sc); st.colorSpace = THREE.SRGBColorSpace; const sm = new THREE.MeshBasicMaterial({ map: st });
  for (const d of deskScr) { const m = new THREE.Mesh(new THREE.PlaneGeometry(1.2, .7), sm); m.position.set(d.x, d.y, d.z - .01); m.rotation.y = 0; m.position.z = d.z - .04 + .1; scene.add(m); }
  // carteles
  const label = (txt, bg, w, h, p, ry) => { const c = document.createElement('canvas'); c.width = 512; c.height = 96; const g = c.getContext('2d'); g.fillStyle = bg; g.fillRect(0, 0, 512, 96); g.fillStyle = '#fff'; g.font = '800 40px Arial,sans-serif'; g.textAlign = 'center'; g.textBaseline = 'middle'; g.fillText(txt, 256, 50, 490); const t = new THREE.CanvasTexture(c); t.colorSpace = THREE.SRGBColorSpace; const m = new THREE.Mesh(new THREE.PlaneGeometry(w, h), new THREE.MeshBasicMaterial({ map: t })); m.position.set(...p); m.rotation.y = ry; scene.add(m); };
  label('TAQUILLA · BILLETES', '#d62828', 3.4, .64, [W / 2 - .2, 3.2, 5], -Math.PI / 2);
  label('CÁMARAS DE ESTACIONES · EN DIRECTO', '#1f3b99', 4.4, .5, [-W / 2 + .25, 4.7, -1.7], Math.PI / 2);
  label('CENTRO DE CONTROL FERROVIARIO', '#15181f', 7, 1.3, [0, .9, D / 2 - .1], Math.PI);
  return {
    scene, kind: 'ctc', bigScreen, W, D, door: { x: 0, z: D / 2 - .8 }, spots: [], solids, seats, mons,
    wall: { cv, tex }, spawn: { x: 0, z: D / 2 - 2 },
    acts: [{ id: 'ticket', x: W / 2 - 4.6, z: 5, name: 'Comprar un billete (taquilla)' }, { id: 'chief', x: 0, z: -1.9, name: 'Hablar con la jefa de circulación' }, { id: 'cams', x: -W / 2 + 4, z: -2, name: 'Ver las cámaras de las estaciones en directo' }, { id: 'wall', x: 0, z: -6.6, name: 'Mirar la pantalla gigante de cerca' }, { id: 'hold', x: -3.5, z: 1.7, name: 'Ordenador: retener 20 s el tren que está en el andén' }, { id: 'go', x: 3.5, z: 1.7, name: 'Ordenador: dar salida al tren del andén' }],
    collide(o, rad) {
      o.x = Math.max(-W / 2 + rad + .3, Math.min(W / 2 - rad - .3, o.x)); o.z = Math.max(-D / 2 + rad + .5, Math.min(D / 2 - rad - .1, o.z));
      for (const q of solids) { if (o.x > q.x0 && o.x < q.x1 && o.z > q.z0 && o.z < q.z1) { const m = [o.x - q.x0, q.x1 - o.x, o.z - q.z0, q.z1 - o.z], i = m.indexOf(Math.min(...m)); if (i === 0) o.x = q.x0; else if (i === 1) o.x = q.x1; else if (i === 2) o.z = q.z0; else o.z = q.z1; } }
    },
    tick() { },
  };
}
