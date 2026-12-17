/* John's Obby: a 3D obstacle course. */
import { THREE, $, LS, mobile, needWebGL, makeRenderer, myJohn, tex, lam, tone, noise, A, soundOn, setSound, fullscreen } from '../3d-common.js';
needWebGL($('#loading'));
const { renderer, addCam } = makeRenderer($('#gl'), $('#stage'));
const scene = new THREE.Scene();
const sky = tex(4, 256, (g) => { const gr = g.createLinearGradient(0, 0, 0, 256); gr.addColorStop(0, '#4aa3ff'); gr.addColorStop(.7, '#bfe3ff'); gr.addColorStop(1, '#ffffff'); g.fillStyle = gr; g.fillRect(0, 0, 4, 256) }); scene.background = sky;
scene.fog = new THREE.Fog(0xbfe3ff, 60, 160);
const cam = new THREE.PerspectiveCamera(65, 1.6, .1, 400); addCam(cam);
scene.add(new THREE.HemisphereLight(0xffffff, 0x88aa88, 1.2)); const sun = new THREE.DirectionalLight(0xffffff, 1.4); sun.position.set(30, 60, 20); scene.add(sun);
/* studs texture, like classic building bricks */
const studT = tex(64, 64, (g) => { g.fillStyle = '#ffffff'; g.fillRect(0, 0, 64, 64); g.fillStyle = 'rgba(0,0,0,.10)'; g.beginPath(); g.arc(32, 32, 14, 0, 7); g.fill(); g.fillStyle = 'rgba(255,255,255,.6)'; g.beginPath(); g.arc(29, 29, 10, 0, 7); g.fill(); g.strokeStyle = 'rgba(0,0,0,.08)'; g.strokeRect(0, 0, 64, 64) });
studT.wrapS = studT.wrapT = THREE.RepeatWrapping;
const COLS = [0x2f6fd6, 0x3ddc84, 0xf5c518, 0xff8a2a, 0xb04fe0, 0x35c9f0, 0xe0569b];
/* ---------- level ---------- */
const solids = [], killers = [], spinners = [], pads = [], checks = [];
let ci = 0;
function box(x, y, z, w, h, d, opt = {}) {
 const t = studT.clone(); t.needsUpdate = true; t.repeat.set(Math.max(1, w / 2), Math.max(1, d / 2));
 const col = opt.col ?? COLS[ci++ % COLS.length];
 const mat = opt.lava ? new THREE.MeshLambertMaterial({ color: 0xff3b1f, emissive: 0xaa1500 }) : lam(col, { map: t, transparent: !!opt.fade });
 const m = new THREE.Mesh(new THREE.BoxGeometry(w, h, d), mat); m.position.set(x, y, z); scene.add(m);
 const b = { m, x, y, z, w, h, d, ox: x, oy: y, oz: z, ...opt, dx: 0, dy: 0, dz: 0, solid: true };
 if (opt.lava) killers.push(b); else solids.push(b); return b;
}
function spinner(x, y, z, len, speed) { const g = new THREE.Group(); g.position.set(x, y, z); const bar = new THREE.Mesh(new THREE.BoxGeometry(len, .5, .5), new THREE.MeshLambertMaterial({ color: 0xff3b1f, emissive: 0x661000 })); g.add(bar); const hub = new THREE.Mesh(new THREE.CylinderGeometry(.35, .35, 1.2, 12), lam(0x444444)); hub.position.y = -.4; g.add(hub); scene.add(g); spinners.push({ g, x, y, z, len, speed, a: 0 }) }
function pad(x, y, z) { const m = new THREE.Mesh(new THREE.CylinderGeometry(.9, .9, .25, 20), new THREE.MeshLambertMaterial({ color: 0xffe14a, emissive: 0x665500 })); m.position.set(x, y + .12, z); scene.add(m); pads.push({ x, y, z, m }) }
function checkpoint(x, y, z, n) { const b = box(x, y, z, 5, 1, 5, { col: 0x2bb24c }); const f = new THREE.Group(); const pole = new THREE.Mesh(new THREE.CylinderGeometry(.08, .08, 3, 8), lam(0xdddddd)); pole.position.y = 1.5; f.add(pole); const flag = new THREE.Mesh(new THREE.PlaneGeometry(1.2, .8), new THREE.MeshLambertMaterial({ color: 0xff3b5c, side: THREE.DoubleSide })); flag.position.set(.6, 2.6, 0); f.add(flag); f.position.set(x + 1.8, y + .5, z - 1.8); scene.add(f); checks.push({ x, y: y + .5, z, n, b, flag }) }
// build the course along -z
let Z = 0, Y = 0;
checkpoint(0, 0, 0, 0); Z = -5;
function stage(n, build) { build(); checkpoint(0, Y, Z - 3, n); Z -= 6 }
stage(1, () => { for (let i = 0; i < 4; i++) { Z -= 4; box(0, Y, Z, 3, 1, 3) } Z -= 2 });
stage(2, () => { const gaps = [4.5, 5, 5.5, 6]; for (const g of gaps) { Z -= g; box((Math.random() - .5) * 2, Y, Z, 2.6, 1, 2.6) } Z -= 2 });
stage(3, () => { Z -= 3; const start = Z; box(0, Y - .4, Z - 9, 8, .4, 20, { lava: true }); for (let i = 0; i < 6; i++) { Z -= 3; box(((i % 2) * 2 - 1) * 1.6, Y, Z, 2, 1, 2) } Z -= 4 });
stage(4, () => { for (let i = 0; i < 3; i++) { Z -= 5.5; box(0, Y, Z, 3, 1, 3, { move: { ax: 'x', amp: 3, sp: .9 + i * .25, ph: i } }) } Z -= 3 });
stage(5, () => { Z -= 4; box(0, Y, Z - 6, 6, 1, 14); spinner(0, Y + 1.1, Z - 3, 6, 1.6); spinner(0, Y + 1.1, Z - 9, 6, -2); Z -= 13 });
stage(6, () => { Z -= 4; box(0, Y, Z, 4, 1, 4); pad(0, Y + .5, Z); Y += 5; Z -= 5; box(0, Y, Z, 4, 1, 4); pad(0, Y + .5, Z); Y += 5; Z -= 5; box(0, Y, Z, 4, 1, 4); Z -= 2 });
stage(7, () => { Z -= 3; box(0, Y, Z - 5, .8, 1, 10); Z -= 10.4; box(2, Y, Z, 4.8, 1, .8); box(4, Y, Z - 5, .8, 1, 10); Z -= 10.4; box(2, Y, Z, 4.8, 1, .8); box(0, Y, Z - 4, .8, 1, 8); Z -= 9 });
stage(8, () => { for (let i = 0; i < 6; i++) { Z -= 3.6; box(((i % 3) - 1) * 1.8, Y, Z, 2.4, 1, 2.4, { fade: true, col: 0xf0f0f0 }) } Z -= 2 });
stage(9, () => { for (let i = 0; i < 7; i++) { Z -= 3; Y += 1.4; box(i % 2 ? 2 : -2, Y, Z, 2.4, 1, 2.4) } Z -= 2 });
stage(10, () => { Z -= 4; box(0, Y, Z - 8, 7, 1, 18); spinner(0, Y + 1.1, Z - 3, 7, 2); spinner(0, Y + 1.1, Z - 8, 7, -2.4); spinner(0, Y + 1.1, Z - 13, 7, 2.8); Z -= 17 });
stage(11, () => { for (let i = 0; i < 4; i++) { Z -= 4.6; box(0, Y + .6, Z, 3.4, 1, 3.4, { move: { ax: 'y', amp: 1.2, sp: 1, ph: -i * .9 } }) } Y += 0; Z -= 3 });
stage(12, () => { Z -= 3; box(0, Y - .4, Z - 10, 9, .4, 22, { lava: true }); for (let i = 0; i < 3; i++) { Z -= 6.5; box(0, Y, Z, 2.8, 1, 2.8, { move: { ax: 'x', amp: 2.8, sp: 1.3, ph: i * 2 } }) } Z -= 5 });
stage(13, () => { Z -= 4; box(0, Y, Z, 3, 1, 3); pad(0, Y + .5, Z); Y += 5; Z -= 4.5; box(0, Y, Z, 2.4, 1, 2.4, { fade: true, col: 0xf0f0f0 }); Z -= 4; box(-2, Y + 1, Z, 2.4, 1, 2.4); Y += 1; pad(-2, Y + .5, Z); Y += 5; Z -= 4.5; box(0, Y, Z, 3, 1, 3); Z -= 2 });
stage(14, () => { const L = [5.2, 6, 6.6]; for (const g of L) { Z -= g; box(0, Y, Z, 2.4, 1, 2.4) } Z -= 2 });
// finale
Z -= 4; box(0, Y, Z, 2.2, 1, 2.2, { fade: true, col: 0xf0f0f0 }); Z -= 4; box(0, Y, Z - 4, 7, 1, 10); spinner(0, Y + 1.1, Z - 4, 7, 3); Z -= 12;
const endPlat = box(0, Y, Z, 8, 1, 8, { col: 0xf5c518 }); const trophy = new THREE.Group(); const cup = new THREE.Mesh(new THREE.CylinderGeometry(.7, .35, 1.1, 16), new THREE.MeshLambertMaterial({ color: 0xffd84a, emissive: 0x664400 })); cup.position.y = 1.6; trophy.add(cup); const st = new THREE.Mesh(new THREE.BoxGeometry(.8, .8, .8), lam(0x8a5a34)); st.position.y = .9; trophy.add(st); trophy.position.set(0, Y + .5, Z); scene.add(trophy);
const END = { x: 0, y: Y + .5, z: Z };
const TOTAL = 14;
// scenery: clouds and a big Big John statue
for (let i = 0; i < 40; i++) { const c = new THREE.Group(); for (let k = 0; k < 3; k++) { const s = new THREE.Mesh(new THREE.SphereGeometry(2 + Math.random() * 2, 10, 8), new THREE.MeshLambertMaterial({ color: 0xffffff, emissive: 0x666666 })); s.position.set(k * 3, Math.random(), Math.random()); c.add(s) } c.position.set((Math.random() < .5 ? -1 : 1) * (18 + Math.random() * 60), -10 + Math.random() * 40, 20 - Math.random() * (Math.abs(Z) + 60)); scene.add(c) }
/* ---------- player ---------- */
const me = myJohn(); me.root.scale.setScalar(.6); scene.add(me.root);
const P = { x: 0, y: .5, z: 0, vx: 0, vy: 0, vz: 0, ground: null, yaw: Math.PI, face: Math.PI };
const HW = .32, HH = 1.45;
let spawn = { x: 0, y: .5, z: 0 }, stageN = 0, deaths = 0, timeT = 0, mode = 'menu', won = false, camYaw = 0, best = LS.get('bj_obby_best', null), saved = LS.get('bj_obby_save', null);
const input = { f: 0, r: 0, jump: false };
function respawn() { P.x = spawn.x; P.y = spawn.y; P.z = spawn.z; P.vx = P.vy = P.vz = 0; P.ground = null; camYaw = 0 }
function die(why) { deaths++; noise(.25, .25, 900); tone(400, 120, .35, 'sawtooth', .08); flash(why); respawn() }
let flashT = null; function flash(t) { const e = $('#msg'); e.textContent = t; e.classList.add('on'); clearTimeout(flashT); flashT = setTimeout(() => e.classList.remove('on'), 1300) }
const ov = (a1, a2, b1, b2) => a1 < b2 && a2 > b1;
function hits(b, px, py, pz) { if (b.fade && b.gone) return false; return ov(px - HW, px + HW, b.x - b.w / 2, b.x + b.w / 2) && ov(py, py + HH, b.y - b.h / 2, b.y + b.h / 2) && ov(pz - HW, pz + HW, b.z - b.d / 2, b.z + b.d / 2) }
function step(dt) {
 // moving and fading platforms
 const tt = performance.now() / 1000;
 for (const b of solids) {
  if (b.move) { const v = Math.sin(tt * b.move.sp + b.move.ph) * b.move.amp; const nx = b.move.ax === 'x' ? b.ox + v : b.ox, ny = b.move.ax === 'y' ? b.oy + v : b.oy; b.dx = nx - b.x; b.dy = ny - b.y; b.x = nx; b.y = ny; b.m.position.set(b.x, b.y, b.z) }
  if (b.fade) { if (b.touchT != null && !b.gone) { b.touchT += dt; b.m.material.opacity = Math.max(.2, 1 - b.touchT / .7); if (b.touchT > .7) { b.gone = true; b.m.visible = false; b.backT = 2.5 } } if (b.gone) { b.backT -= dt; if (b.backT <= 0) { b.gone = false; b.m.visible = true; b.touchT = null; b.m.material.opacity = 1 } } }
 }
 // ride the platform you stand on
 if (P.ground && P.ground.move) { P.x += P.ground.dx; P.y += P.ground.dy }
 // input relative to camera
 const sp = 7.2, fwd = input.f, rt = input.r, len = Math.hypot(fwd, rt) || 1;
 const sx = Math.sin(camYaw), cz = Math.cos(camYaw);
 const wx = (-fwd * sx + rt * cz) / len * Math.min(1, Math.hypot(fwd, rt)), wz = (-fwd * cz - rt * sx) / len * Math.min(1, Math.hypot(fwd, rt));
 const acc = P.ground ? 14 : 6; P.vx += (wx * sp - P.vx) * Math.min(1, acc * dt); P.vz += (wz * sp - P.vz) * Math.min(1, acc * dt);
 if (Math.hypot(wx, wz) > .1) P.face = Math.atan2(wx, wz);
 if (input.jump && P.ground) { P.vy = 11.5; P.ground = null; tone(300, 600, .1, 'triangle', .05) }
 P.vy -= 30 * dt; if (P.vy < -30) P.vy = -30;
 // move one axis at a time and push out of solids
 P.x += P.vx * dt; for (const b of solids) if (hits(b, P.x, P.y + .35, P.z)) { P.x = P.vx > 0 ? b.x - b.w / 2 - HW - .001 : b.x + b.w / 2 + HW + .001; P.vx = 0 }
 P.z += P.vz * dt; for (const b of solids) if (hits(b, P.x, P.y + .35, P.z)) { P.z = P.vz > 0 ? b.z - b.d / 2 - HW - .001 : b.z + b.d / 2 + HW + .001; P.vz = 0 }
 const wasGround = P.ground; P.y += P.vy * dt; P.ground = null;
 for (const b of solids) if (hits(b, P.x, P.y, P.z)) { if (P.vy <= 0) { P.y = b.y + b.h / 2; P.vy = 0; P.ground = b; if (b.fade && b.touchT == null) b.touchT = 0 } else { P.y = b.y - b.h / 2 - HH - .001; P.vy = 0 } }
 if (P.ground && !wasGround) tone(120, 80, .06, 'sine', .04);
 // hazards
 for (const k of killers) if (ov(P.x - HW, P.x + HW, k.x - k.w / 2, k.x + k.w / 2) && ov(P.z - HW, P.z + HW, k.z - k.d / 2, k.z + k.d / 2) && P.y < k.y + k.h / 2 + .05) return die('Lava!');
 for (const s of spinners) { s.a += s.speed * dt; s.g.rotation.y = s.a; const lx = (P.x - s.x) * Math.cos(s.a) - (P.z - s.z) * Math.sin(s.a), lz = (P.x - s.x) * Math.sin(s.a) + (P.z - s.z) * Math.cos(s.a); if (Math.abs(lx) < s.len / 2 + HW && Math.abs(lz) < .25 + HW && ov(P.y, P.y + HH, s.y - .25, s.y + .25)) { const push = Math.sign(s.speed) * 9; P.vx = -Math.sin(s.a) * push; P.vz = -Math.cos(s.a) * push; P.vy = 7; tone(200, 100, .2, 'square', .06) } }
 for (const p of pads) if (P.ground && Math.hypot(P.x - p.x, P.z - p.z) < .95 && Math.abs(P.y - (p.y)) < .3) { P.vy = 20; P.ground = null; tone(300, 1200, .25, 'square', .06) }
 for (const c of checks) if (c.n > stageN && P.ground === c.b) { stageN = c.n; spawn = { x: c.x, y: c.y, z: c.z }; c.flag.material.color.set(0x2bdc5c); tone(523, 523, .1, 'triangle', .07); tone(784, 784, .15, 'triangle', .07, .1); flash(`Stage ${stageN} done!`); LS.set('bj_obby_save', { stageN, spawn, deaths, timeT }) }
 if (P.y < spawn.y - 16) die('You fell!');
 if (!won && P.ground === endPlat) win();
}
function win() { won = true; mode = 'won'; [523, 659, 784, 1047, 1319].forEach((f, i) => tone(f, f, .3, 'triangle', .08, i * .12)); if (best == null || timeT < best) { best = timeT; LS.set('bj_obby_best', best) } LS.set('bj_obby_save', null);
 $('#hud').classList.add('hidden'); $('#won').classList.remove('hidden'); $('#wX').innerHTML = `Time <b>${fmt(timeT)}</b> · ${deaths} falls<br>Best ${fmt(best)}` }
