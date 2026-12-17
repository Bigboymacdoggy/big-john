/* 5 Nights at John's: game logic, rendering and menus. */
import * as THREE from './vendor/three.min.js';
import { makeJohn, buildPizzeria, CREW } from './models.js';

const $ = s => document.querySelector(s);
const LS = { get(k, d) { try { const v = localStorage.getItem(k); return v == null ? d : JSON.parse(v) } catch (e) { return d } }, set(k, v) { try { localStorage.setItem(k, JSON.stringify(v)) } catch (e) { } } };
const rnd = n => Math.floor(Math.random() * n);
let save = LS.get('bj_5n2', { night: 1, stars: 0, soft: false });

/* ---------- renderer ---------- */
const canvas = $('#gl');
{ const tc = document.createElement('canvas'); if (!(tc.getContext('webgl2') || tc.getContext('webgl'))) { $('#loading').textContent = 'This game needs 3D graphics (WebGL), which is turned off in this browser. Try Chrome, Safari or Edge on your phone or computer.'; throw new Error('No WebGL') } }
const mobile = matchMedia('(pointer:coarse)').matches;
const renderer = new THREE.WebGLRenderer({ canvas, antialias: !mobile, powerPreference: 'high-performance' });
renderer.setPixelRatio(Math.min(devicePixelRatio || 1, mobile ? 1.25 : 1.75));
renderer.outputColorSpace = THREE.SRGBColorSpace;
renderer.toneMapping = THREE.ACESFilmicToneMapping;
function resize() { const r = $('#stage').getBoundingClientRect(); renderer.setSize(r.width, r.height, false); for (const c of allCams()) { c.aspect = r.width / r.height; c.updateProjectionMatrix() } }
addEventListener('resize', () => setTimeout(resize, 50));
document.addEventListener('fullscreenchange', () => setTimeout(resize, 100));

/* ---------- sound ---------- */
let ac = null, hum = null;
function A() { if (!ac) { try { ac = new (window.AudioContext || window.webkitAudioContext)() } catch (e) { } } return ac }
function out(node, pan) { const a = A(); if (a.createStereoPanner) { const p = a.createStereoPanner(); p.pan.value = pan || 0; node.connect(p).connect(a.destination) } else node.connect(a.destination) }
function noise(dur, vol, lp = 2000, pan = 0) { const a = A(); if (!a) return; const n = a.createBuffer(1, a.sampleRate * dur, a.sampleRate), d = n.getChannelData(0); for (let i = 0; i < d.length; i++)d[i] = (Math.random() * 2 - 1) * (1 - i / d.length); const s = a.createBufferSource(); s.buffer = n; const f = a.createBiquadFilter(); f.type = 'lowpass'; f.frequency.value = lp; const g = a.createGain(); g.gain.value = vol; s.connect(f).connect(g); out(g, pan); s.start() }
function tone(f1, f2, dur, type = 'sine', vol = .15, pan = 0, delay = 0) { const a = A(); if (!a) return; const o = a.createOscillator(), g = a.createGain(), t = a.currentTime + delay; o.type = type; o.frequency.setValueAtTime(f1, t); o.frequency.exponentialRampToValueAtTime(Math.max(20, f2), t + dur); g.gain.setValueAtTime(.0001, t); g.gain.exponentialRampToValueAtTime(vol, t + .01); g.gain.exponentialRampToValueAtTime(.0001, t + dur); o.connect(g); out(g, pan); o.start(t); o.stop(t + dur + .05) }
const S = {
 door: p => { noise(.3, .55, 500, p); tone(90, 40, .3, 'sine', .45, p) }, light: () => tone(120, 120, .08, 'square', .03), cam: () => { noise(.12, .12, 4000); tone(1800, 1200, .05, 'square', .03) },
 step: p => { noise(.09, .25, 260, p); setTimeout(() => noise(.09, .2, 260, p), 420) }, clank: p => { tone(800, 600, .25, 'triangle', .06, p); noise(.1, .1, 3000, p) },
 bang: p => { for (let i = 0; i < 3; i++)setTimeout(() => { noise(.2, .8, 600, p); tone(70, 40, .2, 'sine', .6, p) }, i * 260) },
 scare: () => { if (save.soft) { tone(500, 200, .5, 'square', .12); return } noise(1.3, 1, 7000); tone(900, 110, 1.2, 'sawtooth', .4); tone(1350, 180, 1.1, 'square', .2); tone(60, 40, 1, 'sine', .6) },
 chime: () => { [523, 659, 784, 1047, 784, 1047].forEach((f, i) => tone(f, f, .9, 'triangle', .18, 0, i * .32)) },
 out: () => tone(220, 30, 1.6, 'sawtooth', .25),
 musicBox: () => { const notes = [784, 659, 523, 659, 784, 784, 784, 698, 659, 587, 659, 523]; notes.forEach((f, i) => tone(f, f * .995, .5, 'triangle', .07, -.7, i * .38)) },
 laugh: p => { [0, .18, .36].forEach(d => tone(300, 170, .16, 'square', .05, p, d)) }
};
function startHum() { const a = A(); if (!a || hum) return; const o = a.createOscillator(), g = a.createGain(), o2 = a.createOscillator(); o.type = 'sawtooth'; o.frequency.value = 60; o2.type = 'sine'; o2.frequency.value = 43; g.gain.value = .014; o.connect(g); o2.connect(g); g.connect(a.destination); o.start(); o2.start(); hum = { o, o2, g } }
function stopHum() { if (hum) { try { hum.o.stop(); hum.o2.stop() } catch (e) { } hum = null } }

