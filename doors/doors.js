/* John's Doors: 100 doors through Big John's Hotel. The same game as the Roblox version, ported back line for line.
   Jeff rushes through when the lights flicker (hide in a wardrobe), Johnny Johnson's oven counts down in kitchens,
   Jumbo Janice drags you out of wardrobes if you hog them, and Big John chases you when his eyes are on the walls. */
import { THREE, makeJohn, $, LS, mobile, needWebGL, makeRenderer, tex, lam, A, soundOn, setSound, fullscreen } from '../3d-common.js';
needWebGL($('#loading'));
const { renderer, addCam } = makeRenderer($('#gl'), $('#stage'));
renderer.toneMapping = THREE.ACESFilmicToneMapping; renderer.toneMappingExposure = 1.35;
const scene = new THREE.Scene();
scene.background = new THREE.Color(0x0a0608); scene.fog = new THREE.Fog(0x0a0608, 5, 30);
const cam = new THREE.PerspectiveCamera(72, 1.6, .05, 60); cam.rotation.order = 'YXZ'; addCam(cam); scene.add(cam);
scene.add(new THREE.HemisphereLight(0x9a8070, 0x150a08, .7));
const V = (x = 0, y = 0, z = 0) => new THREE.Vector3(x, y, z);
const rnd = (a, b) => a + Math.random() * (b - a);
const pick = t => t[Math.floor(Math.random() * t.length)];
const clamp = (v, a, b) => Math.max(a, Math.min(b, v));
const H = 3.2, DOORW = 2.0, LAST = 100;
const CHASES = [[30, 35], [68, 74], [94, 99]];
const chaseAt = n => CHASES.find(c => n >= c[0] && n <= c[1]) || null;
const PAINT = ['paint_hills', 'paint_sea', 'paint_flowers', 'paint_founder'];
const TIPS = {
 jeff: ['When the lights flicker, Jeff is coming. Get in a wardrobe before he gets to you.', 'Jeff runs through every room near you. A wardrobe is the only safe place.', 'You get a few seconds of flickering. Use them to find a wardrobe.'],
 johnny: ["When an oven is ticking, turn the knob off or leave the kitchen before it dings.", "Johnny Johnson only comes out if you're still in his kitchen when the oven dings."],
 janice: ['Don\'t hog the wardrobe. Get out before the pink bar fills, or Janice will drag you out.', 'Jumbo Janice threw you out at a bad moment. Leave the wardrobe as soon as Jeff has gone past.'],
 bigjohn: ["When Big John's eyes appear on the walls, get ready to run. Don't stop for drawers.", 'In a chase, weave around the tables and keep going through the doors.']
};
const stats = LS.get('bj_doors', { best: 0, wins: 0, coins: 0, runs: 0 });

/* ================= sounds (the site's tone()/noise(), with delays and fade shapes) ================= */
function tone(f1, f2, d, type = 'square', v = .08, delay = 0) { const a = A(); if (!a || !soundOn) return; const o = a.createOscillator(), g = a.createGain(), t = a.currentTime + delay; o.type = type; o.frequency.setValueAtTime(f1, t); o.frequency.exponentialRampToValueAtTime(Math.max(20, f2), t + d); g.gain.setValueAtTime(v, t); g.gain.exponentialRampToValueAtTime(.0001, t + d); o.connect(g).connect(a.destination); o.start(t); o.stop(t + d + .03) }
function noise(d, v = .2, lp = 1500, pow = 1, delay = 0) { const a = A(); if (!a || !soundOn) return; const n = a.createBuffer(1, a.sampleRate * d, a.sampleRate), x = n.getChannelData(0); for (let i = 0; i < x.length; i++)x[i] = (Math.random() * 2 - 1) * Math.pow(1 - i / x.length, pow); const s = a.createBufferSource(); s.buffer = n; const f = a.createBiquadFilter(); f.type = 'lowpass'; f.frequency.value = lp; const g = a.createGain(); g.gain.value = v; s.connect(f).connect(g).connect(a.destination); s.start(a.currentTime + delay) }
const loops = {};
function loopStop(k) { const l = loops[k]; if (!l) return; for (const s of l.srcs) try { s.stop() } catch (e) { } delete loops[k] }
const nbuf = a => { const n = a.createBuffer(1, a.sampleRate * 2, a.sampleRate), d = n.getChannelData(0); for (let i = 0; i < d.length; i++)d[i] = Math.random() * 2 - 1; const s = a.createBufferSource(); s.buffer = n; s.loop = true; return s };
const SFX = {
 door() { noise(.35, .12, 700); tone(190, 150, .45, 'sawtooth', .025); tone(260, 210, .3, 'triangle', .02, .12) },
 slam() { noise(.3, .6, 500); tone(80, 40, .3, 'sine', .5) },
 rattle() { for (let i = 0; i < 3; i++) { noise(.06, .25, 2500, 1, i * .09); tone(900, 700, .04, 'square', .02, i * .09) } },
 unlock() { tone(1200, 1200, .05, 'square', .05); tone(900, 900, .08, 'square', .05, .07) },
 drawer() { noise(.22, .18, 1400); tone(300, 240, .12, 'triangle', .04) },
 coin() { tone(1320, 1320, .06, 'triangle', .06); tone(1760, 1760, .12, 'triangle', .06, .06) },
 key() { [1047, 1319, 1568].forEach((f, i) => tone(f, f, .12, 'triangle', .08, i * .07)) },
 batt() { tone(600, 900, .12, 'square', .04) },
 click() { tone(2200, 2000, .03, 'square', .05) },
 wardrobe() { noise(.25, .25, 500, 2); tone(110, 80, .2, 'sine', .2) },
 knob() { tone(300, 200, .1, 'square', .04) },
 tick() { tone(2400, 2400, .02, 'square', .03) },
 ding() { tone(1568, 1568, 1.4, 'sine', .15); tone(2093, 2093, 1.2, 'sine', .08, .02) },
 buzz() { tone(120, 118, .07, 'square', .03) },
 rumble() { tone(60, 40, 2.6, 'sawtooth', .06); noise(2.5, .12, 200) },
 eyes() { tone(48, 30, 1.6, 'sine', .35); tone(1800, 1500, 1.2, 'sine', .01) },
 giggle() { tone(700, 950, .09, 'triangle', .04); tone(760, 1000, .09, 'triangle', .035, .12) },
 janice() { tone(500, 200, .35, 'square', .08); noise(.3, .35, 900) },
 step(run) { noise(.2, run ? .22 : .12, 400, 3) },
 stomp(v) { noise(.25, .5 * v, 220, 3); tone(70, 40, .2, 'sine', .4 * v) },
 scare() { noise(1.3, 1, 7000); tone(900, 110, 1.2, 'sawtooth', .4); tone(1350, 180, 1.1, 'square', .2); tone(60, 40, 1, 'sine', .6) },
 win() { [523, 659, 784, 1047, 784, 1047].forEach((f, i) => tone(f, f, .8, 'triangle', .15, i * .3)) },
 creak() { tone(160, 95, 1.6, 'sawtooth', .02); noise(1.2, .05, 300) },
 humOn() {
  const a = A(); if (!a || !soundOn || loops.hum) return;
  const o = a.createOscillator(), g = a.createGain(); o.frequency.value = 60; g.gain.value = .012; o.connect(g).connect(a.destination); o.start();
  const n = nbuf(a), f = a.createBiquadFilter(), ng = a.createGain(); f.type = 'lowpass'; f.frequency.value = 200; ng.gain.value = .06; n.connect(f).connect(ng).connect(a.destination); n.start();
  loops.hum = { srcs: [o, n] };
 },
 rushOn() {
  const a = A(); if (!a || !soundOn || loops.rush) return;
  const o = a.createOscillator(), o2 = a.createOscillator(), f = a.createBiquadFilter(), g = a.createGain(); o.type = 'sawtooth'; o.frequency.value = 70; o2.type = 'square'; o2.frequency.value = 104; f.type = 'lowpass'; f.frequency.value = 500; g.gain.value = 0;
  o.connect(f); o2.connect(f); f.connect(g).connect(a.destination); o.start(); o2.start();
  const n = nbuf(a), nf = a.createBiquadFilter(), ng = a.createGain(); nf.type = 'bandpass'; nf.frequency.value = 600; nf.Q.value = .8; ng.gain.value = 0; n.connect(nf).connect(ng).connect(a.destination); n.start();
  loops.rush = { srcs: [o, o2, n], g, ng, o };
 },
 rushNear(d) { const l = loops.rush; if (!l) return; const a = A(), k = clamp(1 - d / 28, 0, 1); l.g.gain.setTargetAtTime(.25 * k * k, a.currentTime, .05); l.ng.gain.setTargetAtTime(.9 * k * k, a.currentTime, .05); l.o.frequency.setTargetAtTime(60 + k * 50, a.currentTime, .1) },
 chaseOn() {
  const a = A(); if (!a || !soundOn || loops.chase) return;
  const c1 = a.createOscillator(), c2 = a.createOscillator(), cl = a.createBiquadFilter(), cg = a.createGain(); c1.type = c2.type = 'sawtooth'; c1.frequency.value = 55; c2.frequency.value = 58.3; cl.type = 'lowpass'; cl.frequency.value = 400; cg.gain.value = 0;
  c1.connect(cl); c2.connect(cl); cl.connect(cg).connect(a.destination); c1.start(); c2.start(); cg.gain.setTargetAtTime(.09, a.currentTime, .4);
  loops.chase = { srcs: [c1, c2] };
 },
 stopLoops() { for (const k of Object.keys(loops)) loopStop(k) }
};

