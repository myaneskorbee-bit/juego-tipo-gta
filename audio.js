// Bahía Sol · efectos de sonido sintetizados (WebAudio, sin archivos): motor, arranque, frenos, derrape,
// claxon, sirena de dos tonos, alarma, golpes y el rumor del tráfico cercano.
export function createSfx(AC) {
  const out = AC.createGain(); out.gain.value = .9; out.connect(AC.destination);
  const nb = AC.createBuffer(1, AC.sampleRate * 2, AC.sampleRate), nd = nb.getChannelData(0);
  for (let i = 0; i < nd.length; i++) nd[i] = Math.random() * 2 - 1;
  const noiseSrc = () => { const s = AC.createBufferSource(); s.buffer = nb; s.loop = true; s.start(); return s; };
  const gain = (v = 0, to = out) => { const g = AC.createGain(); g.gain.value = v; g.connect(to); return g; };
  const filt = (type, f, Q = 1, to) => { const b = AC.createBiquadFilter(); b.type = type; b.frequency.value = f; b.Q.value = Q; b.connect(to); return b; };
  const osc = (type, f, to) => { const o = AC.createOscillator(); o.type = type; o.frequency.value = f; o.connect(to); o.start(); return o; };
  const set = (p, v, tc = .06) => p.setTargetAtTime(v, AC.currentTime, tc);

  // motor del vehículo del jugador
  const engG = gain(0), engF = filt('lowpass', 400, 2, engG);
  const e1 = osc('sawtooth', 40, engF), e2 = osc('square', 20, gain(.5, engF)), e3 = osc('sawtooth', 80.5, gain(.35, engF));
  const rumbleG = gain(0, engF); noiseSrc().connect(filt('lowpass', 160, 1, rumbleG));
  // derrape, freno y viento
  const skidG = gain(0); noiseSrc().connect(filt('bandpass', 1100, 3, skidG));
  const brakeG = gain(0); noiseSrc().connect(filt('bandpass', 3200, 9, brakeG));
  const windG = gain(0); noiseSrc().connect(filt('lowpass', 700, .7, windG));
  // tráfico cercano: un motor grave genérico
  const trG = gain(0), trF = filt('lowpass', 260, 1, trG); const t1 = osc('sawtooth', 46, trF); osc('square', 23.3, gain(.4, trF));
  // sirena de dos tonos (policía) y sirena grave (bomberos / ambulancia)
  const sirG = gain(0), sirF = filt('lowpass', 2400, 1, sirG), so = osc('square', 650, sirF); osc('triangle', 650, gain(.6, sirF));
  // alarma (banco, casas)
  const alG = gain(0), ao = osc('square', 980, filt('lowpass', 3000, 1, alG));
  // claxon
  const hoG = gain(0), hoF = filt('lowpass', 1800, 1, hoG), ho1 = osc('square', 415, hoF), ho2 = osc('square', 523, hoF), ho3 = osc('sawtooth', 0, gain(.5, hoF));
  // tonos de claxon por tipo de vehículo [notas, filtro, volumen]
  const HORN = { car: [[415, 523, 0], 1800, .13], bike: [[640, 760, 0], 2600, .1], truck: [[196, 247, 294], 1100, .17], police: [[466, 587, 0], 2000, .14], bus: [[233, 294, 349], 1200, .16], train: [[311, 370, 466], 1400, .2] };

  // lluvia: ruido suave y agudo que sube con la intensidad
  const rainG = gain(0); noiseSrc().connect(filt('highpass', 1400, .5, filt('lowpass', 7000, .5, rainG)));
  let kind = 'car', rpm = 0, on = false, sirenT = 0;
  const base = { car: [34, 120], bike: [52, 210], truck: [24, 60] };
  function burst(f0, f1, dur, vol, type = 'noise', lp = 1200) {
    const t = AC.currentTime, g = AC.createGain(); g.connect(out); g.gain.setValueAtTime(vol, t); g.gain.exponentialRampToValueAtTime(.001, t + dur);
    if (type === 'noise') { const s = AC.createBufferSource(); s.buffer = nb; const f = filt('lowpass', lp, 1, g); s.connect(f); s.start(t, Math.random()); s.stop(t + dur + .05); }
    else { const o = AC.createOscillator(); o.type = type; o.frequency.setValueAtTime(f0, t); o.frequency.exponentialRampToValueAtTime(f1, t + dur); o.connect(g); o.start(t); o.stop(t + dur + .05); }
  }
  // rumor del público (plaza de toros): ruido en dos bandas que sube y baja, más palmas y gritos de ánimo
  const crG = gain(0), crF = filt('bandpass', 520, .5, crG), crF2 = filt('bandpass', 1400, 1.2, crG); noiseSrc().connect(crF); noiseSrc().connect(crF2);
  const voxG = gain(0), voxF = filt('bandpass', 700, 2, voxG); const vx1 = osc('sawtooth', 190, voxF), vx2 = osc('sawtooth', 247, gain(.7, voxF)), vx3 = osc('sawtooth', 311, gain(.4, voxF));
  // reactores de avión: silbido agudo y rugido grave
  const jetG = gain(0); noiseSrc().connect(filt('highpass', 2200, .7, jetG)); noiseSrc().connect(filt('lowpass', 220, .8, gain(1.6, jetG)));
  return {
    jet(v) { set(jetG.gain, v * .12, .4); },
    // v: volumen del rumor (0-1), ex: emoción (sube el tono y el volumen)
    crowd(v, ex = 0) { set(crG.gain, v * (.05 + ex * .08), .3); set(crF.frequency, 480 + ex * 260, .4); set(crF2.frequency, 1300 + ex * 500, .4); },
    clap(v = 1) { const n = 6 + Math.floor(Math.random() * 6); for (let i = 0; i < n; i++) setTimeout(() => burst(0, 0, .03, .05 * v * (.5 + Math.random()), 'noise', 2600 + Math.random() * 1600), Math.random() * 120); },
    // grito de ánimo: «¡eh, toro!», «¡olé!» con varias voces desafinadas
    shout(v = 1) { const t = AC.currentTime, b = 160 + Math.random() * 90; for (const [o, k] of [[vx1, 1], [vx2, 1.26], [vx3, 1.5]]) { o.frequency.setValueAtTime(b * k, t); o.frequency.linearRampToValueAtTime(b * k * 1.25, t + .25); o.frequency.linearRampToValueAtTime(b * k * .9, t + .7); }
      voxG.gain.cancelScheduledValues(t); voxG.gain.setValueAtTime(0, t); voxG.gain.linearRampToValueAtTime(.05 * v, t + .06); voxG.gain.setValueAtTime(.05 * v, t + .3); voxG.gain.linearRampToValueAtTime(.06 * v, t + .4); voxG.gain.linearRampToValueAtTime(0, t + .85);
      voxF.frequency.setValueAtTime(600, t); voxF.frequency.linearRampToValueAtTime(900, t + .35); voxF.frequency.linearRampToValueAtTime(500, t + .8); },
    // al subir al vehículo: motor de arranque + subida de vueltas
    start(k) {
      kind = k; on = true; const t = AC.currentTime;
      for (let i = 0; i < 3; i++) setTimeout(() => burst(90, 60, .11, .25, 'sawtooth'), i * 120);
      engG.gain.cancelScheduledValues(t); engG.gain.setValueAtTime(0, t); engG.gain.linearRampToValueAtTime(.22, t + .45);
      rpm = .9; setTimeout(() => { rpm = .2; }, 600);
    },
    stop() { on = false; set(engG.gain, 0, .15); burst(70, 40, .3, .12, 'sawtooth'); set(skidG.gain, 0); set(brakeG.gain, 0); set(windG.gain, 0); set(rumbleG.gain, 0); },
    // cada fotograma mientras conduces
    drive({ speed, max, throttle, brake, skid }) {
      if (!on) return;
      const gears = kind === 'bike' ? 6 : 5, f = Math.min(1, Math.abs(speed) / max), gp = f * gears, gearFrac = gp - Math.floor(gp);
      const target = Math.abs(speed) < 1.5 ? .12 + Math.max(0, throttle) * .35 : .25 + .7 * (Math.floor(gp) === 0 ? gp : .3 + gearFrac * .7) + throttle * .05;
      rpm += (target - rpm) * .15;
      const [b0, b1] = base[kind], fr = b0 + rpm * b1;
      set(e1.frequency, fr, .03); set(e2.frequency, fr / 2, .03); set(e3.frequency, fr * 2.01, .03);
      set(engF.frequency, 250 + rpm * (kind === 'bike' ? 2600 : 1600) * (.55 + .45 * Math.max(0, throttle)));
      set(engG.gain, (kind === 'bike' ? .16 : .13) + .12 * Math.max(0, throttle) + rpm * .05);
      set(rumbleG.gain, .5 + rpm);
      set(skidG.gain, Math.min(.32, skid * .05));
      set(brakeG.gain, brake && Math.abs(speed) > 6 ? Math.min(.12, Math.abs(speed) * .004) : 0);
      set(windG.gain, Math.min(.18, f * f * .25));
    },
    traffic(dist) { set(trG.gain, dist < 60 ? .14 * (1 - dist / 60) ** 2 : 0, .2); set(t1.frequency, 42 + Math.random() * 10, .3); },
    siren(level, red, dt) {
      // bomberos: grave y lenta · ambulancia: aguda y rápida · policía: dos tonos
      sirenT += dt; const fire = red === 'fire' || red === true, amb = red === 'amb', hi = Math.floor(sirenT * (fire ? 1.4 : amb ? 2.6 : 2)) % 2;
      set(so.frequency, fire ? (hi ? 520 : 390) : amb ? (hi ? 960 : 770) : (hi ? 870 : 650), .01); set(sirG.gain, Math.min(.16, level * .16), .15);
    },
    alarm(level, t) { set(alG.gain, level > 0 && Math.floor(t * 4) % 2 ? Math.min(.12, level * .12) : 0, .01); set(ao.frequency, Math.floor(t * 2) % 2 ? 980 : 760, .01); },
    horn(onH, k = 'car') {
      const [n, lp, v] = HORN[k] || HORN.car;
      set(ho1.frequency, n[0], .005); set(ho2.frequency, n[1], .005); set(ho3.frequency, n[2], .005); set(hoF.frequency, lp, .01);
      set(hoG.gain, onH ? v : 0, .02);
    },
    // pitido de otro vehículo (tráfico, bomberos, tren): una o dos pitadas, más flojo cuanto más lejos
    honk(k = 'car', dist = 0, n = 1, len = .35) {
      const [notes, lp, v] = HORN[k] || HORN.car, vol = v * Math.max(0, 1 - dist / (k === 'train' ? 320 : 90)) ** 1.5;
      if (vol < .005) return;
      for (let r = 0; r < n; r++) {
        const t = AC.currentTime + r * (len + .12), g = AC.createGain(), f = filt('lowpass', lp, 1, g); g.connect(out);
        g.gain.setValueAtTime(0, t); g.gain.linearRampToValueAtTime(vol, t + .02); g.gain.setValueAtTime(vol, t + len); g.gain.linearRampToValueAtTime(0, t + len + .06);
        for (const fr of notes) if (fr) { const o = AC.createOscillator(); o.type = k === 'train' || k === 'truck' || k === 'bus' ? 'sawtooth' : 'square'; o.frequency.value = fr * (1 + (Math.random() - .5) * .02); o.connect(f); o.start(t); o.stop(t + len + .1); }
      }
    },
    // público de la plaza: ovación (ruido filtrado que sube y baja, con un «o-lé» grave de fondo)
    cheer(v = 1) {
      const t = AC.currentTime, g = AC.createGain(), f = filt('bandpass', 750, .6, g); g.connect(out);
      g.gain.setValueAtTime(0, t); g.gain.linearRampToValueAtTime(.22 * v, t + .25); g.gain.setValueAtTime(.22 * v, t + .9); g.gain.exponentialRampToValueAtTime(.001, t + 2.2);
      const s = AC.createBufferSource(); s.buffer = nb; s.connect(f); s.start(t, Math.random()); s.stop(t + 2.3);
      for (const [f0, d] of [[220, 0], [262, .32]]) { const o = AC.createOscillator(), og = AC.createGain(); o.type = 'sawtooth'; o.frequency.value = f0; og.gain.setValueAtTime(0, t + d); og.gain.linearRampToValueAtTime(.05 * v, t + d + .05); og.gain.linearRampToValueAtTime(0, t + d + .4); o.connect(filt('lowpass', 900, 1, og)); og.connect(out); o.start(t + d); o.stop(t + d + .45); }
    },
    crash(v) { burst(0, 0, .25 + v * .02, Math.min(.5, v * .04), 'noise', 900); burst(120, 40, .2, Math.min(.35, v * .03), 'sine'); },
    thud() { burst(140, 50, .15, .3, 'sine'); burst(0, 0, .08, .15, 'noise', 500); },
    coin() { burst(880, 1320, .12, .12, 'triangle'); setTimeout(() => burst(1320, 1760, .15, .1, 'triangle'), 90); },
    door() { burst(200, 90, .18, .2, 'square'); burst(0, 0, .1, .15, 'noise', 600); },
    // avisos del coche: pitido, tic-tac de intermitente, cinturón, vibración de carril, obturador de radar
    beep(f = 1500, dur = .09, vol = .1) { burst(f, f, dur, vol, 'square'); },
    tick(hi) { burst(hi ? 2400 : 1800, hi ? 2200 : 1600, .025, .08, 'square'); },
    belt() { burst(3000, 3000, .03, .08, 'square'); setTimeout(() => burst(1200, 600, .05, .1, 'triangle'), 40); },
    rumble() { for (let i = 0; i < 6; i++) setTimeout(() => burst(60, 50, .05, .25, 'sawtooth'), i * 55); },
    shutter() { burst(0, 0, .05, .3, 'noise', 5000); setTimeout(() => burst(0, 0, .06, .25, 'noise', 3000), 90); },
    // puertas del tren: pitidos de aviso y soplido neumático
    doors(open) { if (!open) for (let i = 0; i < 3; i++) setTimeout(() => burst(1180, 1180, .16, .09, 'sine'), i * 260);
      setTimeout(() => { burst(0, 0, .55, .22, 'noise', 2400); burst(140, 90, .25, .08, 'triangle'); }, open ? 0 : 800); },
    // campana del paso a nivel y silbato del agente
    bell() { burst(1250, 1240, .22, .07, 'triangle'); burst(2500, 2480, .12, .03, 'sine'); },
    whistle() { burst(2900, 2950, .35, .06, 'sine'); },
    chime() { burst(660, 660, .5, .12, 'sine'); setTimeout(() => burst(880, 880, .5, .1, 'sine'), 260); setTimeout(() => burst(550, 550, .7, .1, 'sine'), 520); },
    rain(v) { set(rainG.gain, Math.min(.16, v * .16), .4); },
    wiper() { burst(260, 180, .12, .05, 'triangle'); burst(0, 0, .14, .05, 'noise', 900); },
    washer() { burst(0, 0, .6, .12, 'noise', 3500); burst(90, 70, .3, .06, 'sine'); },
    // megáfono: ruido de estática y dos tonos de voz filtrada
    megaphone() { burst(0, 0, .12, .08, 'noise', 2500); for (let i = 0; i < 6; i++) setTimeout(() => burst(320 + Math.random() * 180, 260 + Math.random() * 120, .14, .07, 'square'), 120 + i * 150); },
    silence() { for (const g of [engG, skidG, brakeG, windG, trG, sirG, alG, hoG, rainG]) set(g.gain, 0, .1); on = false; },
  };
}