/* ---------- the world ---------- */
const scene = new THREE.Scene();
scene.background = new THREE.Color(0x020102);
scene.fog = new THREE.Fog(0x020102, 6, 30);
const world = buildPizzeria(scene);
const amb = new THREE.AmbientLight(0x6a6080, .35); scene.add(amb);
const hemi = new THREE.HemisphereLight(0x8890ff, 0x201010, .25); scene.add(hemi);
function pl(c, i, x, y, z, d = 14) { const l = new THREE.PointLight(c, i, d, 1.6); l.position.set(x, y, z); scene.add(l); return l }
const scareLight = new THREE.PointLight(0xffe6d0, 0, 4, 1.2); scene.add(scareLight);
const L = {
 office: pl(0xffd9a0, 7, 0, 2.8, .4, 9), dining: pl(0xd8e0ff, 5, 0, 3, -21, 18), stage: pl(0xffb0b0, 11, 0, 3.1, -25, 11),
 backstage: pl(0xa0a8ff, 3, -14, 3, -26, 9), kitchen: pl(0xfff0c0, 4, 14, 3, -26, 10), party: pl(0xd0a0ff, 5, -13, 3, -16, 9),
 wh: pl(0xb0b8d0, 1.6, -4.5, 3, -9, 8), eh: pl(0xb0b8d0, 1.6, 4.5, 3, -9, 8),
 doorL: pl(0xf0f4ff, 0, -4.4, 2.4, 0, 6), doorR: pl(0xf0f4ff, 0, 4.4, 2.4, 0, 6)
};
const baseI = Object.fromEntries(Object.entries(L).map(([k, l]) => [k, l.intensity]));
const johns = { bj: makeJohn('bj'), party: makeJohn('party'), chef: makeJohn('chef'), cowboy: makeJohn('cowboy') };
for (const j of Object.values(johns)) scene.add(j.root);

/* rooms, cameras, where each animatronic stands */
const ROOMS = {
 stage: { cam: '1', name: 'Show Stage', pos: [1.5, 2.9, -21.5], look: [0, 1.6, -28.3] },
 dining: { cam: '2', name: 'Dining Area', pos: [8.5, 2.9, -14.6], look: [-3, .9, -22] },
 backstage: { cam: '3', name: 'Backstage', pos: [-10.6, 2.8, -22.6], look: [-15, 1, -28.5] },
 kitchen: { cam: '4', name: 'Kitchen', pos: [10.6, 2.8, -22.6], look: [15, 1, -27] },
 partyRoom: { cam: '5', name: 'Party Room', pos: [-10.6, 2.8, -13.6], look: [-16, 1.2, -17] },
 westHall: { cam: '6A', name: 'West Hall', pos: [-4.5, 2.9, -3.2], look: [-4.5, 1.1, -13] },
 westCorner: { cam: '6B', name: 'West Corner', pos: [-5.7, 2.95, -6.5], look: [-3.8, .8, 1] },
 eastHall: { cam: '7A', name: 'East Hall', pos: [4.5, 2.9, -3.2], look: [4.5, 1.1, -13] },
 eastCorner: { cam: '7B', name: 'East Corner', pos: [5.7, 2.95, -6.5], look: [3.8, .8, 1] }
};
const MAPPOS = { stage: [36, 2, 28, 13], dining: [30, 19, 40, 22], backstage: [2, 4, 25, 15], partyRoom: [2, 25, 25, 15], kitchen: [73, 4, 25, 15], westHall: [30, 45, 12, 22], westCorner: [30, 70, 12, 12], eastHall: [58, 45, 12, 22], eastCorner: [58, 70, 12, 12] };
const camObjs = {};
for (const [k, r] of Object.entries(ROOMS)) { const c = new THREE.PerspectiveCamera(70, 1.6, .1, 60); c.position.set(...r.pos); c.lookAt(...r.look); camObjs[k] = c }
const officeCam = new THREE.PerspectiveCamera(72, 1.6, .05, 60); officeCam.position.set(0, 1.65, 1.9);
const menuCam = new THREE.PerspectiveCamera(40, 1.6, .1, 50);
function allCams() { return [officeCam, menuCam, ...Object.values(camObjs)] }
const SPOT = {
 stage: { bj: [0, .82, -28.3], party: [-3, .82, -28], chef: [3, .82, -28] },
 dining: { bj: [-3, 0, -19.2], party: [1.6, 0, -17.6], chef: [5, 0, -20.6] },
 backstage: { party: [-12.6, 0, -26] }, kitchen: { chef: [13.2, 0, -25.6] },
 westHall: { bj: [-4.5, 0, -10.5], cowboy: [-4.5, 0, -9] }, westCorner: { bj: [-4.7, 0, -2.6] },
 eastHall: { party: [4.4, 0, -10.5], chef: [4.7, 0, -8] }, eastCorner: { party: [4.6, 0, -2.6], chef: [5.3, 0, -1.4] },
 DOOR_L: { bj: [-3.95, 0, 0], cowboy: [-3.95, 0, 0] }, DOOR_R: { party: [3.95, 0, -.2], chef: [4.55, 0, .55] }
};
const PATHS = { bj: ['stage', 'dining', 'westHall', 'westCorner', 'DOOR_L'], party: ['stage', 'backstage', 'dining', 'eastHall', 'eastCorner', 'DOOR_R'], chef: ['kitchen', 'dining', 'eastHall', 'eastCorner', 'DOOR_R'] };
const AI = [null, { bj: 2, party: 0, chef: 0, cowboy: 0 }, { bj: 3, party: 2, chef: 2, cowboy: 1 }, { bj: 5, party: 4, chef: 3, cowboy: 3 }, { bj: 7, party: 6, chef: 6, cowboy: 5 }, { bj: 9, party: 8, chef: 8, cowboy: 7 }, { bj: 13, party: 12, chef: 12, cowboy: 11 }];
const HOUR = 45;

