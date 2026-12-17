/* Big John Bowling: ten frames, pins with Big John's head on top. */
import { THREE, makeJohn, $, LS, mobile, needWebGL, makeRenderer, myJohn, tex, lam, tone, noise, A, soundOn, setSound, fullscreen } from '../3d-common.js';
needWebGL($('#loading'));
const { renderer, addCam } = makeRenderer($('#gl'), $('#stage'));
const scene = new THREE.Scene(); scene.background = new THREE.Color(0x14081c); scene.fog = new THREE.Fog(0x14081c, 22, 45);
const cam = new THREE.PerspectiveCamera(55, 1.6, .05, 100); addCam(cam);
scene.add(new THREE.HemisphereLight(0xfff2e0, 0x302040, 1.1));
const spot = new THREE.PointLight(0xffffff, 30, 12, 1.6); spot.position.set(0, 3, -18); scene.add(spot);
const spot2 = new THREE.PointLight(0xffe0c0, 18, 14, 1.6); spot2.position.set(0, 3, -3); scene.add(spot2);
/* ---------- alley ---------- */
const LW = 1.05, HALF = LW / 2, LEN = 18.29, PIN_Z = -LEN;
const wood = tex(256, 1024, (g, w, h) => { for (let i = 0; i < 39; i++) { const c = 170 + (i * 37 % 30); g.fillStyle = `rgb(${c + 40},${c},${c - 70})`; g.fillRect(i * w / 39, 0, w / 39 + 1, h) } g.fillStyle = 'rgba(0,0,0,.15)'; for (let i = 0; i < 39; i++) g.fillRect(i * w / 39, 0, 1, h); g.fillStyle = 'rgba(255,255,255,.15)'; g.fillRect(0, 0, w, h);
 // aiming arrows and dots
 g.fillStyle = '#7a2a12'; for (let i = 0; i < 7; i++) { const x = w * (i + 1) / 8, y = h * .78 - Math.abs(i - 3) * 14; g.beginPath(); g.moveTo(x, y - 18); g.lineTo(x - 6, y + 6); g.lineTo(x + 6, y + 6); g.fill() } for (let i = 0; i < 7; i++) { g.beginPath(); g.arc(w * (i + 1) / 8, h * .94, 3, 0, 7); g.fill() } });