/* ================= textures ================= */
const loader = new THREE.TextureLoader(); const TEX = {};
for (const n of ['hotel_wall', 'hotel_carpet', 'hotel_wood', 'hotel_tile', ...PAINT]) { const t = loader.load(n + '.jpg'); t.colorSpace = THREE.SRGBColorSpace; t.anisotropy = 4; TEX[n] = t }
const repTex = {};
function rep(name, u, v) { const k = name + u.toFixed(2) + 'x' + v.toFixed(2); if (!repTex[k]) { const t = TEX[name].clone(); t.wrapS = t.wrapT = THREE.RepeatWrapping; t.repeat.set(u, v); if (t.image) t.needsUpdate = true; repTex[k] = t } return repTex[k] }
const matCache = {};
const M = (c, o) => { const k = c + JSON.stringify(o || {}); return matCache[k] || (matCache[k] = lam(c, o)) };
const wallMat = len => { const n = Math.max(1, Math.round(len / 2.5)); return matCache['w' + n] || (matCache['w' + n] = lam(0xffffff, { map: rep('hotel_wall', n, 1) })) };
const plaqueTex = n => tex(160, 60, (g, w, h) => { g.fillStyle = '#c8a03c'; g.fillRect(0, 0, w, h); g.fillStyle = '#281a0a'; g.font = '900 40px "Archivo Black", Impact, sans-serif'; g.textAlign = 'center'; g.textBaseline = 'middle'; g.fillText(n, w / 2, h / 2 + 2) });
const signTex = (t, bg, col, w = 600, h = 100) => tex(w, h, (g) => { g.fillStyle = bg; g.fillRect(0, 0, w, h); g.fillStyle = col; g.font = `900 ${h * .62}px "Archivo Black", Impact, sans-serif`; g.textAlign = 'center'; g.textBaseline = 'middle'; g.fillText(t, w / 2, h / 2 + 2) });
const eyesTex = tex(128, 112, (g, w, h) => { g.fillStyle = '#0b0b0b'; g.beginPath(); g.ellipse(36, 50, 18, 26, 0, 0, 7); g.ellipse(92, 50, 18, 26, 0, 0, 7); g.fill(); g.fillStyle = '#fff'; g.beginPath(); g.arc(38, 54, 6, 0, 7); g.arc(90, 54, 6, 0, 7); g.fill() });

