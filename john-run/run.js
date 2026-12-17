/* John Run: endless 3-lane runner through Big John's Pizzeria. */
import { THREE, makeJohn, $, LS, mobile, needWebGL, makeRenderer, myJohn, tex, lam, tone, noise, A, soundOn, setSound, fullscreen, swipes } from '../3d-common.js';
needWebGL($('#loading'));
const { renderer, addCam } = makeRenderer($('#gl'), $('#stage'));
const scene = new THREE.Scene(); scene.background = new THREE.Color(0x1a0c14); scene.fog = new THREE.Fog(0x1a0c14, 30, 95);
const cam = new THREE.PerspectiveCamera(65, 1.6, .1, 200); addCam(cam);
scene.add(new THREE.HemisphereLight(0xffe8e0, 0x302028, 1.15)); const key = new THREE.DirectionalLight(0xffffff, 1.2); key.position.set(4, 10, 6); scene.add(key);
const LANES = [-2.3, 0, 2.3], SEG = 20, NSEG = 6;
/* ---------- the endless corridor ---------- */
const floorT = tex(128, 128, (g) => { for (let y = 0; y < 4; y++)for (let x = 0; x < 4; x++) { g.fillStyle = (x + y) % 2 ? '#191515' : '#e6dfd0'; g.fillRect(x * 32, y * 32, 32, 32) } }, [4, 8]);
const wallT = tex(256, 256, (g) => { g.fillStyle = '#3b3440'; g.fillRect(0, 0, 256, 256); g.fillStyle = '#262028'; g.fillRect(0, 150, 256, 106); g.fillStyle = '#c8102e'; g.fillRect(0, 142, 256, 10); for (let x = 0; x < 256; x += 32) { g.fillRect(x, 160, 16, 16); g.fillRect(x + 16, 176, 16, 16) } }, [2, 1]);
const posterTex = ['RUN!', 'PIZZA', 'BIG JOHN', 'FASTER', 'DON’T STOP', 'SMILE'].map(t => tex(256, 340, (g) => { g.fillStyle = '#e8e0d0'; g.fillRect(0, 0, 256, 340); g.fillStyle = '#c8102e'; g.font = '900 54px Impact, Arial Black, sans-serif'; g.textAlign = 'center'; g.fillText(t, 128, 180) }));
const segs = [];
for (let i = 0; i < NSEG; i++) {
 const g = new THREE.Group();
 const fl = new THREE.Mesh(new THREE.PlaneGeometry(9, SEG), lam(0xffffff, { map: floorT })); fl.rotation.x = -Math.PI / 2; g.add(fl);
 for (const s of [-1, 1]) { const w = new THREE.Mesh(new THREE.PlaneGeometry(SEG, 5), lam(0xffffff, { map: wallT })); w.position.set(s * 4.5, 2.5, 0); w.rotation.y = -s * Math.PI / 2; g.add(w); const p = new THREE.Mesh(new THREE.PlaneGeometry(1.4, 1.9), lam(0xffffff, { map: posterTex[(i * 2 + (s > 0 ? 1 : 0)) % posterTex.length] })); p.position.set(s * 4.45, 2.6, -3 + s * 4); p.rotation.y = -s * Math.PI / 2; g.add(p) }
 const ceil = new THREE.Mesh(new THREE.PlaneGeometry(9, SEG), lam(0x140c10)); ceil.rotation.x = Math.PI / 2; ceil.position.y = 5; g.add(ceil);
 const lamp = new THREE.Mesh(new THREE.BoxGeometry(2.4, .1, .5), new THREE.MeshBasicMaterial({ color: 0xfff2d0 })); lamp.position.set(0, 4.9, 0); g.add(lamp);
 g.position.z = -i * SEG; scene.add(g); segs.push(g);
}
/* ---------- the player ---------- */
const me = myJohn(); me.root.rotation.y = Math.PI; me.root.scale.setScalar(.8); scene.add(me.root);
const chaser = makeJohn('bj'); chaser.root.scale.setScalar(1.25); chaser.root.position.set(0, 0, 12); scene.add(chaser.root); chaser.face('creepy');
/* ---------- obstacles (pooled) ---------- */
const stripe = tex(64, 16, (g) => { for (let i = 0; i < 8; i++) { g.fillStyle = i % 2 ? '#fff' : '#c8102e'; g.fillRect(i * 8, 0, 8, 16) } });
function makeBarrier() { const g = new THREE.Group(); const b = new THREE.Mesh(new THREE.BoxGeometry(2, .5, .3), lam(0xffffff, { map: stripe })); b.position.y = .7; g.add(b); for (const s of [-1, 1]) { const l = new THREE.Mesh(new THREE.BoxGeometry(.12, .7, .12), lam(0x555555)); l.position.set(s * .85, .35, 0); g.add(l) } return g }
function makeBar() { const g = new THREE.Group(); const b = new THREE.Mesh(new THREE.BoxGeometry(2.1, .35, .35), lam(0xffffff, { map: stripe })); b.position.y = 1.75; g.add(b); for (const s of [-1, 1]) { const l = new THREE.Mesh(new THREE.BoxGeometry(.14, 1.95, .14), lam(0x555555)); l.position.set(s * 1, .97, 0); g.add(l) } return g }
function makeTable() { const g = new THREE.Group(); const t = new THREE.Mesh(new THREE.BoxGeometry(2, 1.6, 1.4), lam(0x8a1b2b)); t.position.y = .8; g.add(t); const top = new THREE.Mesh(new THREE.BoxGeometry(2.1, .12, 1.5), lam(0xeeeeee)); top.position.y = 1.66; g.add(top); const pz = new THREE.Mesh(new THREE.CylinderGeometry(.45, .45, .08, 16), lam(0xd23a1f)); pz.position.y = 1.76; g.add(pz); return g }
const crewKinds = ['party', 'chef', 'cowboy', 'bj'];
const pools = { barrier: [], bar: [], table: [], crew: [], coin: [] };
const coinGeo = new THREE.ConeGeometry(.32, .12, 3), coinMat = lam(0xf5c26b, { emissive: 0x553300 });
function get(type) { const free = pools[type].find(o => !o.active); if (free) { free.active = true; free.mesh.visible = true; return free }
 let mesh; if (type === 'barrier') mesh = makeBarrier(); else if (type === 'bar') mesh = makeBar(); else if (type === 'table') mesh = makeTable(); else if (type === 'crew') { const j = makeJohn(crewKinds[pools.crew.length % 4]); j.root.scale.setScalar(.85); j.face('creepy'); mesh = j.root } else { mesh = new THREE.Mesh(coinGeo, coinMat); mesh.rotation.x = Math.PI / 2 }
 scene.add(mesh); const o = { type, mesh, active: true }; pools[type].push(o); return o }