const lane = new THREE.Mesh(new THREE.PlaneGeometry(LW, LEN + 1.2), new THREE.MeshPhongMaterial({ map: wood, shininess: 80, specular: 0x555555 })); lane.rotation.x = -Math.PI / 2; lane.position.z = -LEN / 2 - .3; scene.add(lane);
for (const s of [-1, 1]) {
 const gut = new THREE.Mesh(new THREE.CylinderGeometry(.13, .13, LEN + 1.2, 16, 1, true, 0, Math.PI), lam(0x2a2a33, { side: THREE.DoubleSide })); gut.rotation.x = Math.PI / 2; gut.rotation.y = Math.PI; gut.rotation.z = 0; gut.position.set(s * (HALF + .13), .0, -LEN / 2 - .3); gut.rotation.set(Math.PI / 2, 0, 0); gut.rotation.y = 0; scene.add(gut);
 const gm = new THREE.Mesh(new THREE.PlaneGeometry(.26, LEN + 1.2), lam(0x22222a)); gm.rotation.x = -Math.PI / 2; gm.position.set(s * (HALF + .13), -.08, -LEN / 2 - .3); scene.add(gm);
 const wall = new THREE.Mesh(new THREE.BoxGeometry(.3, .5, LEN + 4), lam(0x3a1f4a)); wall.position.set(s * (HALF + .45), .2, -LEN / 2 - 1.3); scene.add(wall);
 // neighbouring lanes, for atmosphere
 const nl = new THREE.Mesh(new THREE.PlaneGeometry(LW, LEN + 1.2), new THREE.MeshPhongMaterial({ map: wood, shininess: 60, color: 0xbbbbbb })); nl.rotation.x = -Math.PI / 2; nl.position.set(s * 1.9, 0, -LEN / 2 - .3); scene.add(nl);
}
const floor = new THREE.Mesh(new THREE.PlaneGeometry(30, 10), lam(0x2a1238, { map: tex(64, 64, (g) => { g.fillStyle = '#2a1238'; g.fillRect(0, 0, 64, 64); g.fillStyle = '#ff3b8a'; g.fillRect(8, 8, 6, 6); g.fillStyle = '#35c9f0'; g.fillRect(40, 30, 8, 3); g.fillStyle = '#ffe14a'; g.beginPath(); g.arc(20, 48, 4, 0, 7); g.fill() }, [30, 10]) })); floor.rotation.x = -Math.PI / 2; floor.position.set(0, -.01, 4.3); scene.add(floor);
const back = new THREE.Mesh(new THREE.PlaneGeometry(12, 4), lam(0x0c0610)); back.position.set(0, 1.5, PIN_Z - 1.4); scene.add(back);
const hood = new THREE.Mesh(new THREE.BoxGeometry(6, 1.2, 1.2), lam(0x1d0d28)); hood.position.set(0, 1.6, PIN_Z - .6); scene.add(hood);
const sign = new THREE.Mesh(new THREE.PlaneGeometry(4.2, .9), new THREE.MeshBasicMaterial({ map: tex(512, 110, (g, w, h) => { g.fillStyle = '#1d0d28'; g.fillRect(0, 0, w, h); g.font = '400 50px "Archivo Black",Impact,sans-serif'; g.textAlign = 'center'; g.textBaseline = 'middle'; g.shadowColor = '#ff3b8a'; g.shadowBlur = 18; g.fillStyle = '#ffd1e4'; g.fillText('BIG JOHN BOWL', w / 2, h / 2 + 4) }) })); sign.position.set(0, 1.6, PIN_Z + .02); scene.add(sign);
/* ---------- pins: white pins wearing Big John's head ---------- */
const headTex = new THREE.TextureLoader().load('../head.png'); headTex.colorSpace = THREE.SRGBColorSpace;
const prof = [[0, 0], [.026, 0], [.04, .04], [.06, .12], [.061, .16], [.05, .23], [.03, .29], [.022, .31], [.02, .33], [0, .33]].map(([x, y]) => new THREE.Vector2(x, y));
const pinGeo = new THREE.LatheGeometry(prof, 18);
const pinMat = new THREE.MeshPhongMaterial({ color: 0xffffff, shininess: 90 });
const stripe = new THREE.Mesh(new THREE.CylinderGeometry(.031, .033, .02, 18), lam(0xc8102e));
const headGeo = new THREE.BoxGeometry(.09, .09, .09);
const headMats = [lam(0xc8102e), lam(0xc8102e), lam(0xc8102e), lam(0xc8102e), new THREE.MeshLambertMaterial({ map: headTex, transparent: true, alphaTest: .3 }), lam(0xc8102e)];
const PIN_SPOTS = []; { const sp = .3048; for (let r = 0; r < 4; r++) for (let i = 0; i <= r; i++) PIN_SPOTS.push([(i - r / 2) * sp, PIN_Z - r * sp * .866]) }
const pins = PIN_SPOTS.map(([x, z]) => {
 const g = new THREE.Group(); const body = new THREE.Mesh(pinGeo, pinMat); g.add(body); const st = stripe.clone(); st.position.y = .27; g.add(st);
 const h = new THREE.Mesh(headGeo, headMats); h.position.y = .372; g.add(h); scene.add(g);
 return { g, hx: x, hz: z, x, z, vx: 0, vz: 0, down: false, tilt: 0, tdir: 0, gone: false, out: false };
});
const RB = .108, RP = .062;
/* ---------- ball ---------- */
const ballMat = new THREE.MeshPhongMaterial({ color: 0xc8102e, shininess: 120, specular: 0xffffff });
const ball = new THREE.Mesh(new THREE.SphereGeometry(RB, 24, 18), ballMat); scene.add(ball);
for (const [a, b] of [[.3, .5], [.45, .3], [.15, .3]]) { const hole = new THREE.Mesh(new THREE.CircleGeometry(.014, 10), new THREE.MeshBasicMaterial({ color: 0x111111 })); const n = new THREE.Vector3(Math.sin(a) * Math.cos(b), Math.cos(a), Math.sin(a) * Math.sin(b)).normalize(); hole.position.copy(n).multiplyScalar(RB + .001); hole.lookAt(n.clone().multiplyScalar(2)); ball.add(hole) }
const B = { x: 0, z: -.3, vx: 0, vz: 0, spin: 0, rolling: false, gutter: false, done: false };
/* ---------- bowlers ---------- */
function fitJohn(j, h) { const b = new THREE.Box3().setFromObject(j.root); j.root.scale.multiplyScalar(h / (b.max.y - b.min.y)); return j }
let me = fitJohn(myJohn(), 1.75); scene.add(me.root);
const bj = fitJohn(makeJohn('bj'), 1.9); scene.add(bj.root);
const av = window.BJAvatar ? BJAvatar.get() : { color: '#c8102e' };
/* ---------- game state ---------- */
const players = []; let cur = 0, mode = 'menu', phase = 'aim', settleT = 0, diff = LS.get('bj_bowl_diff', 1);
let aim = { x: 0, ang: 0, power: .7 };
const best = () => LS.get('bj_bowl_best', 0);
function newPlayer(name, bot) { return { name, bot, rolls: [], frames: [] } }
function frameState(p) { // which frame and roll the player is on, from their rolls
 let f = 0, i = 0; const r = p.rolls;
 while (f < 9 && i < r.length) { if (r[i] === 10) { i++; f++ } else if (i + 1 < r.length) { i += 2; f++ } else return { frame: f, roll: 1, standing: 10 - r[i] } }
 if (f < 9) return { frame: f, roll: 0, standing: 10 };
 const t = r.slice(i); // tenth frame
 if (t.length === 0) return { frame: 9, roll: 0, standing: 10 };
 if (t.length === 1) return { frame: 9, roll: 1, standing: t[0] === 10 ? 10 : 10 - t[0] };
 if (t.length === 2) { if (t[0] === 10) return { frame: 9, roll: 2, standing: t[1] === 10 ? 10 : 10 - t[1] }; if (t[0] + t[1] === 10) return { frame: 9, roll: 2, standing: 10 }; return { frame: 10 } }
 return { frame: 10 };
}
function score(p) { // per-frame running totals (null where not known yet)
 const r = p.rolls, out = []; let i = 0, tot = 0;
 for (let f = 0; f < 10; f++) {
  if (i >= r.length) { out.push(null); continue }
  if (r[i] === 10) { if (r[i + 2] == null) { out.push(null); i++; continue } tot += 10 + r[i + 1] + r[i + 2]; out.push(tot); i++ }
  else if (r[i + 1] == null) { out.push(null); i++ }
  else if (r[i] + r[i + 1] === 10) { if (r[i + 2] == null) { out.push(null); i += 2; continue } tot += 10 + r[i + 2]; out.push(tot); i += 2 }
  else { tot += r[i] + r[i + 1]; out.push(tot); i += 2 }
 }
 return out;
}
function marks(p) { // what to write in each little box
 const r = p.rolls, m = []; let i = 0;
 for (let f = 0; f < 9; f++) { if (i >= r.length) { m.push(['', '']); continue } if (r[i] === 10) { m.push(['', 'X']); i++ } else { const a = r[i], b = r[i + 1]; m.push([a === 0 ? '-' : a, b == null ? '' : a + b === 10 ? '/' : b === 0 ? '-' : b]); i += 2 } }
 const t = r.slice(i), s = []; for (let k = 0; k < t.length; k++) { const v = t[k]; const prev = t[k - 1]; if (v === 10 && (k === 0 || prev === 10 || (k === 2 && t[0] + t[1] === 10))) s.push('X'); else if (k > 0 && prev !== 10 && !(k === 2 && t[0] + t[1] === 10) && prev + v === 10) s.push('/'); else s.push(v === 0 ? '-' : v) }
 while (s.length < 3) s.push(''); m.push(s); return m;
}
function drawBoard() {
 const el = $('#board'); el.innerHTML = players.map((p, pi) => { const sc = score(p), mk = marks(p), fs = frameState(p); const last = sc.filter(v => v != null).pop() ?? 0;
  return `<div class="pl${pi === cur && mode === 'play' ? ' now' : ''}"><div class="nm">${esc(p.name)}</div>${mk.map((m, f) => `<div class="fr${fs.frame === f && pi === cur ? ' cur' : ''}"><div class="mk">${m.map(x => `<span>${x}</span>`).join('')}</div><div class="tt">${sc[f] ?? ''}</div></div>`).join('')}<div class="tot">${last}</div></div>` }).join('');
}
const esc = s => String(s).replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' })[c]);
function resetPins(all) { for (const p of pins) { if (all) { p.gone = false; p.out = false; p.down = false } if (p.down || p.out) { p.gone = true } p.x = p.hx; p.z = p.hz; p.vx = p.vz = 0; p.tilt = 0; if (all) p.down = false; p.g.visible = !p.gone; p.g.position.set(p.x, 0, p.z); p.g.rotation.set(0, 0, 0) } }
function resetBall() { Object.assign(B, { x: aim.x, z: -.3, vx: 0, vz: 0, spin: 0, rolling: false, gutter: false, done: false }); ball.position.set(B.x, RB, B.z); ball.visible = true }
function startTurn() {
 const p = players[cur], fs = frameState(p); phase = 'aim'; aim.x = 0; aim.ang = 0; resetBall();
 ballMat.color.set(p.bot ? 0x111111 : av.color); me.root.visible = !p.bot; bj.root.visible = p.bot; drawBoard();
 $('#turn').textContent = `${p.name}: frame ${fs.frame + 1}, ball ${fs.roll + 1}`; $('#hint').classList.toggle('hidden', p.bot);
 if (p.bot) setTimeout(botThrow, 1100);
}
function throwBall(x, ang, power) {
 if (phase !== 'aim') return; A(); phase = 'roll'; B.x = x; const sp = 5 + power * 5.5; B.vx = Math.sin(ang) * sp; B.vz = -Math.cos(ang) * sp; B.rolling = true;
 $('#hint').classList.add('hidden'); B.spin = (Math.random() - .5) * .3; noise(.25, .15, 400); rollSnd(true);
}
function botThrow() {
 // Big John aims for the pocket between the 1 and 3 pins; Easy wobbles a lot, Hard barely at all
 const wob = [.11, .06, .028][diff]; const pAim = 0.06 + (Math.random() - .5) * .04;
 const sx = (Math.random() - .5) * .3; const ang = Math.atan2(pAim - sx, LEN) + (Math.random() - .5) * wob * 2 * .055;
 throwBall(sx, ang, .55 + Math.random() * .35); aim.x = sx;
}
/* rolling sound */
let rollNode = null;
function rollSnd(on) { const ac = A(); if (!ac || !soundOn) return; if (on && !rollNode) { const n = ac.createBuffer(1, ac.sampleRate * 2, ac.sampleRate), d = n.getChannelData(0); for (let i = 0; i < d.length; i++)d[i] = Math.random() * 2 - 1; const s = ac.createBufferSource(); s.buffer = n; s.loop = true; const f = ac.createBiquadFilter(); f.type = 'lowpass'; f.frequency.value = 180; const g = ac.createGain(); g.gain.value = .25; s.connect(f).connect(g).connect(ac.destination); s.start(); rollNode = { s, g } } if (!on && rollNode) { rollNode.s.stop(); rollNode = null } }
let lastClack = 0; function clack(v) { const t = performance.now(); if (t - lastClack < 30) return; lastClack = t; noise(.08, Math.min(.35, .08 + v * .04), 3000); tone(900 + Math.random() * 500, 300, .06, 'triangle', .05) }
/* ---------- physics ---------- */
function physics(dt) {
 if (B.rolling) {
  B.vx += B.spin * dt; B.x += B.vx * dt; B.z += B.vz * dt;
  if (!B.gutter && Math.abs(B.x) > HALF - .02 && B.z > PIN_Z + .2) { B.gutter = true; B.vx = 0; tone(150, 60, .4, 'sawtooth', .04) }
  if (B.gutter) { B.x = Math.sign(B.x) * (HALF + .12); }
  ball.position.set(B.x, B.gutter ? .02 : RB, B.z); ball.rotation.x -= B.vz * dt / RB;
  if (B.z < PIN_Z - 1.3 || Math.abs(B.x) > HALF + .4) { B.rolling = false; ball.visible = false; rollSnd(false); settleT = 0; phase = 'settle' }
 }
 // ball hits pins (not from the gutter)
 for (const p of pins) {
  if (p.gone || p.out) continue;
  if (B.rolling && !B.gutter) { const dx = p.x - B.x, dz = p.z - B.z, d = Math.hypot(dx, dz); if (d < RB + RP) { const nx = dx / d, nz = dz / d; const rel = (B.vx - p.vx) * nx + (B.vz - p.vz) * nz; if (rel > 0) { const j = rel * 1.6; p.vx += nx * j + (Math.random() - .5) * .6; p.vz += nz * j; B.vx -= nx * j * .18; B.vz -= nz * j * .18; knock(p, nx, nz); clack(rel) } p.x = B.x + nx * (RB + RP); p.z = B.z + nz * (RB + RP) } }
 }
 // pins hit pins
 for (let a = 0; a < pins.length; a++) for (let b = a + 1; b < pins.length; b++) {
  const p = pins[a], q = pins[b]; if (p.gone || q.gone || p.out || q.out) continue; const reach = (p.down || q.down ? RP * 2.6 : RP * 2);
  const dx = q.x - p.x, dz = q.z - p.z, d = Math.hypot(dx, dz) || .001; if (d >= reach) continue; const nx = dx / d, nz = dz / d; const rel = (p.vx - q.vx) * nx + (p.vz - q.vz) * nz; if (rel <= .15) continue;
  const j = rel * .85; p.vx -= nx * j; p.vz -= nz * j; q.vx += nx * j; q.vz += nz * j; if (!q.down) knock(q, nx, nz); if (!p.down) knock(p, -nx, -nz); clack(rel);
 }
 for (const p of pins) {
  if (p.gone || p.out) continue; p.x += p.vx * dt; p.z += p.vz * dt; const fr = p.down ? 2.2 : 6; p.vx *= Math.max(0, 1 - fr * dt); p.vz *= Math.max(0, 1 - fr * dt);
  if (p.down) p.tilt = Math.min(Math.PI / 2, p.tilt + dt * 9);
  if (Math.abs(p.x) > HALF + .05 || p.z < PIN_Z - 1.2 || p.z > PIN_Z + 1.2) { p.out = true; p.down = true; p.g.visible = false }
  p.g.position.set(p.x, p.down ? Math.sin(p.tilt) * .055 : 0, p.z); if (p.down) { p.g.rotation.set(0, 0, 0); p.g.rotateOnWorldAxis(new THREE.Vector3(Math.cos(p.tdir), 0, -Math.sin(p.tdir)), -p.tilt) }
 }
}
function knock(p, nx, nz) { if (p.down) return; p.down = true; p.tdir = Math.atan2(nx, -nz) }
function settleCheck(dt) {
 settleT += dt; const moving = pins.some(p => !p.gone && !p.out && Math.hypot(p.vx, p.vz) > .05);
 if (settleT > 1.2 && (!moving || settleT > 4)) {
  const p = players[cur], fs = frameState(p); const downNow = pins.filter(q => !q.gone && q.down).length; p.rolls.push(downNow); showCall(downNow, fs);
  const after = frameState(p); const sameFrame = after.frame === fs.frame && after.frame < 10;
  if (sameFrame && after.standing < 10) { resetPins(false); phase = 'wait'; setTimeout(startTurn, 1300) }
  else { resetPins(true); phase = 'wait'; setTimeout(nextPlayer, 1500) }
  drawBoard();
 }
}
function showCall(n, fs) { let t = ''; const p = players[cur]; if (n === fs.standing && fs.standing === 10) t = 'STRIKE!'; else if (n === fs.standing) t = 'SPARE!'; else if (n === 0) t = B.gutter ? 'Gutter ball' : 'Missed'; else t = n + (n === 1 ? ' pin' : ' pins');
 const e = $('#call'); e.textContent = t; e.classList.remove('on'); void e.offsetWidth; e.classList.add('on');
 if (t === 'STRIKE!') { [523, 659, 784, 1047].forEach((f, i) => tone(f, f, .25, 'square', .07, i * .09)); if (p.bot) say(['Too easy.', 'Big John strikes.', 'Watch and learn.'][Math.floor(Math.random() * 3)]) }
 else if (t === 'SPARE!') [523, 784].forEach((f, i) => tone(f, f, .2, 'triangle', .07, i * .1));
 else if (n === 0 && p.bot) say('That did not happen.'); else if (n === 0 && !p.bot && players.length > 1) say(Math.random() < .5 ? 'Gutter.' : 'Bold choice.');
}
let sayT = null; function say(t) { const e = $('#say'); e.textContent = t; e.classList.add('on'); clearTimeout(sayT); sayT = setTimeout(() => e.classList.remove('on'), 2200) }
function nextPlayer() {
 const allDone = players.every(p => frameState(p).frame >= 10); if (allDone) return gameOver();
 let n = cur; for (let k = 0; k < players.length; k++) { n = (n + 1) % players.length; if (frameState(players[n]).frame < 10) break } cur = n; startTurn();
}
function gameOver() {
 mode = 'over'; drawBoard(); const sc = players.map(p => score(p)[9] ?? 0); const mine = sc[0];
 if (mine > best()) LS.set('bj_bowl_best', mine);
 let t = `You scored <b>${mine}</b>.`; let h = 'Game over';
 if (players.length > 1) { h = mine > sc[1] ? 'You beat Big John!' : mine === sc[1] ? 'A draw' : 'Big John wins'; t = `You ${mine} · Big John ${sc[1]}`; if (mine < sc[1]) say('Same time tomorrow?') }
 $('#oT').textContent = h; $('#oX').innerHTML = `${t}<br>Best ${best()}`; $('#over').classList.remove('hidden'); $('#hint').classList.add('hidden');
}
function start(vs) { A(); players.length = 0; players.push(newPlayer(window.BJP ? BJP.full() : 'You', false)); if (vs) players.push(newPlayer('Big John', true)); cur = 0; mode = 'play'; resetPins(true); ['menu', 'over'].forEach(i => $('#' + i).classList.add('hidden')); $('#hud').classList.remove('hidden'); startTurn() }
/* ---------- controls ---------- */
// drag sideways on the lane to move, then swipe up to throw. keyboard: left/right move, A/D angle, hold Space for power
let sw = null;
const stageEl = $('#stage');
stageEl.addEventListener('pointerdown', e => { if (mode !== 'play' || phase !== 'aim' || players[cur].bot || e.target.closest('button,a')) return; sw = { x0: e.clientX, y0: e.clientY, x: e.clientX, y: e.clientY, t0: performance.now(), pts: [[e.clientX, e.clientY, performance.now()]], ax: aim.x }; stageEl.setPointerCapture(e.pointerId) });
stageEl.addEventListener('pointermove', e => { if (!sw) return; sw.x = e.clientX; sw.y = e.clientY; sw.pts.push([e.clientX, e.clientY, performance.now()]); if (sw.pts.length > 12) sw.pts.shift();
 const W = stageEl.clientWidth; if (sw.y0 - e.clientY < 30) { aim.x = clampX(sw.ax + (e.clientX - sw.x0) / W * 1.4); resetBall() } });