/* ================= rooms ================= */
const world = new THREE.Group(); scene.add(world);
let rooms = {}, P, mode = 'menu', doorN = 0, roomI = 1, jeffCool = 3;
const KINDS = ['room', 'room', 'hall', 'dining', 'storage', 'room', 'hall'];
function newRoom(i) {
 const prev = rooms[i - 1], n = i - 1;
 const entryX = prev ? prev.exitX : 0, z0 = prev ? prev.z1 : 0;
 const chase = chaseAt(n + 1), preChase = !chase && !!(chaseAt(n + 2) || chaseAt(n + 3));
 let kind;
 if (n === 0) kind = 'lobby'; else if (n + 1 === LAST) kind = 'final'; else if (chase) kind = 'chase'; else if (preChase) kind = 'hall'; else if (n >= 8 && Math.random() < .16) kind = 'kitchen'; else kind = pick(KINDS);
 const w = kind === 'hall' ? rnd(4.5, 6) : kind === 'chase' ? rnd(6, 8) : kind === 'lobby' ? 14 : rnd(9, 14);
 const L = kind === 'hall' ? rnd(16, 24) : kind === 'chase' ? rnd(28, 36) : kind === 'lobby' ? 14 : rnd(9, 15);
 const cx = entryX + rnd(-(w / 2 - 1.8), w / 2 - 1.8), x0 = cx - w / 2, x1 = cx + w / 2, z1 = z0 - L;
 const exitX = rnd(x0 + 1.8, x1 - 1.8);
 const f = new THREE.Group(); world.add(f);
 const r = { i, n, kind, x0, x1, z0, z1, cx, w, L, entryX, exitX, f, boxes: [], wardrobes: [], drawers: [], lamps: [], chase: !!chase, preChase };
 const box = (x, y, z, sw, sh, sd, mat) => { const m = new THREE.Mesh(new THREE.BoxGeometry(sw, sh, sd), mat); m.position.set(x, y, z); f.add(m); return m };
 const solid = (x, y, z, sw, sh, sd, mat) => { r.boxes.push({ x0: x - sw / 2, x1: x + sw / 2, z0: z - sd / 2, z1: z + sd / 2 }); return box(x, y, z, sw, sh, sd, mat) };
 // floor, ceiling, walls
 const carpet = kind === 'kitchen' ? 'hotel_tile' : (kind === 'dining' || kind === 'storage') ? 'hotel_wood' : 'hotel_carpet', tile = carpet === 'hotel_tile' ? 2 : 3;
 const fl = new THREE.Mesh(new THREE.PlaneGeometry(w, L), lam(0xffffff, { map: rep(carpet, w / tile, L / tile) })); fl.rotation.x = -Math.PI / 2; fl.position.set(cx, 0, z0 - L / 2); f.add(fl);
 const ce = new THREE.Mesh(new THREE.PlaneGeometry(w, L), M(0x1a1618)); ce.rotation.x = Math.PI / 2; ce.position.set(cx, H, z0 - L / 2); f.add(ce);
 for (const s of [-1, 1]) solid(cx + s * (w / 2 + .1), H / 2, z0 - L / 2, .2, H, L, wallMat(L));
 const frontWall = (z, gapX) => {
  const a = x0 - .2, b = x1 + .2, g0 = gapX - DOORW / 2 - .1, g1 = gapX + DOORW / 2 + .1;
  if (g0 > a) solid((a + g0) / 2, H / 2, z, g0 - a, H, .2, wallMat(g0 - a));
  if (b > g1) solid((g1 + b) / 2, H / 2, z, b - g1, H, .2, wallMat(b - g1));
  box(gapX, (2.4 + H) / 2, z, g1 - g0, H - 2.4, .2, wallMat(1));
  for (const s of [-1, 1]) box(gapX + s * (DOORW / 2 + .05), 1.2, z, .1, 2.4, .26, M(0x3e2a1d));
 };
 frontWall(z0 - .1, entryX);
 if (n === 0) solid(entryX, 1.2, z0 - .1, DOORW, 2.4, .12, M(0x6e4628));
 frontWall(z1 + .1, exitX);
 // the exit door, hinged on its left edge
 const locked = n >= 6 && !chase && kind !== 'final' && kind !== 'lobby' && Math.random() < .2;
 const hinge = new THREE.Group(); hinge.position.set(exitX - DOORW / 2, 0, z1); f.add(hinge);
 const door = new THREE.Mesh(new THREE.BoxGeometry(DOORW, 2.4, .12), M(0x6e4628)); door.position.set(DOORW / 2, 1.2, 0); hinge.add(door);
 for (const s of [-1, 1]) for (const yy of [.7, 1.7]) { const pn = new THREE.Mesh(new THREE.BoxGeometry(.7, .7, .02), M(0x5a3820)); pn.position.set(DOORW / 2 + s * .45, yy, s * 0 + .07); hinge.add(pn); const pn2 = pn.clone(); pn2.position.z = -.07; hinge.add(pn2) }
 const knob = new THREE.Mesh(new THREE.SphereGeometry(.06, 10, 8), M(0xc8aa50)); knob.position.set(DOORW - .25, 1.1, .09); hinge.add(knob);
 const plate = new THREE.Mesh(new THREE.PlaneGeometry(.8, .3), lam(0xffffff, { map: plaqueTex(String(n + 1).padStart(4, '0')) })); plate.position.set(exitX, 2.65, z1 + .12); f.add(plate);
 r.door = { hinge, x: exitX, z: z1, open: 0, want: 0, locked };
 if (locked) { r.lockPart = box(exitX + DOORW / 2 - .25, 1.0, z1 + .12, .22, .26, .06, M(0xe6c850)) }
 r.doorBox = { x0: exitX - DOORW / 2, x1: exitX + DOORW / 2, z0: z1 - .1, z1: z1 + .1, door: true }; r.boxes.push(r.doorBox);
 // lights
 const nL = Math.max(1, Math.floor(L / 8)); r.dark = n >= 15 && !chase && kind !== 'final' && Math.random() < .15;
 for (let k = 1; k <= nL; k++) { const lz = z0 - L * (k - .5) / nL; const pn = box(cx, H - .03, lz, 1.4, .05, .7, new THREE.MeshBasicMaterial({ color: r.dark ? 0x3c3732 : 0xffe6b4 })); r.lamps.push({ p: pn, x: cx, z: lz, base: r.dark ? 0 : 1, cur: r.dark ? 0 : 1 }) }
 // furniture
 const wardrobe = (side, z) => {
  const x = side < 0 ? x0 + .5 : x1 - .5; solid(x, 1.2, z, .9, 2.4, 1.4, M(0x5a3a22));
  for (const s of [-1, 1]) box(x - side * .46, 1.2, z + s * .35, .02, 2.2, .66, M(0x6e4a2c)); box(x - side * .48, 1.2, z, .03, 2.2, .02, M(0x1e140c));
  r.wardrobes.push({ x, z, side, outX: x - side * 1.1 });
 };
 const dresser = (side, z, contents) => {
  const x = side < 0 ? x0 + .35 : x1 - .35; solid(x, .45, z, .6, .9, 1.2, M(0x785030));
  const fronts = []; for (let k = 0; k < 2; k++) fronts.push(box(x - side * .31, .25 + k * .4, z, .03, .3, 1.05, M(0x8c5f3a)));
  r.drawers.push({ x, z, side, fronts, opened: false, contents });
 };
 const table = (x, z, hats) => {
  solid(x, .38, z, 1.8, .76, 1, M(0x3e2a1d)); box(x, .78, z, 1.9, .06, 1.1, M(0xececec));
  if (hats) for (let k = -1; k <= 1; k++) { const c = new THREE.Mesh(new THREE.CylinderGeometry(.06, .06, .22, 10), M(pick([0xff3d7f, 0x3dd1ff, 0xffd23f, 0x7cff6b]))); c.position.set(x + k * .5, .92, z); f.add(c) }
 };
 const poster = (side, z, name) => { const m = new THREE.Mesh(new THREE.PlaneGeometry(1.28, 1.0), lam(0xffffff, { map: TEX[name] })); m.position.set(side < 0 ? x0 + .01 : x1 - .01, 1.85, z); m.rotation.y = side < 0 ? Math.PI / 2 : -Math.PI / 2; f.add(m) };
 let wantWardrobe = false;
 if (n >= 4 && !chase && !preChase && kind !== 'final' && jeffCool <= 0 && Math.random() < .14 + n * .002) { r.jeff = true; jeffCool = 3; wantWardrobe = true } else jeffCool--;
 let keyPlaced = false;
 const contents = () => { if (locked && !keyPlaced) { keyPlaced = true; return { key: true } } const q = Math.random(); return q < .45 ? { coins: 3 + Math.floor(Math.random() * 10) } : q < .65 ? { batt: .35 } : {} };
 if (kind === 'lobby') {
  solid(cx, .55, z0 - 9, 5, 1.1, 1.2, M(0x5a1e1e));
  const sign = new THREE.Mesh(new THREE.PlaneGeometry(6, 1), new THREE.MeshBasicMaterial({ map: signTex("BIG JOHN'S HOTEL", '#1d1416', '#ff4d66') })); sign.position.set(cx, 2.6, z0 - 13.88); f.add(sign);
  poster(-1, z0 - 6, 'paint_founder'); poster(1, z0 - 6, 'paint_hills');
  solid(cx - 4.5, .55, z0 - 9, .8, 1.1, 3, M(0x50321e));
  for (const px of [x0 + .6, x1 - .6]) { const pot = new THREE.Mesh(new THREE.CylinderGeometry(.3, .3, .5, 12), M(0x8a5a32)); pot.position.set(px, .25, z0 - 12.5); f.add(pot); const leaf = new THREE.Mesh(new THREE.SphereGeometry(.45, 12, 10), M(0x3f7a3a)); leaf.position.set(px, .9, z0 - 12.5); f.add(leaf) }
  const statue = makeJohn('bj'); statue.root.scale.setScalar(1.1); statue.root.position.set(cx + 4.5, 0, z0 - 4); statue.root.rotation.y = -Math.PI / 2; statue.arms[0].rotation.x = -.3; statue.arms[1].rotation.x = -2.6; f.add(statue.root);
  r.boxes.push({ x0: cx + 4, x1: cx + 5, z0: z0 - 4.5, z1: z0 - 3.5 });
  wardrobe(-1, z0 - 4); dresser(-1, z0 - 9, { coins: 5 });
 } else if (kind === 'room') {
  const bs = Math.random() < .5 ? -1 : 1;
  solid(bs < 0 ? x0 + 1.1 : x1 - 1.1, .3, z0 - L * .35, 2, .6, 2.4, M(0x961e28)); box(bs < 0 ? x0 + 1.1 : x1 - 1.1, .65, z0 - L * .35 - .9, 1.6, .2, .5, M(0xf0ece4));
  dresser(-bs, z0 - L * .3, contents());
  if (Math.random() < .7 || wantWardrobe) wardrobe(bs, z0 - L * .75);
  if (Math.random() < .4) wardrobe(-bs, z0 - L * .72);
  if (Math.random() < .5) dresser(bs, z0 - L * .55, contents());
  poster(-bs, z0 - L * .5, pick(PAINT));
 } else if (kind === 'hall') {
  for (let k = 1; k <= Math.floor(L / 6); k++) poster(k % 2 === 0 ? -1 : 1, z0 - k * 5.5, pick(PAINT));
  if (wantWardrobe || Math.random() < .6) wardrobe(Math.random() < .5 ? -1 : 1, z0 - L * rnd(.3, .7));
  if (locked || Math.random() < .4) dresser(Math.random() < .5 ? -1 : 1, z0 - L * rnd(.2, .5), contents());
 } else if (kind === 'dining') {
  const nt = 2 + Math.floor(Math.random() * 3); for (let k = 1; k <= nt; k++) table(cx + rnd(-w / 2 + 1.5, w / 2 - 1.5), z0 - L * k / 5, true);
  wardrobe(-1, z0 - L * .6); if (wantWardrobe || Math.random() < .5) wardrobe(1, z0 - L * .4);
  dresser(1, z0 - L * .8, contents());
  const cz = z0 - L / 2, gold = lam(0xd8b04a, { emissive: 0x201000 });
  const hub = new THREE.Mesh(new THREE.SphereGeometry(.18, 12, 10), gold); hub.position.set(cx, H - .5, cz); f.add(hub); box(cx, H - .2, cz, .04, .4, .04, gold);
  for (let a = 0; a < 6; a++) { const ang = a / 6 * Math.PI * 2; const b = new THREE.Mesh(new THREE.SphereGeometry(.09, 8, 6), new THREE.MeshBasicMaterial({ color: 0xfff2c8 })); b.position.set(cx + Math.cos(ang) * .45, H - .55, cz + Math.sin(ang) * .45); f.add(b) }
  poster(-1, z0 - L * .3, pick(PAINT)); poster(1, z0 - L * .75, pick(PAINT));
 } else if (kind === 'storage') {
  for (let k = 1; k <= Math.floor(L / 3); k++) { const s = k % 2 === 0 ? -1 : 1; const sx = s < 0 ? x0 + .4 : x1 - .4; solid(sx, 1, z0 - k * 3, .7, 2, 1.8, M(0x3e2a1d)); for (let b2 = 0; b2 < 2; b2++) box(sx, .7 + b2 * .9, z0 - k * 3 + rnd(-.4, .4), .5, .35, .5, M(0xbe9664)) }
  dresser(-1, z0 - L * .9, contents()); dresser(1, z0 - L * .5, contents());
  if (wantWardrobe) wardrobe(Math.random() < .5 ? -1 : 1, z0 - L * .7);
 } else if (kind === 'kitchen') {
  for (let k = 1; k <= Math.floor(L / 3); k++) solid(x1 - .45, .47, z0 - k * 2.6, .8, .95, 2.4, M(0x7d8088));
  solid(x0 + .55, .8, z0 - L * .5, 1, 1.6, 2, M(0x333333));
  r.ovenGlow = box(x0 + 1.06, .8, z0 - L * .5, .02, .5, 1.2, new THREE.MeshBasicMaterial({ color: 0x3c140a }));
  r.ovenKnob = { x: x0 + 1.1, z: z0 - L * .5 + .7, p: box(x0 + 1.07, 1.35, z0 - L * .5 + .7, .08, .14, .14, new THREE.MeshBasicMaterial({ color: 0xc82828 })) };
  r.oven = n >= 8 && Math.random() < .6; r.ovenT = 14;
  dresser(1, z0 - L * .85, contents());
  if (wantWardrobe) wardrobe(-1, z0 - L * .2);
 } else if (kind === 'chase') {
  for (let k = 1; k <= Math.floor(L / 6); k++) table(cx + (k % 2 === 0 ? -1 : 1) * rnd(w * .12, w * .28), z0 - k * 5.5 - rnd(-1, 1), false);
  for (let k = 1; k <= Math.floor(L / 3); k++) box(cx + Math.sin(k) * w * .3, .03, z0 - k * 3, .4, .02, .4, new THREE.MeshBasicMaterial({ color: 0x78c8ff }));
 } else if (kind === 'final') {
  const sign = new THREE.Mesh(new THREE.PlaneGeometry(3.5, .5), new THREE.MeshBasicMaterial({ map: signTex('WAY OUT', '#006633', '#c8ffdc', 400, 60) })); sign.position.set(exitX, 2.85, z1 + .3); f.add(sign);
 }
 if (locked && !keyPlaced) dresser(Math.random() < .5 ? -1 : 1, z0 - L * .5, { key: true });
 // Big John's eyes on the walls before a chase
 if (preChase || chase) for (let k = 0; k < (chase ? 6 : 3); k++) {
  const s = Math.random() < .5 ? -1 : 1; const e = new THREE.Mesh(new THREE.PlaneGeometry(.8, .7), new THREE.MeshBasicMaterial({ map: eyesTex, transparent: true }));
  e.position.set(s < 0 ? x0 + .015 : x1 - .015, rnd(.8, 2.6), z0 - rnd(1, L - 1)); e.rotation.y = s < 0 ? Math.PI / 2 : -Math.PI / 2; f.add(e);
 }
 rooms[i] = r; return r;
}
function dispose(g) { g.traverse(o => { if (o.geometry) o.geometry.dispose() }); world.remove(g) }
function clearRooms() { for (const k of Object.keys(rooms)) dispose(rooms[k].f); rooms = {} }
function roomAt(z) { for (const k of Object.keys(rooms)) { const r = rooms[k]; if (z <= r.z0 && z > r.z1) return [r, +k] } return [null, null] }