const fmt = t => { const m = Math.floor(t / 60), s = (t % 60).toFixed(1); return `${m}:${s.padStart(4, '0')}` };
function start(fromSave) { A(); won = false; if (fromSave && saved) { stageN = saved.stageN; spawn = saved.spawn; deaths = saved.deaths; timeT = saved.timeT; for (const c of checks) if (c.n <= stageN) c.flag.material.color.set(0x2bdc5c) } else { stageN = 0; spawn = { x: 0, y: .5, z: 0 }; deaths = 0; timeT = 0; for (const c of checks) c.flag.material.color.set(0xff3b5c) } respawn(); mode = 'play'; ['menu', 'won'].forEach(i => $('#' + i).classList.add('hidden')); $('#hud').classList.remove('hidden'); $('#touch').classList.toggle('hidden', !mobile) }
/* ---------- input ---------- */
const K = {};
addEventListener('keydown', e => { K[e.key.toLowerCase()] = true; if ([' ', 'arrowup', 'arrowdown', 'arrowleft', 'arrowright'].includes(e.key.toLowerCase())) e.preventDefault(); if (e.key === 'Escape' && mode === 'play') toMenu() });
addEventListener('keyup', e => { K[e.key.toLowerCase()] = false });
function keys() { if ((mobile && joy.active) || window.__botOn) return; input.f = (K.w || K.arrowup ? 1 : 0) - (K.s || K.arrowdown ? 1 : 0); input.r = (K.d ? 1 : 0) - (K.a ? 1 : 0); if (K.arrowleft) camYaw += .04; if (K.arrowright) camYaw -= .04; if (!mobile) input.jump = !!K[' '] }
// mouse drag (or right side of the screen on phones) turns the camera
let drag = null; const stageEl = $('#stage');
stageEl.addEventListener('pointerdown', e => { if (e.target.closest('button,a,.joy')) return; drag = { x: e.clientX, id: e.pointerId } });
addEventListener('pointermove', e => { if (drag && e.pointerId === drag.id) { camYaw -= (e.clientX - drag.x) * .008; drag.x = e.clientX } });
addEventListener('pointerup', e => { if (drag && e.pointerId === drag.id) drag = null });
// joystick
const joy = { active: false, id: null, cx: 0, cy: 0 }; const jEl = $('#joy'), jKnob = $('#knob');
jEl.addEventListener('pointerdown', e => { e.preventDefault(); const r = jEl.getBoundingClientRect(); joy.active = true; joy.id = e.pointerId; joy.cx = r.left + r.width / 2; joy.cy = r.top + r.height / 2; jEl.setPointerCapture(e.pointerId); moveJoy(e) });
jEl.addEventListener('pointermove', e => { if (joy.active && e.pointerId === joy.id) moveJoy(e) });
const endJoy = () => { joy.active = false; input.f = input.r = 0; jKnob.style.transform = '' }; jEl.addEventListener('pointerup', endJoy); jEl.addEventListener('pointercancel', endJoy);
function moveJoy(e) { const R = jEl.getBoundingClientRect().width / 2; let dx = e.clientX - joy.cx, dy = e.clientY - joy.cy; const l = Math.hypot(dx, dy); if (l > R) { dx *= R / l; dy *= R / l } jKnob.style.transform = `translate(${dx}px,${dy}px)`; input.r = dx / R; input.f = -dy / R }
const jb = $('#jumpB'); jb.addEventListener('pointerdown', e => { e.preventDefault(); input.jump = true }); for (const ev of ['pointerup', 'pointercancel', 'pointerleave']) jb.addEventListener(ev, () => input.jump = false);
/* ---------- menu ---------- */
function toMenu() { mode = 'menu'; saved = LS.get('bj_obby_save', null); ['hud', 'won', 'touch'].forEach(i => $('#' + i).classList.add('hidden')); $('#menu').classList.remove('hidden'); menuUI() }
function menuUI() { $('#cont').classList.toggle('hidden', !saved); if (saved) $('#cont').textContent = `Continue from stage ${saved.stageN}`; $('#mBest').textContent = best != null ? `Best time ${fmt(best)}` : ''; $('#snd').textContent = 'Sound: ' + (soundOn ? 'on' : 'off') }
$('#go').onclick = () => { LS.set('bj_obby_save', null); saved = null; start(false) }; $('#cont').onclick = () => start(true); $('#again').onclick = () => start(false); $('#quit').onclick = toMenu; $('#reset').onclick = () => die('Back to the checkpoint');
$('#full').onclick = () => fullscreen($('#stage')); $('#snd').onclick = () => { setSound(!soundOn); menuUI() };
/* ---------- loop ---------- */
let last = 0, menuA = 0;
function frame(ts) {
 requestAnimationFrame(frame); const dt = Math.min(.033, (ts - last) / 1000 || 0); last = ts; if (document.hidden) return;
 if (mode === 'play') { keys(); const n = Math.ceil(dt / (1 / 120)); for (let i = 0; i < n; i++) step(dt / n); timeT += dt; $('#stageN').textContent = `Stage ${stageN}/${TOTAL}`; $('#timer').textContent = fmt(timeT); $('#deaths').textContent = `${deaths} falls` }
 else for (const s of spinners) { s.a += s.speed * dt; s.g.rotation.y = s.a }
 trophy.rotation.y += dt;
 // character
 me.root.position.set(P.x, P.y, P.z); let d = P.face - me.root.rotation.y; while (d > Math.PI) d -= 6.283; while (d < -Math.PI) d += 6.283; me.root.rotation.y += d * Math.min(1, dt * 12);
 const moving = Math.hypot(P.vx, P.vz) > 1 && P.ground; const sw = moving ? Math.sin(ts / 90) : 0; me.arms[0].rotation.x = P.ground ? sw * .8 : -2.6; me.arms[1].rotation.x = P.ground ? -sw * .8 : -2.6;
 // camera
 if (mode === 'menu') { menuA += dt * .15; cam.position.set(Math.sin(menuA) * 14, 8, Math.cos(menuA) * 14); cam.lookAt(0, 1, -4) }
 else { const dist = 8.5; const tx = P.x + Math.sin(camYaw) * dist, tz = P.z + Math.cos(camYaw) * dist, ty = P.y + 4.6; cam.position.lerp(new THREE.Vector3(tx, ty, tz), Math.min(1, dt * 8)); cam.lookAt(P.x, P.y + 1.4, P.z) }
 renderer.render(scene, cam);
}
$('#loading').classList.add('hidden'); toMenu(); requestAnimationFrame(frame);
window.__obby = { P, get mode() { return mode }, get stageN() { return stageN }, start, input, set yaw(v) { camYaw = v }, END, solids, checks };