/* ---------- game state ---------- */
let G = null, camRoom = LS.get('bj_5n_cam2', 'stage'), mode = 'menu', yaw = 0, yawT = 0, scareT = 0, scareWho = null;
function newNight(n) {
 G = {
  n, t: 0, power: 100, doorL: false, doorR: false, lightL: false, lightR: false, cams: false, over: false, out: false, outT: 0, outPhase: 0,
  ai: Object.assign({}, AI[Math.min(n, 6)]), hourShown: 0,
  m: { bj: { i: 0, timer: 5 }, party: { i: 0, timer: 4.6 }, chef: { i: 0, timer: 4.9 } },
  cow: { stage: 0, timer: 5.5, run: 0, lastSeen: -9 }, doorAnim: { L: 0, R: 0 }, camGlitch: 0
 };
 placeAll();
}
function roomOf(k) { return k === 'cowboy' ? (G.cow.run > 0 ? (G.cow.run > 2.2 ? 'DOOR_L' : 'westHall') : 'partyRoom') : PATHS[k][G.m[k].i] }
function placeAll() {
 for (const k of Object.keys(johns)) {
  const j = johns[k], r = roomOf(k);
  let p;
  if (k === 'cowboy' && r === 'partyRoom') { const st = G.cow.stage; p = st === 0 ? [-16, .5, -17.6] : st === 1 ? [-15.3, .5, -16.6] : [-13.8, 0, -15]; j.root.visible = true }
  else if (k === 'cowboy' && r === 'westHall') { const f = Math.min(1, G.cow.run / 2.2); p = [-4.5, 0, -13 + f * 10] }
  else p = SPOT[r][k];
  j.root.position.set(...p);
  const near = r === 'DOOR_L' || r === 'DOOR_R' || r === 'westCorner' || r === 'eastCorner';
  if (r === 'DOOR_L') j.root.lookAt(0, 0, .3); else if (r === 'DOOR_R') j.root.lookAt(0, 0, .3);
  else { const cam = ROOMS[r] ? ROOMS[r].pos : [0, 0, 0]; j.root.lookAt(cam[0], 0, cam[2]) }
  if (k === 'cowboy' && r === 'partyRoom' && G.cow.stage === 0) j.root.lookAt(-16, 0, -10);
  j.face(near || (k === 'cowboy' && (G.cow.stage >= 2 || G.cow.run)) ? 'creepy' : (G.n >= 3 && Math.random() < .3 ? 'creepy' : 'normal'));
  j.root.visible = !(G.out && G.outPhase >= 1 && k === 'bj' && false);
 }
 // party room curtains open as the cowboy gets restless
 const st = G.cow.run ? 3 : G.cow.stage; world.curtL.position.x = -17 - st * .35; world.curtR.position.x = -15 + st * .35;
}