stageEl.addEventListener('pointerup', e => { if (!sw) return; const s = sw; sw = null; const dy = s.y0 - e.clientY; if (dy < 50) return; const p0 = s.pts[0], p1 = s.pts[s.pts.length - 1]; const dt = Math.max(16, p1[2] - p0[2]); const vy = (p0[1] - p1[1]) / dt, vx = (p1[0] - p0[0]) / dt; const H = stageEl.clientHeight;
 const power = Math.max(.15, Math.min(1, vy * 600 / H / 2.2)); const ang = Math.max(-.07, Math.min(.07, Math.atan2(vx, Math.max(.1, vy)) * .12)); throwBall(aim.x, ang, power) });
const clampX = x => Math.max(-HALF + RB, Math.min(HALF - RB, x));
const K = {}; let charge = null;
addEventListener('keydown', e => { const k = e.key.toLowerCase(); if ([' ', 'arrowleft', 'arrowright'].includes(k)) e.preventDefault(); if (K[k]) return; K[k] = true; if (k === ' ' && mode === 'play' && phase === 'aim' && !players[cur].bot) charge = performance.now() });
addEventListener('keyup', e => { const k = e.key.toLowerCase(); K[k] = false; if (k === ' ' && charge != null) { const t = (performance.now() - charge) / 1000; charge = null; throwBall(aim.x, aim.ang, powerAt(t)) } });
const powerAt = t => .15 + .85 * (1 - Math.abs(((t * .9) % 2) - 1));
function keys(dt) { if (mode !== 'play' || phase !== 'aim' || players[cur].bot) return; if (K.arrowleft) { aim.x = clampX(aim.x - dt * .6); resetBall() } if (K.arrowright) { aim.x = clampX(aim.x + dt * .6); resetBall() } if (K.a) aim.ang = Math.max(-.06, aim.ang - dt * .05); if (K.d) aim.ang = Math.min(.06, aim.ang + dt * .05) }
// aiming line
const aimLine = new THREE.Mesh(new THREE.PlaneGeometry(.025, 5), new THREE.MeshBasicMaterial({ color: 0xffe14a, transparent: true, opacity: .55 })); aimLine.rotation.x = -Math.PI / 2; scene.add(aimLine);
/* ---------- menu ---------- */
function menuUI() { $('#mBest').textContent = best() ? `Best score ${best()}` : ''; $('#snd').textContent = 'Sound: ' + (soundOn ? 'on' : 'off'); document.querySelectorAll('#diff button').forEach((b, i) => b.classList.toggle('sel', i === diff)) }
document.querySelectorAll('#diff button').forEach((b, i) => b.onclick = () => { diff = i; LS.set('bj_bowl_diff', i); menuUI() });
$('#solo').onclick = () => start(false); $('#vs').onclick = () => start(true); $('#again').onclick = () => start(players.length > 1);
$('#menuB').onclick = () => { mode = 'menu'; rollSnd(false); $('#over').classList.add('hidden'); $('#hud').classList.add('hidden'); $('#menu').classList.remove('hidden'); menuUI() };
$('#full').onclick = () => fullscreen(stageEl); $('#snd').onclick = () => { setSound(!soundOn); menuUI() };
/* ---------- loop ---------- */
let last = 0, mA = 0;
const camPos = new THREE.Vector3(0, 1.4, 1.9), camLook = new THREE.Vector3(0, .2, -10);
function frame(ts) {
 requestAnimationFrame(frame); const dt = Math.min(.033, (ts - last) / 1000 || 0); last = ts; if (document.hidden) return;
 if (mode === 'play') { keys(dt); const n = 6; for (let i = 0; i < n; i++) physics(dt / n); if (phase === 'settle') settleCheck(dt) }
 const bowler = players[cur]?.bot ? bj : me;
 // bowler stands behind the ball; swings the arm while throwing
 const swing = phase === 'roll' ? Math.max(0, 1 - (ts - (bowler.tT || (bowler.tT = ts))) / 500) : (bowler.tT = 0, 0);
 bowler.root.position.set(aim.x - .7, 0, .1); bowler.root.rotation.y = Math.PI; bowler.arms[0].rotation.x = phase === 'roll' ? -1.4 * swing - .2 : .2; bowler.arms[1].rotation.x = 0;
 if (mode === 'menu') { me.root.visible = true; bj.root.visible = true; me.root.position.set(-.4, 0, .3); bj.root.position.set(.5, 0, .3); me.root.rotation.y = bj.root.rotation.y = .3; mA += dt * .2; cam.position.set(Math.sin(mA) * 1.2, 1.4, 3.6); cam.lookAt(0, .8, -2); me.root.rotation.y = Math.PI * .85; bj.root.rotation.y = Math.PI * 1.15 }
 else {
  let tp, tl;
  if (phase === 'roll' || phase === 'settle') { const bz = Math.max(PIN_Z + 3.2, Math.min(-1, B.z + 2.4)); tp = new THREE.Vector3(B.gutter ? 0 : B.x * .5, .75, bz); tl = new THREE.Vector3(0, .15, Math.min(B.z - 4, PIN_Z + .2)); if (phase === 'settle' || B.z < PIN_Z + 4) { tp.set(0, .9, PIN_Z + 3.4); tl.set(0, .1, PIN_Z - .3) } }
  else { tp = camPos.clone(); tp.x = aim.x * .6; tl = camLook }
  cam.position.lerp(tp, Math.min(1, dt * 4)); cam.lookAt(tl);
 }
 aimLine.visible = mode === 'play' && phase === 'aim' && !players[cur]?.bot; if (aimLine.visible) { const a = aim.ang; aimLine.position.set(aim.x + Math.sin(a) * 2.7, .005, -.3 - Math.cos(a) * 2.7); aimLine.rotation.z = -a }
 if (charge != null) { const pw = powerAt((performance.now() - charge) / 1000); $('#pw').style.width = (pw * 100) + '%'; $('#pwBox').classList.remove('hidden') } else $('#pwBox').classList.add('hidden');
 bj.face && bj.twitch && bj.twitch(ts / 1000);
 renderer.render(scene, cam);
}
resetPins(true); resetBall(); $('#loading').classList.add('hidden'); menuUI(); $('#menu').classList.remove('hidden'); requestAnimationFrame(frame);
window.__bowl = { throwBall, get phase() { return phase }, get mode() { return mode }, players, pins, B, aim, score, marks, frameState, start };
