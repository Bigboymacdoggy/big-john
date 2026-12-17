/* John Kart: a small 3D kart racer. Uses the animatronic models from 5 Nights at John's. */
import * as THREE from '../five-nights/vendor/three.min.js';
import { makeJohn } from '../five-nights/models.js';

const $ = s => document.querySelector(s);
const LS = { get(k, d) { try { const v = localStorage.getItem(k); return v == null ? d : JSON.parse(v) } catch (e) { return d } }, set(k, v) { try { localStorage.setItem(k, JSON.stringify(v)) } catch (e) { } } };
{ const tc = document.createElement('canvas'); if (!(tc.getContext('webgl2') || tc.getContext('webgl'))) { $('#loading').textContent = 'John Kart needs 3D graphics (WebGL), which is turned off in this browser. Try Chrome, Safari or Edge.'; throw new Error('No WebGL') } }
const save = LS.get('bj_kart', { best: {}, wins: 0, char: 'me', diff: 'normal', sound: true });
const AV = window.BJAvatar ? BJAvatar.get() : { color: '#c8102e', hat: 'none', suit: 'none' };
const avCol = parseInt(AV.color.slice(1), 16);
const DRIVERS = {
 me: { name: 'You', col: avCol, top: 34.5, acc: 23, grip: 2.4, txt: 'Your John', custom: { body: avCol, dark: new THREE.Color(avCol).multiplyScalar(.6).getHex(), hat: AV.hat, suit: AV.suit, name: 'You' } },
 bj: { name: 'Big John', col: 0xc8102e, top: 34, acc: 22, grip: 2.3, txt: 'All-rounder' },
 party: { name: 'Jumbo Janice', col: 0xe0569b, top: 36, acc: 18, grip: 2.0, txt: 'Top speed' },
 chef: { name: 'Johnny Johnson', col: 0xe8b31a, top: 33, acc: 22, grip: 2.7, txt: 'Handling' },
 cowboy: { name: 'Jeff', col: 0x2f9d55, top: 33.5, acc: 27, grip: 2.2, txt: 'Acceleration' }
};
const DIFF = { easy: .86, normal: .96, hard: 1.03 };

/* ---------- renderer & scene ---------- */
const canvas = $('#gl'); const mobile = matchMedia('(pointer:coarse)').matches;
const renderer = new THREE.WebGLRenderer({ canvas, antialias: !mobile });
renderer.setPixelRatio(Math.min(devicePixelRatio || 1, mobile ? 1.25 : 1.75)); renderer.outputColorSpace = THREE.SRGBColorSpace;
const scene = new THREE.Scene(); scene.background = new THREE.Color(0x8fd3ff); scene.fog = new THREE.Fog(0x8fd3ff, 120, 420);
const cam = new THREE.PerspectiveCamera(68, 1.6, .1, 800);
scene.add(new THREE.HemisphereLight(0xffffff, 0x4a7a3a, 1.1)); const sun = new THREE.DirectionalLight(0xfff2dd, 1.6); sun.position.set(80, 140, 40); scene.add(sun);
function resize() { const r = $('#stage').getBoundingClientRect(); renderer.setSize(r.width, r.height, false); cam.aspect = r.width / r.height; cam.updateProjectionMatrix() }
addEventListener('resize', () => setTimeout(resize, 50)); document.addEventListener('fullscreenchange', () => setTimeout(resize, 100));
const tex = (w, h, draw, rep) => { const c = document.createElement('canvas'); c.width = w; c.height = h; draw(c.getContext('2d'), w, h); const t = new THREE.CanvasTexture(c); t.colorSpace = THREE.SRGBColorSpace; if (rep) { t.wrapS = t.wrapT = THREE.RepeatWrapping; t.repeat.set(...rep) } t.anisotropy = 4; return t };
const lam = (c, o = {}) => new THREE.MeshLambertMaterial(Object.assign({ color: c }, o));