/* ---------- HUD & input ---------- */
const usage = () => 1 + (G.doorL ? 1 : 0) + (G.doorR ? 1 : 0) + (G.lightL ? 1 : 0) + (G.lightR ? 1 : 0) + (G.cams ? 1 : 0);
function hud() {
 const h = Math.floor(G.t / HOUR); $('#clock').textContent = (h === 0 ? 12 : h) + ' AM'; $('#nightTxt').textContent = 'Night ' + G.n;
 $('#pow').textContent = Math.max(0, Math.ceil(G.power)); $('#usage').innerHTML = '<i></i>'.repeat(usage());
 for (const [id, k] of [['#dL', 'doorL'], ['#dR', 'doorR'], ['#lL', 'lightL'], ['#lR', 'lightR']]) { const b = $(id); b.classList.toggle('on', G[k]); b.setAttribute('aria-pressed', G[k]); b.disabled = G.out }
 $('#camBtn').disabled = G.out;
}
function toggle(k) {
 if (!G || G.over || G.out) return; const left = k === 'doorL' || k === 'lightL', pan = left ? -.8 : .8;
 if (k.startsWith('light')) { const o = left ? 'lightR' : 'lightL'; G[o] = false; G[k] = !G[k]; S.light(); if (G[k]) yawT = left ? .95 : -.95; const who = left ? (roomOf('bj') === 'DOOR_L' || roomOf('cowboy') === 'DOOR_L') : (roomOf('party') === 'DOOR_R' || roomOf('chef') === 'DOOR_R'); if (G[k] && who) tone(240, 200, .5, 'square', .08, pan) }
 else { G[k] = !G[k]; S.door(pan) }
 hud();
}
$('#dL').onclick = () => toggle('doorL'); $('#dR').onclick = () => toggle('doorR'); $('#lL').onclick = () => toggle('lightL'); $('#lR').onclick = () => toggle('lightR');
function setCams(on) {
 if (!G || G.over) return; if (G.out && on) return; G.cams = on; $('#camUI').classList.toggle('hidden', !on); $('#camBtn').textContent = on ? '▼ CAMERAS ▼' : '▲ CAMERAS ▲';
 $('#stage').classList.toggle('camview', on); if (on) { G.lightL = G.lightR = false; burst(); camUI() } S.cam(); hud()
}
$('#camBtn').onclick = () => setCams(!G.cams);
function buildMap() {
 $('#map').innerHTML = Object.entries(MAPPOS).map(([r, [x, y, w, h]]) => `<button class="rm" data-r="${r}" style="left:${x}%;top:${y}%;width:${w}%;height:${h}%" aria-label="Camera ${ROOMS[r].cam}, ${ROOMS[r].name}">CAM ${ROOMS[r].cam}</button>`).join('') + '<div class="you">YOU</div>';
 $('#map').querySelectorAll('.rm').forEach(b => b.onpointerdown = e => { e.stopPropagation(); e.preventDefault(); camRoom = b.dataset.r; LS.set('bj_5n_cam2', camRoom); burst(); S.cam(); camUI() })
}
function camUI() { $('#camLabel').textContent = `CAM ${ROOMS[camRoom].cam} · ${ROOMS[camRoom].name.toUpperCase()}`; $('#camNote').textContent = camRoom === 'partyRoom' ? (G.cow.stage >= 2 ? 'He’s out of the curtain.' : 'Watching the Party Room keeps Jeff behind the curtain.') : camRoom === 'kitchen' ? 'Camera audio only… just kidding.' : ''; document.querySelectorAll('#map .rm').forEach(b => b.classList.toggle('on', b.dataset.r === camRoom)) }
const sc = $('#static').getContext('2d'), simg = sc.createImageData(160, 100);
function staticFrame() { const d = simg.data; for (let i = 0; i < d.length; i += 4) { const v = rnd(255); d[i] = d[i + 1] = d[i + 2] = v; d[i + 3] = 255 } sc.putImageData(simg, 0, 0) }
function burst() { const e = $('#static'); e.classList.add('burst'); setTimeout(() => e.classList.remove('burst'), 200) }
// looking around the office
let dragX = null;
$('#stage').addEventListener('pointermove', e => { if (mode !== 'play' || G.cams) return; const r = $('#stage').getBoundingClientRect(); if (e.pointerType === 'mouse') { const f = (e.clientX - r.left) / r.width; yawT = f < .3 ? (.3 - f) / .3 * 1.0 : f > .7 ? -(f - .7) / .3 * 1.0 : yawT * .98 } else if (dragX != null) { yawT = Math.max(-1, Math.min(1, yawT + (e.clientX - dragX) / r.width * 2.4)); dragX = e.clientX } });
$('#stage').addEventListener('pointerdown', e => { if (e.pointerType !== 'mouse') dragX = e.clientX });
addEventListener('pointerup', () => dragX = null);
addEventListener('keydown', e => {
 if (mode !== 'play' || !G || G.over) return; const k = e.key.toLowerCase();
 if (k === 'a') toggle('doorL'); else if (k === 'd') toggle('doorR'); else if (k === 'q') toggle('lightL'); else if (k === 'e') toggle('lightR'); else if (k === ' ' || k === 's') { e.preventDefault(); setCams(!G.cams) } else if (k === 'arrowleft') yawT = 1; else if (k === 'arrowright') yawT = -1;
});