/* ================= lights: a few real lights moved to the nearest lamps ================= */
const NL = mobile ? 4 : 6; const pls = []; for (let i = 0; i < NL; i++) { const l = new THREE.PointLight(0xffd6aa, 0, 15, 1.2); scene.add(l); pls.push(l) }
const torch = new THREE.SpotLight(0xfff6e0, 0, 22, .45, .5, 1.2); cam.add(torch); torch.position.set(.15, -.12, 0); torch.target.position.set(0, -.1, -1); cam.add(torch.target);
function placeLights() {
 const all = []; for (let k = roomI - 1; k <= roomI + 1; k++) { const r = rooms[k]; if (r) for (const lp of r.lamps) all.push(lp) }
 all.sort((a, b) => Math.hypot(a.x - P.x, a.z - P.z) - Math.hypot(b.x - P.x, b.z - P.z));
 pls.forEach((l, i) => { const lp = all[i]; if (lp) { l.position.set(lp.x, H - .3, lp.z); l.intensity = 12 * lp.cur } else l.intensity = 0 });
 for (const lp of all) lp.p.material.color.setHex(lp.cur > .5 ? 0xffe6b4 : lp.cur > .05 ? 0x8a7a60 : 0x3c3732);
}
function lampsAround(fn) { for (let k = roomI - 2; k <= roomI + 1; k++) { const r = rooms[k]; if (r) r.lamps.forEach(lp => fn(lp, r)) } }

