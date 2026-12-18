// Bahía Sol · Garaje y vestuario: visor 3D de los coches y personajes (usa el mismo renderer que el juego).
import * as THREE from 'three';
import { OrbitControls } from 'three/addons/controls/OrbitControls.js';
import { BIKE_SPECS, buildBike, CAR_SPECS, CHARACTERS, OUTFIT_NAMES, EXTRA_NAMES, ITEMS, buildCar, buildCharacter, animChar, disposeChar, loadInv, saveInv, invGridHTML, loadChoice, saveChoice } from './models.js';

export const LUX = ['veloce', 'saetta', 'brighton', 'sovereign'];
export const BIKES = Object.keys(BIKE_SPECS);
export function loadCarChoice() {
  try { const v = JSON.parse(localStorage.getItem('bs-car')); if (v && CAR_SPECS[v.id]) return v; } catch (e) { }
  return { id: 'veloce', paint: CAR_SPECS.veloce.paint };
}
const esc = s => String(s).replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));

export function createGarage({ renderer, root, onDrive, onPlayAs, onClose }) {
  const scene = new THREE.Scene();
  const bg = document.createElement('canvas'); bg.width = 4; bg.height = 256;
  { const c = bg.getContext('2d'), g = c.createLinearGradient(0, 0, 0, 256); g.addColorStop(0, '#2a1352'); g.addColorStop(.55, '#a8458f'); g.addColorStop(.8, '#ff8a6b'); g.addColorStop(1, '#3a1840'); c.fillStyle = g; c.fillRect(0, 0, 4, 256); }
  const bgT = new THREE.CanvasTexture(bg); bgT.colorSpace = THREE.SRGBColorSpace; scene.background = bgT;
  scene.add(new THREE.HemisphereLight(0xffe9f2, 0x3a2140, 1.1));
  const key = new THREE.DirectionalLight(0xfff2e0, 2.6); key.position.set(4, 7, 3); key.castShadow = true;
  key.shadow.mapSize.set(1024, 1024); Object.assign(key.shadow.camera, { left: -5, right: 5, top: 5, bottom: -5, near: 1, far: 20 }); key.shadow.bias = -.0005;
  scene.add(key);
  const rim = new THREE.DirectionalLight(0xff7aa8, 1.3); rim.position.set(-5, 3, -4); scene.add(rim);
  const floor = new THREE.Mesh(new THREE.CircleGeometry(6, 64), new THREE.MeshStandardMaterial({ color: '#1d1426', roughness: .35, metalness: .2 }));
  floor.rotation.x = -Math.PI / 2; floor.receiveShadow = true; scene.add(floor);
  const ring = new THREE.Mesh(new THREE.RingGeometry(3.6, 3.68, 96), new THREE.MeshBasicMaterial({ color: '#ff4f7b' }));
  ring.rotation.x = -Math.PI / 2; ring.position.y = .005; scene.add(ring);
  const camera = new THREE.PerspectiveCamera(36, 1, .1, 100);
  const controls = new OrbitControls(camera, renderer.domElement);
  Object.assign(controls, { enableDamping: true, autoRotate: true, autoRotateSpeed: 1.2, enablePan: false, maxPolarAngle: Math.PI * .49, minDistance: 1.4, maxDistance: 14 });
  controls.enabled = false;

  let tab = 'coches', bikeId = 'rayo', carId = loadCarChoice().id, carPaint = {}, model = null, ch = null, t = 0;
  const choice = loadChoice();
  let charId = choice.id, outfit = choice.outfit || 'calle', extras = {}, sel = -1;
  { const c = loadCarChoice(); carPaint[c.id] = c.paint; }
  if (choice.extras) extras[charId + outfit] = new Set(choice.extras);
  const defOf = id => CHARACTERS.find(c => c.id === id);
  const exSet = () => extras[charId + outfit] || (extras[charId + outfit] = new Set(defOf(charId).outfits[outfit].extras));

  function clear() { if (model) { scene.remove(model.group); model.paint.dispose(); model = null; } if (ch) { scene.remove(ch.group); disposeChar(ch); ch = null; } }
  function show() {
    clear();
    if (tab === 'motos') {
      const S = BIKE_SPECS[bikeId]; model = buildBike(bikeId, { paint: carPaint[bikeId] || S.paint }); scene.add(model.group);
      controls.target.set(0, .6, 0); camera.position.set(2.2, 1.3, 2.6); controls.minDistance = 1.6; controls.maxDistance = 8;
    } else if (tab === 'coches') {
      const S = CAR_SPECS[carId]; model = buildCar(carId, { paint: carPaint[carId] || S.paint });
      model.group.position.x = -(S.wh.xf + S.wh.xr) / 2; scene.add(model.group);
      controls.target.set(0, .55, 0); camera.position.set(S.L * .95, 1.7, S.L * 1.05);
      controls.minDistance = 3; controls.maxDistance = 14;
    } else {
      const def = defOf(charId); ch = buildCharacter(def, outfit, [...exSet()]);
      ch.group.rotation.y = -Math.PI / 2; scene.add(ch.group);
      controls.target.set(0, .9, 0); camera.position.set(1.2, 1.3, 4.2);
      controls.minDistance = 1.4; controls.maxDistance = 6;
    }
    controls.update();
  }

  // ---- UI ----
  root.innerHTML = `<div class="gtop"><h2>Garaje y vestuario</h2><div class="gtabs" role="tablist">
  <button role="tab" data-t="coches">Coches</button><button role="tab" data-t="motos">Motos</button><button role="tab" data-t="personajes">Personajes</button></div>
  <button class="gx" aria-label="Cerrar">✕</button></div><aside class="gpanel"></aside><p class="ghelp">Arrastra para girar · rueda o pellizco para acercar</p>`;
  const panel = root.querySelector('.gpanel');
  root.querySelectorAll('.gtabs button').forEach(b => b.onclick = () => { tab = b.dataset.t; sel = -1; render(); show(); });
  root.querySelector('.gx').onclick = () => onClose();

  function render() {
    root.querySelectorAll('.gtabs button').forEach(b => b.setAttribute('aria-selected', b.dataset.t === tab));
    if (tab === 'coches' || tab === 'motos') {
      const mo = tab === 'motos', SP = mo ? BIKE_SPECS : CAR_SPECS, LIST = mo ? BIKES : LUX, id0 = mo ? bikeId : carId, S = SP[id0], cur = carPaint[id0] || S.paint;
      panel.innerHTML = `<div class="glist">${LIST.map(id => `<button class="gcard${id === id0 ? ' on' : ''}" data-id="${id}"><b>${esc(SP[id].name)}</b><span>${esc(SP[id].cls)}</span></button>`).join('')}</div>
      <h3>${esc(S.name)}</h3><p class="gtag">${esc(S.tag)}</p>
      <div class="gstats">${[['Potencia', S.stats.cv + ' CV', S.stats.cv / (mo ? 230 : 1100)], ['0–100 km/h', S.stats.acc.toFixed(1) + ' s', (6.2 - S.stats.acc) / 4], ['Velocidad máx.', S.stats.vmax + ' km/h', S.stats.vmax / 370]]
        .map(([n, v, k]) => `<div><span>${n}</span><i><em style="width:${Math.round(Math.min(1, k) * 100)}%"></em></i><b>${v}</b></div>`).join('')}<small>Ficha ficticia de un diseño original.</small></div>
      <h4>Pintura</h4><div class="gsw">${S.paints.map(p => `<button style="--c:${p}" data-p="${p}" aria-label="Color ${p}" class="${p === cur ? 'on' : ''}"></button>`).join('')}</div>
      <button class="gplay">Conducir en Bahía Sol</button>`;
      panel.querySelectorAll('.gcard').forEach(b => b.onclick = () => { if (mo) bikeId = b.dataset.id; else carId = b.dataset.id; render(); show(); });
      panel.querySelectorAll('.gsw button').forEach(b => b.onclick = () => { carPaint[id0] = b.dataset.p; if (model) model.paint.color.set(b.dataset.p); render(); });
      panel.querySelector('.gplay').onclick = () => { const v = { id: id0, paint: carPaint[id0] || S.paint }; if (!mo) try { localStorage.setItem('bs-car', JSON.stringify(v)); } catch (e) { } onDrive(v); };
    } else {
      const def = defOf(charId), inv = loadInv(def), ex = exSet(), it = inv[sel];
      panel.innerHTML = `<div class="glist">${CHARACTERS.map(c => `<button class="gcard${c.id === charId ? ' on' : ''}" data-id="${c.id}"><b>${esc(c.name)}</b><span>${esc(c.role)}</span></button>`).join('')}</div>
      ${def.img ? `<p class="gtag">Personaje original de Bahía Sol, tal cual está dibujado. Gira la vista para verle por delante y por detrás.</p>` : `<h4>Ropa</h4><div class="gseg">${Object.keys(def.outfits).map(k => `<button data-o="${k}" class="${k === outfit ? 'on' : ''}">${OUTFIT_NAMES[k]}</button>`).join('')}</div>
      <h4>Complementos</h4><div class="gchips">${Object.keys(EXTRA_NAMES).map(k => `<button data-x="${k}" aria-pressed="${ex.has(k)}">${EXTRA_NAMES[k]}</button>`).join('')}</div>`}
      <h4>Mochila · ${inv.reduce((s, x) => s + x[1], 0)} objetos</h4><div class="inv">${invGridHTML(inv, sel)}</div>
      <div class="gitem">${it ? `<b>${esc(ITEMS[it[0]].n)}${it[1] > 1 ? ' ×' + it[1] : ''}</b><span>${esc(ITEMS[it[0]].d)}</span><button class="gdrop">Tirar uno</button>` : '<span>Toca un objeto para verlo. En el juego, pulsa <kbd>I</kbd> para usarlo.</span>'}</div>
      <button class="glink grest">Restaurar mochila</button>
      <button class="gplay">Jugar con ${esc(def.name.split(' ')[0])}</button>`;
      panel.querySelectorAll('.gcard').forEach(b => b.onclick = () => { charId = b.dataset.id; outfit = 'calle'; sel = -1; render(); show(); });
      panel.querySelectorAll('.gseg button').forEach(b => b.onclick = () => { outfit = b.dataset.o; render(); show(); });
      panel.querySelectorAll('.gchips button').forEach(b => b.onclick = () => { const k = b.dataset.x; ex.has(k) ? ex.delete(k) : ex.add(k); render(); show(); });
      panel.querySelectorAll('.inv .slot[data-k]').forEach(b => b.onclick = () => { sel = +b.dataset.k; render(); });
      const dr = panel.querySelector('.gdrop'); if (dr) dr.onclick = () => { inv[sel][1]--; if (inv[sel][1] <= 0) { inv.splice(sel, 1); sel = -1; } saveInv(def, inv); render(); };
      panel.querySelector('.grest').onclick = () => { saveInv(def, def.inv.map(x => [...x])); sel = -1; render(); };
      panel.querySelector('.gplay').onclick = () => { const v = { id: charId, outfit, extras: [...ex] }; saveChoice(v); onPlayAs(v); };
    }
  }

  let open = false;
  return {
    get open() { return open; },
    show(which) { if (which) tab = which; open = true; root.style.display = 'block'; controls.enabled = true; render(); show(); },
    hide() { open = false; root.style.display = 'none'; controls.enabled = false; clear(); camera.clearViewOffset(); },
    frame(dt) {
      t += dt;
      const W = innerWidth, H = innerHeight, wide = W > 760;
      if (camera.aspect !== W / H) { camera.aspect = W / H; }
      const pw = wide ? Math.min(400, W * .42) : 0, ph = wide ? 0 : panel.offsetHeight;
      camera.setViewOffset(W, H, pw / 2, ph / 2 - 20, W, H);
      if (ch) animChar(ch, t * 1.4, .06);
      controls.update(); renderer.render(scene, camera);
    },
  };
}