/* ---------- phone calls ---------- */
const CALLS = {
 1: ['Hello? Hey! Welcome to Big John’s Pizzeria. I’m Big John. The singing one. You’re the new night guard.', 'Small thing: at night we animatronics get a bit… restless. We wander. It’s fine. Mostly.', 'If you see me at the LEFT door, shut it. I just want a hug. A very tight, permanent hug.', 'Doors and lights use power. If the power runs out, the doors open. Don’t let the power run out.', 'Cameras: bottom button or space. Doors: A and D. Lights: Q and E. Look around by moving to the edges. Night!'],
 2: ['Night two! Jumbo Janice and Johnny Johnson are up now. They both like the RIGHT door.', 'Johnny Johnson starts in the kitchen. Janice goes round the back. She’s… big. Check the east corner.'],
 3: ['Night three. Jeff in the Party Room has been… twitchy. Nobody knows what Jeff’s deal is.', 'He hates being watched. Check CAM 5. If he’s left the curtain, shut the LEFT door fast. Jeff runs.'],
 4: ['Night four. Everyone’s faster now. Use the lights before you close a door, save power.'],
 5: ['Night five. I’ll be honest, we all really want to meet you tonight. Good luck.'],
 6: ['…', 'Why are you still here?']
};
let callTimer = null;
function startCall(n) { const c = CALLS[Math.min(n, 6)]; let i = 0; $('#call').classList.remove('hidden'); const step = () => { if (i >= c.length) { $('#call').classList.add('hidden'); return } $('#callTxt').textContent = c[i++]; callTimer = setTimeout(step, 6200) }; step() }
$('#callX').onclick = () => { clearTimeout(callTimer); $('#call').classList.add('hidden') };