/* ================= the hotel's staff ================= */
const mk = (kind, s, face) => { const j = makeJohn(kind); if (s !== 1) j.root.scale.multiplyScalar(s); j.face(face); j.root.visible = false; scene.add(j.root); return j };
const jeff = mk('cowboy', 1, 'scream'), bigjohn = mk('bj', 1.25, 'creepy'), johnny = mk('chef', 1, 'scream'), janice = mk('party', 1, 'creepy');
const arms = (j, l, r) => { j.arms[0].rotation.x = l; j.arms[1].rotation.x = r };
let rush = null, chase = null, janiceT = 0, shake = 0;

/* ================= HUD ================= */
let hN = 0; function hint(t, secs = 3) { const my = ++hN; $('#hint').textContent = t; $('#hint').classList.add('on'); setTimeout(() => { if (hN === my) $('#hint').classList.remove('on') }, secs * 1000) }
const show = (id, on) => $('#' + id).classList.toggle('hidden', !on);
const cards = ['menu', 'who', 'paused', 'dead', 'won'];
const card = id => cards.forEach(c => show(c, c === id));
let locked = false;
const stageEl = $('#stage');
const freeMouse = () => { if (document.pointerLockElement) document.exitPointerLock() };

/* ================= death and winning ================= */
const saveStats = () => LS.set('bj_doors', stats);
let deathT = null;
function die(who, why) {
 if (mode !== 'play') return;
 mode = 'dead'; freeMouse(); show('hud', false); show('touch', false); show('slits', false); $('#pink').style.opacity = 0; SFX.stopLoops(); SFX.scare();
 const pj = { jeff, johnny, janice }[who] || bigjohn; pj.root.visible = true; pj.face('scream');
 deathT = { pj, t: 0, pos: cam.position.clone(), yaw: P.yaw };
 const fx = $('#fx'); [[0, '#fff', .9], [100, '#c8102e', .7], [250, '#000', .4], [550, '#000', 1]].forEach(([ms, c, o]) => setTimeout(() => { fx.style.background = c; fx.style.opacity = o }, ms));
 stats.best = Math.max(stats.best, doorN); stats.coins += P.coins; saveStats();
 const names = { jeff: 'Jeff', johnny: 'Johnny Johnson', janice: 'Jumbo Janice', bigjohn: 'Big John' };
 setTimeout(() => { fx.style.opacity = 0; $('#deadT').textContent = `Door ${doorN} · ${names[who]} got you.` + (why ? ' ' + why : ''); $('#deadTip').textContent = pick(TIPS[who]); $('#deadBest').textContent = 'Best: Door ' + stats.best; card('dead') }, 1400);
}
function win() {
 mode = 'won'; freeMouse(); show('hud', false); show('touch', false); SFX.stopLoops(); SFX.win();
 stats.best = LAST; stats.wins++; stats.coins += P.coins; saveStats();
 $('#wonT').textContent = `You got through all 100 doors of Big John's Hotel with ${P.coins} gold coins. Big John says: come back soon. He means it.`; card('won');
}

/* ================= events ================= */
function startRush() { rush = { phase: 'flicker', t: rnd(2.6, 3.6) }; SFX.rumble(); shake = 3.2 }
function rushPath() {
 const path = [], from = Math.max(1, roomI - 2), first = rooms[from];
 path.push(V(first.entryX, 0, first.z0 + .5));
 for (let k = from; k <= roomI + 1; k++) { const r = rooms[k]; if (r) { path.push(V(r.cx, 0, (r.z0 + r.z1) / 2)); path.push(V(r.exitX, 0, r.z1 - .3)) } }
 return path;
}
function rushStep(dt, t) {
 if (!rush) return;
 if (rush.phase === 'flicker') {
  rush.t -= dt; lampsAround(lp => lp.cur = Math.random() < .5 ? lp.base : lp.base * .05); if (Math.random() < .15) SFX.buzz();
  if (rush.t <= 0) { rush.phase = 'run'; rush.path = rushPath(); rush.idx = 0; rush.x = rush.path[0].x; rush.z = rush.path[0].z; jeff.root.visible = true; jeff.face('scream'); SFX.rushOn() }
 } else {
  const tgt = rush.path[rush.idx + 1];
  if (!tgt) { jeff.root.visible = false; rush = null; loopStop('rush'); lampsAround(lp => { lp.base *= .25; lp.cur = lp.base }); hint("He's gone. For now.", 2); return }
  const dx = tgt.x - rush.x, dz = tgt.z - rush.z, d = Math.hypot(dx, dz), step = 26 * dt;
  if (d <= step) { rush.x = tgt.x; rush.z = tgt.z; rush.idx++ } else { rush.x += dx / d * step; rush.z += dz / d * step }
  const sw = Math.sin(t * 30);
  jeff.root.position.set(rush.x, Math.abs(sw) * .1, rush.z); jeff.root.rotation.set(.5, Math.atan2(dx, dz), 0, 'YXZ'); arms(jeff, -1.2 - sw * .4, -1.2 + sw * .4);
  lampsAround(lp => lp.cur = Math.random() < .7 ? lp.base : 0);
  shake = .6; SFX.rushNear(Math.hypot(rush.x - P.x, rush.z - P.z));
  if (!P.hidden && Math.abs(rush.z - P.z) < 1.6) die('jeff', 'Jeff ran right through the room you were in.');
 }
}
function startChase(r) {
 const back = rooms[roomI - 1] || r;
 chase = { x: back.entryX, z: back.z0 - .5, trail: [V(P.x, 0, P.z)], speed: 4.9, endN: chaseAt(doorN + 1)[1], stepT: 0 };
 bigjohn.root.visible = true; bigjohn.face('creepy'); hint('RUN!', 2); shake = 1.2; SFX.chaseOn();
}
function chaseStep(dt, t) {
 if (!chase) return;
 const last = chase.trail[chase.trail.length - 1]; if (Math.hypot(last.x - P.x, last.z - P.z) > .8) chase.trail.push(V(P.x, 0, P.z));
 chase.speed = Math.min(5.6, chase.speed + dt * .02);
 let step = chase.speed * dt;
 while (step > 0 && chase.trail.length) { const tp = chase.trail[0], dx = tp.x - chase.x, dz = tp.z - chase.z, d = Math.hypot(dx, dz); if (d <= step) { chase.x = tp.x; chase.z = tp.z; step -= d; chase.trail.shift() } else { chase.x += dx / d * step; chase.z += dz / d * step; chase.yaw = Math.atan2(dx, dz); step = 0 } }
 const dx = P.x - chase.x, dz = P.z - chase.z;
 if (!chase.trail.length) { const d = Math.hypot(dx, dz); if (d > 0) { chase.x += dx / d * Math.min(d, chase.speed * dt); chase.z += dz / d * Math.min(d, chase.speed * dt) } chase.yaw = Math.atan2(dx, dz) }
 const sw = Math.sin(t * 11);
 chase.stepT -= dt; if (chase.stepT <= 0) { chase.stepT = .42; SFX.stomp(clamp(1 - Math.hypot(P.x - chase.x, P.z - chase.z) / 20, .15, 1)) }
 bigjohn.root.position.set(chase.x, Math.abs(sw) * .08, chase.z); bigjohn.root.rotation.y = chase.yaw || 0; arms(bigjohn, -1.5 + sw * .3, -1.5 - sw * .3);
 const d = Math.hypot(P.x - chase.x, P.z - chase.z); $('#vig').style.opacity = clamp(1 - d / 14, 0, .9);
 shake = Math.max(shake, .2);
 if (d < 1.2) die('bigjohn');
}
function enterRoom(r) {
 if (r.jeff && !r.jeffDone) { r.jeffDone = true; setTimeout(() => { if (mode === 'play' && !rush && !chase) startRush() }, rnd(600, 2500)) }
 if (r.kind === 'kitchen' && r.oven && !r.ovenStarted) { r.ovenStarted = true; hint('Something is ticking in the oven…', 2.5) }
 if (r.chase && !chase && doorN >= chaseAt(doorN + 1)[0] - 1) startChase(r);
 if (r.preChase && !r.eyesHint) { r.eyesHint = true; SFX.eyes(); hint("Big John's eyes are on the walls…", 2.5) }
}
function ovenStep(dt, t) {
 for (const r of Object.values(rooms)) if (r.ovenStarted && r.oven) {
  r.ovenT -= dt; r.tickT = (r.tickT || 0) - dt; if (r.tickT <= 0) { r.tickT = Math.max(.12, r.ovenT / 14 * .8); SFX.tick() }
  r.ovenGlow.material.color.setRGB(1, (90 + (Math.sin(t * (16 - r.ovenT)) + 1) * 40) / 255, 30 / 255);
  if (r.ovenT <= 0) {
   r.oven = false; r.ovenGlow.material.color.setHex(0x3c140a); SFX.ding();
   if (P.z <= r.z0 && P.z > r.z1) { johnny.root.visible = true; johnny.root.position.set(r.x0 + 1.4, 0, (r.z0 + r.z1) / 2); johnny.root.rotation.y = Math.PI / 2; die('johnny', 'The oven dinged with you still in the kitchen.') }
   else hint('Ding! Good thing you left.', 2);
  }
 }
}

