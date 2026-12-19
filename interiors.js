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
  const sec = bank ? addSecurity(scene, solids, W, D / 2 - 3, false) : null;
  const fl = addFlair(scene, bank ? 'bank' : 'house', W, D, WH, solids, !bank);
  return {
    scene, kind, W, D, door, spots, solids, sec,
    spawn: { x: 0, z: D / 2 - 1.6 },
    collide(o, rad) {
      o.x = Math.max(-W / 2 + rad + .1, Math.min(W / 2 - rad - .1, o.x)); o.z = Math.max(-D / 2 + rad + .1, Math.min(D / 2 - rad - .1, o.z));
      for (const q of solids) { if (o.x > q.x0 && o.x < q.x1 && o.z > q.z0 && o.z < q.z1) { const m = [o.x - q.x0, q.x1 - o.x, o.z - q.z0, q.z1 - o.z], i = m.indexOf(Math.min(...m)); if (i === 0) o.x = q.x0; else if (i === 1) o.x = q.x1; else if (i === 2) o.z = q.z0; else o.z = q.z1; } }
    },
    tick(t) { fl(t); for (const s of spots) if (s.g) { s.g.rotation.y = t * 1.5; s.g.position.y = s.y + .25 + Math.sin(t * 3 + s.x) * .05; } },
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

// ---------------- edificios visitables: comisaría, bomberos, ayuntamiento, plaza de toros y museo de arte ----------------
// cuadros originales pintados con canvas (nada copiado: composiciones generadas aquí)
function artCanvas(style, seed) {
  const c = document.createElement('canvas'); c.width = 256; c.height = 192; const g = c.getContext('2d'), r = rng(seed);
  const W = 256, H = 192;
  if (style === 'sunset') { // atardecer en la bahía
    const gr = g.createLinearGradient(0, 0, 0, H * .62); gr.addColorStop(0, '#2b1d5c'); gr.addColorStop(.55, '#e8576b'); gr.addColorStop(1, '#ffc46b'); g.fillStyle = gr; g.fillRect(0, 0, W, H);
    g.fillStyle = '#ffe2a0'; g.beginPath(); g.arc(W * .62, H * .6, 26, Math.PI, 0); g.fill();
    g.fillStyle = '#1d4e7a'; g.fillRect(0, H * .6, W, H * .4); g.fillStyle = 'rgba(255,214,140,.55)'; for (let i = 0; i < 18; i++) g.fillRect(W * .62 - 30 + r() * 60, H * .62 + i * 4, 10 + r() * 30, 2);
    g.fillStyle = '#152238'; g.beginPath(); g.moveTo(0, H * .6); g.lineTo(40, H * .48); g.lineTo(90, H * .6); g.fill();
    g.strokeStyle = '#152238'; g.lineWidth = 3; g.beginPath(); g.moveTo(200, H); g.quadraticCurveTo(205, 120, 190, 70); g.stroke();
    for (let k = 0; k < 6; k++) { g.beginPath(); g.moveTo(190, 70); g.quadraticCurveTo(190 + Math.cos(k) * 30, 60 + Math.sin(k * 2) * 10, 190 + Math.cos(k * 1.1) * 44, 80 + k * 3); g.stroke(); }
  } else if (style === 'geo') { // geometría de colores
    g.fillStyle = '#f4efe4'; g.fillRect(0, 0, W, H); const C = ['#e63946', '#1d3557', '#f1c40f', '#2a9d8f', '#f4a261', '#111'];
    for (let i = 0; i < 14; i++) { g.fillStyle = C[Math.floor(r() * C.length)]; const x = r() * W, y = r() * H, s = 20 + r() * 70; if (r() < .4) { g.beginPath(); g.arc(x, y, s / 2, 0, 7); g.fill(); } else if (r() < .5) g.fillRect(x - s / 2, y - s / 3, s, s * .66); else { g.beginPath(); g.moveTo(x, y - s / 2); g.lineTo(x + s / 2, y + s / 2); g.lineTo(x - s / 2, y + s / 2); g.fill(); } }
    g.strokeStyle = '#111'; g.lineWidth = 4; for (let i = 0; i < 4; i++) { g.beginPath(); g.moveTo(r() * W, 0); g.lineTo(r() * W, H); g.stroke(); }
  } else if (style === 'city') { // ciudad de noche
    g.fillStyle = '#0d1430'; g.fillRect(0, 0, W, H); g.fillStyle = '#f5f0c8'; g.beginPath(); g.arc(40, 36, 14, 0, 7); g.fill();
    for (let x = 0; x < W;) { const w = 18 + r() * 30, h = 50 + r() * 110; g.fillStyle = ['#1f2a50', '#26335e', '#18213f'][Math.floor(r() * 3)]; g.fillRect(x, H - h, w, h); g.fillStyle = '#ffd36b'; for (let yy = H - h + 6; yy < H - 6; yy += 9) for (let xx = x + 3; xx < x + w - 4; xx += 7) if (r() < .45) g.fillRect(xx, yy, 3, 4); x += w + 2; }
  } else if (style === 'sea') { // olas
    g.fillStyle = '#bfe3f0'; g.fillRect(0, 0, W, H);
    for (let k = 0; k < 9; k++) { g.fillStyle = ['#0b4f7c', '#1b73a8', '#3d9bd1', '#e9f6fb'][k % 4]; g.beginPath(); g.moveTo(0, H); for (let x = 0; x <= W; x += 8) g.lineTo(x, 70 + k * 14 + Math.sin(x / 22 + k) * 10); g.lineTo(W, H); g.fill(); }
  } else if (style === 'portrait') { // retrato abstracto
    g.fillStyle = ['#e9c46a', '#a8dadc', '#f4a6a6'][Math.floor(r() * 3)]; g.fillRect(0, 0, W, H);
    g.fillStyle = '#5a3d2b'; g.beginPath(); g.ellipse(W / 2, 82, 40, 50, 0, 0, 7); g.fill(); g.fillStyle = '#d9a37a'; g.beginPath(); g.ellipse(W / 2, 92, 30, 38, 0, 0, 7); g.fill();
    g.fillStyle = '#264653'; g.fillRect(W / 2 - 55, 140, 110, 60); g.fillStyle = '#111'; g.fillRect(W / 2 - 14, 86, 6, 4); g.fillRect(W / 2 + 8, 86, 6, 4); g.fillStyle = '#b5523b'; g.fillRect(W / 2 - 8, 110, 16, 3);
  } else if (style === 'field') { // campos y molino
    g.fillStyle = '#9fd3ff'; g.fillRect(0, 0, W, H); g.fillStyle = '#fff'; for (let i = 0; i < 4; i++) { g.beginPath(); g.ellipse(30 + r() * 200, 20 + r() * 40, 22, 9, 0, 0, 7); g.fill(); }
    for (let k = 0; k < 5; k++) { g.fillStyle = ['#e9c46a', '#8ab17d', '#d4a017', '#6a994e', '#c9a227'][k]; g.beginPath(); g.moveTo(0, 100 + k * 18); g.quadraticCurveTo(W / 2, 80 + k * 22, W, 104 + k * 16); g.lineTo(W, H); g.lineTo(0, H); g.fill(); }
    g.fillStyle = '#f2f2f2'; g.fillRect(180, 60, 16, 46); g.strokeStyle = '#555'; g.lineWidth = 3; g.beginPath(); g.moveTo(170, 50); g.lineTo(206, 76); g.moveTo(206, 50); g.lineTo(170, 76); g.stroke();
  } else { // manchas expresivas
    g.fillStyle = '#f7f3ea'; g.fillRect(0, 0, W, H);
    for (let i = 0; i < 40; i++) { g.strokeStyle = `hsl(${Math.floor(r() * 360)},70%,${35 + r() * 30}%)`; g.lineWidth = 2 + r() * 10; g.beginPath(); const x = r() * W, y = r() * H; g.moveTo(x, y); g.bezierCurveTo(x + r() * 80 - 40, y + r() * 80 - 40, x + r() * 80 - 40, y + r() * 80 - 40, x + r() * 120 - 60, y + r() * 120 - 60); g.stroke(); }
  }
  const t = new THREE.CanvasTexture(c); t.colorSpace = THREE.SRGBColorSpace; return t;
}
function posterCanvas(lines, bg, fg) {
  const c = document.createElement('canvas'); c.width = 192; c.height = 256; const g = c.getContext('2d'); g.fillStyle = bg; g.fillRect(0, 0, 192, 256);
  g.strokeStyle = fg; g.lineWidth = 6; g.strokeRect(8, 8, 176, 240); g.fillStyle = fg; g.textAlign = 'center';
  lines.forEach((l, i) => { g.font = (i === 0 ? '900 26px' : '700 17px') + ' Arial,sans-serif'; g.fillText(l, 96, 50 + i * 34, 170); });
  const t = new THREE.CanvasTexture(c); t.colorSpace = THREE.SRGBColorSpace; return t;
}
const ART = [
  ['sunset', 'Atardecer en la bahía', 'Carmen Robles, 1998', 'Óleo sobre lienzo. El sol se esconde tras el faro de Puerto Este.'],
  ['geo', 'Plaza de colores', 'Iván Serrat, 2004', 'Formas puras: la pintora quería «oír» los colores de la feria.'],
  ['city', 'Noche en Bahía Sol', 'Marta Quiles, 2011', 'Las ventanas encendidas de los rascacielos del centro.'],
  ['sea', 'Mar de levante', 'Joan Ferrer, 1987', 'Las olas del temporal que cerró el puerto tres días.'],
  ['portrait', 'Retrato de la abuela Rosa', 'Lucía Varela, 1976', 'La autora pintó a su abuela, pescadora de Cala Dorada.'],
  ['field', 'Campos de Valle Verde', 'Tomás Gil, 1965', 'Trigo, olivos y el viejo molino antes de la autovía.'],
  ['splash', 'Ritmo', 'Nerea Sol, 2019', 'Pintura de acción: la artista bailaba mientras pintaba.'],
  ['geo', 'Tranvía azul', 'Iván Serrat, 2009', 'Homenaje a la primera línea de tren de la isla.'],
  ['sunset', 'Palmeras al viento', 'Carmen Robles, 2002', 'Acuarela pintada desde la playa de Poniente.'],
  ['city', 'Rascacielos', 'Marta Quiles, 2016', 'Los edificios de cristal vistos desde el río Claro.'],
];

export function createVisit(kind) {
  const R = rng(kind.length * 977 + 13);
  const cfg = {
    police: { W: 26, D: 18, floor: '#8b919c', tile: '#7d838e', wall: '#e3e8ef', bg: '#141820', title: 'COMISARÍA DE POLICÍA LOCAL', tc: '#1f3b99' },
    fire: { W: 32, D: 22, floor: '#6b6f75', tile: '#62666b', wall: '#e9e1d6', bg: '#16130f', title: 'PARQUE DE BOMBEROS', tc: '#c8141e' },
    ayto: { W: 30, D: 22, floor: '#e8e0cf', tile: '#d9cfb9', wall: '#f3ead6', bg: '#1a150e', title: 'AYUNTAMIENTO DE BAHÍA SOL', tc: '#7a5a1e' },
    toros: { W: 28, D: 20, floor: '#c9a27a', tile: '#bb9268', wall: '#f4ead8', bg: '#1a120c', title: 'MUSEO TAURINO · PATIO DE CUADRILLAS', tc: '#8b1e1e' },
    bus: { W: 28, D: 18, floor: '#b9bec4', tile: '#aeb3b9', wall: '#eef1f4', bg: '#13161b', title: 'ESTACIÓN DE AUTOBUSES', tc: '#0b7a4b' },
    gym: { W: 36, D: 24, floor: '#5a5f66', tile: '#535860', wall: '#eef3f6', bg: '#101418', title: 'POLIDEPORTIVO · GIMNASIO Y PISCINA CUBIERTA', tc: '#e85d04' },
    airport: { W: 44, D: 28, floor: '#d9dde2', tile: '#cdd2d8', wall: '#f2f5f8', bg: '#0f1620', title: 'AEROPUERTO INTERNACIONAL DE BAHÍA SOL', tc: '#1d4ed8' },
    tv: { W: 40, D: 26, floor: '#2a2e36', tile: '#30353e', wall: '#1d2230', bg: '#0b0e14', title: 'TV BAHÍA SOL · CENTRO DE PRODUCCIÓN Y RADIO', tc: '#c8102e' },
    castle: { W: 34, D: 26, floor: '#8c8173', tile: '#7d7366', wall: '#b8ad98', bg: '#120e0a', title: 'CASTILLO DEL PICO DEL SOL · SALÓN DEL TRONO', tc: '#7a1f2b' },
    museo: { W: 34, D: 24, floor: '#d8d2c8', tile: '#cfc8bc', wall: '#fbfaf6', bg: '#16161a', title: 'MUSEO DE ARTE DE BAHÍA SOL', tc: '#222' },
  }[kind];
  const { W, D } = cfg, WH = 5.2;
  const scene = new THREE.Scene(); scene.background = new THREE.Color(cfg.bg);
  scene.add(new THREE.HemisphereLight(0xfff6e8, 0x3a342c, 1.25));
  for (const x of [-W / 3, 0, W / 3]) { const l = new THREE.PointLight(0xfff0d8, 20, 26, 1.6); l.position.set(x, 4.4, -1); scene.add(l); }
  const P = [], solids = [], acts = [], npcs = [], extra = [];
  const box = (sz, p, col, solid = true) => { P.push(part(new THREE.BoxGeometry(...sz), col, { p })); if (solid) solids.push({ x0: p[0] - sz[0] / 2 - .2, x1: p[0] + sz[0] / 2 + .2, z0: p[2] - sz[2] / 2 - .2, z1: p[2] + sz[2] / 2 + .2 }); };
  const cyl = (r, h, p, col, solid = true) => { P.push(part(new THREE.CylinderGeometry(r, r, h, 14), col, { p })); if (solid) solids.push({ x0: p[0] - r - .2, x1: p[0] + r + .2, z0: p[2] - r - .2, z1: p[2] + r + .2 }); };
  const plane = (w, h, p, ry, mat) => { const m = new THREE.Mesh(new THREE.PlaneGeometry(w, h), mat); m.position.set(...p); m.rotation.y = ry; scene.add(m); return m; };
  const label = (txt, bg, w, h, p, ry, fg = '#fff') => { const c = document.createElement('canvas'); c.width = 512; c.height = 96; const g = c.getContext('2d'); g.fillStyle = bg; g.fillRect(0, 0, 512, 96); g.fillStyle = fg; g.font = '800 40px Arial,sans-serif'; g.textAlign = 'center'; g.textBaseline = 'middle'; g.fillText(txt, 256, 50, 490); const t = new THREE.CanvasTexture(c); t.colorSpace = THREE.SRGBColorSpace; return plane(w, h, p, ry, new THREE.MeshBasicMaterial({ map: t })); };
  // suelo con baldosas, paredes al fondo y a los lados, zócalo en la puerta
  P.push(part(new THREE.PlaneGeometry(W, D), cfg.floor, { r: [-Math.PI / 2, 0, 0] }));
  for (let x = -W / 2 + 1; x < W / 2; x += 2) for (let z = -D / 2 + 1; z < D / 2; z += 2) if ((x + z) % 4 === 0) P.push(part(new THREE.PlaneGeometry(1.96, 1.96), cfg.tile, { p: [x, .004, z], r: [-Math.PI / 2, 0, 0] }));
  box([W, WH, .3], [0, WH / 2, -D / 2], cfg.wall, false); box([.3, WH, D], [-W / 2, WH / 2, 0], cfg.wall, false); box([.3, WH, D], [W / 2, WH / 2, 0], cfg.wall, false);
  box([W, .25, .35], [0, .12, D / 2], '#9aa1ac', false);
  box([W, .5, .1], [0, .25, -D / 2 + .2], cfg.tc, false); box([.1, .5, D], [-W / 2 + .2, .25, 0], cfg.tc, false); box([.1, .5, D], [W / 2 - .2, .25, 0], cfg.tc, false);
  label(cfg.title, cfg.tc, 8, 1.1, [0, .9, D / 2 - .1], Math.PI);
  const npc = (x, z, a, k, seat = false) => npcs.push({ x, z, a, kind: k, seat });
  const act = (id, x, z, name, o = {}) => acts.push({ id, x, z, name, ...o });
  const desk = (x, z, col = '#6b5a48', pc = true) => { box([2.4, .78, 1.1], [x, .39, z], col); box([2.5, .05, 1.2], [x, .8, z], '#e2ddd3', false); if (pc) { box([.9, .6, .06], [x, 1.15, z - .35], '#111'); box([.1, .3, .1], [x, .95, z - .32], '#333', false); } box([.55, .45, .55], [x, .23, z + 1], '#2e3440', false); box([.55, .65, .08], [x, .8, z + 1.27], '#2e3440', false); };
  const plant = (x, z) => { box([.7, .7, .7], [x, .35, z], '#7a5a3a'); box([.9, 1.2, .9], [x, 1.3, z], '#3f7a3a', false); };
  const picture = (style, seed, x, y, z, ry, w = 2.6, h = 1.95, info = null) => {
    const nx = Math.sin(ry), nz = Math.cos(ry); // la normal del cuadro
    const fr = new THREE.Mesh(new THREE.BoxGeometry(w + .24, h + .24, .08), new THREE.MeshLambertMaterial({ color: '#3a2a1a' })); fr.position.set(x - nx * .03, y, z - nz * .03); fr.rotation.y = ry; scene.add(fr);
    plane(w, h, [x + nx * .02, y, z + nz * .02], ry, new THREE.MeshBasicMaterial({ map: artCanvas(style, seed) }));
    if (info) act('look', x + nx * 2.2, z + nz * 2.2, 'Mirar «' + info[1] + '»', { look: { x, y, z, nx, nz, w }, info });
  };
  if (kind === 'police') {
    // mostrador de atención, mesas de agentes, calabozos y muro de cámaras de tráfico
    box([7, 1.1, .9], [0, .55, 2.6], '#3d4f7a'); box([7.2, .06, 1.1], [0, 1.13, 2.6], '#cfd6e2', false); box([7, .5, .05], [0, 1.4, 2.2], '#9fc7d9', false);
    npc(0, 1.4, -Math.PI / 2, 'pn'); act('pol_desk', 0, 4.1, 'Hablar con el agente de guardia');
    for (const [x, z] of [[-9, -1.5], [-5, -1.5], [-9, -5.5], [-5, -5.5]]) { desk(x, z, '#4a5876'); npc(x, z + 1, -Math.PI / 2, 'pn', true); }
    act('pol_pay', -4.2, 3.4, 'Pagar y borrar tu búsqueda (se entregan tus estrellas)');
    // calabozos al fondo derecha
    for (let k = 0; k < 3; k++) { const x = 3 + k * 3.4; box([.15, WH, 4], [x - 1.7, WH / 2, -D / 2 + 2], '#9aa1ac'); for (let b = 0; b < 9; b++) box([.06, 2.6, .06], [x - 1.4 + b * .34, 1.3, -D / 2 + 4], '#555b66', false); box([3.3, .1, .1], [x, 2.6, -D / 2 + 4], '#555b66', false); box([2, .4, .8], [x, .3, -D / 2 + .8], '#7f6a55', false); }
    solids.push({ x0: 1, x1: W / 2, z0: -D / 2, z1: -D / 2 + 4.2 });
    act('pol_cells', 6.5, -D / 2 + 5.6, 'Mirar los calabozos'); npc(11.5, -3.5, Math.PI, 'pn');
    // muro CCTV en la pared derecha (4 pantallas con cámaras de calles en directo)
    const mons = [];
    for (let i = 0; i < 4; i++) { const r = Math.floor(i / 2), c = i % 2, z = .8 + c * 3.6, y = 3.4 - r * 1.9; box([.08, 1.75, 3.45], [W / 2 - .1, y, z], '#15181f', false); mons.push({ x: W / 2 - .2, y, z, w: 3.3, h: 1.65, ry: -Math.PI / 2 }); }
    label('CCTV · TRÁFICO EN DIRECTO', '#1f3b99', 3.6, .45, [W / 2 - .25, 4.75, 2.6], -Math.PI / 2);
    box([3, .78, 1], [W / 2 - 3, .39, 2.6], '#4a5876'); npc(W / 2 - 4.4, 2.6, 0, 'pn', true);
    act('pol_cams', W / 2 - 3.5, 4.6, 'Ver las cámaras de tráfico (CCTV) a pantalla completa');
    extra.push(['mons', mons]);
    for (const [txt, x] of [['SE BUSCA', -11], ['AVISOS', -7.5]]) { plane(2, 2.6, [x, 2.6, -D / 2 + .17], 0, new THREE.MeshBasicMaterial({ map: posterCanvas([txt, 'Bahía Sol', '· · ·', 'Llama al 092'], '#f2eee2', '#1f3b99') })); }
    plant(-W / 2 + 1, D / 2 - 1.4); plant(W / 2 - 1, D / 2 - 1.4);
  } else if (kind === 'fire') {
    // dos camiones en las cocheras, taquillas con cascos, barra para bajar y zona de mangueras
    const truck = (x) => { box([3, 2.4, 9], [x, 1.6, -3], '#c8141e'); box([2.9, .9, 2.6], [x, 2.9, .2], '#c8141e', false); box([2.6, .7, .1], [x, 2.6, 1.55], '#9fd0e8', false); box([.4, .3, 7], [x - .9, 3.2, -4], '#d9d9d9', false); box([.4, .3, 7], [x + .9, 3.2, -4], '#d9d9d9', false); for (let k = 0; k < 8; k++) box([2.2, .08, .08], [x, 3.2, -7 + k * .9], '#d9d9d9', false); box([3.1, .25, 9.1], [x, .9, -3], '#eeeeee', false); for (const zz of [-6, -1, 1.5]) for (const s of [-1, 1]) cyl(.55, .4, [x + s * 1.45, .55, zz], '#1a1a1a', false); box([3.1, .25, .2], [x, 2.3, 1.5], '#f2c200', false); };
    truck(-8); truck(-2.5);
    act('fire_truck', -5.2, 3.2, 'Ver los camiones de bomberos');
    for (let k = 0; k < 8; k++) { const x = 4 + k * 1.1; box([1, 2.1, .6], [x, 1.05, -D / 2 + .5], '#8a1a1a'); cyl(.25, .22, [x, 2.35, -D / 2 + .5], '#f2c200', false); }
    act('fire_helmet', 8, -D / 2 + 2.4, 'Ponerte un casco y el traje de bombero');
    cyl(.07, WH, [12.5, WH / 2, -2], '#d9d9d9', false); box([1.6, .05, 1.6], [12.5, .03, -2], '#333', false); act('fire_pole', 12.5, -.6, 'Bajar por la barra');
    for (let k = 0; k < 4; k++) cyl(.45, .4, [W / 2 - .6, 1 + k * .9, 4 + k * 0], '#d6c24a', false);
    box([3, .78, 1.6], [7, .39, 4], '#8a6b4a'); for (const s of [-1, 1]) box([3, .45, .45], [7, .23, 4 + s * 1.3], '#5a4636', false);
    npc(6, 5.3, -Math.PI / 2, 'fire', true); npc(8, 2.7, Math.PI / 2, 'fire', true); npc(-5.2, 1.6, -Math.PI / 2, 'fire');
    act('fire_chief', 7, 6.8, 'Hablar con la jefa de bomberos'); npc(7, 8, -Math.PI / 2, 'fire');
    label('PELIGRO · SALIDA DE VEHÍCULOS', '#c8141e', 6, .7, [-5.2, 4.6, -D / 2 + .18], 0);
    plant(W / 2 - 1, D / 2 - 1.4);
  } else if (kind === 'ayto') {
    // alfombra roja hasta el despacho de la alcaldesa, sala de plenos y atención ciudadana
    box([3, .03, D - 4], [0, .02, 1], '#9b1b1b', false);
    box([6, .9, 1.4], [0, .45, -D / 2 + 3], '#5a3a22'); box([6.2, .06, 1.6], [0, .92, -D / 2 + 3], '#3a2614', false);
    box([.8, 1.4, .8], [0, .7, -D / 2 + 1.6], '#2e2018', false); npc(0, -D / 2 + 1.8, Math.PI / 2, false, true);
    for (const [dx, c1, c2] of [[-4.6, '#c60b1e', '#ffc400'], [4.6, '#003399', '#ffcc00'], [3.2, '#ffffff', '#2f6bff']]) { cyl(.05, 3.2, [dx, 1.6, -D / 2 + 1.2], '#d8d8d8', false); box([1.2, .8, .02], [dx + .6, 2.8, -D / 2 + 1.2], c1, false); box([1.2, .27, .03], [dx + .6, 2.8, -D / 2 + 1.2], c2, false); }
    act('ayto_mayor', 0, -D / 2 + 5.2, 'Hablar con la alcaldesa');
    // sala de plenos: escaños en semicírculo a la izquierda
    for (let k = 0; k < 9; k++) { const a = Math.PI * (.15 + k * .085), x = -9 + Math.cos(a) * 4.5, z = -1 + Math.sin(a) * 4.5 - 4; box([1.1, .75, .6], [x, .38, z], '#6b4a2e', false); }
    solids.push({ x0: -14, x1: -4.5, z0: -8, z1: 1.2 });
    act('ayto_pleno', -9, 2.6, 'Asistir al pleno municipal');
    // atención ciudadana a la derecha
    box([6, 1.1, .9], [9, .55, 1], '#c9b48a'); box([6.2, .06, 1.1], [9, 1.13, 1], '#fff', false); npc(9, -.4, Math.PI / 2, false);
    act('ayto_pts', 9, 2.7, 'Atención ciudadana: curso para recuperar puntos del carnet');
    act('ayto_hist', -4.2, 6.6, 'Leer la historia de Bahía Sol (panel)');
    plane(3.4, 2.4, [-W / 2 + .17, 2.6, 6], Math.PI / 2, new THREE.MeshBasicMaterial({ map: posterCanvas(['BAHÍA SOL', 'Fundada por', 'pescadores', 'en 1871'], '#f3ead6', '#7a5a1e') }));
    label('HISTORIA', '#7a5a1e', 2, .4, [-W / 2 + .2, 4.1, 6], Math.PI / 2);
    picture('portrait', 31, -8, 2.9, -D / 2 + .18, 0, 2.2, 2.6, ['portrait', 'Primer alcalde', 'Anónimo, 1890', 'Retrato del primer alcalde, armador de barcos.']);
    picture('sea', 44, 8, 2.9, -D / 2 + .18, 0, 2.6, 1.95, ['sea', 'El puerto antiguo', 'Joan Ferrer, 1960', 'Así era el puerto antes de la gran escollera.']);
    for (const x of [-12, 12]) for (const z of [-8, 7]) cyl(.4, WH, [x, WH / 2, z], '#efe4cc');
    plant(-W / 2 + 1, D / 2 - 1.4); plant(W / 2 - 1, D / 2 - 1.4);
  } else if (kind === 'toros') {
    // museo taurino: carteles de la feria, capotes, traje de luces y taquilla para subir al tendido
    box([4, 1.1, .9], [9, .55, 4], '#8b1e1e'); box([4.2, .06, 1.1], [9, 1.13, 4], '#f2c200', false); npc(9, 2.8, Math.PI / 2, false);
    act('toro_ticket', 9, 5.8, 'Comprar entrada ($5) y subir al tendido a ver el espectáculo');
    const carteles = [['FERIA', 'DE BAHÍA SOL', '1952', 'Seis novillos'], ['CORRIDA', 'DE LA VIRGEN', '1978', 'del Carmen'], ['GRAN', 'FESTIVAL', '1994', 'Plaza de toros'], ['FERIA', 'DE AGOSTO', '2023', 'Bahía Sol']];
    carteles.forEach((l, i) => { const x = -10 + i * 4.2; plane(2, 2.7, [x, 2.6, -D / 2 + .17], 0, new THREE.MeshBasicMaterial({ map: posterCanvas(l, ['#f6d365', '#ffeedd', '#e8f0ff', '#ffe0e0'][i], '#8b1e1e') })); });
    act('toro_cartel', -4, -D / 2 + 2.6, 'Ver los carteles antiguos de la feria');
    // capotes en la pared izquierda
    for (let k = 0; k < 3; k++) { const z = -5 + k * 4; box([.05, 2, 2.4], [-W / 2 + .2, 2.6, z], k === 1 ? '#c8141e' : '#e85a9b', false); box([.06, 2, .5], [-W / 2 + .22, 2.6, z + .95], '#f2c200', false); }
    act('toro_capote', -W / 2 + 2.4, -1, 'Mirar los capotes de brega');
    // traje de luces en una vitrina
    box([1.6, .3, 1.6], [3, .15, -3], '#3a2614'); box([.5, 1, .3], [3, 1.6, -3], '#d4af37', false); box([.45, .9, .3], [3, .75, -3], '#e84a8a', false); cyl(.16, .3, [3, 2.3, -3], '#111', false); for (const s of [-1, 1]) box([.16, .8, .16], [3 + s * .38, 1.6, -3], '#d4af37', false);
    box([1.7, 2.6, .05], [3, 1.4, -2.15], '#cfe6f2', false); act('toro_traje', 3, -.8, 'Ver el traje de luces en su vitrina');
    // capilla pequeña y patio con arena
    box([3, .02, 3], [-8, .02, 5], '#d8b47a', false); box([1, .9, .5], [-8, .45, 3.6], '#efe4cc'); cyl(.05, .6, [-8, 1.2, 3.6], '#d4af37', false);
    act('toro_capilla', -8, 6.8, 'Entrar en la capilla de la plaza');
    npc(-2, 4, Math.PI, false); npc(6, -6, 0, false);
    label('PLAZA DE TOROS DE BAHÍA SOL', '#8b1e1e', 7, .8, [0, 4.4, -D / 2 + .18], 0);
  } else if (kind === 'bus') {
    // vestíbulo: taquillas, pantalla de salidas, bancos, cafetería y puertas a las dársenas
    box([7, 1.1, .9], [-7, .55, -4], '#0b7a4b'); box([7.2, .06, 1.1], [-7, 1.13, -4], '#e8f3ec', false); for (let k = 0; k < 3; k++) { box([.06, 1.2, .9], [-9.3 + k * 2.3, 1.75, -4], '#9fc7d9', false); npc(-9.3 + k * 2.3 + 1.1, -5.3, Math.PI / 2, false); }
    label('TAQUILLAS · BILLETES', '#0b7a4b', 4, .55, [-7, 3.2, -4.5], 0);
    act('bus_ticket', -7, -2.2, 'Comprar un billete de autobús a los pueblos');
    const scr = document.createElement('canvas'); scr.width = 1024; scr.height = 384; extra.push(['bscr', scr]);
    const st = new THREE.CanvasTexture(scr); st.colorSpace = THREE.SRGBColorSpace; const sm = plane(6, 2.2, [4, 4, -D / 2 + .2], 0, new THREE.MeshBasicMaterial({ map: st })); extra.push(['bscrT', st]);
    box([6.3, 2.5, .12], [4, 4, -D / 2 + .12], '#111', false);
    act('bus_board', 4, -D / 2 + 3.4, 'Mirar la pantalla de salidas');
    for (const z of [0, 3]) for (const x of [-3, 3, 9]) { box([3.4, .45, .7], [x, .25, z], '#2f4f45'); box([3.4, .6, .1], [x, .75, z + .35], '#2f4f45', false); }
    npc(-3, 0, -Math.PI / 2, false, true); npc(9.6, 3, -Math.PI / 2, false, true); npc(3.5, 0, -Math.PI / 2, false, true); npc(1, 5.5, 0, false);
    box([.9, 1.9, .7], [W / 2 - .6, .95, -1], '#c8141e'); box([.9, 1.9, .7], [W / 2 - .6, .95, .2], '#2a6fd1');
    box([3.6, 1.1, 1.2], [W / 2 - 3, .55, 5], '#7a5a3a'); box([3.7, .06, 1.3], [W / 2 - 3, 1.13, 5], '#e2ddd3', false); npc(W / 2 - 3, 4, Math.PI / 2, false);
    act('bus_cafe', W / 2 - 3, 6.8, 'Cafetería: tomar un café ($1)');
    for (let k = 0; k < 4; k++) { box([2.2, 2.6, .08], [-10 + k * 6.6, 1.3, -D / 2 + .15], '#9fc7d9', false); label('DÁRSENA ' + (k + 1), '#0b7a4b', 2, .3, [-10 + k * 6.6, 2.75, -D / 2 + .2], 0); }
    plant(-W / 2 + 1, D / 2 - 1.4);
  } else if (kind === 'gym') {
    // izquierda: gimnasio (cintas, bicis, pesas, bancos y espejos); derecha: piscina cubierta tras un cristal
    for (let k = 0; k < 4; k++) { const x = -15 + k * 2.4; box([1, .25, 2.2], [x, .15, -9], '#222'); box([1, 1.3, .12], [x, .9, -10], '#333', false); box([.9, .4, .1], [x, 1.5, -9.95], '#111', false); }
    act('gym_run', -11.4, -6.8, 'Correr en la cinta');
    for (let k = 0; k < 3; k++) { const x = -15 + k * 2.4; box([.5, .9, 1.4], [x, .45, -4], '#e85d04'); cyl(.35, .1, [x, .95, -4.3], '#111', false); }
    act('gym_bike', -12.6, -2, 'Pedalear en la bicicleta estática');
    box([4, 2, .5], [-4.5, 1, -D / 2 + .5], '#2a2d33'); for (let k = 0; k < 6; k++) cyl(.12 + k * .02, .25, [-6 + k * .6, 1.4, -D / 2 + .85], '#111', false);
    for (const x of [-7, -3]) { box([.5, .45, 1.8], [x, .3, -5], '#3a3d44'); box([2.2, .06, .06], [x, 1.2, -5.6], '#aaa', false); cyl(.3, .08, [x - 1.1, 1.2, -5.6], '#111', false); cyl(.3, .08, [x + 1.1, 1.2, -5.6], '#111', false); }
    act('gym_weights', -5, -2.8, 'Levantar pesas en el banco');
    plane(10, 2.4, [-11, 1.6, -D / 2 + .17], 0, new THREE.MeshLambertMaterial({ color: '#cfe3ee' }));
    npc(-15, -9, Math.PI / 2, false); npc(-7, -5.2, 0, false); npc(-12.6, -4, -Math.PI / 2, false, true);
    box([.15, 3, D - 6], [1, 1.5, -2], '#bfe2f2', true); // cristal
    // piscina cubierta 25 m (escala) con calles
    const PX0 = 3.5, PX1 = W / 2 - 1.2, PZ0 = -D / 2 + 1.5, PZ1 = 5;
    box([PX1 - PX0 + 1.2, .3, PZ1 - PZ0 + 1.2], [(PX0 + PX1) / 2, .15, (PZ0 + PZ1) / 2], '#e9eef2', false);
    const water = new THREE.Mesh(new THREE.PlaneGeometry(PX1 - PX0, PZ1 - PZ0), new THREE.MeshLambertMaterial({ color: '#2fa6d9', transparent: true, opacity: .88 })); water.rotation.x = -Math.PI / 2; water.position.set((PX0 + PX1) / 2, .32, (PZ0 + PZ1) / 2); scene.add(water); extra.push(['water', water]);
    for (let k = 1; k < 6; k++) box([PX1 - PX0, .05, .06], [(PX0 + PX1) / 2, .34, PZ0 + k * (PZ1 - PZ0) / 6], k % 2 ? '#e63946' : '#f2c200', false);
    solids.push({ x0: PX0 - .3, x1: PX1 + .3, z0: PZ0 - .3, z1: PZ1 + .3 });
    box([.8, .1, 2.2], [PX0 - .9, .9, -2], '#2a6fd1', false); for (const s of [-1, 1]) box([.06, 1, .06], [PX0 - .4, .5, -2 + s * .3], '#ccc', false);
    act('gym_swim', (PX0 + PX1) / 2, PZ1 + 1.6, 'Nadar unos largos en la piscina cubierta');
    for (const x of [6, 10, 14]) { box([1.6, .3, .7], [x, .2, 8], '#fff'); }
    npc(9, 8.2, -Math.PI / 2, false); npc(PX1 - 1, PZ1 + 1, Math.PI, false);
    label('PISCINA CUBIERTA', '#2a6fd1', 4, .5, [(PX0 + PX1) / 2, 4.4, -D / 2 + .18], 0); label('GIMNASIO', '#e85d04', 3, .5, [-9, 4.4, -D / 2 + .18], 0);
    box([4, 1.1, .9], [-W / 2 + 4, .55, 7], '#e85d04'); npc(-W / 2 + 4, 6, Math.PI / 2, false); act('gym_desk', -W / 2 + 4, 8.6, 'Recepción: abono del polideportivo');
  } else if (kind === 'airport') {
    // zona pública: mostradores de facturación con cintas; control de seguridad en medio; zona de embarque con puertas
    for (let k = 0; k < 5; k++) { const x = -16 + k * 4.2; box([3, 1.05, .9], [x, .52, 6.5], '#1d4ed8'); box([3.1, .06, 1], [x, 1.08, 6.5], '#e8eef8', false); box([1.2, .35, 1.6], [x + 1, .2, 5.4], '#2a2d33', false); label('FACTURACIÓN ' + (k + 1), '#1d4ed8', 2.2, .32, [x, 2.4, 6.1], 0); npc(x - .4, 5.6, Math.PI / 2, false); }
    act('air_checkin', -7.6, 8.3, 'Facturación: elegir vuelo y billete (básico, económico o VIP)');
    const scr = document.createElement('canvas'); scr.width = 1024; scr.height = 384; extra.push(['bscr', scr]);
    const st = new THREE.CanvasTexture(scr); st.colorSpace = THREE.SRGBColorSpace; plane(7, 2.6, [11, 3.3, 7.6], Math.PI, new THREE.MeshBasicMaterial({ map: st })); extra.push(['bscrT', st]);
    box([7.3, 2.9, .2], [11, 3.3, 7.75], '#111', false); cyl(.15, 2, [11, 1, 7.75], '#555');
    act('air_board_look', 11, 5.6, 'Mirar el panel de salidas');
    npc(-12, 9, -Math.PI / 2, false); npc(4, 9.5, Math.PI, false); npc(14, 10, -Math.PI / 2, false);
    // zona de embarque
    for (let g = 0; g < 4; g++) { const x = -15 + g * 10; box([4.4, 2.8, .1], [x, 1.4, -D / 2 + .15], '#8fc3e6', false); label('PUERTA ' + String.fromCharCode(65 + g) + (g + 1), '#1d4ed8', 2.4, .45, [x, 3.3, -D / 2 + .2], 0);
      box([2.4, 1.05, .8], [x + 3.2, .52, -D / 2 + 2], '#2a2d33'); npc(x + 3.2, -D / 2 + 1.3, Math.PI / 2, false);
      for (const z of [-6, -3.5]) { box([5, .45, .7], [x, .25, z], '#3b4a63'); box([5, .6, .1], [x, .75, z + .35], '#3b4a63', false); } }
    npc(-15, -6, -Math.PI / 2, false, true); npc(-4, -3.5, -Math.PI / 2, false, true); npc(6, -6, -Math.PI / 2, false, true); npc(16, -3.5, -Math.PI / 2, false, true); npc(-10, -9, 0, false);
    act('air_gate', -15 + 3.2, -D / 2 + 3.6, 'Puertas de embarque: enseña tu tarjeta y sube al avión');
    // tienda libre de impuestos y cafetería
    box([6, 1.2, 3], [W / 2 - 4, .6, -2], '#c9a24b'); label('TIENDA LIBRE DE IMPUESTOS', '#c9a24b', 4.5, .5, [W / 2 - .2, 3, -2], -Math.PI / 2); act('air_shop', W / 2 - 4, .4, 'Mirar la tienda libre de impuestos');
    box([5, 1.1, 1.2], [-W / 2 + 4, .55, -3], '#7a5a3a'); npc(-W / 2 + 4, -4.2, Math.PI / 2, false); act('air_cafe', -W / 2 + 4, -1.2, 'Cafetería: tomar algo antes de volar ($2)');
    // recogida de equipajes: cinta con maletas
    box([1.8, .6, 4.6], [-19.6, .3, 5.2], '#3a3f47'); box([1.5, .05, 4.4], [-19.6, .62, 5.2], '#1b1d21', false);
    for (const [z, c] of [[3.4, '#d0021b'], [4.6, '#1d4ed8'], [5.8, '#2a9d55'], [6.9, '#f2c200']]) box([.7, .45, .3], [-19.6, .87, z], c, false);
    label('RECOGIDA DE EQUIPAJES · CINTA 1', '#1d4ed8', 3.4, .45, [-W / 2 + .2, 2.6, 5.2], Math.PI / 2);
    act('air_bag', -17.4, 5.2, 'Cinta de equipajes: recoger tu maleta');
    // ventanal con vistas a la pista
    plane(W - 1, 2.4, [0, 3.9, -D / 2 + .16], 0, new THREE.MeshBasicMaterial({ color: '#9cc9ec' }));
  } else if (kind === 'tv') {
    // plató de informativos (izquierda), sala de control (derecha) y estudio de radio (fondo)
    const scr = [];
    // plató: mesa curva, fondo de pantallas, focos y cámaras
    box([7, 1.0, 1.6], [-11, .5, -4], '#c8102e'); box([7.2, .08, 1.8], [-11, 1.04, -4], '#e9eef5', false);
    npc(-11, -5.2, Math.PI / 2, false, true); npc(-9, -5.2, Math.PI / 2, false, true);
    scr.push({ w: 9, h: 3.4, p: [-11, 2.9, -D / 2 + .25], ry: 0 });
    for (const x of [-16, -6]) { box([.2, 3.8, 3], [x, 1.9, -D / 2 + 1.6], '#1b2b4a', false); }
    label('TELEDIARIO', '#c8102e', 4, .7, [-11, 4.95, -D / 2 + .3], 0);
    for (const [x, z] of [[-14, 2], [-11, 3], [-8, 2]]) { cyl(.08, 1.4, [x, .7, z], '#333'); box([.6, .5, 1], [x, 1.6, z], '#222', false); box([.5, .35, .1], [x, 1.6, z + .55], '#111', false); }
    act('tv_desk', -11, -2.6, 'Plató: sentarte a presentar el telediario en directo');
    act('tv_cam', -11, 3.8, 'Cámara 2: mirar el plató por la cámara');
    // sala de control: mesa de realización con monitores
    box([12, 1, 1.6], [9, .5, -1], '#2b2f3a'); box([12.2, .06, 1.8], [9, 1.03, -1], '#444a56', false);
    for (let k = 0; k < 4; k++) scr.push({ w: 2.6, h: 1.5, p: [4.5 + k * 3, 2.1, -1.95], ry: 0 });
    scr.push({ w: 5.5, h: 2.6, p: [9, 4.0, -1.95], ry: 0 });
    box([12.4, 4.6, .2], [9, 2.4, -2.15], '#151922', false);
    npc(6, .3, -Math.PI / 2, false, true); npc(12, .3, -Math.PI / 2, false, true);
    label('REALIZACIÓN · EN EL AIRE', '#c8102e', 5, .6, [9, 5.65, -2.0], 0);
    act('tv_air', 9, 1.2, 'Mesa de realización: elegir qué se emite ahora');
    act('tv_sched', 15.5, 4, 'Programación: ver y cambiar la parrilla de TV Bahía Sol');
    box([.2, 3, 5], [W / 2 - .3, 1.8, 4], '#0f1520', false); scr.push({ w: 4.6, h: 2.6, p: [W / 2 - .45, 2, 4], ry: -Math.PI / 2 });
    // estudio de radio con cristal
    box([.15, 2.6, 7], [0, 1.3, -9.4], '#8fc3e6', false); box([5, .9, 1.4], [5.5, .45, -10.5], '#3b2f4a'); cyl(.05, .5, [5.5, 1.15, -10.5], '#222', false);
    npc(5.5, -11.7, Math.PI / 2, false, true); label('BAHÍA SOL RADIO · ON AIR', '#7b2cbf', 5, .6, [5.5, 3.4, -D / 2 + .3], 0);
    act('tv_radio', 5.5, -8.7, 'Estudio de radio: entrar en antena con Bahía Sol Radio');
    // vestíbulo
    box([4, 1.1, 1], [-2, .55, 8.5], '#c8102e'); npc(-2, 7.4, Math.PI / 2, false); act('tv_info', -2, 10, 'Recepción: visita guiada de TV Bahía Sol');
    npc(-14, 6, 0, false); npc(14, 8, Math.PI, false);
    extra.push(['tvScr', scr]);
  } else if (kind === 'castle') {
    // salón del trono: alfombra roja, estrado con el trono, columnas, estandartes, mesa de banquete y armaduras
    P.push(part(new THREE.PlaneGeometry(3.2, 19), '#9b1b2a', { p: [0, .012, -.5], r: [-Math.PI / 2, 0, 0] }));
    for (const x of [-1.7, 1.7]) P.push(part(new THREE.PlaneGeometry(.22, 19), '#d4af37', { p: [x, .014, -.5], r: [-Math.PI / 2, 0, 0] }));
    box([10, .3, 5.4], [0, .15, -D / 2 + 2.7], '#a3977f'); box([7.4, .3, 4.2], [0, .45, -D / 2 + 2.2], '#b3a78f');
    // trono
    const tz = -D / 2 + 3.2; box([1.5, .55, 1.3], [0, .875, tz], '#d4af37'); box([1.32, .1, 1.12], [0, 1.2, tz], '#9b1b2a', false);
    box([1.7, 3, .3], [0, 2.1, tz - .7], '#d4af37', false); box([1.2, 2.2, .06], [0, 2.1, tz - .53], '#9b1b2a', false);
    for (const s of [-1, 1]) { box([.22, .55, 1.2], [s * .8, 1.38, tz], '#d4af37', false); P.push(part(new THREE.SphereGeometry(.16, 10, 8), '#f2d24a', { p: [s * .7, 3.75, tz - .7] })); }
    P.push(part(new THREE.SphereGeometry(.24, 12, 8), '#f2d24a', { p: [0, 3.85, tz - .7] }));
    npc(2.4, tz + .3, Math.PI / 2, 'king'); npc(-4.4, tz + 1.4, Math.PI / 2, 'guard'); npc(4.4, tz + 1.4, Math.PI / 2, 'guard');
    npc(-2.6, D / 2 - 2.6, -Math.PI / 2, 'guard'); npc(2.6, D / 2 - 2.6, -Math.PI / 2, 'guard');
    act('cas_throne', 0, tz + 2.2, 'Sentarte en el trono del rey', { seat: { x: 0, y: .32, z: tz + .05 } });
    act('cas_king', 2.4, tz + 2.3, 'Hablar con el rey del Pico del Sol');
    // columnas y estandartes
    for (const z of [-6, -1, 4]) for (const x of [-5, 5]) { cyl(.55, WH, [x, WH / 2, z], '#cfc4ad'); box([1.4, .4, 1.4], [x, .2, z], '#a3977f', false); box([1.3, .3, 1.3], [x, WH - .15, z], '#a3977f', false); }
    for (const x of [-9, -4.5, 4.5, 9]) { box([1.6, 3.4, .06], [x, 3.1, -D / 2 + .2], '#8b1e1e', false); P.push(part(new THREE.CylinderGeometry(.45, .45, .07, 16), '#f2c200', { p: [x, 3.3, -D / 2 + .26], r: [Math.PI / 2, 0, 0] })); box([1.6, .2, .08], [x, 1.45, -D / 2 + .22], '#f2c200', false); }
    for (const z of [-7, 1, 8]) for (const s of [-1, 1]) { box([.12, .6, .12], [s * (W / 2 - .25), 2.8, z], '#3a2a1a', false); P.push(part(new THREE.SphereGeometry(.18, 8, 6), '#ffb347', { p: [s * (W / 2 - .35), 3.2, z] })); }
    P.push(part(new THREE.TorusGeometry(1.6, .07, 6, 24), '#3a2a1a', { p: [0, 4.6, -1], r: [Math.PI / 2, 0, 0] }));
    for (let k = 0; k < 8; k++) { const a = k / 8 * Math.PI * 2; P.push(part(new THREE.SphereGeometry(.12, 6, 5), '#ffd27a', { p: [Math.cos(a) * 1.6, 4.75, -1 + Math.sin(a) * 1.6] })); }
    // chimenea y mesa de banquete (izquierda)
    box([.8, 3, 4], [-W / 2 + .5, 1.5, -6], '#7d7366'); box([.3, 1.2, 2.4], [-W / 2 + .95, .6, -6], '#1d1410', false); box([.3, .5, 1.6], [-W / 2 + 1.05, .3, -6], '#ff7a1f', false);
    box([2.2, .8, 10], [-11, .4, 3], '#6b4a2e'); box([2.4, .08, 10.2], [-11, .82, 3], '#7a5434', false);
    for (const s of [-1, 1]) box([.5, .45, 9.4], [-11 + s * 1.6, .23, 3], '#5a3a20');
    for (let k = 0; k < 6; k++) { const z = -1 + k * 1.6; for (const s of [-1, 1]) P.push(part(new THREE.CylinderGeometry(.22, .2, .04, 12), '#e9e4d8', { p: [-11 + s * .6, .88, z] })); }
    P.push(part(new THREE.SphereGeometry(.35, 10, 8), '#b5651d', { p: [-11, 1.05, 3] }));
    for (const z of [-.5, 6.5]) P.push(part(new THREE.CylinderGeometry(.06, .06, .5, 8), '#f2c200', { p: [-11, 1.1, z] }));
    act('cas_table', -8.6, 3, 'Banquete: sentarte a comer en la mesa del rey');
    npc(-12.6, 1, 0, false, true); npc(-12.6, 5, 0, false, true); npc(-9.4, 3, Math.PI, false, true);
    // armaduras (derecha)
    for (const z of [-6, -2.5, 1]) { box([.8, .25, .8], [12.5, .12, z], '#5a5a5a'); box([.7, 1.3, .45], [12.5, 1.3, z], '#a9b0b8', false); box([.22, .9, .22], [12.3, .55, z], '#8a9098', false); box([.22, .9, .22], [12.7, .55, z], '#8a9098', false); P.push(part(new THREE.SphereGeometry(.26, 10, 8), '#a9b0b8', { p: [12.5, 2.2, z] })); box([.06, 2.6, .06], [12.0, 1.3, z + .35], '#6b4a2e', false); }
    act('cas_armor', 10.2, -2.5, 'Mirar las armaduras de los caballeros');
    act('cas_hist', 6, D / 2 - 2, 'Leer la historia del castillo');
    act('cas_tower', -6, D / 2 - 2, 'Subir a lo alto de la torre del homenaje');
    label('SALÓN DEL TRONO', '#7a1f2b', 4.4, .6, [0, 4.6, -D / 2 + .2], 0);
  } else if (kind === 'museo') {
    // salas con tabiques, cuadros con cartela, esculturas sobre peanas y bancos
    box([.3, 4, 8], [-6, 2, -4], cfg.wall); box([.3, 4, 8], [6, 2, -4], cfg.wall);
    let a = 0; const put = (x, y, z, ry, w, h) => { const s = ART[a % ART.length]; picture(s[0], 100 + a * 7, x, y, z, ry, w, h, s); a++; };
    put(-11, 2.6, -D / 2 + .18, 0, 3.4, 2.4); put(0, 2.6, -D / 2 + .18, 0, 3.6, 2.6); put(11, 2.6, -D / 2 + .18, 0, 3.4, 2.4);
    put(-W / 2 + .18, 2.6, -5, Math.PI / 2, 2.8, 2.1); put(-W / 2 + .18, 2.6, 3, Math.PI / 2, 2.8, 2.1);
    put(W / 2 - .18, 2.6, -5, -Math.PI / 2, 2.8, 2.1); put(W / 2 - .18, 2.6, 3, -Math.PI / 2, 2.8, 2.1);
    put(-5.83, 2.4, -4, Math.PI / 2, 2.6, 1.9); put(5.83, 2.4, -4, -Math.PI / 2, 2.6, 1.9); put(-6.17, 2.4, -4, -Math.PI / 2, 2.4, 1.8);
    // esculturas originales
    const sculpt = (geo, col, x, z, info) => { box([1.2, 1, 1.2], [x, .5, z], '#f2f0ea'); const m = new THREE.Mesh(geo, new THREE.MeshStandardMaterial({ color: col, metalness: .6, roughness: .3 })); m.position.set(x, 1.9, z); scene.add(m); extra.push(['spin', m]); act('look', x, z + 2, 'Mirar la escultura «' + info[1] + '»', { look: { x, y: 1.9, z, nx: 0, nz: 1, w: 2 }, info }); };
    sculpt(new THREE.TorusKnotGeometry(.5, .16, 80, 12), '#c9a24b', -11, 4, ['', 'Nudo marinero', 'Pablo Mena, 2001', 'Bronce pulido: la cuerda de los pescadores de la bahía.']);
    sculpt(new THREE.IcosahedronGeometry(.75, 0), '#5aa3c9', 11, 4, ['', 'Gota de mar', 'Inés Torres, 2015', 'Acero azul. Cada cara refleja una parte de la sala.']);
    sculpt(new THREE.TorusGeometry(.6, .2, 12, 30), '#d65a3a', 0, 2, ['', 'Sol naciente', 'Pablo Mena, 1995', 'El anillo de cobre que da nombre a la ciudad.']);
    for (const x of [-6, 6]) box([3, .45, .8], [x, .25, 6.5], '#3a3a3a');
    box([4, 1.1, .9], [11, .55, 8.5], '#222'); npc(11, 7.3, Math.PI / 2, false); act('museo_desk', 11, 10, 'Recepción: folleto del museo (entrada gratuita)');
    npc(-3, 5, Math.PI, false); npc(4, -1, 0, false); npc(-10, -2, Math.PI / 2, false); npc(9, 0, -Math.PI / 2, false);
    label('SALA 1 · PINTURA DE LA ISLA', '#222', 4.4, .5, [0, 4.6, -D / 2 + .18], 0);
  }
  const sec = (kind === 'police' || kind === 'ayto') ? addSecurity(scene, solids, W, D / 2 - 3.4) : kind === 'airport' ? addSecurity(scene, solids, W, 1.5) : null;
  scene.add(new THREE.Mesh(mergeG(P), new THREE.MeshLambertMaterial({ vertexColors: true })));
  const fl = addFlair(scene, kind, W, D, WH, solids, false);
  const it = {
    scene, kind, W, D, door: { x: 0, z: D / 2 - .8 }, spots: [], solids, acts, npcs, spawn: { x: 0, z: sec && kind !== 'airport' ? D / 2 - 1.3 : D / 2 - 2 }, visit: true, title: cfg.title, sec,
    collide(o, rad) {
      o.x = Math.max(-W / 2 + rad + .3, Math.min(W / 2 - rad - .3, o.x)); o.z = Math.max(-D / 2 + rad + .5, Math.min(D / 2 - rad - .1, o.z));
      for (const q of solids) { if (o.x > q.x0 && o.x < q.x1 && o.z > q.z0 && o.z < q.z1) { const m = [o.x - q.x0, q.x1 - o.x, o.z - q.z0, q.z1 - o.z], i = m.indexOf(Math.min(...m)); if (i === 0) o.x = q.x0; else if (i === 1) o.x = q.x1; else if (i === 2) o.z = q.z0; else o.z = q.z1; } }
    },
    tick(t) { fl(t); for (const [k, m] of extra) { if (k === 'spin') m.rotation.y = t * .4; if (k === 'water') m.material.opacity = .84 + Math.sin(t * 2) * .04; } },
  };
  for (const [k, v] of extra) { if (k === 'mons') it.mons = v; if (k === 'bscr') it.bscr = v; if (k === 'bscrT') it.bscrT = v; if (k === 'tvScr') it.tvScr = v; }
  return it;
}

// control de seguridad en la entrada: arco detector de metales, vallas a los lados, cinta de rayos X y bandeja
export function addSecurity(scene, solids, W, z, belt = true) {
  const P = [], box = (sz, p, col, solid = true) => { P.push(part(new THREE.BoxGeometry(...sz), col, { p })); if (solid) solids.push({ x0: p[0] - sz[0] / 2 - .15, x1: p[0] + sz[0] / 2 + .15, z0: p[2] - sz[2] / 2 - .15, z1: p[2] + sz[2] / 2 + .15 }); };
  // vallas: sólo se puede pasar por el arco
  box([W / 2 - 1.1, 1, .12], [-(W / 2 + 1.1) / 2, .5, z], '#9aa1ac'); box([W / 2 - 1.1, 1, .12], [(W / 2 + 1.1) / 2, .5, z], '#9aa1ac');
  for (let x = -W / 2 + 1; x < W / 2; x += 2) if (Math.abs(x) > 1.4) box([.08, 1.05, .08], [x, .52, z], '#5a6068', false);
  // arco
  box([.22, 2.3, .5], [-.95, 1.15, z], '#d8dce3', false); box([.22, 2.3, .5], [.95, 1.15, z], '#d8dce3', false); box([2.12, .3, .5], [0, 2.35, z], '#d8dce3', false);
  box([.24, .6, .52], [-.95, 1.6, z], '#2a2d33', false);
  if (belt) { box([.9, .8, 3], [-2.4, .4, z], '#3a3d44'); box([.95, .05, 3], [-2.4, .82, z], '#15171a', false); box([1, .9, 1], [-2.4, 1.1, z], '#c9ccd1', false); box([.7, .5, .02], [-2.4, 1.1, z + .51], '#111', false); }
  box([.8, .75, .6], [-2.4, .38, z + 2.1], '#7a7f87'); box([.6, .06, .4], [-2.4, .78, z + 2.1], '#2a6fd1', false); // mesa con bandeja
  box([.8, .75, .6], [2.4, .38, z - 1.2], '#7a7f87');
  scene.add(new THREE.Mesh(mergeG(P), new THREE.MeshLambertMaterial({ vertexColors: true })));
  const light = new THREE.Mesh(new THREE.BoxGeometry(.3, .12, .3), new THREE.MeshBasicMaterial({ color: '#30d158' })); light.position.set(0, 2.58, z); scene.add(light);
  return { z, light, tray: { x: -2.4, z: z + 2.9 }, guard: { x: 2.0, z: z - .5, a: Math.PI / 2 } };
}

// toques creativos en todos los interiores: tiras LED en el techo, lámparas colgantes, videowall animado,
// jardín vertical, hologramas flotantes y, en las casas, un acuario con peces. Nada ocupa el paso.
const THEME = {
  house: ['#ff7ad9', '#7ad7ff', 'TU CASA · HOGAR DULCE HOGAR'], bank: ['#ffd23f', '#4fd1c5', 'BANCO DEL SOL · TU DINERO A SALVO'],
  police: ['#2f6bff', '#ff2d3d', 'POLICÍA LOCAL · 24 H A TU SERVICIO'], fire: ['#ff5a1f', '#ffd23f', 'BOMBEROS · SIEMPRE LISTOS'],
  ayto: ['#ffcf5a', '#5ad1ff', 'AYUNTAMIENTO · TU CIUDAD, TU VOZ'], toros: ['#ff4d4d', '#ffd23f', 'MUSEO TAURINO · ARTE Y TRADICIÓN'],
  bus: ['#2fd88a', '#ffd23f', 'ESTACIÓN DE AUTOBUSES · TODAS LAS ISLAS'], gym: ['#ff8a1f', '#38e0ff', 'POLIDEPORTIVO · ¡A TOPE!'],
  airport: ['#3d8bff', '#9b6bff', 'AEROPUERTO · BUEN VIAJE'], tv: ['#ff2d55', '#2dd4ff', 'TV BAHÍA SOL · EN DIRECTO'],
  castle: ['#ffb347', '#ff5a1f', 'CASTILLO DEL PICO DEL SOL'], museo: ['#c084fc', '#38e0ff', 'MUSEO DE ARTE · SALA DIGITAL'],
};
export function addFlair(scene, kind, W, D, WH, solids, house) {
  const th = THEME[kind] || THEME.house, c1 = new THREE.Color(th[0]), c2 = new THREE.Color(th[1]), anim = [];
  const ledM = new THREE.MeshBasicMaterial({ color: c1 }), led2 = new THREE.MeshBasicMaterial({ color: c2 });
  // tiras LED alrededor del techo
  const y = WH - .12;
  for (const [sx, sz, px, pz] of [[W - .4, .08, 0, -D / 2 + .12], [.08, D - .4, -W / 2 + .12, 0], [.08, D - .4, W / 2 - .12, 0]]) {
    const m = new THREE.Mesh(new THREE.BoxGeometry(sx, .07, sz), ledM); m.position.set(px, y, pz); scene.add(m);
    const m2 = new THREE.Mesh(new THREE.BoxGeometry(sx, .04, sz), led2); m2.position.set(px, y - .3, pz); scene.add(m2);
  }
  anim.push(t => { const k = .55 + .45 * Math.sin(t * 1.6); ledM.color.copy(c1).multiplyScalar(.5 + k * .6); led2.color.copy(c2).multiplyScalar(1.1 - k * .5); });
  // zócalo de neón a ras de suelo (se ve desde la cámara cenital) y proyección interactiva en el suelo
  for (const [sx, sz, px, pz] of [[W - .3, .06, 0, -D / 2 + .1], [.06, D - .3, -W / 2 + .1, 0], [.06, D - .3, W / 2 - .1, 0], [W / 2 - 1.2, .06, -W / 4 - .6, D / 2 - .1], [W / 2 - 1.2, .06, W / 4 + .6, D / 2 - .1]]) {
    const m = new THREE.Mesh(new THREE.BoxGeometry(sx, .05, sz), led2); m.position.set(px, .03, pz); scene.add(m);
  }
  {
    const fc = document.createElement('canvas'); fc.width = fc.height = 256; const ft = new THREE.CanvasTexture(fc); ft.colorSpace = THREE.SRGBColorSpace;
    const R = house ? 1.1 : Math.min(3.2, W / 9), fm = new THREE.MeshBasicMaterial({ map: ft, transparent: true, opacity: .85, depthWrite: false, blending: THREE.AdditiveBlending });
    const fp = new THREE.Mesh(new THREE.CircleGeometry(R, 48), fm); fp.rotation.x = -Math.PI / 2; fp.position.set(house ? 2.6 : -W / 4, .025, house ? .6 : D / 6); scene.add(fp);
    let lf = -1;
    anim.push(t => { if (t - lf < .08) return; lf = t; const g = fc.getContext('2d'); g.clearRect(0, 0, 256, 256);
      for (let k = 0; k < 6; k++) { const rr = ((t * 40 + k * 22) % 128); g.strokeStyle = k % 2 ? th[0] : th[1]; g.globalAlpha = 1 - rr / 128; g.lineWidth = 6; g.beginPath(); g.arc(128, 128, rr, 0, 7); g.stroke(); }
      g.globalAlpha = 1; for (let k = 0; k < 8; k++) { const a = t * .8 + k * Math.PI / 4; g.fillStyle = k % 2 ? th[0] : th[1]; g.beginPath(); g.arc(128 + Math.cos(a) * 84, 128 + Math.sin(a) * 84, 9, 0, 7); g.fill(); }
      g.fillStyle = th[0]; g.beginPath(); g.arc(128, 128, 20 + Math.sin(t * 3) * 5, 0, 7); g.fill(); ft.needsUpdate = true; });
  }
  // videowall animado en la pared lateral izquierda (alto, por encima de los muebles)
  const cv = document.createElement('canvas'); cv.width = 512; cv.height = 224; const tex = new THREE.CanvasTexture(cv); tex.colorSpace = THREE.SRGBColorSpace;
  const vw = house ? 2.6 : 4.4, vh = vw * 224 / 512, vy = house ? 2.05 : WH - .55 - vh / 2, vx = W / 2 - 1.2 - vw / 2;
  const scr = new THREE.Mesh(new THREE.PlaneGeometry(vw, vh), new THREE.MeshBasicMaterial({ map: tex })); if (house) { scr.position.set(-W / 2 + .07, vy, 2.0); scr.rotation.y = Math.PI / 2; } else scr.position.set(vx, vy, -D / 2 + .1); scene.add(scr);
  const fr = new THREE.Mesh(house ? new THREE.BoxGeometry(.06, vh + .16, vw + .16) : new THREE.BoxGeometry(vw + .16, vh + .16, .06), new THREE.MeshLambertMaterial({ color: '#111' })); fr.position.set(house ? -W / 2 + .03 : vx, vy, house ? 2.0 : -D / 2 + .05); scene.add(fr);
  let lastT = -1;
  const draw = t => {
    const g = cv.getContext('2d'), w = 512, h = 224, gr = g.createLinearGradient(0, 0, w, h); gr.addColorStop(0, '#0a0718'); gr.addColorStop(1, '#1a0b2e'); g.fillStyle = gr; g.fillRect(0, 0, w, h);
    for (let k = 0; k < 5; k++) { g.strokeStyle = k % 2 ? th[1] : th[0]; g.globalAlpha = .55; g.lineWidth = 3; g.beginPath(); for (let x = 0; x <= w; x += 8) { const yy = 112 + Math.sin(x * .02 + t * (1 + k * .3) + k) * (24 + k * 9); x ? g.lineTo(x, yy) : g.moveTo(x, yy); } g.stroke(); }
    g.globalAlpha = 1; for (let k = 0; k < 18; k++) { const px = (k * 97 + t * 40 * (1 + k % 3)) % w, py = (k * 53) % h; g.fillStyle = k % 2 ? th[0] : th[1]; g.beginPath(); g.arc(px, py, 2 + k % 3, 0, 7); g.fill(); }
    g.fillStyle = 'rgba(0,0,0,.55)'; g.fillRect(0, h - 46, w, 46); g.fillStyle = '#fff'; g.font = '800 24px Arial,sans-serif'; g.textAlign = 'center'; g.fillText(th[2], w / 2, h - 16, w - 20);
    const hh = new Date(); g.font = '800 20px Arial,sans-serif'; g.textAlign = 'right'; g.fillText(String(hh.getHours()).padStart(2, '0') + ':' + String(hh.getMinutes()).padStart(2, '0'), w - 14, 30); tex.needsUpdate = true;
  };
  anim.push(t => { if (t - lastT > .1) { lastT = t; draw(t); } });
  // jardín vertical en la pared del fondo (franja alta)
  const gw = house ? Math.min(W * .5, 6) : Math.min(W * .28, 8), gh = house ? .7 : 1.2, gy = house ? 2.5 : WH - 1.0, gx = house ? 0 : -W / 2 + 1 + gw / 2, leaves = [];
  { const P2 = []; const back = new THREE.BoxGeometry(gw, gh, .08); back.translate(gx, gy, -D / 2 + .06); P2.push(colorize(back, '#3b2a1c'));
    for (let i = 0; i < gw * gh * 9; i++) { const s = .14 + ((i * 37) % 10) / 60, g2 = new THREE.IcosahedronGeometry(s, 0); g2.translate(gx - gw / 2 + ((i * 0.618) % 1) * gw, gy - gh / 2 + ((i * 0.381) % 1) * gh, -D / 2 + .14); P2.push(colorize(g2, ['#2f8f3a', '#3fae4a', '#1f6b2a', '#6cc04a', '#ff6fa8'][i % 5])); }
    const m = new THREE.Mesh(mergeG(P2), new THREE.MeshLambertMaterial({ vertexColors: true, flatShading: true })); scene.add(m); leaves.push(m); }
  // holograma flotante que gira (cerca del techo, sobre la entrada)
  { const hm = new THREE.MeshBasicMaterial({ color: c2, wireframe: true, transparent: true, opacity: .8 }), ho = new THREE.Mesh(new THREE.IcosahedronGeometry(house ? .35 : .8, 1), hm), z = D / 2 - (house ? 2.2 : 3.5);
    ho.position.set(W / 2 - (house ? 1.4 : 3), house ? 2.3 : WH - 1.3, z); scene.add(ho);
    const ring = new THREE.Mesh(new THREE.TorusGeometry(house ? .5 : 1.1, .03, 6, 40), new THREE.MeshBasicMaterial({ color: c1 })); ring.position.copy(ho.position); ring.rotation.x = Math.PI / 2; scene.add(ring);
    anim.push(t => { ho.rotation.y = t * .9; ho.rotation.x = t * .4; ho.position.y = (house ? 2.3 : WH - 1.3) + Math.sin(t * 1.4) * .12; ring.rotation.z = -t * .6; ring.position.y = ho.position.y; }); }
  // acuario en las casas (pared izquierda, delante del tabique)
  if (house) {
    const ax = -W / 2 + .5, az = 1.6, P3 = [];
    const st = new THREE.BoxGeometry(.8, .6, 2.6); st.translate(ax, .3, az); P3.push(colorize(st, '#2a2320'));
    const cap = new THREE.BoxGeometry(.84, .12, 2.64); cap.translate(ax, 1.56, az); P3.push(colorize(cap, '#1b1b1e'));
    const sand = new THREE.BoxGeometry(.76, .08, 2.56); sand.translate(ax, .64, az); P3.push(colorize(sand, '#e8d39a'));
    for (let i = 0; i < 6; i++) { const w2 = new THREE.ConeGeometry(.05, .4 + (i % 3) * .15, 5); w2.translate(ax + ((i % 2) - .5) * .3, .85 + (i % 3) * .07, az - 1.1 + i * .42); P3.push(colorize(w2, i % 2 ? '#2fae5a' : '#5ad18a')); }
    scene.add(new THREE.Mesh(mergeG(P3), new THREE.MeshLambertMaterial({ vertexColors: true })));
    const wat = new THREE.Mesh(new THREE.BoxGeometry(.76, .86, 2.56), new THREE.MeshLambertMaterial({ color: '#4fc3f7', transparent: true, opacity: .35, depthWrite: false })); wat.position.set(ax, 1.08, az); scene.add(wat);
    const al = new THREE.PointLight(0x7ad7ff, 3, 4, 1.5); al.position.set(ax + .2, 1.4, az); scene.add(al);
    const fish = [];
    for (let i = 0; i < 6; i++) { const f = new THREE.Mesh(new THREE.ConeGeometry(.05, .16, 6), new THREE.MeshLambertMaterial({ color: ['#ff8a1f', '#ffd23f', '#ff4d6d', '#38e0ff'][i % 4], emissive: '#331100' })); f.rotation.z = Math.PI / 2; scene.add(f); fish.push(f); }
    anim.push(t => fish.forEach((f, i) => { const u = t * (.4 + i * .07) + i * 1.7, zz = az + Math.sin(u) * 1.05; f.position.set(ax + Math.sin(u * 1.7) * .2, .85 + (i % 3) * .2 + Math.sin(u * 2) * .05, zz); f.rotation.y = Math.cos(u) > 0 ? Math.PI / 2 : -Math.PI / 2; }));
    solids.push({ x0: ax - .6, x1: ax + .6, z0: az - 1.5, z1: az + 1.5 });
  }
  draw(0);
  return t => { for (const f of anim) f(t); };
}