/* ---------- mid-night save: rejoin where you left off ---------- */
const MID = 'bj_5n_mid';
function saveMid() { if (!G || G.over || mode !== 'play' || G.out) return; LS.set(MID, { n: G.n, t: G.t, power: G.power, doorL: G.doorL, doorR: G.doorR, ai: G.ai, hourShown: G.hourShown, m: G.m, cow: G.cow, at: Date.now() }) }
function clearMid() { try { localStorage.removeItem(MID) } catch (e) { } }
const midSave = () => { const m = LS.get(MID, null); return m && m.n && m.t < HOUR * 6 ? m : null };
setInterval(saveMid, 2000); addEventListener('pagehide', saveMid); document.addEventListener('visibilitychange', () => { if (document.hidden) saveMid() });
/* ---------- game tick (10x per second) ---------- */
let tickT = null;
const chance = ai => rnd(20) + 1 <= ai;
function tick(dt) {
 const g = G; if (!g || g.over || mode !== 'play') return; g.t += dt;
 const hour = Math.floor(g.t / HOUR);
 if (hour > g.hourShown) { g.hourShown = hour; if (hour === 2) g.ai.bj++; if (hour === 3) { g.ai.party++; g.ai.chef++; g.ai.cowboy++ } if (hour === 4) for (const k in g.ai) g.ai[k]++ }
 if (g.t >= HOUR * 6) return win();
 if (!g.out) {
  g.power -= dt * (.098 * usage() + (g.n >= 6 ? .02 : 0));
  if (g.power <= 0) { g.power = 0; g.out = true; g.doorL = g.doorR = g.lightL = g.lightR = false; setCams(false); S.out(); stopHum(); hud() }
 } else {
  g.outT += dt;
  if (g.outPhase === 0 && g.outT > 3) { g.outPhase = 1; g.m.bj.i = 4; placeAll(); S.musicBox() }
  if (g.outPhase === 1 && g.outT > 3 + 6 + rnd(3) * 0) { g.outPhase = 2 }
  if (g.outPhase === 2 && g.outT > 11) return scare('bj');
  hud(); return;
 }
 let moved = false;
 for (const k of ['bj', 'party', 'chef']) {
  const c = g.m[k], path = PATHS[k], last = path.length - 1, side = path[last] === 'DOOR_L' ? 'L' : 'R', pan = side === 'L' ? -.8 : .8; c.timer -= dt;
  if (c.timer > 0) continue; c.timer = { bj: 5, party: 4.6, chef: 4.9 }[k] + Math.random();
  if (c.i === last) { if (!chance(g.ai[k] + 4)) continue; if (g['door' + side]) { c.i = 1 + rnd(2); moved = true; S.step(pan) } else return scare(k) }
  else if (chance(g.ai[k])) { const was = path[c.i]; c.i = Math.min(last, c.i + 1); if (side === 'L' && c.i === last && roomOf('cowboy') === 'DOOR_L') c.i--; moved = true; if (c.i >= last - 2) S.step(pan); if (G.cams && (was === camRoom || path[c.i] === camRoom)) { g.camGlitch = 1.2; burst() } if (k === 'chef' && path[c.i] === 'kitchen') S.clank(.6) }
 }
 // Cowboy John
 const cw = g.cow; if (G.cams && camRoom === 'partyRoom') cw.lastSeen = g.t;
 if (cw.run > 0) {
  const before = cw.run; cw.run += dt; moved = true;
  if (before < .1) { S.step(-.5) } if (before < 1.4 && cw.run >= 1.4) S.step(-.9);
  if (cw.run >= 3.4) { if (g.doorL) { S.bang(-.9); g.power -= 5 + g.n; cw.run = 0; cw.stage = rnd(2) } else return scare('cowboy') }
 } else {
  cw.timer -= dt; if (cw.timer <= 0) { cw.timer = 5.5 + Math.random(); if (g.t - cw.lastSeen > 1.5 && chance(g.ai.cowboy)) { cw.stage++; moved = true; if (cw.stage >= 3) { cw.run = .01 } if (G.cams && camRoom === 'partyRoom') burst() } }
 }
 if (moved) placeAll();
 if (Math.random() < .003 && !G.cams) S.laugh(Math.random() * 2 - 1);
 hud();
}
function scare(who) {
 const g = G; if (g.over) return; g.over = true; clearMid(); clearInterval(tickT); stopHum(); setCams(false); $('#call').classList.add('hidden');
 $('#hudL').classList.add('hidden');
 scareWho = who; scareT = 0; const j = johns[who]; j.face('scream'); j.root.visible = true;
 L.office.intensity = baseI.office * 1.4; yawT = yaw; S.scare(); if (navigator.vibrate) try { navigator.vibrate(500) } catch (e) { }
 const lines = { bj: ['Big John got you. He just wanted a hug.', 'Big John: “Pizza time.”', 'Big John came through the left door.'], party: ['Jumbo Janice got you. She just wanted a jumbo hug.', 'Jumbo Janice came through the right door.'], chef: ['Johnny Johnson got you. You’re on the menu now.', 'Johnny Johnson came through the right door.'], cowboy: ['Jeff ran in. Should have watched the Party Room.', 'Jeff got you. Classic Jeff.'] };
 if (g.out) lines.bj = ['The power ran out and Big John found you in the dark.'];
 setTimeout(() => { mode = 'dead'; $('#dead').classList.remove('hidden'); const l = lines[who]; $('#deadTxt').textContent = l[rnd(l.length)] }, save.soft ? 1000 : 1500);
}
function win() {
 const g = G; g.over = true; clearMid(); clearInterval(tickT); stopHum(); setCams(false); S.chime(); mode = 'six';
 if (g.n >= save.night && g.n < 6) save.night = g.n + 1; if (g.n === 5) save.stars = Math.max(save.stars, 1); if (g.n === 6) save.stars = 2; LS.set('bj_5n2', save);
 $('#six').classList.remove('hidden');
 $('#sixTxt').textContent = g.n === 5 ? 'You survived all five nights. Big John is… proud? Night 6 is now open.' : g.n === 6 ? 'You beat Night 6. Nobody beats Night 6.' : `Night ${g.n} survived. ${['', 'Not bad for a first shift.', 'Jumbo Janice is sulking.', 'Jeff wants a rematch.', 'One more night.'][g.n] || ''}`;
 $('#nextN').textContent = g.n >= 6 ? 'Play Night 6 again' : 'Night ' + (g.n + 1); $('#nextN').dataset.n = Math.min(g.n + 1, 6);
}
function begin(n, resume) {
 A(); if (ac && ac.state === 'suspended') ac.resume();
 ['menu', 'dead', 'six', 'crew'].forEach(x => $('#' + x).classList.add('hidden')); $('#hudL').classList.remove('hidden'); $('#playUI').classList.remove('hidden');
 for (const j of Object.values(johns)) { scene.add(j.root); j.root.scale.setScalar(1) }
 newNight(n);
 if (resume) { Object.assign(G, { t: resume.t, power: resume.power, doorL: resume.doorL, doorR: resume.doorR, ai: resume.ai, hourShown: resume.hourShown, m: resume.m, cow: resume.cow }); G.cow.lastSeen = -9; G.t -= 0; placeAll(); for (const s of ['L', 'R']) G.doorAnim[s] = G['door' + s] ? 1 : 0 }
 clearMid(); setCams(false); yaw = yawT = 0; scareWho = null; mode = 'intro';
 $('#introN').textContent = 'Night ' + n; $('#introT').textContent = resume ? `${Math.floor(G.t / HOUR) || 12}:00 AM · Power ${Math.ceil(G.power)}%` : '12:00 AM'; $('#intro').classList.remove('hidden'); hud();
 setTimeout(() => { $('#intro').classList.add('hidden'); mode = 'play'; startHum(); if (!resume) startCall(n); let last = performance.now(); clearInterval(tickT); tickT = setInterval(() => { const now = performance.now(); tick(Math.min(.25, (now - last) / 1000)); last = now }, 100) }, 2400);
}