/* ================= interaction ================= */
function interactables() {
 const list = [];
 for (let k = roomI - 1; k <= roomI + 1; k++) { const r = rooms[k]; if (!r) continue;
  for (const wd of r.wardrobes) list.push({ kind: 'wardrobe', x: wd.outX, z: wd.z, obj: wd, r });
  for (const dr of r.drawers) if (!dr.opened) list.push({ kind: 'drawer', x: dr.x - dr.side * .8, z: dr.z, obj: dr, r });
  if (r.oven && r.ovenStarted) list.push({ kind: 'oven', x: r.ovenKnob.x + .6, z: r.ovenKnob.z, obj: r, r });
  if (r.door.locked) list.push({ kind: 'lock', x: r.door.x, z: r.door.z + .9, obj: r, r });
 }
 return list;
}
let focus = null;
function findFocus() {
 if (P.hidden) return { kind: 'leave' };
 let best = null, bd = 1.6; const fx = -Math.sin(P.yaw), fz = -Math.cos(P.yaw);
 for (const it of interactables()) { const dx = it.x - P.x, dz = it.z - P.z, d = Math.hypot(dx, dz); if (d < bd && (d < .5 || (dx * fx + dz * fz) / d > .2)) { best = it; bd = d } }
 return best;
}
function interact() {
 if (mode !== 'play' || !focus) return; const it = focus;
 if (it.kind === 'leave') { SFX.wardrobe(); const wd = P.hidden; P.hidden = null; P.x = wd.outX; P.z = wd.z; P.yaw = wd.side < 0 ? -Math.PI / 2 : Math.PI / 2; show('slits', false); $('#pink').style.opacity = 0; show('hideM', false) }
 else if (it.kind === 'wardrobe') { SFX.wardrobe(); P.hidden = it.obj; P.hideT = 0; janiceT = 7.5 - Math.min(3.5, doorN / 28) + rnd(0, 1.5); show('slits', true); show('hideM', true); P.yaw = it.obj.side < 0 ? -Math.PI / 2 : Math.PI / 2; P.pitch = 0 }
 else if (it.kind === 'drawer') {
  const dr = it.obj; dr.opened = true; SFX.drawer(); dr.fronts.forEach(fr => fr.position.x -= dr.side * .35);
  const c = dr.contents || {};
  if (c.key) { P.keys[it.r.i] = true; show('keyB', true); SFX.key(); hint('You found a key.', 2) }
  else if (c.coins) { P.coins += c.coins; SFX.coin(); hint(`+${c.coins} gold coins`, 1.5) }
  else if (c.batt) { P.batt = Math.min(1, P.batt + c.batt); SFX.batt(); hint('Torch batteries', 1.5) }
  else hint('Empty.', 1);
 } else if (it.kind === 'oven') { SFX.knob(); it.obj.oven = false; it.obj.ovenGlow.material.color.setHex(0x3c140a); it.obj.ovenKnob.p.material.color.setHex(0x3c3c3c); hint('You turned the oven off. Phew.', 2) }
 else if (it.kind === 'lock') {
  if (P.keys[it.r.i]) { SFX.unlock(); it.r.door.locked = false; delete P.keys[it.r.i]; show('keyB', false); if (it.r.lockPart) it.r.f.remove(it.r.lockPart); hint('Unlocked.', 1) }
  else { SFX.rattle(); hint("It's locked. The key is in a drawer in this room.", 2.5) }
 }
}
function toggleLight() { if (P.batt <= 0 && !P.light) return hint('The torch is dead.', 1.5); P.light = !P.light; SFX.click() }