let objs = [];
function spawnRow(z) {
 const r = Math.random(); const free = Math.floor(Math.random() * 3); const types = [];
 for (let l = 0; l < 3; l++) {
  if (l === free) { types.push(Math.random() < .5 ? 'coin' : null); continue }
  const x = Math.random(); types.push(x < .25 ? 'barrier' : x < .45 ? 'bar' : x < .65 ? (dist > 300 ? 'crew' : 'table') : x < .78 ? 'table' : x < .9 ? 'coin' : null);
 }
 types.forEach((t, l) => { if (!t) return; if (t === 'coin') { for (let k = 0; k < 4; k++) { const o = get('coin'); o.lane = l; o.z = z - k * 1.6; o.y = 1; objs.push(o) } return }
  const o = get(t); o.lane = l; o.z = z; o.y = 0; o.mesh.rotation.y = t === 'crew' ? 0 : 0; objs.push(o) });
}
/* ---------- state ---------- */
let mode = 'menu', speed = 14, dist = 0, coins = 0, lane = 1, x = 0, y = 0, vy = 0, slide = 0, nextRow = -40, deadT = 0, t = 0, best = LS.get('bj_run_best', 0), totalCoins = LS.get('bj_run_coins', 0);
function reset() { objs.forEach(o => { o.active = false; o.mesh.visible = false }); objs = []; speed = 14; dist = 0; coins = 0; lane = 1; x = 0; y = 0; vy = 0; slide = 0; nextRow = -30; deadT = 0; chaser.root.position.z = 12; for (let z = -30; z > -100; z -= 14) spawnRow(z); nextRow = -100 }
function start() { A(); reset(); mode = 'play'; ['menu', 'over'].forEach(i => $('#' + i).classList.add('hidden')); $('#hud').classList.remove('hidden'); tone(523, 523, .1); tone(784, 784, .15, 'square', .08, .1) }
function crash(what) { if (mode !== 'play') return; mode = 'dead'; deadT = 0; noise(.4, .35, 800); tone(300, 60, .6, 'sawtooth', .12);
 const score = Math.floor(dist) + coins * 10; totalCoins += coins; LS.set('bj_run_coins', totalCoins); const nb = score > best; if (nb) { best = score; LS.set('bj_run_best', best) }
 setTimeout(() => { $('#hud').classList.add('hidden'); $('#over').classList.remove('hidden'); $('#oT').textContent = nb ? 'New best!' : 'Caught!'; $('#oX').innerHTML = `${what}<br>Score <b>${score}</b> · ${Math.floor(dist)} m · ${coins} pizza slices<br>Best ${best}` }, 900) }