/* ---------- main menu scene ---------- */
const menuScene = new THREE.Scene(); menuScene.background = new THREE.Color(0x030102); menuScene.fog = new THREE.Fog(0x030102, 4, 14);
const mfloor = new THREE.Mesh(new THREE.PlaneGeometry(30, 30), new THREE.MeshLambertMaterial({ color: 0x151012 })); mfloor.rotation.x = -Math.PI / 2; menuScene.add(mfloor);
const mJohns = { bj: makeJohn('bj'), party: makeJohn('party'), chef: makeJohn('chef'), cowboy: makeJohn('cowboy') };
mJohns.bj.root.position.set(1.1, 0, 0); mJohns.party.root.position.set(-1.4, 0, -2.2); mJohns.chef.root.position.set(2.9, 0, -2.6); mJohns.cowboy.root.position.set(-3.2, 0, -3.2);
for (const j of Object.values(mJohns)) menuScene.add(j.root);
const mTarget = new THREE.Object3D(); mTarget.position.set(1.1, 2.1, 0); menuScene.add(mTarget);
const mSpot = new THREE.SpotLight(0xffe0c0, 60, 14, .5, .6, 1.2); mSpot.position.set(1.4, .6, 3); mSpot.target = mTarget; menuScene.add(mSpot);
const mFill = new THREE.PointLight(0xff3050, 3, 6, 1.5); mFill.position.set(2.5, 2.4, 1.5); menuScene.add(mFill);
const mBack = new THREE.PointLight(0x8a1030, 6, 10, 1.5); mBack.position.set(0, 3, -4); menuScene.add(mBack);
menuScene.add(new THREE.AmbientLight(0x404060, .25));
let menuView = 'title';
function menuUI() {
 $('#bCont').textContent = `Continue: Night ${save.night}`; $('#bCont').classList.toggle('hidden', save.night <= 1); $('#bSix').classList.toggle('hidden', save.stars < 1);
 $('#stars').textContent = save.stars ? '★'.repeat(save.stars) : '';
 const ms = midSave(); $('#bResume').classList.toggle('hidden', !ms); if (ms) $('#bResume').textContent = `Resume Night ${ms.n} (${Math.floor(ms.t / HOUR) || 12} AM)`; $('#bScare').textContent = 'Jump scares: ' + (save.soft ? 'softer' : 'full');
}
function toMenu() { clearInterval(tickT); stopHum(); G = null; mode = 'menu'; menuView = 'title'; ['dead', 'six', 'intro', 'crew', 'playUI'].forEach(x => $('#' + x).classList.add('hidden')); $('#menu').classList.remove('hidden'); setCamsOff(); menuUI() }
function setCamsOff() { $('#camUI').classList.add('hidden'); $('#stage').classList.remove('camview') }
$('#bNew').onclick = () => { if ((save.night > 1 || midSave()) && !confirm('Start again from Night 1? Your progress will reset.')) return; clearMid(); save.night = 1; LS.set('bj_5n2', save); begin(1) };
$('#bCont').onclick = () => begin(save.night);
$('#bResume').onclick = () => { const ms = midSave(); if (ms) begin(ms.n, ms) }; $('#bSix').onclick = () => begin(6);
$('#bScare').onclick = () => { save.soft = !save.soft; LS.set('bj_5n2', save); menuUI() };
$('#bCrew').onclick = () => { menuView = 'crew'; $('#menu').classList.add('hidden'); $('#crew').classList.remove('hidden') };
$('#crewBack').onclick = () => { menuView = 'title'; $('#crew').classList.add('hidden'); $('#menu').classList.remove('hidden') };
$('#bFull').onclick = async () => { const st = $('#stage'); try { if (document.fullscreenElement) await document.exitFullscreen(); else { await (st.requestFullscreen || st.webkitRequestFullscreen).call(st); try { await screen.orientation.lock('landscape') } catch (e) { } } } catch (e) { } };
if (!(document.fullscreenEnabled || document.webkitFullscreenEnabled)) $('#bFull').classList.add('hidden');
$('#toTitle').onclick = toMenu; $('#toTitle2').onclick = toMenu;
$('#pauseOut').onclick = () => { saveMid(); toMenu() }; $('#retry').onclick = () => begin(G.n); $('#nextN').onclick = e => begin(+e.target.dataset.n);