/* ================= input ================= */
const K = {};
addEventListener('keydown', e => { const k = e.key.toLowerCase(); if ([' ', 'arrowup', 'arrowdown', 'arrowleft', 'arrowright'].includes(k) && mode === 'play') e.preventDefault(); K[k] = true; if (mode !== 'play') return; if (k === 'e') interact(); if (k === 'f') toggleLight(); if (k === 'escape' || k === 'p') pause() });
addEventListener('keyup', e => { K[e.key.toLowerCase()] = false });
stageEl.addEventListener('click', e => { if (mode === 'play' && !mobile && !locked && !e.target.closest('button,a')) stageEl.requestPointerLock?.() });
document.addEventListener('pointerlockchange', () => { locked = document.pointerLockElement === stageEl; show('clickHint', !locked && !mobile && mode === 'play'); if (!locked && mode === 'play' && !mobile) pause() });
document.addEventListener('mousemove', e => { if (!locked || mode !== 'play') return; P.yaw -= e.movementX * .0022; P.pitch = clamp(P.pitch - e.movementY * .0022, -1.3, 1.3) });
let look = null;
stageEl.addEventListener('pointerdown', e => { if (!mobile || mode !== 'play' || e.target.closest('button,a,.joy')) return; look = { id: e.pointerId, x: e.clientX, y: e.clientY } });
addEventListener('pointermove', e => { if (!look || e.pointerId !== look.id) return; P.yaw -= (e.clientX - look.x) * .006; P.pitch = clamp(P.pitch - (e.clientY - look.y) * .006, -1.3, 1.3); look.x = e.clientX; look.y = e.clientY });
addEventListener('pointerup', e => { if (look && e.pointerId === look.id) look = null });
const joy = { active: false, id: null, cx: 0, cy: 0, x: 0, y: 0 }; const jEl = $('#joy'), jKnob = $('#knob');
jEl.addEventListener('pointerdown', e => { e.preventDefault(); e.stopPropagation(); const r = jEl.getBoundingClientRect(); joy.active = true; joy.id = e.pointerId; joy.cx = r.left + r.width / 2; joy.cy = r.top + r.height / 2; jEl.setPointerCapture(e.pointerId); moveJoy(e) });
jEl.addEventListener('pointermove', e => { if (joy.active && e.pointerId === joy.id) moveJoy(e) });
const endJoy = () => { joy.active = false; joy.x = joy.y = 0; jKnob.style.transform = '' }; jEl.addEventListener('pointerup', endJoy); jEl.addEventListener('pointercancel', endJoy);
function moveJoy(e) { const R = jEl.getBoundingClientRect().width / 2; let dx = e.clientX - joy.cx, dy = e.clientY - joy.cy; const l = Math.hypot(dx, dy); if (l > R) { dx *= R / l; dy *= R / l } jKnob.style.transform = `translate(${dx}px,${dy}px)`; joy.x = dx / R; joy.y = -dy / R }
$('#useB').addEventListener('pointerdown', e => { e.preventDefault(); e.stopPropagation(); interact() });
$('#lightB').addEventListener('pointerdown', e => { e.preventDefault(); e.stopPropagation(); if (mode === 'play') toggleLight() });
// controllers: left stick moves, right stick looks, A/X uses, Y torch, Start pauses
let padPrev = {};
function pad() {
 const g = navigator.getGamepads ? [...navigator.getGamepads()].find(p => p) : null; if (!g) return null;
 const dz = v => Math.abs(v) < .18 ? 0 : v, b = i => g.buttons[i] && g.buttons[i].pressed;
 const now = { use: b(0) || b(2), torch: b(3), pause: b(9) };
 if (mode === 'play') { if (now.use && !padPrev.use) interact(); if (now.torch && !padPrev.torch) toggleLight(); if (now.pause && !padPrev.pause) pause() }
 padPrev = now;
 return { mx: dz(g.axes[0]), my: dz(g.axes[1]), lx: dz(g.axes[2]), ly: dz(g.axes[3]) };
}

/* ================= flow ================= */
function pause() { if (mode !== 'play') return; mode = 'paused'; freeMouse(); card('paused') }
$('#resume').onclick = () => { card(null); mode = 'play'; if (!mobile) stageEl.requestPointerLock?.() };
$('#quitB').onclick = () => menu();
function start() {
 A(); SFX.stopLoops(); card(null); clearRooms(); rush = null; chase = null; jeffCool = 3; deathT = null;
 [jeff, bigjohn, johnny, janice].forEach(j => j.root.visible = false);
 P = { x: 0, z: -2, yaw: 0, pitch: 0, batt: 1, light: false, hidden: null, hideT: 0, keys: {}, coins: 0, bob: 0, ambT: 10, gigT: 0 };
 doorN = 0; roomI = 1; newRoom(1); newRoom(2);
 stats.runs++; saveStats();
 mode = 'play'; show('hud', true); show('touch', mobile); show('slits', false); show('keyB', false); show('hideM', false); $('#vig').style.opacity = 0; $('#pink').style.opacity = 0;
 if (!mobile) stageEl.requestPointerLock?.();
 hint('Get through 100 doors. Walk into a door to open it.', 4); SFX.humOn();
}
function menu() {
 SFX.stopLoops(); mode = 'menu'; freeMouse(); show('hud', false); show('touch', false); show('slits', false); rush = null; chase = null;
 [jeff, bigjohn, johnny, janice].forEach(j => j.root.visible = false); $('#vig').style.opacity = 0; $('#pink').style.opacity = 0;
 clearRooms(); doorN = 0; roomI = 1; jeffCool = 99; P = { x: 0, z: -2, yaw: 0, pitch: 0, keys: {} }; newRoom(1);
 $('#stats').textContent = `Best: Door ${stats.best} · Escapes: ${stats.wins} · Gold coins found: ${stats.coins}`;
 $('#snd').textContent = 'Sound: ' + (soundOn ? 'on' : 'off');
 card('menu');
}
$('#playB').onclick = start; $('#retryB').onclick = start; $('#againB').onclick = start;
$('#menuB').onclick = menu; $('#menuB2').onclick = menu;
$('#whoB').onclick = () => card('who'); $('#whoBack').onclick = () => card('menu');
$('#snd').onclick = () => { setSound(!soundOn); $('#snd').textContent = 'Sound: ' + (soundOn ? 'on' : 'off') };
$('#full').onclick = () => fullscreen(stageEl);