function act(a) {
 if (mode !== 'play') { if (a === 'tap' || a === 'up') { if (mode === 'menu' || (mode === 'dead' && deadT > 1.2)) start() } return }
 if (a === 'left' && lane > 0) { lane--; tone(400, 500, .06, 'triangle', .05) } else if (a === 'right' && lane < 2) { lane++; tone(400, 500, .06, 'triangle', .05) }
 else if (a === 'up' && y < .05) { vy = 11; slide = 0; tone(300, 700, .15, 'triangle', .07) } else if (a === 'down') { slide = .8; if (y > 0) vy = -18; tone(500, 200, .12, 'sine', .07) }
}
swipes($('#stage'), act);
addEventListener('keydown', e => { const k = e.key.toLowerCase(); const m = { arrowleft: 'left', a: 'left', arrowright: 'right', d: 'right', arrowup: 'up', w: 'up', ' ': 'up', arrowdown: 'down', s: 'down' }[k]; if (m) { e.preventDefault(); act(m) } });
$('#go').onclick = start; $('#again').onclick = start; $('#full').onclick = () => fullscreen($('#stage'));
$('#snd').onclick = () => { setSound(!soundOn); $('#snd').textContent = 'Sound: ' + (soundOn ? 'on' : 'off') }; $('#snd').textContent = 'Sound: ' + (soundOn ? 'on' : 'off');
$('#mBest').textContent = best ? `Best ${best} · ${totalCoins} pizza slices collected` : '';
/* ---------- loop ---------- */
let last = 0;
function frame(ts) {
 requestAnimationFrame(frame); const dt = Math.min(.04, (ts - last) / 1000 || 0); last = ts; if (document.hidden) return; t += dt;
 const run = mode === 'play' ? speed : mode === 'menu' ? 8 : 0;
 if (mode === 'play') { speed = Math.min(34, speed + dt * .35); dist += speed * dt }
 // scroll the world toward the camera
 for (const s of segs) { s.position.z += run * dt; if (s.position.z > SEG) s.position.z -= NSEG * SEG }
 if (mode === 'play') { nextRow += run * dt; let gap = 11 + Math.random() * 6 + speed * .12; while (nextRow - gap > -112) { nextRow -= gap; spawnRow(nextRow); gap = 11 + Math.random() * 6 + speed * .12 } }
 for (const o of objs) { o.z += run * dt; o.mesh.position.set(LANES[o.lane], o.type === 'coin' ? o.y + Math.sin(t * 4 + o.z) * .1 : 0, o.z); if (o.type === 'coin') o.mesh.rotation.z += dt * 4; if (o.z > 12) { o.active = false; o.mesh.visible = false } }
 objs = objs.filter(o => o.active);
 // player movement
 x += (LANES[lane] - x) * Math.min(1, dt * 14); vy -= 30 * dt; y = Math.max(0, y + vy * dt); if (y === 0) vy = Math.max(0, vy); slide = Math.max(0, slide - dt);
 me.root.position.set(x, y, 0); me.root.scale.set(.8, slide > 0 ? .5 : .8, .8);
 const sw = mode === 'dead' ? 0 : Math.sin(t * speed * .7); me.arms[0].rotation.x = sw * .9 - .2; me.arms[1].rotation.x = -sw * .9 - .2; if (y === 0 && mode === 'play' && slide === 0) me.root.position.y = Math.abs(sw) * .12;
 if (mode === 'dead') { deadT += dt; me.root.rotation.x = Math.min(1.3, deadT * 3) }
 else me.root.rotation.x = slide > 0 ? -.5 : 0;
 // collisions
 if (mode === 'play') for (const o of objs) { if (Math.abs(o.z) > .7) continue; const myLane = Math.round((x + 2.3) / 2.3); if (o.lane !== myLane) continue;
  if (o.type === 'coin') { if (Math.abs(o.y - (y + 1)) < 1.4) { coins++; o.active = false; o.mesh.visible = false; tone(880, 1320, .08, 'triangle', .06) } }
  else if (o.type === 'barrier') { if (y < .75) crash('You tripped over a barrier.') } else if (o.type === 'bar') { if (slide <= 0) crash('You hit a bar. Slide under those.') }
  else crash(o.type === 'crew' ? 'You ran straight into the crew.' : 'You ran into a pizza table.') }
 // Big John chases you
 chaser.root.position.x += (x - chaser.root.position.x) * dt * 2; chaser.root.position.z += ((mode === 'dead' ? 1.6 : 11) - chaser.root.position.z) * dt * (mode === 'dead' ? 3 : 1.5); chaser.root.rotation.y = Math.PI; const csw = Math.sin(t * 9); chaser.arms[0].rotation.x = csw - .6; chaser.arms[1].rotation.x = -csw - .6; chaser.root.position.y = Math.abs(csw) * .15;
 // camera
 const cx = x * .55; cam.position.set(cx, 3.6 + y * .3, 6.5); cam.lookAt(cx * .6, 1.4, -6);
 if (mode === 'play') { $('#score').textContent = Math.floor(dist) + coins * 10; $('#coins').textContent = coins; $('#spd').textContent = Math.round(speed * 3.6) + ' km/h' }
 renderer.render(scene, cam);
}
$('#loading').classList.add('hidden'); $('#menu').classList.remove('hidden'); requestAnimationFrame(frame);
window.__run = { get mode() { return mode }, get dist() { return dist }, get coins() { return coins }, act, get objs() { return objs }, get lane() { return lane } };