/* ---------- render loop ---------- */
const clock = new THREE.Timer(); let flick = 0, frame = 0;
function render(ts) {
 requestAnimationFrame(render); clock.update(ts); if (document.hidden) return;
 const dt = Math.min(.05, clock.getDelta()), t = clock.getElapsed(); frame++;
 if (mode === 'menu') {
  const crew = menuView === 'crew';
  const tx = crew ? 0 : Math.sin(t * .15) * .4 + .3, tz = crew ? 7.5 : 3.6, ty = crew ? 1.7 : 2.25;
  menuCam.position.lerp(new THREE.Vector3(tx, ty, tz), .04); menuCam.lookAt(crew ? 0 : .9, crew ? 1.3 : 2.2, crew ? -1.5 : 0);
  mSpot.intensity = (Math.random() < .03 ? 6 : 60) * (crew ? 1.4 : 1); mSpot.angle = crew ? 1 : .5; mSpot.position.set(crew ? 0 : 1.4, crew ? 4 : .6, crew ? 6 : 3); mTarget.position.set(crew ? 0 : mJohns.bj.root.position.x, crew ? 1.2 : 2.1, 0);
  const j = mJohns.bj; j.head.rotation.y = Math.sin(t * .7) * .12 + (Math.random() < .01 ? .4 : 0); j.head.rotation.z = Math.random() < .02 ? .25 : j.head.rotation.z * .9;
  if (frame % 40 === 0) j.face(Math.random() < .35 ? 'creepy' : 'normal');
  for (const [k, m] of Object.entries(mJohns)) if (k !== 'bj') { m.head.rotation.y = Math.sin(t * .5 + k.length) * .2; m.face('creepy') }
  if (crew) { mJohns.bj.root.position.lerp(new THREE.Vector3(-.9, 0, 0), .05); mJohns.party.root.position.lerp(new THREE.Vector3(-2.7, 0, 0), .05); mJohns.chef.root.position.lerp(new THREE.Vector3(.9, 0, 0), .05); mJohns.cowboy.root.position.lerp(new THREE.Vector3(2.7, 0, 0), .05) }
  else { mJohns.bj.root.position.lerp(new THREE.Vector3(1.1, 0, 0), .05); mJohns.party.root.position.lerp(new THREE.Vector3(-1.4, 0, -2.2), .05); mJohns.chef.root.position.lerp(new THREE.Vector3(2.9, 0, -2.6), .05); mJohns.cowboy.root.position.lerp(new THREE.Vector3(-3.2, 0, -3.2), .05) }
  renderer.toneMappingExposure = 1.1; renderer.render(menuScene, menuCam);
  if (frame % 3 === 0) staticFrame(); return;
 }
 if (!G) return;
 // lights flicker
 flick -= dt; if (flick < 0) { flick = Math.random() * 2; }
 const dim = G.out ? 0 : 1;
 L.dining.intensity = baseI.dining * (Math.random() < .02 ? .2 : 1) * dim; L.kitchen.intensity = baseI.kitchen * (Math.random() < .04 ? .1 : 1) * dim;
 L.stage.intensity = baseI.stage * dim; L.wh.intensity = baseI.wh * dim; L.eh.intensity = baseI.eh * dim; L.party.intensity = baseI.party * dim; L.backstage.intensity = baseI.backstage * dim;
 L.office.intensity = scareWho ? baseI.office * 1.5 : G.out ? (G.outPhase === 1 ? 0 : 0) : baseI.office * (Math.random() < .01 ? .4 : 1);
 L.doorL.intensity = G.lightL ? 12 : 0; L.doorR.intensity = G.lightR ? 12 : 0;
 amb.intensity = G.out ? .06 : .35; hemi.intensity = G.out ? .03 : .25;
 world.ovenGlow.material.color.setHSL(.06, 1, .35 + Math.random() * .1);
 if (!G.out) world.fan.rotation.z -= dt * 25;
 // doors slide
 for (const s of ['L', 'R']) { const want = G['door' + s] ? 1 : 0; G.doorAnim[s] += (want - G.doorAnim[s]) * Math.min(1, dt * 14); world['door' + s].position.y = 3.7 - G.doorAnim[s] * 2.45 }
 // animatronic twitches
 for (const j of Object.values(johns)) { j.twitch(t + j.kind.length); if (Math.random() < .004) j.head.rotation.y = (Math.random() - .5) * .8; j.head.rotation.y *= .995 }
 // power out: Big John's eyes blink in the doorway
 if (G.out && G.outPhase === 1) { johns.bj.face(Math.sin(t * 9) > 0 ? 'creepy' : 'normal') }
 if (scareWho) {
  scareT += dt; const j = johns[scareWho]; const dir = new THREE.Vector3(-Math.sin(yaw), 0, -Math.cos(yaw)); scareLight.intensity = 6; scareLight.position.copy(officeCam.position).addScaledVector(dir, .3);
  const d = Math.max(1.0, 2.2 - scareT * 4.5); const p = officeCam.position.clone().addScaledVector(dir, d); j.root.position.set(p.x, 1.65 - 2.4 + Math.sin(scareT * 40) * .03, p.z);
  j.root.lookAt(officeCam.position.x, j.root.position.y, officeCam.position.z); j.head.rotation.x = -.15 + Math.sin(scareT * 30) * .05;
  officeCam.position.x = (Math.random() - .5) * .06 * (save.soft ? .3 : 1); officeCam.position.y = 1.65 + (Math.random() - .5) * .06 * (save.soft ? .3 : 1);
 } else { officeCam.position.set(0, 1.65, 1.9); scareLight.intensity = 0 }
 yaw += (yawT - yaw) * Math.min(1, dt * 6);
 if (!G.cams || scareWho) {
  officeCam.rotation.set(0, yaw, 0); renderer.toneMappingExposure = G.out ? .5 : 1.05; renderer.render(scene, officeCam);
 } else {
  G.camGlitch = Math.max(0, G.camGlitch - dt);
  if (G.camGlitch > .6) { renderer.setClearColor(0x000000); renderer.clear(); $('#camOff').classList.remove('hidden') }
  else { $('#camOff').classList.add('hidden'); const c = camObjs[camRoom]; renderer.toneMappingExposure = 2.3; renderer.render(scene, c) }
  if (frame % 2 === 0) staticFrame();
 }
}
/* ---------- start ---------- */
buildMap(); staticFrame(); menuUI(); resize();
$('#loading').classList.add('hidden'); $('#menu').classList.remove('hidden');
render();
window.__5n = { get yaw(){return yaw}, get who(){return scareWho}, get mode(){return mode}, get G() { return G }, begin, scare, setRoom: r => { camRoom = r; camUI() }, placeAll, johns };