/* ================= loop ================= */
const PR = .3; let last = 0, menuA = 0;
function frame(ts) {
 requestAnimationFrame(frame); const dt = Math.min(.05, (ts - last) / 1000 || 0); last = ts; if (document.hidden) return; const t = ts / 1000;
 const g = pad();
 if (mode === 'menu') {
  menuA += dt * .1; const r = rooms[1];
  if (r) { cam.position.set(r.cx + Math.sin(menuA) * 3, 1.7, r.z0 - 7 + Math.cos(menuA) * 3); cam.lookAt(r.cx + 4.5, 1.8, r.z0 - 4) }
  placeLights(); torch.intensity = 0; renderer.render(scene, cam); return;
 }
 if (mode === 'dead' && deathT) {
  deathT.t += dt; const k = deathT.t, pj = deathT.pj;
  if (k < 1.1) {
   const fx = -Math.sin(deathT.yaw), fz = -Math.cos(deathT.yaw), d = Math.max(1.1, 3.2 - k * 6);
   pj.root.position.set(deathT.pos.x + fx * d, 0, deathT.pos.z + fz * d); pj.root.rotation.set(0, deathT.yaw, 0); arms(pj, -1.9 + Math.sin(k * 25) * .2, -1.9 + Math.sin(k * 25 + 1) * .2);
   cam.position.set(deathT.pos.x + (Math.random() - .5) * .08, deathT.pos.y + (Math.random() - .5) * .08, deathT.pos.z); cam.rotation.set(0, deathT.yaw, (Math.random() - .5) * .1);
  }
  renderer.render(scene, cam); return;
 }
 if (mode !== 'play') { renderer.render(scene, cam); return }
 // look
 if (g) { P.yaw -= g.lx * 2.6 * dt; P.pitch = clamp(P.pitch - g.ly * 2 * dt, -1.3, 1.3) }
 if (K.arrowleft) P.yaw += 2.2 * dt; if (K.arrowright) P.yaw -= 2.2 * dt;
 if (!P.hidden) {
  let f = (K.w || K.arrowup ? 1 : 0) - (K.s || K.arrowdown ? 1 : 0), r = (K.d ? 1 : 0) - (K.a ? 1 : 0);
  if (joy.active) { f = joy.y; r = joy.x } if (g && (g.mx || g.my)) { f = -g.my; r = g.mx }
  const sp = chase ? 5.8 : 4.4, l = Math.min(1, Math.hypot(f, r)), n = Math.hypot(f, r) || 1;
  const sx = Math.sin(P.yaw), cz = Math.cos(P.yaw); const mx = (-f * sx + r * cz) / n * l, mz = (-f * cz - r * sx) / n * l;
  P.x += mx * sp * dt; P.z += mz * sp * dt;
  if (l > .1) { const was = Math.sin(P.bob); P.bob += dt * sp * 2.2; if (was < 0 && Math.sin(P.bob) >= 0) SFX.step(!!chase) }
  P.ambT -= dt; if (P.ambT <= 0) { P.ambT = 10 + Math.random() * 12; SFX.creak() }
  // doors open when you walk up to them
  for (let k = roomI - 1; k <= roomI + 1; k++) { const rm = rooms[k];
   if (rm && rm.door.open < .05 && rm.door.want === 0 && Math.hypot(P.x - rm.door.x, P.z - rm.door.z) < 1.5) {
    if (rm.door.locked) { if (!rm.rattled) { rm.rattled = true; SFX.rattle(); setTimeout(() => rm.rattled = false, 800) } if (!rm.lockHint) { rm.lockHint = true; hint("It's locked. The key is in a drawer in this room.", 2.5) } }
    else { rm.door.want = 1; SFX.door(); if (!rooms[k + 1] && rm.n + 1 < LAST) newRoom(k + 1) }
   }
  }
  // walls and furniture
  for (let it = 0; it < 2; it++) for (let k = roomI - 1; k <= roomI + 1; k++) { const rm = rooms[k]; if (!rm) continue;
   for (const b of rm.boxes) { if (b.door && rm.door.open > .6) continue; const nx = clamp(P.x, b.x0, b.x1), nz = clamp(P.z, b.z0, b.z1), dx = P.x - nx, dz = P.z - nz, d = Math.hypot(dx, dz); if (d < PR) { if (d < 1e-5) P.z += PR; else { P.x = nx + dx / d * PR; P.z = nz + dz / d * PR } } }
  }
 } else {
  P.hideT += dt; const k = P.hideT / janiceT;
  $('#hideM i').style.width = Math.min(100, k * 100) + '%'; $('#pink').style.opacity = clamp((k - .6) * .6, 0, .3);
  if (k > .6) { P.gigT -= dt; if (P.gigT <= 0) { P.gigT = 1.4 - k; SFX.giggle() } }
  if (k >= 1) {
   const wd = P.hidden; P.hidden = null; show('slits', false); show('hideM', false); $('#pink').style.opacity = 0; P.x = wd.outX; P.z = wd.z;
   janice.root.visible = true; janice.root.position.set(wd.outX - wd.side * .9, 0, wd.z); janice.root.rotation.y = wd.side < 0 ? -Math.PI / 2 : Math.PI / 2; arms(janice, -1.5, -1.5);
   setTimeout(() => janice.root.visible = false, 1500); SFX.janice(); hint('Jumbo Janice wanted the wardrobe.', 2.5); shake = .8;
  }
 }
 // which room are you in?
 const [cur, ci] = roomAt(P.z);
 if (ci && ci !== roomI) {
  if (ci > roomI) {
   roomI = ci; if (cur.n > doorN) doorN = cur.n; enterRoom(cur);
   for (const k of Object.keys(rooms)) if (+k < roomI - 2) { dispose(rooms[k].f); delete rooms[k] }
   if (cur.chase) { cur.door.want = 1; SFX.door(); if (!rooms[ci + 1] && cur.n + 1 < LAST) newRoom(ci + 1) }
   if (chase && doorN > chase.endN) { chase = null; bigjohn.root.visible = false; $('#vig').style.opacity = 0; loopStop('chase'); const back = rooms[ci - 1]; if (back) { back.door.want = 0; SFX.slam() } hint('The door slammed behind you. You lost him.', 3) }
  } else roomI = ci;
 }
 const lastR = rooms[roomI];
 if (lastR && lastR.kind === 'final' && P.z < lastR.z1 + .6 && Math.abs(P.x - lastR.exitX) < 1 && lastR.door.open > .5) return win();
 for (const rm of Object.values(rooms)) { const d = rm.door; if (Math.abs(d.want - d.open) > .001) { d.open += (d.want - d.open) * Math.min(1, dt * 6); d.hinge.rotation.y = -d.open * 1.7 } }
 rushStep(dt, t); if (mode !== 'play') return; chaseStep(dt, t); if (mode !== 'play') return; ovenStep(dt, t); if (mode !== 'play') return;
 if (!rush) lampsAround(lp => lp.cur = lp.base * (Math.random() < .005 ? .3 : 1));
 placeLights();
 // torch
 if (P.light) { P.batt = Math.max(0, P.batt - dt / 120); if (P.batt <= 0) { P.light = false; hint('The torch is dead.', 1.5) } }
 torch.intensity = P.light ? 14 * (P.batt < .15 && Math.random() < .2 ? .2 : 1) : 0;
 show('battM', P.light || P.batt < 1); $('#battM i').style.width = P.batt * 100 + '%';
 // HUD
 $('#doorN').textContent = 'Door ' + String(Math.max(1, doorN + 1)).padStart(4, '0'); $('#coins').textContent = P.coins + ' gold coins';
 focus = findFocus();
 const key = mobile ? 'USE' : g ? 'X' : 'E';
 if (focus) { show('prompt', true); $('#prompt').textContent = key + '  ' + (focus.kind === 'leave' ? 'Get out' : focus.kind === 'wardrobe' ? 'Hide' : focus.kind === 'drawer' ? 'Search' : focus.kind === 'oven' ? 'Turn the oven off' : (P.keys[focus.r.i] ? 'Unlock' : 'Locked')) } else show('prompt', false);
 // camera
 shake = Math.max(0, shake - dt); const sh = Math.min(1, shake) * .06, bob = P.hidden ? 0 : Math.sin(P.bob) * .035;
 let cx = P.x, cz = P.z, cy = 1.6 + bob; if (P.hidden) { cx = P.hidden.x - P.hidden.side * .25; cz = P.hidden.z; cy = 1.55 }
 cam.position.set(cx + (Math.random() - .5) * sh, cy + (Math.random() - .5) * sh, cz); cam.rotation.set(P.pitch, P.yaw, (Math.random() - .5) * sh * .5);
 renderer.render(scene, cam);
}
$('#loading').classList.add('hidden'); menu(); requestAnimationFrame(frame);
// for testing: window.BJDoors.state()
window.BJDoors = { state: () => ({ mode, door: doorN, room: roomI, P, rooms, rush: rush && rush.phase, R: rush, chase: !!chase }), startRush: () => startRush(), interact: () => interact() };