/* ---------- track ---------- */
const CTRL = [[0, 0], [110, 0], [190, -25], [225, -100], [195, -175], [120, -195], [70, -150], [15, -160], [-55, -215], [-140, -190], [-175, -110], [-135, -40], [-65, -35]];
const curve = new THREE.CatmullRomCurve3(CTRL.map(([x, z]) => new THREE.Vector3(x, 0, z)), true, 'centripetal');
const N = 600, WIDTH = 16, HALF = WIDTH / 2;
const pts = curve.getSpacedPoints(N); pts.pop();
const tang = pts.map((p, i) => pts[(i + 1) % N].clone().sub(pts[(i - 1 + N) % N]).normalize());
const norm = tang.map(t => new THREE.Vector3(-t.z, 0, t.x)); // points to the left
const LAPLEN = curve.getLength();
const grass = new THREE.Mesh(new THREE.PlaneGeometry(1200, 1200), lam(0xffffff, { map: tex(128, 128, (g) => { g.fillStyle = '#5fae4a'; g.fillRect(0, 0, 128, 128); for (let i = 0; i < 400; i++) { g.fillStyle = Math.random() < .5 ? '#56a442' : '#6cbb55'; g.fillRect(Math.random() * 128, Math.random() * 128, 3, 3) } }, [120, 120]) }));
grass.rotation.x = -Math.PI / 2; grass.position.y = -.05; scene.add(grass);
function strip(offA, offB, y, mat, uRep = 1) {
 const pos = [], uv = [], idx = [];
 for (let i = 0; i <= N; i++) { const k = i % N, p = pts[k], n = norm[k]; const a = p.clone().addScaledVector(n, offA), b = p.clone().addScaledVector(n, offB); pos.push(a.x, y, a.z, b.x, y, b.z); const u = i / N * LAPLEN / uRep; uv.push(0, u, 1, u); if (i < N) { const j = i * 2; idx.push(j, j + 1, j + 2, j + 1, j + 3, j + 2) } }
 const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3)); g.setAttribute('uv', new THREE.Float32BufferAttribute(uv, 2)); g.setIndex(idx); g.computeVertexNormals();
 const m = new THREE.Mesh(g, mat); scene.add(m); return m;
}
const road = tex(128, 128, (g) => { g.fillStyle = '#4a4a50'; g.fillRect(0, 0, 128, 128); for (let i = 0; i < 300; i++) { g.fillStyle = `rgba(${Math.random() < .5 ? 255 : 0},${Math.random() < .5 ? 255 : 0},255,.05)`; g.fillRect(Math.random() * 128, Math.random() * 128, 2, 2) } g.fillStyle = '#f2f2f2'; g.fillRect(61, 0, 6, 64) }, null); road.wrapS = road.wrapT = THREE.RepeatWrapping;
strip(HALF, -HALF, 0, new THREE.MeshLambertMaterial({ map: road, side: THREE.DoubleSide }), 12);
const curb = tex(16, 64, (g) => { g.fillStyle = '#e8364f'; g.fillRect(0, 0, 16, 32); g.fillStyle = '#fff'; g.fillRect(0, 32, 16, 32) }); curb.wrapS = curb.wrapT = THREE.RepeatWrapping;
const curbMat = new THREE.MeshLambertMaterial({ map: curb, side: THREE.DoubleSide });
strip(HALF + 1.6, HALF, .02, curbMat, 4); strip(-HALF, -HALF - 1.6, .02, curbMat, 4);
// low walls
function wall(off) { const pos = [], idx = []; for (let i = 0; i <= N; i++) { const k = i % N, p = pts[k].clone().addScaledVector(norm[k], off); pos.push(p.x, 0, p.z, p.x, 1.2, p.z); if (i < N) { const j = i * 2; idx.push(j, j + 1, j + 2, j + 1, j + 3, j + 2) } } const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3)); g.setIndex(idx); g.computeVertexNormals(); scene.add(new THREE.Mesh(g, lam(0x2f6fd6, { side: THREE.DoubleSide }))) }
wall(HALF + 4.5); wall(-HALF - 4.5);
// start line + arch
const chk = tex(64, 16, (g) => { for (let x = 0; x < 8; x++)for (let y = 0; y < 2; y++) { g.fillStyle = (x + y) % 2 ? '#111' : '#fff'; g.fillRect(x * 8, y * 8, 8, 8) } });
const line = new THREE.Mesh(new THREE.PlaneGeometry(WIDTH, 3), lam(0xffffff, { map: chk })); line.rotation.x = -Math.PI / 2; line.position.set(pts[0].x, .03, pts[0].z); line.rotation.z = Math.atan2(tang[0].x, tang[0].z) + Math.PI / 2; scene.add(line);
const arch = new THREE.Group(); scene.add(arch); arch.position.copy(pts[0]); arch.rotation.y = Math.atan2(tang[0].x, tang[0].z);
for (const s of [-1, 1]) { const p = new THREE.Mesh(new THREE.BoxGeometry(1.4, 9, 1.4), lam(0xc8102e)); p.position.set(s * (HALF + 3), 4.5, 0); arch.add(p) }
const banner = new THREE.Mesh(new THREE.BoxGeometry(WIDTH + 8, 2.6, .6), lam(0xffffff, { map: tex(512, 80, (g) => { g.fillStyle = '#c8102e'; g.fillRect(0, 0, 512, 80); g.fillStyle = '#fff'; g.font = '900 54px Impact, Arial Black, sans-serif'; g.textAlign = 'center'; g.textBaseline = 'middle'; g.fillText('JOHN KART', 256, 42) }) })); banner.position.y = 9; arch.add(banner);
// boost pads
const BOOSTS = [90, 210, 330, 470];
const boostTex = tex(64, 64, (g) => { g.fillStyle = '#ff9f1a'; g.fillRect(0, 0, 64, 64); g.fillStyle = '#fff36a'; for (let i = 0; i < 2; i++) { g.beginPath(); g.moveTo(12, 30 + i * 0 - 14 + i * 28); g.lineTo(32, 6 + i * 28); g.lineTo(52, 30 - 14 + i * 28 + 0); g.lineTo(52, 30 + i * 28); g.lineTo(32, 14 + i * 28); g.lineTo(12, 30 + i * 28); g.fill() } });
const boostMat = new THREE.MeshBasicMaterial({ map: boostTex });
for (const b of BOOSTS) { const m = new THREE.Mesh(new THREE.PlaneGeometry(5, 6), boostMat); m.rotation.x = -Math.PI / 2; m.rotation.z = Math.atan2(tang[b].x, tang[b].z) + Math.PI; m.position.copy(pts[b]).addScaledVector(norm[b], (b % 2 ? 1 : -1) * 3); m.position.y = .04; scene.add(m) }
// scenery: trees, a giant pizza, a Big John billboard, the pizzeria
const rnd = (a, b) => a + Math.random() * (b - a);
function nearTrack(x, z, m) { for (let i = 0; i < N; i += 4) { if ((pts[i].x - x) ** 2 + (pts[i].z - z) ** 2 < m * m) return true } return false }
const trunk = lam(0x6b4423), leaf = lam(0x2f8f3a), leaf2 = lam(0x3fa34a);
for (let i = 0; i < 140; i++) { const x = rnd(-330, 380), z = rnd(-380, 160); if (nearTrack(x, z, 18)) continue; const t = new THREE.Group(); const h = rnd(4, 8); const tr = new THREE.Mesh(new THREE.CylinderGeometry(.5, .7, h * .4, 6), trunk); tr.position.y = h * .2; t.add(tr); const lf = new THREE.Mesh(new THREE.ConeGeometry(h * .35, h * .8, 7), Math.random() < .5 ? leaf : leaf2); lf.position.y = h * .7; t.add(lf); t.position.set(x, 0, z); scene.add(t) }
const pizza = new THREE.Group(); pizza.position.set(60, 0, -90); scene.add(pizza);
const crust = new THREE.Mesh(new THREE.CylinderGeometry(22, 22, 2, 40), lam(0xe0a050)); crust.position.y = 1; pizza.add(crust);
const sauce = new THREE.Mesh(new THREE.CylinderGeometry(19.5, 19.5, 2.2, 40), lam(0xd23a1f)); sauce.position.y = 1.05; pizza.add(sauce);
for (let i = 0; i < 18; i++) { const a = Math.random() * 6.28, r = Math.random() * 16; const pp = new THREE.Mesh(new THREE.CylinderGeometry(2, 2, 2.4, 14), lam(0x8e1b1b)); pp.position.set(Math.cos(a) * r, 1.1, Math.sin(a) * r); pizza.add(pp) }
const board = new THREE.Group(); board.position.set(-20, 0, -110); scene.add(board);
const bpost = new THREE.Mesh(new THREE.BoxGeometry(1, 14, 1), lam(0x555555)); bpost.position.y = 7; board.add(bpost);
const headImg = new Image(); headImg.src = '../head.png';
const bTex = tex(512, 256, (g) => { g.fillStyle = '#ffe14a'; g.fillRect(0, 0, 512, 256); g.fillStyle = '#c8102e'; g.font = '900 64px Impact, Arial Black, sans-serif'; g.fillText('BIG JOHN', 220, 110); g.font = '800 34px Arial, sans-serif'; g.fillStyle = '#222'; g.fillText('says: drive fast', 220, 170) });
headImg.onload = () => { const c = bTex.image.getContext('2d'); c.drawImage(headImg, 20, 28, 200, 200); bTex.needsUpdate = true };
const bb = new THREE.Mesh(new THREE.PlaneGeometry(24, 12), lam(0xffffff, { map: bTex, side: THREE.DoubleSide })); bb.position.y = 18; board.add(bb); board.lookAt(0, 0, 40);
const shop = new THREE.Group(); shop.position.set(-90, 0, 40); scene.add(shop);
const sw = new THREE.Mesh(new THREE.BoxGeometry(40, 14, 22), lam(0xf3e6d0)); sw.position.y = 7; shop.add(sw);
const roof = new THREE.Mesh(new THREE.BoxGeometry(42, 2, 24), lam(0xc8102e)); roof.position.y = 15; shop.add(roof);
const sTex = tex(512, 96, (g) => { g.fillStyle = '#1d1416'; g.fillRect(0, 0, 512, 96); g.fillStyle = '#ff4d66'; g.font = '900 52px Impact, Arial Black, sans-serif'; g.textAlign = 'center'; g.fillText("BIG JOHN'S PIZZERIA", 256, 66) });
const sign = new THREE.Mesh(new THREE.PlaneGeometry(36, 6.5), lam(0xffffff, { map: sTex })); sign.position.set(0, 19, 11.2); shop.add(sign); shop.rotation.y = Math.PI;
// clouds
for (let i = 0; i < 18; i++) { const cl = new THREE.Group(); for (let k = 0; k < 4; k++) { const s = new THREE.Mesh(new THREE.SphereGeometry(rnd(6, 11), 10, 8), new THREE.MeshLambertMaterial({ color: 0xffffff, emissive: 0x555555 })); s.position.set(k * 9, rnd(-2, 3), rnd(-3, 3)); cl.add(s) } cl.position.set(rnd(-400, 400), rnd(70, 110), rnd(-450, 200)); scene.add(cl) }

/* ---------- karts ---------- */
function makeKart(key, dOverride) {
 const d = dOverride || DRIVERS[key]; const g = new THREE.Group();
 const body = new THREE.Mesh(new THREE.BoxGeometry(1.9, .6, 3), lam(d.col)); body.position.y = .55; g.add(body);
 const nose = new THREE.Mesh(new THREE.BoxGeometry(1.5, .4, 1), lam(d.col)); nose.position.set(0, .45, 1.9); g.add(nose);
 const bumper = new THREE.Mesh(new THREE.BoxGeometry(2.1, .3, .3), lam(0x222222)); bumper.position.set(0, .35, 2.45); g.add(bumper);
 const seat = new THREE.Mesh(new THREE.BoxGeometry(1.2, .55, .3), lam(0x222222)); seat.position.set(0, 1.05, -.95); g.add(seat);
 const spoiler = new THREE.Mesh(new THREE.BoxGeometry(2.2, .12, .6), lam(0x222222)); spoiler.position.set(0, 1.0, -1.7); g.add(spoiler);
 for (const s of [-1, 1]) { const st = new THREE.Mesh(new THREE.BoxGeometry(.1, .6, .1), lam(0x222222)); st.position.set(s * .8, .85, -1.7); g.add(st) }
 const wheels = [];
 for (const [x, z] of [[-1.05, 1.15], [1.05, 1.15], [-1.1, -1.05], [1.1, -1.05]]) { const w = new THREE.Mesh(new THREE.CylinderGeometry(.45, .45, .5, 14), lam(0x151515)); w.rotation.z = Math.PI / 2; w.position.set(x, .45, z); g.add(w); wheels.push(w) }
 const wheel = new THREE.Mesh(new THREE.TorusGeometry(.28, .05, 6, 16), lam(0x222222)); wheel.position.set(0, 1.25, .55); wheel.rotation.x = -.9; g.add(wheel);
 const john = makeJohn(key, d.custom); john.root.scale.setScalar(.74); john.root.position.set(0, .02, -.35); john.arms.forEach(a => { a.rotation.x = -1.15 }); g.add(john.root);
 const flame = new THREE.Mesh(new THREE.ConeGeometry(.35, 1.6, 8), new THREE.MeshBasicMaterial({ color: 0xffa020, transparent: true, opacity: .85 })); flame.rotation.x = -Math.PI / 2; flame.position.set(0, .55, -2.1); flame.visible = false; g.add(flame);
 scene.add(g);
 return { key, d, g, wheels, john, flame, x: 0, z: 0, h: 0, v: 0, idx: 0, lap: 0, prog: 0, boost: 0, done: false, time: 0, lane: 0, half: false, drift: 0, driftDir: 0, steer: 0 };
}
let racers = [], me = null, mode = 'menu', raceT = 0, count = 0, laps = 3, input = { l: false, r: false, gas: false, brake: false, drift: false }, finishOrder = [];
function nearestIdx(k, x, z) { let best = k.idx, bd = 1e18; for (let o = -25; o <= 40; o++) { const i = (k.idx + o + N) % N; const dd = (pts[i].x - x) ** 2 + (pts[i].z - z) ** 2; if (dd < bd) { bd = dd; best = i } } return best }
/* ---------- online: 1 v 1 against another player ---------- */
function mySpec() { return { key: save.char, av: save.char === 'me' ? AV : null } }
function driverFromSpec(spec, name) {
 if (spec && spec.key === 'me' && spec.av && /^#[0-9a-f]{6}$/i.test(spec.av.color)) { const col = parseInt(spec.av.color.slice(1), 16); return { name, col, top: 34.5, acc: 23, grip: 2.4, custom: { body: col, dark: new THREE.Color(col).multiplyScalar(.6).getHex(), hat: String(spec.av.hat), suit: String(spec.av.suit) } } }
 const k = spec && DRIVERS[spec.key] && spec.key !== 'me' ? spec.key : 'bj'; return Object.assign({}, DRIVERS[k], { name, key: k })
}
let online = null, sendT = 0;
function startOnline(info) {
 if (online && online.sess) online.sess.close();
 online = { info, sess: null, oppSpec: null, oppReady: false, sentHi: false, oppFin: null, left: false };
 $('#online').classList.add('hidden'); $('#menu').classList.add('hidden'); $('#waiting').classList.remove('hidden'); $('#waitTxt').textContent = `Connecting to ${info.opp.name}…`;
 lobbyUI.playing();
 online.sess = BJSession('kart', info.code, info.oppId, {
  onReady() { online.sess.send({ t: 'hi', spec: mySpec() }); online.sentHi = true },
  onMsg(m) {
   if (m.t === 'hi') { online.oppSpec = m.spec; if (!online.sentHi) { online.sess.send({ t: 'hi', spec: mySpec() }); online.sentHi = true } if (info.iFirst && !online.started) { online.started = true; online.sess.send({ t: 'go' }); startRace({ online: true }) } }
   else if (m.t === 'go' && !online.started) { online.started = true; startRace({ online: true }) }
   else if (m.t === 'st' && online.opp) { const o = online.opp; o.tx = +m.x; o.tz = +m.z; o.th = +m.h; o.v = +m.v; o.idx = Math.max(0, Math.min(N - 1, m.i | 0)); o.lap = m.l | 0; o.half = !!m.hf; o.boost = +m.b || 0; o.driftDir = m.dd | 0; o.steer = +m.s || 0 }
   else if (m.t === 'fin' && online.opp) { online.oppFin = +m.time; online.opp.done = true; online.opp.time = +m.time; if (!finishOrder.includes(online.opp)) finishOrder.push(online.opp); if (!me.done) toast(`${info.opp.name} finished!`); else showResults() }
  },
  onLeft() { online.left = true; toast(`${info.opp.name} left the race`); if (mode === 'menu' || !online.started) { $('#waiting').classList.add('hidden'); toMenu() } },
  onTimeout() { $('#waitTxt').textContent = `${info.opp.name} didn’t connect.`; setTimeout(() => { $('#waiting').classList.add('hidden'); toMenu() }, 2000) }
 });
}
function startRace(opts = {}) {
 for (const r of racers) scene.remove(r.g);
 if (opts.online) {
  const iFirst = online.info.iFirst; const mine = makeKart(save.char, driverFromSpec(mySpec(), 'You')), theirs = makeKart('x', driverFromSpec(online.oppSpec, online.info.opp.name));
  racers = iFirst ? [mine, theirs] : [theirs, mine];
  racers.forEach((k, i) => { const side = i ? -1 : 1, i0 = N - 6; k.idx = i0; const p = pts[i0].clone().addScaledVector(norm[i0], side * 3.5); k.x = k.tx = p.x; k.z = k.tz = p.z; k.h = k.th = Math.atan2(tang[i0].x, tang[i0].z); k.lap = 0; k.half = false });
  theirs.remote = true; online.opp = theirs; me = mine; finishOrder = []; raceT = 0; mode = 'count'; count = 3.5; laps = 3; startEngine();
  ['menu', 'results', 'waiting', 'online'].forEach(x => $('#' + x).classList.add('hidden')); $('#hud').classList.remove('hidden'); $('#touch').classList.toggle('hidden', !mobile); return;
 }
 online = null;
 const order = [save.char, ...Object.keys(DRIVERS).filter(k => k !== save.char && k !== 'me')].slice(0, 4);
 racers = order.map((key, i) => { const k = makeKart(key); const row = Math.floor(i / 2), side = i % 2 ? -1 : 1; const i0 = (N - 6 - row * 6) % N; k.idx = i0; const p = pts[i0].clone().addScaledVector(norm[i0], side * 3.5); k.x = p.x; k.z = p.z; k.h = Math.atan2(tang[i0].x, tang[i0].z); k.lap = 0; k.half = false; k.lane = rnd(-3, 3); k.ai = i !== 0; k.skill = DIFF[save.diff] * rnd(.97, 1.02); return k });
 me = racers[0]; finishOrder = []; raceT = 0; mode = 'count'; count = 3.5; laps = 3; startEngine();
 ['menu', 'results'].forEach(x => $('#' + x).classList.add('hidden')); $('#hud').classList.remove('hidden'); $('#touch').classList.toggle('hidden', !mobile);
}
function physics(k, dt) {
 if (k.remote) { const f = Math.min(1, dt * 10); k.x += (k.tx - k.x) * f; k.z += (k.tz - k.z) * f; let dh = k.th - k.h; while (dh > Math.PI) dh -= 6.283; while (dh < -Math.PI) dh += 6.283; k.h += dh * f; return }
 const d = k.d; let steer = 0, gas = 0, brake = 0, drift = false;
 if (k.ai || k.done || k.auto) {
  const ahead = (k.idx + 14) % N; const target = pts[ahead].clone().addScaledVector(norm[ahead], k.lane);
  const want = Math.atan2(target.x - k.x, target.z - k.z); let diff = want - k.h; while (diff > Math.PI) diff -= 6.283; while (diff < -Math.PI) diff += 6.283;
  steer = Math.max(-1, Math.min(1, diff * 2.2)); gas = 1;
  // rubber band so races stay close
  const gap = progress(me) - progress(k); k.rb = gap > 60 ? 1.08 : gap < -60 ? .9 : 1;
  if (Math.random() < .005) k.lane = rnd(-4, 4);
 } else { steer = (input.l ? 1 : 0) - (input.r ? 1 : 0); gas = input.gas ? 1 : 0; brake = input.brake ? 1 : 0; drift = input.drift }
 const off = Math.abs(k.lat || 0) > HALF + .8;
 const top = d.top * (k.ai ? (k.skill * (k.rb || 1)) : 1) * (off ? .55 : 1) * (k.boost > 0 ? 1.45 : 1);
 if (gas) k.v += d.acc * dt * (k.v < top ? 1 : -.6); else k.v -= 9 * dt;
 if (brake) k.v -= 34 * dt;
 if (k.v > top) k.v += (top - k.v) * Math.min(1, dt * 2);
 k.v = Math.max(-8, k.v);
 // drifting: hold drift while turning to build a boost
 if (drift && Math.abs(steer) > 0 && k.v > 14) { if (!k.driftDir) k.driftDir = Math.sign(steer); k.drift += dt } else { if (k.drift > .9) { k.boost = Math.min(1.6, .5 + k.drift * .5); boostSound() } k.drift = 0; k.driftDir = 0 }
 const turn = d.grip * (k.driftDir ? 1.35 : 1) * Math.min(1, Math.abs(k.v) / 9) * Math.sign(k.v || 1);
 k.steer += (steer - k.steer) * Math.min(1, dt * 10);
 k.h += k.steer * turn * dt;
 k.x += Math.sin(k.h) * k.v * dt; k.z += Math.cos(k.h) * k.v * dt;
 k.boost = Math.max(0, k.boost - dt);
 // where are we on the track?
 const prev = k.idx; k.idx = nearestIdx(k, k.x, k.z);
 const n = norm[k.idx], p = pts[k.idx]; k.lat = (k.x - p.x) * n.x + (k.z - p.z) * n.z;
 if (Math.abs(k.lat) > HALF + 3.6) { const s = Math.sign(k.lat); k.x -= n.x * (Math.abs(k.lat) - HALF - 3.6) * s; k.z -= n.z * (Math.abs(k.lat) - HALF - 3.6) * s; k.v *= .7; if (!k.ai) bump() }
 for (const b of BOOSTS) { if (k.idx >= b - 3 && k.idx <= b + 3) { const bl = (b % 2 ? 1 : -1) * 3; if (Math.abs(k.lat - bl) < 3) { if (k.boost < .9) { k.boost = 1.3; if (!k.ai) boostSound() } } } }
 if (prev > N * .45 && prev < N * .55) k.half = true;
 if (prev > N - 30 && k.idx < 30 && k.half && !k.done) { k.lap++; k.half = false; if (!k.ai && k.lap < laps && k.lap > 0) toast(k.lap === laps - 1 ? 'Final lap!' : `Lap ${k.lap + 1}`); if (k.lap === 0) k.lapStart = raceT; else { k.lapTimes = k.lapTimes || []; } if (k.lap >= laps && !k.done) { k.done = true; k.time = raceT; finishOrder.push(k); if (!k.ai) finishRace() } }
 if (prev < 30 && k.idx > N - 30 && k.lap > 0) { /* drove backwards over the line */ }
}
const progress = k => k.lap * N + (k.idx < N * .6 || k.half ? k.idx : k.idx - N);
function collide() { for (let i = 0; i < racers.length; i++)for (let j = i + 1; j < racers.length; j++) { const a = racers[i], b = racers[j]; const dx = b.x - a.x, dz = b.z - a.z, d = Math.hypot(dx, dz); if (d < 2.6 && d > .01) { const push = (2.6 - d) / 2; a.x -= dx / d * push; a.z -= dz / d * push; b.x += dx / d * push; b.z += dz / d * push; if (a === me || b === me) bump(.4) } } }
function place() { const sorted = [...racers].sort((a, b) => (b.done && a.done ? a.time - b.time : b.done ? 1 : a.done ? -1 : progress(b) - progress(a))); return sorted.indexOf(me) + 1 }
function finishRace() {
 if (online) { mode = 'finish'; online.sess.send({ t: 'fin', time: me.time }); toast(online.oppFin != null ? 'FINISH! 2nd' : 'FINISH! 1st!'); online.wait = setTimeout(showResults, online.oppFin != null ? 1500 : 20000); if (online.oppFin != null) { clearTimeout(online.wait); setTimeout(showResults, 1500) } return }
 mode = 'finish'; const pos = place(); setTimeout(() => {
  // let everyone else finish on paper
  const rest = racers.filter(r => !r.done).sort((a, b) => progress(b) - progress(a)); rest.forEach((r, i) => { r.done = true; r.time = raceT + 2 + i * 1.6; finishOrder.push(r) });
  const all = [...finishOrder]; const myPos = all.indexOf(me) + 1;
  if (myPos === 1) save.wins = (save.wins || 0) + 1; const b = save.best[save.diff]; if (!b || me.time < b) save.best[save.diff] = me.time; LS.set('bj_kart', save);
  $('#rTitle').textContent = myPos === 1 ? 'You win!' : ['', '', '2nd place', '3rd place', '4th place'][myPos];
  $('#rList').innerHTML = all.map((r, i) => `<li${r === me ? ' class="me"' : ''}><b>${i + 1}</b><span>${r.d.name}${r === me ? ' (you)' : ''}</span><em>${fmt(r.time)}</em></li>`).join('');
  $('#rBest').textContent = `Best time (${save.diff}): ${fmt(save.best[save.diff])} · Wins: ${save.wins}`;
  $('#results').classList.remove('hidden'); $('#hud').classList.add('hidden'); $('#touch').classList.add('hidden'); stopEngine();
 }, 2500); toast(pos === 1 ? 'FINISH! 1st!' : `FINISH! ${ord(pos)}`)
}
function showResults() {
 if (!online || online.shown || !me.done) return; online.shown = true; clearTimeout(online.wait);
 const opp = online.opp; if (!opp.done) { opp.time = null }
 const all = [me, opp].sort((a, b) => (a.time ?? 1e9) - (b.time ?? 1e9)); const won = all[0] === me;
 if (won) save.wins = (save.wins || 0) + 1; LS.set('bj_kart', save);
 $('#rTitle').textContent = won ? 'You win!' : `${online.info.opp.name} wins`;
 $('#rList').innerHTML = all.map((r, i) => `<li${r === me ? ' class="me"' : ''}><b>${i + 1}</b><span>${r === me ? 'You' : online.info.opp.name}</span><em>${r.time == null ? (online.left ? 'left' : 'did not finish') : fmt(r.time)}</em></li>`).join('');
 $('#rBest').textContent = `Online race · Wins: ${save.wins}`;
 $('#again').textContent = 'Back to online'; $('#results').classList.remove('hidden'); $('#hud').classList.add('hidden'); $('#touch').classList.add('hidden'); stopEngine(); lobbyUI.free();
}
const ord = n => n + ['th', 'st', 'nd', 'rd', 'th'][n] || n + 'th';
const fmt = t => { if (t == null) return '-'; const m = Math.floor(t / 60), s = t % 60; return `${m}:${s.toFixed(2).padStart(5, '0')}` };
let toastT = null; function toast(t) { const e = $('#toast'); e.textContent = t; e.classList.add('on'); clearTimeout(toastT); toastT = setTimeout(() => e.classList.remove('on'), 1600) }

/* ---------- sound ---------- */
let ac = null, eng = null;
function A() { if (!ac) { try { ac = new (window.AudioContext || window.webkitAudioContext)() } catch (e) { } } if (ac && ac.state === 'suspended') ac.resume(); return ac }
function beep(f, d, v = .12, type = 'square') { if (!save.sound || !A()) return; const o = ac.createOscillator(), g = ac.createGain(), t = ac.currentTime; o.type = type; o.frequency.value = f; g.gain.setValueAtTime(v, t); g.gain.exponentialRampToValueAtTime(.0001, t + d); o.connect(g).connect(ac.destination); o.start(t); o.stop(t + d + .02) }
function startEngine() { if (!save.sound || !A() || eng) return; const o = ac.createOscillator(), o2 = ac.createOscillator(), g = ac.createGain(), f = ac.createBiquadFilter(); o.type = 'sawtooth'; o2.type = 'square'; f.type = 'lowpass'; f.frequency.value = 900; g.gain.value = .05; o.connect(f); o2.connect(f); f.connect(g).connect(ac.destination); o.start(); o2.start(); eng = { o, o2, g } }
function stopEngine() { if (eng) { try { eng.o.stop(); eng.o2.stop() } catch (e) { } eng = null } }
let bumpT = 0; function bump(v = 1) { if (bumpT > 0) return; bumpT = .25; beep(90, .15, .15 * v, 'sine') }
function boostSound() { if (!save.sound || !A()) return; const o = ac.createOscillator(), g = ac.createGain(), t = ac.currentTime; o.type = 'sawtooth'; o.frequency.setValueAtTime(200, t); o.frequency.exponentialRampToValueAtTime(900, t + .4); g.gain.setValueAtTime(.08, t); g.gain.exponentialRampToValueAtTime(.0001, t + .5); o.connect(g).connect(ac.destination); o.start(t); o.stop(t + .55) }

/* ---------- input ---------- */
const KEY = { arrowleft: 'l', a: 'l', arrowright: 'r', d: 'r', arrowup: 'gas', w: 'gas', arrowdown: 'brake', s: 'brake', ' ': 'drift', shift: 'drift' };
addEventListener('keydown', e => { const k = KEY[e.key.toLowerCase()]; if (k) { input[k] = true; e.preventDefault() } if (e.key === 'Escape' && mode !== 'menu') toMenu() });
addEventListener('keyup', e => { const k = KEY[e.key.toLowerCase()]; if (k) input[k] = false });
document.querySelectorAll('#touch [data-k]').forEach(b => { const k = b.dataset.k; b.addEventListener('pointerdown', e => { e.preventDefault(); A(); input[k] = true; b.classList.add('on') }); for (const ev of ['pointerup', 'pointercancel', 'pointerleave']) b.addEventListener(ev, () => { input[k] = false; b.classList.remove('on') }) });
if (mobile) input.gas = true; // phones accelerate automatically; use brake to slow down

/* ---------- menu ---------- */
function menuUI() {
 $('#chars').innerHTML = Object.entries(DRIVERS).map(([k, d]) => `<button class="ch${k === save.char ? ' on' : ''}" data-k="${k}" style="--c:#${d.col.toString(16).padStart(6, '0')}"><b>${d.name}</b><small>${d.txt}</small></button>`).join('');
 $('#chars').querySelectorAll('.ch').forEach(b => b.onclick = () => { save.char = b.dataset.k; LS.set('bj_kart', save); menuUI() });
 document.querySelectorAll('#diff button').forEach(b => { b.setAttribute('aria-pressed', b.dataset.d === save.diff); b.onclick = () => { save.diff = b.dataset.d; LS.set('bj_kart', save); menuUI() } });
 $('#mBest').textContent = save.best[save.diff] ? `Best time (${save.diff}): ${fmt(save.best[save.diff])}` : ''; $('#sndB').textContent = 'Sound: ' + (save.sound ? 'on' : 'off');
}
$('#go').onclick = () => { A(); startRace() }; $('#sndB').onclick = () => { save.sound = !save.sound; LS.set('bj_kart', save); if (!save.sound) stopEngine(); menuUI() };
$('#again').onclick = () => { if (online) { if (online.sess) online.sess.close(); online = null; $('#again').textContent = 'Race again'; showOnline() } else startRace() }; $('#toMenu').onclick = () => toMenu(); $('#quit').onclick = () => toMenu();
$('#full').onclick = async () => { const st = $('#stage'); try { if (document.fullscreenElement) await document.exitFullscreen(); else { await st.requestFullscreen(); try { await screen.orientation.lock('landscape') } catch (e) { } } } catch (e) { } };
if (!document.fullscreenEnabled) $('#full').classList.add('hidden');
function toMenu() { if (online && online.sess) { online.sess.close(); online = null; lobbyUI && lobbyUI.reset() } $('#again').textContent = 'Race again'; ['online', 'waiting'].forEach(x => $('#' + x).classList.add('hidden')); mode = 'menu'; stopEngine(); ['hud', 'results', 'touch'].forEach(x => $('#' + x).classList.add('hidden')); $('#menu').classList.remove('hidden'); menuUI() }

/* ---------- minimap ---------- */
const mm = $('#mini').getContext('2d'); let mmBounds = null;
function drawMini() {
 if (!mmBounds) { let minX = 1e9, maxX = -1e9, minZ = 1e9, maxZ = -1e9; for (const p of pts) { minX = Math.min(minX, p.x); maxX = Math.max(maxX, p.x); minZ = Math.min(minZ, p.z); maxZ = Math.max(maxZ, p.z) } mmBounds = { minX, maxX, minZ, maxZ } }
 const { minX, maxX, minZ, maxZ } = mmBounds, s = Math.min(140 / (maxX - minX), 110 / (maxZ - minZ)); const X = x => 10 + (x - minX) * s, Y = z => 10 + (z - minZ) * s;
 mm.clearRect(0, 0, 160, 130); mm.strokeStyle = 'rgba(255,255,255,.85)'; mm.lineWidth = 5; mm.beginPath(); pts.forEach((p, i) => i ? mm.lineTo(X(p.x), Y(p.z)) : mm.moveTo(X(p.x), Y(p.z))); mm.closePath(); mm.stroke();
 for (const r of racers) { mm.fillStyle = '#' + r.d.col.toString(16).padStart(6, '0'); mm.beginPath(); mm.arc(X(r.x), Y(r.z), r === me ? 5 : 4, 0, 7); mm.fill(); if (r === me) { mm.strokeStyle = '#fff'; mm.lineWidth = 2; mm.stroke() } }
}

/* ---------- loop ---------- */
const camPos = new THREE.Vector3(0, 8, 20); let last = 0, menuT = 0;
function frame(ts) {
 requestAnimationFrame(frame); const dt = Math.min(.05, (ts - last) / 1000 || 0); last = ts; if (document.hidden) return; bumpT -= dt;
 if (mode === 'menu') { menuT += dt * .06; const i = Math.floor((menuT % 1) * N), p = pts[i]; cam.position.set(p.x + 30, 22, p.z + 30); cam.lookAt(p.x, 0, p.z); renderer.render(scene, cam); return }
 if (mode === 'count') { count -= dt; const c = Math.ceil(count); if (c !== $('#count')._c) { $('#count')._c = c; $('#count').textContent = c > 0 && c <= 3 ? c : ''; if (c > 0 && c <= 3) beep(440, .2) } if (count <= 0) { mode = 'race'; $('#count').textContent = 'GO!'; beep(880, .4); setTimeout(() => $('#count').textContent = '', 700) } }
 if (mode === 'race' || mode === 'finish') { for (let rep = 0; rep < (window.__ks || 1); rep++) { raceT += dt; for (const k of racers) physics(k, dt); if (!online) collide() } }
 if (online && online.sess && me && (mode === 'race' || mode === 'finish' || mode === 'count')) { sendT -= dt; if (sendT <= 0) { sendT = 1 / 15; online.sess.send({ t: 'st', x: +me.x.toFixed(2), z: +me.z.toFixed(2), h: +me.h.toFixed(3), v: +me.v.toFixed(1), i: me.idx, l: me.lap, hf: me.half ? 1 : 0, b: +me.boost.toFixed(2), dd: me.driftDir, s: +me.steer.toFixed(2) }) } }
 for (const k of racers) { k.g.position.set(k.x, 0, k.z); k.g.rotation.y = k.h + (k.driftDir ? k.driftDir * .35 : 0); k.wheels.forEach(w => w.rotation.x += k.v * dt * 2); k.flame.visible = k.boost > 0; k.flame.scale.setScalar(.8 + Math.random() * .5); k.john.head.rotation.y = -k.steer * .3 }
 if (me) { const back = new THREE.Vector3(-Math.sin(me.h) * 9, 4.2, -Math.cos(me.h) * 9); const want = new THREE.Vector3(me.x, 0, me.z).add(back); camPos.lerp(want, Math.min(1, dt * 6)); cam.position.copy(camPos); cam.lookAt(me.x + Math.sin(me.h) * 6, 1.5, me.z + Math.cos(me.h) * 6); cam.fov = 66 + (me.boost > 0 ? 10 : 0) + Math.max(0, me.v - 20) * .3; cam.updateProjectionMatrix() }
 if (eng && me) { const f = 60 + Math.abs(me.v) * 6; eng.o.frequency.setTargetAtTime(f, ac.currentTime, .05); eng.o2.frequency.setTargetAtTime(f * .5, ac.currentTime, .05) }
 if (me && mode !== 'menu') { const pos = place(); $('#pos').innerHTML = `${pos}<sup>${['', 'st', 'nd', 'rd', 'th'][pos]}</sup>`; $('#lap').textContent = `Lap ${Math.min(laps, Math.max(1, me.lap + 1))}/${laps}`; $('#time').textContent = fmt(raceT); $('#spd').textContent = Math.round(Math.abs(me.v) * 3.6) + ' km/h'; $('#drift').style.opacity = me.drift > .9 ? 1 : me.drift > 0 ? .5 : 0; drawMini() }
 renderer.render(scene, cam);
}
let lobbyUI = null;
function showOnline() { $('#menu').classList.add('hidden'); $('#results').classList.add('hidden'); $('#online').classList.remove('hidden'); if (!lobbyUI && window.BJLobby) lobbyUI = BJLobby.mount($('#lobbyBox'), { kind: 'kart', onStart: startOnline }); lobbyUI && lobbyUI.reset() }
$('#goOnline').onclick = () => { A(); showOnline() }; $('#onlineBack').onclick = () => toMenu();
if (/online/.test(location.search) || sessionStorage.getItem('bj_accept')) setTimeout(showOnline, 50);
resize(); menuUI(); $('#loading').classList.add('hidden'); $('#menu').classList.remove('hidden'); requestAnimationFrame(frame);
window.__kart = { get me() { return me }, get mode() { return mode }, get racers() { return racers }, input, startRace, place };
