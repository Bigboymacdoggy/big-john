/* John Ragdoll Engine: a sandbox where every John goes floppy.
   Johns walk normally; get pushed, flung, launched or fall too far and they turn
   into a Verlet ragdoll (points joined by sticks) until they get back up. */
import { THREE, makeJohn, $, LS, mobile, needWebGL, makeRenderer, tex, lam, tone, noise, A, soundOn, setSound, fullscreen } from '../3d-common.js';
needWebGL($('#loading'));
const { renderer, addCam } = makeRenderer($('#gl'), $('#stage'));
const scene = new THREE.Scene();
scene.background = tex(4, 256, (g) => { const gr = g.createLinearGradient(0, 0, 0, 256); gr.addColorStop(0, '#3d8bfd'); gr.addColorStop(.75, '#a8d8ff'); gr.addColorStop(1, '#e8f6ff'); g.fillStyle = gr; g.fillRect(0, 0, 4, 256) });
scene.fog = new THREE.Fog(0xa8d8ff, 70, 170);
const cam = new THREE.PerspectiveCamera(62, 1.6, .1, 400); addCam(cam);
scene.add(new THREE.HemisphereLight(0xffffff, 0x6b8f5a, 1.15)); const sun = new THREE.DirectionalLight(0xffffff, 1.5); sun.position.set(40, 80, 25); scene.add(sun);
const V = (x = 0, y = 0, z = 0) => new THREE.Vector3(x, y, z);
const G = 34; // gravity

/* ================= world: boxes that can be turned, plus a few moving hazards ================= */
const studT = tex(64, 64, (g) => { g.fillStyle = '#fff'; g.fillRect(0, 0, 64, 64); g.fillStyle = 'rgba(0,0,0,.09)'; g.beginPath(); g.arc(32, 32, 14, 0, 7); g.fill(); g.fillStyle = 'rgba(255,255,255,.6)'; g.beginPath(); g.arc(29, 29, 10, 0, 7); g.fill(); g.strokeStyle = 'rgba(0,0,0,.07)'; g.strokeRect(0, 0, 64, 64) });
studT.wrapS = studT.wrapT = THREE.RepeatWrapping;
const cols = [];
function solid(x, y, z, w, h, d, o = {}) {
 const t = studT.clone(); t.needsUpdate = true; t.repeat.set(Math.max(1, w / 2), Math.max(1, d / 2));
 const m = new THREE.Mesh(new THREE.BoxGeometry(w, h, d), o.mat || lam(o.col ?? 0x8c8c96, { map: t }));
 m.position.set(x, y, z); if (o.rx) m.rotation.x = o.rx; if (o.ry) m.rotation.y = o.ry; if (o.rz) m.rotation.z = o.rz; scene.add(m);
 const c = { m, br: Math.hypot(w, h, d) / 2, h: V(w / 2, h / 2, d / 2), c: V(), ax: [V(), V(), V()], type: o.type || 'solid', dir: o.dir, vel: V(), noRender: false };
 syncCol(c); cols.push(c); return c;
}
function syncCol(c) { c.m.updateMatrixWorld(); c.c.setFromMatrixPosition(c.m.matrixWorld); c.m.matrixWorld.extractBasis(c.ax[0], c.ax[1], c.ax[2]); c.ax.forEach(a => a.normalize()) }
const _d = V(), _l = V(), _cp = V();
/* push a sphere out of a box. returns the push normal (or null) */
function sphereBox(p, r, c, out) {
 if (p.distanceToSquared(c.c) > (c.br + r) * (c.br + r)) return null;
 _d.subVectors(p, c.c); const lx = _d.dot(c.ax[0]), ly = _d.dot(c.ax[1]), lz = _d.dot(c.ax[2]); const h = c.h;
 const cx = Math.max(-h.x, Math.min(h.x, lx)), cy = Math.max(-h.y, Math.min(h.y, ly)), cz = Math.max(-h.z, Math.min(h.z, lz));
 if (cx === lx && cy === ly && cz === lz) { // centre is inside: leave by the nearest face
  const px = h.x - Math.abs(lx), py = h.y - Math.abs(ly), pz = h.z - Math.abs(lz);
  if (py <= px && py <= pz) out.copy(c.ax[1]).multiplyScalar(Math.sign(ly) || 1); else if (px <= pz) out.copy(c.ax[0]).multiplyScalar(Math.sign(lx) || 1); else out.copy(c.ax[2]).multiplyScalar(Math.sign(lz) || 1);
  const pen = Math.min(px, py, pz) + r; p.addScaledVector(out, pen); return out;
 }
 _cp.copy(c.c).addScaledVector(c.ax[0], cx).addScaledVector(c.ax[1], cy).addScaledVector(c.ax[2], cz);
 _l.subVectors(p, _cp); const dist = _l.length(); if (dist >= r || dist < 1e-6) return null;
 out.copy(_l).multiplyScalar(1 / dist); p.addScaledVector(out, r - dist); return out;
}
// island
const grass = tex(128, 128, (g) => { g.fillStyle = '#5bbf4a'; g.fillRect(0, 0, 128, 128); for (let i = 0; i < 400; i++) { g.fillStyle = Math.random() < .5 ? '#52b043' : '#68cc55'; g.fillRect(Math.random() * 128, Math.random() * 128, 2, 3) } }, [30, 30]);
solid(0, -1, 0, 120, 2, 120, { mat: lam(0xffffff, { map: grass }) });
const cliff = lam(0x8a6a48); for (const [x, z, w, d] of [[0, 60.5, 121, 1], [0, -60.5, 121, 1], [60.5, 0, 1, 121], [-60.5, 0, 1, 121]]) { const m = new THREE.Mesh(new THREE.BoxGeometry(w, 14, d), cliff); m.position.set(x, -8.8, z); scene.add(m) }
// spawn plaza
solid(0, .1, 0, 14, .2, 14, { col: 0xd8d0c0 });
// the tower with stairs and the big slide
const TX = -28, TZ = -22, TH = 12;
for (let i = 0; i < 16; i++) solid(TX, i * .75 + .375, TZ + .55 + (15 - i) * 1.1, 4, .75, 1.12, { col: 0xf5c518 });
solid(TX, TH - .25, TZ - 4.5, 10, .5, 8, { col: 0x2f6fd6 }); // tower top
for (const [x, z] of [[TX - 4.5, TZ - 1], [TX + 4.5, TZ - 1], [TX - 4.5, TZ - 8], [TX + 4.5, TZ - 8]]) solid(x, TH / 2 - .25, z, 1, TH - .5, 1, { col: 0xdddddd });
solid(TX - 5, TH + .4, TZ - 4.5, .4, .8, 8, { col: 0x2f6fd6 }); solid(TX, TH + .4, TZ - 8.6, 10, .8, .4, { col: 0x2f6fd6 });
{ // the big slide, from the tower top down toward the plaza
 const len = 30, ang = Math.atan2(TH, len), L = Math.hypot(len, TH); const cx = TX + 5 + len / 2, cy = TH / 2 - .45, cz = TZ - 4.5;
 solid(cx, cy, cz, L, .4, 4, { col: 0xff3b8a, rz: -ang, type: 'slide', dir: V(Math.cos(ang), -Math.sin(ang), 0) });
 for (const s of [-1, 1]) solid(cx, cy + .55, cz + s * 2.1, L, .9, .2, { col: 0xc81f6a, rz: -ang });
}
// jump ramp
solid(22, 1.55, -6, 7, .4, 12, { col: 0x35c9f0, rx: .27 });
// trampolines
const trampM = new THREE.MeshLambertMaterial({ color: 0x3ddc84, emissive: 0x0a4a20 });
for (const [x, z] of [[14, 14], [19, 18], [12, 22], [24, 22]]) { solid(x, .35, z, 3.4, .7, 3.4, { col: 0x222222 }); solid(x, .75, z, 3, .12, 3, { mat: trampM, type: 'tramp' }) }
// launch pads (they throw you, ragdoll and all)
const launchM = new THREE.MeshLambertMaterial({ color: 0xff8a2a, emissive: 0x662a00 });
const launchers = [[-16, 14, 1, .2], [-22, 10, .6, -1], [8, -22, -1, .3]];
for (const [x, z, dx, dz] of launchers) { const l = Math.hypot(dx, dz); solid(x, .2, z, 2.6, .4, 2.6, { mat: launchM, type: 'launch', dir: V(dx / l, 0, dz / l) }); const ar = new THREE.Mesh(new THREE.ConeGeometry(.5, 1.1, 3), lam(0xffffff)); ar.quaternion.setFromUnitVectors(V(0, 1, 0), V(dx / l, .35, dz / l).normalize()); ar.position.set(x, .7, z); scene.add(ar) }
// spinner arena
const AR = { x: 0, z: 30 }; solid(AR.x, .25, AR.z, 18, .5, 18, { col: 0xb04fe0 });
const sweep = solid(AR.x, 1.3, AR.z, 17, .5, .5, { mat: new THREE.MeshLambertMaterial({ color: 0xff3b1f, emissive: 0x551100 }), type: 'sweep' }); sweep.ang = 0; sweep.spd = 1.7;
const hub = new THREE.Mesh(new THREE.CylinderGeometry(.6, .6, 1.6, 16), lam(0x333333)); hub.position.set(AR.x, 1.0, AR.z); scene.add(hub);
// wrecking ball
const WB = { px: 34, py: 17, pz: 26, L: 13, a: 0, pos: V(), vel: V(), R: 1.8 };
const ballM = new THREE.Mesh(new THREE.SphereGeometry(WB.R, 24, 18), new THREE.MeshPhongMaterial({ color: 0x2a2a30, shininess: 90 })); scene.add(ballM);
const chain = new THREE.Mesh(new THREE.CylinderGeometry(.08, .08, 1, 6), lam(0x777777)); scene.add(chain);
solid(WB.px, WB.py, WB.pz, 28, .8, .8, { col: 0xf5c518 }); for (const s of [-1, 1]) solid(WB.px + s * 13.6, WB.py / 2, WB.pz, .8, WB.py, .8, { col: 0xf5c518 });
// crates and a wall to fall off
for (let i = 0; i < 8; i++) solid(-10 + (i % 4) * 1.6, .8 + Math.floor(i / 4) * 1.6, -14, 1.6, 1.6, 1.6, { col: 0xa8743c });
solid(-30, 3, 22, 10, 6, 1.2, { col: 0x8c8c96 }); solid(-30, 5.8, 18, 10, .4, 7, { col: 0x8c8c96 }); for (let i = 0; i < 8; i++) solid(-30 + 6.5, i * .7 + .35, 14 + 7 - i * .9, 3, .7, .9, { col: 0xdddddd });
// trees and clouds (just for looks)
for (let i = 0; i < 22; i++) { const a = Math.random() * 6.28, r = 40 + Math.random() * 16; const x = Math.cos(a) * r, z = Math.sin(a) * r; const tr = new THREE.Mesh(new THREE.CylinderGeometry(.35, .45, 3, 8), lam(0x7a5230)); tr.position.set(x, 1.5, z); scene.add(tr); const lf = new THREE.Mesh(new THREE.BoxGeometry(3, 3, 3), lam(0x2f9d55)); lf.position.set(x, 4, z); lf.rotation.y = a; scene.add(lf) }
for (let i = 0; i < 26; i++) { const c = new THREE.Group(); for (let k = 0; k < 3; k++) { const s = new THREE.Mesh(new THREE.SphereGeometry(3 + Math.random() * 2, 10, 8), new THREE.MeshLambertMaterial({ color: 0xffffff, emissive: 0x777777 })); s.position.set(k * 4, Math.random(), Math.random() * 2); c.add(s) } const a = Math.random() * 6.28, r = 80 + Math.random() * 60; c.position.set(Math.cos(a) * r, 20 + Math.random() * 30, Math.sin(a) * r); scene.add(c) }
const signTex = tex(512, 128, (g, w, h) => { g.fillStyle = '#c8102e'; g.fillRect(0, 0, w, h); g.fillStyle = '#fff'; g.font = '400 46px "Archivo Black",Impact,sans-serif'; g.textAlign = 'center'; g.textBaseline = 'middle'; g.fillText('RAGDOLL ENGINE', w / 2, h / 2 + 4) });
const sign = new THREE.Mesh(new THREE.PlaneGeometry(8, 2), new THREE.MeshBasicMaterial({ map: signTex, side: THREE.DoubleSide })); sign.position.set(0, 4.2, -9.2); scene.add(sign); solid(-3.6, 1.6, -9.3, .3, 3.2, .3, { col: 0x555555 }); solid(3.6, 1.6, -9.3, .3, 3.2, .3, { col: 0x555555 });

/* ================= the John rig ================= */
// points: 0 head, 1 chest, 2 pelvis, 3/4 shoulders, 5/6 hands, 7/8 hips, 9/10 feet, 11 front of chest
const REST = [[0, 2.38, 0], [0, 1.78, 0], [0, 1.05, 0], [-.55, 1.78, 0], [.55, 1.78, 0], [-.55, .72, 0], [.55, .72, 0], [-.22, 1.03, 0], [.22, 1.03, 0], [-.22, .06, 0], [.22, .06, 0], [0, 1.4, .26]].map(a => V(...a));
const RAD = [.38, .3, .3, .18, .18, .14, .14, .18, .18, .15, .15, .2];
const STICKS = []; { const torso = [1, 2, 3, 4, 7, 8, 11]; for (let i = 0; i < torso.length; i++) for (let j = i + 1; j < torso.length; j++) STICKS.push([torso[i], torso[j], 1]);
 for (const t of [1, 3, 4, 11]) STICKS.push([0, t, 1]); STICKS.push([3, 5, 1], [4, 6, 1], [7, 9, 1], [8, 10, 1]);
 // soft limits so arms and legs don't fold right through the body
 STICKS.push([5, 11, -.45], [6, 11, -.45], [9, 2, -.55], [10, 2, -.55], [9, 10, -.25], [5, 7, -.3], [6, 8, -.3]); }
STICKS.forEach(s => s[3] = REST[s[0]].distanceTo(REST[s[1]]));
const ARM = 1.06, LEG = .97;
const _x = V(), _y = V(), _z = V(), _m = new THREE.Matrix4(), _v = V(), _n = V();
let johns = [];
class John {
 constructor(look, name, opts = {}) {
  this.name = name; this.bot = !!opts.bot; this.remote = !!opts.remote; this.id = opts.id || null;
  const j = typeof look === 'string' ? makeJohn(look) : makeJohn('me', look); this.mj = j;
  const g = new THREE.Group(); scene.add(g); this.g = g;
  const bone = () => { const b = new THREE.Group(); b.matrixAutoUpdate = false; g.add(b); return b };
  this.b = { torso: bone(), head: bone(), armL: bone(), armR: bone(), legL: bone(), legR: bone() };
  const root = j.root, kids = [...root.children];
  const origin = { torso: REST[2], head: V(0, 2.02, 0), armL: REST[3], armR: REST[4], legL: REST[7], legR: REST[8] };
  for (const k of kids) {
   let which;
   if (k === j.head) which = 'head'; else if (k === j.arms[0]) which = 'armL'; else if (k === j.arms[1]) which = 'armR';
   else if (k.position.y < .95 && Math.abs(k.position.x) > .05) which = k.position.x < 0 ? 'legL' : 'legR'; else which = 'torso';
   root.remove(k); k.position.sub(origin[which]); if (which.startsWith('arm')) { k.rotation.set(0, 0, 0) } this.b[which].add(k);
  }
  this.P = REST.map(v => v.clone()); this.O = REST.map(v => v.clone());
  this.pos = V(); this.vel = V(); this.yaw = 0; this.ground = false; this.rag = false; this.ragT = 0; this.still = 0; this.phase = 0; this.pushT = 0; this.pushAnim = 0; this.walk = V(); this.jump = false; this.airT = 0;
  this.tag = nameTag(name); this.tag.visible = !!opts.showTag; g.add(this.tag);
  johns.push(this);
 }
 // stand-up pose from position, facing and walk cycle
 pose() {
  const s = Math.sin(this.phase) * .85 * Math.min(1, Math.hypot(this.vel.x, this.vel.z) / 8);
  const air = !this.ground && this.airT > .12; let aL = s, aR = -s, lL = -s * .9, lR = s * .9;
  if (air) { aL = aR = -2.7; lL = .3; lR = -.2 } if (this.pushAnim > 0) aL = aR = -1.5;
  const loc = REST.map(v => v.clone());
  const arm = (sh, a) => V(sh.x, sh.y - ARM * Math.cos(a), -ARM * Math.sin(a));
  loc[5] = arm(REST[3], aL); loc[6] = arm(REST[4], aR); loc[9] = V(REST[7].x, REST[7].y - LEG * Math.cos(lL), -LEG * Math.sin(lL)); loc[10] = V(REST[8].x, REST[8].y - LEG * Math.cos(lR), -LEG * Math.sin(lR));
  const c = Math.cos(this.yaw), sn = Math.sin(this.yaw);
  for (let i = 0; i < 12; i++) { const l = loc[i]; this.P[i].set(this.pos.x + l.x * c + l.z * sn, this.pos.y + l.y, this.pos.z - l.x * sn + l.z * c) }
 }
 // place the meshes from the points
 draw() {
  const P = this.P; const right = _x.subVectors(P[4], P[3]).normalize();
  const place = (b, o, up) => { _y.copy(up).normalize(); _n.copy(right).addScaledVector(_y, -right.dot(_y)); if (_n.lengthSq() < 1e-6) _n.set(1, 0, 0); _n.normalize(); _z.crossVectors(_n, _y); _m.makeBasis(_n, _y, _z); _m.setPosition(o); b.matrix.copy(_m); b.matrixWorldNeedsUpdate = true };
  place(this.b.torso, P[2], _v.subVectors(P[1], P[2]).clone());
  const neck = _v.copy(P[1]).add(_n.subVectors(P[0], P[1]).normalize().multiplyScalar(.24)).clone(); place(this.b.head, neck, V().subVectors(P[0], P[1]));
  place(this.b.armL, P[3], V().subVectors(P[3], P[5])); place(this.b.armR, P[4], V().subVectors(P[4], P[6]));
  place(this.b.legL, P[7], V().subVectors(P[7], P[9])); place(this.b.legR, P[8], V().subVectors(P[8], P[10]));
  this.tag.position.copy(P[0]).y += 1.1;
 }
 ragdoll(v, spin = 0, mild = false) {
  if (this.rag) { if (!mild) this.mild = false; for (let i = 0; i < 12; i++) this.O[i].addScaledVector(v, -STEP); return }
  this.pose(); this.rag = true; this.ragT = 0; this.still = 0; this.mild = mild; this.recover = mild && Math.random() < .4; this.gy = this.pos.y; this.blend = null;
  for (let i = 0; i < 12; i++) { this.O[i].copy(this.P[i]).addScaledVector(v, -STEP); if (spin) { const h = (this.P[i].y - this.pos.y - 1.2) * spin * STEP; this.O[i].x += h * Math.cos(this.yaw); this.O[i].z -= h * Math.sin(this.yaw) } }
  if (this === me) { flop(); ragUI() }
 }
 getUp() {
  const P = this.P; this.blend = { t: 0, from: P.map(v => v.clone()) }; this.rag = false; this.pos.set(P[2].x, Math.max(P[2].y, P[9].y, P[10].y) + .3, P[2].z); const f = _v.subVectors(P[11], P[2]); this.yaw = Math.atan2(f.x, f.z) || this.yaw; this.vel.set(0, 0, 0); this.airT = 0;
  if (this === me) ragUI();
 }
}
function nameTag(name) { const c = document.createElement('canvas'); c.width = 256; c.height = 48; const g = c.getContext('2d'); g.font = '800 26px Inter,system-ui,sans-serif'; const w = Math.min(250, g.measureText(name).width + 20); g.fillStyle = 'rgba(0,0,0,.55)'; g.beginPath(); g.roundRect((256 - w) / 2, 4, w, 40, 14); g.fill(); g.fillStyle = '#fff'; g.textAlign = 'center'; g.textBaseline = 'middle'; g.fillText(name.slice(0, 18), 128, 25); const t = new THREE.CanvasTexture(c); t.colorSpace = THREE.SRGBColorSpace; const s = new THREE.Sprite(new THREE.SpriteMaterial({ map: t, depthTest: false, transparent: true })); s.scale.set(2.4, .45, 1); s.renderOrder = 10; return s }

/* ================= physics ================= */
const _zero = new THREE.Vector3(); const STEP = 1 / 120, FEET = .45, TOP = 2.3, CR = .45;
function charStep(j, dt) {
 const wantSpeed = 9; const w = j.blend ? _zero : j.walk; const acc = j.slide ? 1.2 : j.ground ? 16 : 5; if (j.slide) j.vel.addScaledVector(j.slide, 26 * dt); j.slide = null;
 j.vel.x += (w.x * wantSpeed - j.vel.x) * Math.min(1, acc * dt); j.vel.z += (w.z * wantSpeed - j.vel.z) * Math.min(1, acc * dt);
 if (Math.hypot(w.x, w.z) > .1) { const ty = Math.atan2(w.x, w.z); let d = ty - j.yaw; while (d > Math.PI) d -= 6.283; while (d < -Math.PI) d += 6.283; j.yaw += d * Math.min(1, dt * 14) }
 if (j.jump && j.ground) { j.vel.y = 13; j.ground = false; if (j === me) tone(300, 650, .1, 'triangle', .05) }
 const preVy = j.vel.y; j.vel.y -= G * dt; j.pos.addScaledVector(j.vel, dt); j.ground = false; j.airT += dt;
 for (const c of cols) for (const off of [FEET, 1.35, TOP - .1]) {
  _v.set(j.pos.x, j.pos.y + off, j.pos.z); const n = sphereBox(_v, CR, c, _n); if (!n) continue;
  if (c.type === 'sweep') { const tv = sweepVel(_v); return j.ragdoll(tv.multiplyScalar(1.4).add(V(0, 9, 0)), 4) }
  j.pos.set(_v.x, _v.y - off, _v.z); const vn = j.vel.dot(n); if (vn < 0) j.vel.addScaledVector(n, -vn);
  if (n.y > .6 && off === FEET) {
   j.ground = true; j.airT = 0;
   if (preVy < -27 && j.vel.y > -1) return j.ragdoll(V(j.vel.x, 4, j.vel.z), 2);
   if (c.type === 'slide') j.slide = c.dir;
   if (c.type === 'tramp') { j.vel.y = 24; j.ground = false; if (j === me) tone(200, 900, .25, 'sine', .07) }
   if (c.type === 'launch') { tone(150, 900, .4, 'square', .06); return j.ragdoll(c.dir.clone().multiplyScalar(26).add(V(0, 24, 0)), 3) }
  } else if (n.y > .6 && off !== FEET) { /* standing on something with the body: treat as ground */ j.ground = true }
 }
 // wrecking ball
 _v.set(j.pos.x, j.pos.y + 1.2, j.pos.z); if (_v.distanceTo(WB.pos) < WB.R + .9 && WB.vel.length() > 2) { const d = _v.clone().sub(WB.pos).normalize(); boom(); return j.ragdoll(WB.vel.clone().multiplyScalar(1.6).addScaledVector(d, 10).add(V(0, 10, 0)), 5) }
 if (j.pos.y < -40) respawn(j);
}
const sweepVel = (p) => { const r = V(p.x - AR.x, 0, p.z - AR.z); return V(r.z, 0, -r.x).multiplyScalar(sweep.spd) };
function ragStep(j, dt) {
 const P = j.P, O = j.O; j.ragT += dt;
 const VMAX = 60 * dt; for (let i = 0; i < 12; i++) { const p = P[i], o = O[i]; let vx = (p.x - o.x) * .998, vy = (p.y - o.y) * .998, vz = (p.z - o.z) * .998; const sp = Math.hypot(vx, vy, vz); if (sp > VMAX) { vx *= VMAX / sp; vy *= VMAX / sp; vz *= VMAX / sp } o.copy(p); p.x += vx; p.y += vy - G * dt * dt; p.z += vz }
 muscles(j, dt);
 for (let it = 0; it < 6; it++) {
  for (const [a, b, k, L] of STICKS) { const pa = P[a], pb = P[b]; _v.subVectors(pb, pa); const d = _v.length() || 1e-6;
   if (k < 0) { if (d >= L * (1 + k)) continue; const diff = (d - L * (1 + k)) / d * .5; pa.addScaledVector(_v, diff); pb.addScaledVector(_v, -diff); continue }
   const diff = (d - L) / d * .5; pa.addScaledVector(_v, diff); pb.addScaledVector(_v, -diff) }
 }
 let touching = false;
 for (let i = 0; i < 12; i++) {
  const p = P[i], o = O[i], r = RAD[i];
  for (const c of cols) { const n = sphereBox(p, r, c, _n); if (!n) continue; touching = true; if (n.y > .6) j.gy = p.y - r;
   const vel = _v.subVectors(p, o); const vn = vel.dot(n);
   if (c.type === 'sweep') { const tv = sweepVel(p).multiplyScalar(STEP * 1.2); o.copy(p).sub(tv).sub(V(0, 5 * STEP, 0)); continue }
   if (c.type === 'tramp' && n.y > .6) { o.set(p.x - vel.x, p.y - 22 * STEP, p.z - vel.z); continue }
   if (c.type === 'launch' && n.y > .6 && j.ragT > .5) { const lv = c.dir.clone().multiplyScalar(26).add(V(0, 24, 0)).multiplyScalar(STEP); for (let q = 0; q < 12; q++) O[q].copy(P[q]).sub(lv); j.ragT = 0; continue }
   if (vn < 0) vel.addScaledVector(n, -vn * 1.25); vel.multiplyScalar(.8); o.subVectors(p, vel);
  }
  if (p.distanceTo(WB.pos) < WB.R + r) { const d = _n.subVectors(p, WB.pos).normalize(); p.copy(WB.pos).addScaledVector(d, WB.R + r); if (WB.vel.length() > 2) { o.copy(p).addScaledVector(WB.vel, -STEP * 1.3) } }
 }
 j.touch = touching;
 // how still is the body?
 const sp = P[2].distanceTo(O[2]) / dt; if (sp < 1.2 && touching) j.still += dt; else j.still = 0;
 if (P[2].y < -40) respawn(j);
}
/* Euphoria-style active ragdoll: the body fights back. It tries to keep its balance and steps
   to catch itself, windmills its arms in the air, throws its hands out to break a fall, keeps
   its head up, and squirms on the floor before getting up. */
function muscles(j, dt) {
 const P = j.P, t = j.ragT, dt2 = dt * dt;
 // muscles pull a body part toward a target and push back on the joint they hang from (equal and opposite), so the body can't fly itself around
 const pull = (i, tx, ty, tz, k, a) => { const p = P[i], f = Math.min(.4, k * dt2); const dx = (tx - p.x) * f, dy = (ty - p.y) * f, dz = (tz - p.z) * f; p.x += dx * .6; p.y += dy * .6; p.z += dz * .6; const q = P[a]; q.x -= dx * .4; q.y -= dy * .4; q.z -= dz * .4 };
 const vel = V().subVectors(P[1], j.O[1]).multiplyScalar(1 / dt);
 const up = V().subVectors(P[1], P[2]).normalize(), right = V().subVectors(P[4], P[3]).normalize(), fwd = V().crossVectors(right, up).normalize();
 const gy = j.gy ?? Math.min(P[9].y, P[10].y);
 // keep the head up on the neck
 pull(0, P[1].x + up.x * .6 + fwd.x * .05, P[1].y + up.y * .6, P[1].z + up.z * .6 + fwd.z * .05, 260, 1);
 // balance: lift the chest and take quick steps to try to stay standing
 const bal = j.mild ? 1.15 : .3;
 if (t < bal) {
  const f = 1 - t / bal; for (const i of [0, 1, 11, 3, 4]) P[i].y += G * .55 * f * dt2;
  const foot = Math.floor(t / .2) % 2 ? 9 : 10, side = foot === 9 ? -1 : 1;
  const hv = V(vel.x, 0, vel.z); if (hv.length() > 3) hv.setLength(3);
  pull(foot, P[2].x + hv.x * .15 + right.x * .22 * side, Math.max(gy + .08, P[foot].y - .05), P[2].z + hv.z * .15 + right.z * .22 * side, 260 * f, foot === 9 ? 7 : 8);
 }
 const falling = vel.y < -1.5, low = P[1].y - gy < 1.7;
 if (falling && low && t < 3.5) { // brace: hands out toward the ground in the direction of the fall
  const h = V(vel.x, 0, vel.z); if (h.lengthSq() < .5) h.set(fwd.x, 0, fwd.z); h.normalize();
  for (const [hand, sh] of [[5, 3], [6, 4]]) pull(hand, P[sh].x + h.x * .55, gy + .15, P[sh].z + h.z * .55, 900, sh);
  pull(0, P[0].x - h.x * .3, P[0].y + .2, P[0].z - h.z * .3, 120, 1); // tuck the head away from the impact
 } else if (!j.touch && t < 2.5) { // in the air: windmill the arms and cycle the legs
  for (const [hand, sh, ph] of [[5, 3, 0], [6, 4, Math.PI]]) { const a = t * 13 + ph; pull(hand, P[sh].x + fwd.x * Math.sin(a) * .95 + up.x * Math.cos(a) * .95, P[sh].y + fwd.y * Math.sin(a) * .95 + up.y * Math.cos(a) * .95, P[sh].z + fwd.z * Math.sin(a) * .95 + up.z * Math.cos(a) * .95, 420, sh) }
  for (const [foot, hip, ph] of [[9, 7, 0], [10, 8, Math.PI]]) { const a = t * 10 + ph; pull(foot, P[hip].x - up.x * .8 + fwd.x * Math.sin(a) * .45, P[hip].y - up.y * .8 + fwd.y * Math.sin(a) * .45, P[hip].z - up.z * .8 + fwd.z * Math.sin(a) * .45, 220, hip) }
 }
 // lying down: squirm, kick, try to push up
 if (j.touch && j.still > .35 && t > 1.2) {
  j.wT = (j.wT || 0) - dt;
  if (j.wT <= 0) { j.wT = .45 + Math.random() * .8; j.wI = [5, 6, 9, 10, 5, 6][Math.floor(Math.random() * 6)]; j.wTar = P[j.wI].clone().add(V((Math.random() - .5) * .7, .25 + Math.random() * .35, (Math.random() - .5) * .7)) }
  if (j.wT > .2) pull(j.wI, j.wTar.x, j.wTar.y, j.wTar.z, 160, 2);
  if (t > 2.2 && Math.sin(t * 2.1) > .6) { for (const [hand, sh] of [[5, 3], [6, 4]]) pull(hand, P[sh].x, gy + .1, P[sh].z, 220, sh); P[1].y += G * .5 * dt2; P[0].y += G * .5 * dt2 }
 }
}
function bumpJohns() { // standing Johns push each other apart a little; ragdolls knock standing Johns over
 for (let a = 0; a < johns.length; a++) for (let b = a + 1; b < johns.length; b++) {
  const p = johns[a], q = johns[b]; if (p.remote || q.remote) continue;
  if (!p.rag && !q.rag) { const dx = q.pos.x - p.pos.x, dz = q.pos.z - p.pos.z, d = Math.hypot(dx, dz); if (d < .9 && d > 1e-4 && Math.abs(q.pos.y - p.pos.y) < 2) { const k = (.9 - d) / d * .5; p.pos.x -= dx * k; p.pos.z -= dz * k; q.pos.x += dx * k; q.pos.z += dz * k } }
  else if (p.rag !== q.rag) { const r = p.rag ? p : q, s = p.rag ? q : p; const v = _v.subVectors(r.P[2], r.O[2]).multiplyScalar(1 / STEP); if (v.length() > 9) { const d = Math.hypot(r.P[2].x - s.pos.x, r.P[2].z - s.pos.z); if (d < 1.1 && r.P[2].y > s.pos.y - .5 && r.P[2].y < s.pos.y + 2.6) s.ragdoll(v.clone().multiplyScalar(.7).add(V(0, 4, 0)), 2, true) } }
 }
}
function respawn(j) { j.rag = false; j.pos.set((Math.random() - .5) * 6, 1, (Math.random() - .5) * 6); j.vel.set(0, 0, 0); j.yaw = Math.PI; if (j === me) { ragUI(); toast('Back to spawn') } }
function push(j) {
 if (j.rag || j.pushT > 0) return; j.pushT = .7; j.pushAnim = .3; let best = null, bd = 2.3; const f = V(Math.sin(j.yaw), 0, Math.cos(j.yaw));
 for (const o of johns) { if (o === j) continue; const op = o.rag ? o.P[2] : o.pos; const d = V(op.x - j.pos.x, 0, op.z - j.pos.z); const dist = d.length(); if (dist > bd || Math.abs(op.y - j.pos.y - (o.rag ? 1 : 0)) > 2.2) continue; if (d.normalize().dot(f) < .35) continue; best = o; bd = dist }
 if (j === me) tone(220, 110, .12, 'square', .05);
 if (!best) return; const v = f.clone().multiplyScalar(13).add(V(0, 5, 0)); noise(.15, .3, 1200);
 if (best.remote) net.push(best, v); else best.ragdoll(v, 1.5, true);
 if (j === me) { pushes++; } if (best === me) toast(`${j.name} pushed you`);
}
let lastBoom = 0; function boom() { const t = performance.now(); if (t - lastBoom < 300) return; lastBoom = t; noise(.4, .45, 600); tone(90, 40, .4, 'sine', .15) }
let lastFlop = 0; function flop() { const t = performance.now(); if (t - lastFlop < 250) return; lastFlop = t; noise(.12, .2, 700); tone(180, 70, .18, 'triangle', .06) }

/* ================= you, the bots, the menu ================= */
const myLook = () => { const av = window.BJAvatar ? BJAvatar.get() : { color: '#c8102e', hat: 'none', suit: 'none' }; const col = parseInt(av.color.slice(1), 16); return { body: col, dark: new THREE.Color(col).multiplyScalar(.6).getHex(), hat: av.hat, suit: av.suit, name: 'You' } };
const myName = () => window.BJP ? BJP.full() : 'You';
let me = new John(myLook(), myName()); me.pos.set(0, .5, 3); me.yaw = Math.PI;
let bots = [], mode = 'menu', online = false, pushes = 0, botsOn = LS.get('bj_rag_bots', true), botPush = LS.get('bj_rag_botpush', true);
const BOT_LOOKS = [['bj', 'Big John'], ['party', 'Jumbo Janice'], ['chef', 'Johnny Johnson'], ['cowboy', 'Jeff']];
function setBots(on) {
 for (const b of bots) { scene.remove(b.g); johns = johns.filter(j => j !== b) } bots = [];
 if (!on) return; for (const [k, n] of BOT_LOOKS) { const b = new John(k, n, { bot: true, showTag: true }); b.pos.set((Math.random() - .5) * 20, 1, (Math.random() - .5) * 20 - 4); b.goal = V(); b.think = 0; bots.push(b) }
}
const SPOTS = [[0, 0], [22, -2], [16, 18], [-16, 14], [0, 30], [34, 26], [-10, -12], [-20, -6], [8, -22]];
function botBrain(b, dt) {
 b.think -= dt; b.pushT = Math.max(0, b.pushT - dt);
 if (b.rag) { if (b.ragT > 2.2 && (b.still > .8 || b.ragT > 7)) b.getUp(); return }
 if (b.think <= 0) { b.think = 3 + Math.random() * 5; if (botPush && Math.random() < .35) b.chase = johns.filter(j => j !== b && !j.rag)[Math.floor(Math.random() * johns.length)] || null; else { b.chase = null; const s = SPOTS[Math.floor(Math.random() * SPOTS.length)]; b.goal.set(s[0] + (Math.random() - .5) * 6, 0, s[1] + (Math.random() - .5) * 6) } }
 const tgt = b.chase && !b.chase.rag ? b.chase.pos : b.goal; const dx = tgt.x - b.pos.x, dz = tgt.z - b.pos.z, d = Math.hypot(dx, dz);
 if (d > 1.3) b.walk.set(dx / d, 0, dz / d).multiplyScalar(b.chase ? 1 : .6); else b.walk.set(0, 0, 0);
 b.jump = b.ground && (Math.random() < .004 || (Math.hypot(b.vel.x, b.vel.z) < 1 && d > 2 && Math.random() < .05));
 if (b.chase && d < 1.8 && botPush) { push(b); b.chase = null; b.think = 1.5 }
}
/* ================= online (public server over MQTT) ================= */
const net = {
 on: false, last: 0, peers: new Map(),
 start() {
  if (!window.BJNet) return toast('Online is not available here'); this.on = true; BJNet.start();
  this.unsub = BJNet.on('rag/s/+', m => { if (m.from === BJNet.id) return; this.recv(m) });
  this.unbox = BJNet.inbox(m => { if (m.t === 'push' && !me.rag) { me.ragdoll(V(m.v[0], m.v[1], m.v[2]), 1.5, true); toast(`${m.n || 'Someone'} pushed you`) } });
  BJNet.onStatus(n => { $('#netS').textContent = n ? 'Online' : 'Connecting…' });
 },
 stop() { this.on = false; this.unsub && this.unsub(); this.unbox && this.unbox(); for (const p of this.peers.values()) { scene.remove(p.g); johns = johns.filter(j => j !== p) } this.peers.clear() },
 send(t) {
  if (!this.on || t - this.last < 100) return; this.last = t; const av = window.BJAvatar ? BJAvatar.get() : {};
  const m = { n: me.name.slice(0, 24), a: [av.color, av.hat, av.suit], r: me.rag ? 1 : 0 };
  if (me.rag) m.p = me.P.flatMap(v => [+v.x.toFixed(2), +v.y.toFixed(2), +v.z.toFixed(2)]); else m.s = [+me.pos.x.toFixed(2), +me.pos.y.toFixed(2), +me.pos.z.toFixed(2), +me.yaw.toFixed(2), +me.vel.x.toFixed(1), +me.vel.z.toFixed(1), me.ground ? 1 : 0, me.pushAnim > 0 ? 1 : 0];
  BJNet.pub('rag/s/' + BJNet.id, m, false);
 },
 recv(m) {
  let p = this.peers.get(m.from);
  if (!p) { const [c, h, s] = Array.isArray(m.a) ? m.a : []; const col = /^#[0-9a-f]{6}$/i.test(c || '') ? parseInt(c.slice(1), 16) : 0xc8102e; const okH = ['none', 'tophat', 'crown', 'cap', 'cowboy', 'party', 'chef', 'bow', 'beanie', 'halo']; const okS = ['none', 'suit', 'tux', 'hoodie', 'tracksuit', 'football'];
   p = new John({ body: col, dark: new THREE.Color(col).multiplyScalar(.6).getHex(), hat: okH.includes(h) ? h : 'none', suit: okS.includes(s) ? s : 'none', name: 'x' }, String(m.n || 'Player').slice(0, 24), { remote: true, id: m.from, showTag: true }); this.peers.set(m.from, p); p.tP = REST.map(v => v.clone()); p.tPos = V(); toast(`${p.name} joined`) }
  p.seen = performance.now();
  if (m.r && Array.isArray(m.p) && m.p.length === 36) { if (!p.rag) { p.rag = true; for (let i = 0; i < 12; i++) p.P[i].set(m.p[i * 3], m.p[i * 3 + 1], m.p[i * 3 + 2]) } for (let i = 0; i < 12; i++) p.tP[i].set(m.p[i * 3], m.p[i * 3 + 1], m.p[i * 3 + 2]) }
  else if (Array.isArray(m.s)) { if (p.rag) { p.rag = false; p.pos.set(m.s[0], m.s[1], m.s[2]) } p.tPos.set(m.s[0], m.s[1], m.s[2]); p.tYaw = m.s[3]; p.vel.set(m.s[4], 0, m.s[5]); p.ground = !!m.s[6]; p.airT = p.ground ? 0 : 1; if (m.s[7]) p.pushAnim = .3 }
 },
 tick(dt) {
  const now = performance.now();
  for (const [id, p] of this.peers) {
   if (now - p.seen > 5000) { scene.remove(p.g); johns = johns.filter(j => j !== p); this.peers.delete(id); toast(`${p.name} left`); continue }
   if (p.rag) for (let i = 0; i < 12; i++) p.P[i].lerp(p.tP[i], Math.min(1, dt * 12));
   else { p.pos.lerp(p.tPos, Math.min(1, dt * 10)); let d = (p.tYaw ?? p.yaw) - p.yaw; while (d > Math.PI) d -= 6.283; while (d < -Math.PI) d += 6.283; p.yaw += d * Math.min(1, dt * 10); p.phase += Math.hypot(p.vel.x, p.vel.z) * dt * 1.3; p.pushAnim = Math.max(0, p.pushAnim - dt); p.pose() }
  }
  $('#count').textContent = `${this.peers.size + 1} here`;
 },
 push(p, v) { BJNet.send(p.id, { t: 'push', v: [v.x, v.y, v.z], n: me.name }) }
};
/* ================= input ================= */
const K = {}; let camYaw = 0, camPitch = .35, camDist = 10;
addEventListener('keydown', e => { const k = e.key.toLowerCase(); if ([' ', 'arrowup', 'arrowdown', 'arrowleft', 'arrowright'].includes(k)) e.preventDefault(); if (K[k]) return; K[k] = true; if (mode !== 'play') return; if (k === 'r') toggleRag(); if (k === 'e' || k === 'f') push(me); if (k === 'escape') toMenu() });
addEventListener('keyup', e => { K[e.key.toLowerCase()] = false });
let drag = null; const stageEl = $('#stage');
stageEl.addEventListener('pointerdown', e => { if (e.target.closest('button,a,.joy,input,label')) return; drag = { x: e.clientX, y: e.clientY, id: e.pointerId } });
addEventListener('pointermove', e => { if (drag && e.pointerId === drag.id) { camYaw -= (e.clientX - drag.x) * .008; camPitch = Math.max(-.2, Math.min(1.25, camPitch + (e.clientY - drag.y) * .006)); drag.x = e.clientX; drag.y = e.clientY } });
addEventListener('pointerup', e => { if (drag && e.pointerId === drag.id) drag = null });
stageEl.addEventListener('wheel', e => { if (mode !== 'play') return; e.preventDefault(); camDist = Math.max(4, Math.min(22, camDist + e.deltaY * .01)) }, { passive: false });
const joy = { active: false, id: null, cx: 0, cy: 0, x: 0, y: 0 }; const jEl = $('#joy'), jKnob = $('#knob');
jEl.addEventListener('pointerdown', e => { e.preventDefault(); const r = jEl.getBoundingClientRect(); joy.active = true; joy.id = e.pointerId; joy.cx = r.left + r.width / 2; joy.cy = r.top + r.height / 2; jEl.setPointerCapture(e.pointerId); moveJoy(e) });
jEl.addEventListener('pointermove', e => { if (joy.active && e.pointerId === joy.id) moveJoy(e) });
const endJoy = () => { joy.active = false; joy.x = joy.y = 0; jKnob.style.transform = '' }; jEl.addEventListener('pointerup', endJoy); jEl.addEventListener('pointercancel', endJoy);
function moveJoy(e) { const R = jEl.getBoundingClientRect().width / 2; let dx = e.clientX - joy.cx, dy = e.clientY - joy.cy; const l = Math.hypot(dx, dy); if (l > R) { dx *= R / l; dy *= R / l } jKnob.style.transform = `translate(${dx}px,${dy}px)`; joy.x = dx / R; joy.y = -dy / R }
let jumpHeld = false; const jb = $('#jumpB'); jb.addEventListener('pointerdown', e => { e.preventDefault(); jumpHeld = true }); for (const ev of ['pointerup', 'pointercancel', 'pointerleave']) jb.addEventListener(ev, () => jumpHeld = false);
$('#ragB').addEventListener('pointerdown', e => { e.preventDefault(); toggleRag() }); $('#pushB').addEventListener('pointerdown', e => { e.preventDefault(); push(me) });
function toggleRag() { if (me.rag) { if (me.ragT > .6) me.getUp() } else me.ragdoll(me.vel.clone().add(V(0, 3, 0)), 1.5, true) }
function ragUI() { $('#ragB').textContent = me.rag ? 'Get up' : 'Ragdoll'; $('#ragK').textContent = me.rag ? 'R: get up' : 'R: ragdoll' }
function readInput() {
 let f = (K.w || K.arrowup ? 1 : 0) - (K.s || K.arrowdown ? 1 : 0), r = (K.d ? 1 : 0) - (K.a ? 1 : 0);
 // left and right arrows turn the camera, like the Obby
 if (K.arrowleft) camYaw += .04; if (K.arrowright) camYaw -= .04;
 if (joy.active) { f = joy.y; r = joy.x }
 const sx = Math.sin(camYaw), cz = Math.cos(camYaw); // camera sits at yaw behind; forward is away from camera
 let wx = -f * sx + r * cz, wz = -f * cz - r * sx; const l = Math.hypot(wx, wz); if (l > 1) { wx /= l; wz /= l }
 if (window.__botOn) return; me.walk.set(wx, 0, wz); me.jump = !!K[' '] || jumpHeld;
}
let toastT = null; function toast(t) { const e = $('#toast'); e.textContent = t; e.classList.add('on'); clearTimeout(toastT); toastT = setTimeout(() => e.classList.remove('on'), 1800) }
/* ================= menu ================= */
function start(on) {
 A(); online = on; mode = 'play'; pushes = 0; me.name = myName(); respawn(me); setBots(botsOn);
 if (on) { net.start(); $('#netBox').classList.remove('hidden') } else { net.stop(); $('#netBox').classList.add('hidden') }
 ['menu'].forEach(i => $('#' + i).classList.add('hidden')); $('#hud').classList.remove('hidden'); $('#touch').classList.toggle('hidden', !mobile); ragUI();
}
function toMenu() { mode = 'menu'; net.stop(); ['hud', 'touch'].forEach(i => $('#' + i).classList.add('hidden')); $('#menu').classList.remove('hidden'); menuUI() }
function menuUI() { $('#snd').textContent = 'Sound: ' + (soundOn ? 'on' : 'off'); $('#botsC').checked = botsOn; $('#bpC').checked = botPush; $('#who').textContent = 'Playing as ' + myName() }
$('#play').onclick = () => start(false); $('#playOn').onclick = () => start(true); $('#quit').onclick = toMenu;
$('#botsC').onchange = e => { botsOn = e.target.checked; LS.set('bj_rag_bots', botsOn) }; $('#bpC').onchange = e => { botPush = e.target.checked; LS.set('bj_rag_botpush', botPush) };
$('#full').onclick = () => fullscreen(stageEl); $('#snd').onclick = () => { setSound(!soundOn); menuUI() };
/* ================= loop ================= */
let last = 0, acc = 0, mA = 0; const camT = V(0, 2, 0);
function frame(ts) {
 requestAnimationFrame(frame); const dt = Math.min(.05, (ts - last) / 1000 || 0); last = ts; if (document.hidden) return;
 if (mode === 'play') readInput(); else { me.walk.set(0, 0, 0); me.jump = false }
 for (const b of bots) botBrain(b, dt);
 // moving hazards
 sweep.ang += sweep.spd * dt; sweep.m.rotation.y = sweep.ang; syncCol(sweep);
 WB.a = Math.sin(ts / 1000 * 1.1) * 1.05; const np = V(WB.px + Math.sin(WB.a) * WB.L, WB.py - Math.cos(WB.a) * WB.L, WB.pz); WB.vel.subVectors(np, WB.pos).multiplyScalar(1 / Math.max(dt, 1e-3)); WB.pos.copy(np); ballM.position.copy(np);
 chain.position.set((WB.px + np.x) / 2, (WB.py + np.y) / 2, WB.pz); chain.scale.y = WB.L; chain.rotation.z = WB.a;
 acc += dt; let n = 0;
 while (acc >= STEP && n < 8) { acc -= STEP; n++;
  for (const j of johns) { if (j.remote) continue; if (j.rag) ragStep(j, STEP); else charStep(j, STEP) }
  bumpJohns();
 }
 if (n === 8) acc = 0;
 for (const j of johns) { if (j.remote) continue; j.pushT = Math.max(0, j.pushT - dt); j.pushAnim = Math.max(0, j.pushAnim - dt);
  if (j.rag && j.recover && j.ragT > .55 && j.ragT < 1.3 && j.P[0].y - Math.min(j.P[9].y, j.P[10].y) > 2 && j.P[1].y - j.P[2].y > .55) { j.getUp(); j.blend.dur = .25; if (j === me) toast('Caught yourself!') }
  if (!j.rag) { j.phase += Math.hypot(j.vel.x, j.vel.z) * dt * 1.3; j.pose(); if (j.blend) { const B = j.blend; B.t += dt; const d = B.dur || .6, k = Math.min(1, B.t / d), e = k * k * (3 - 2 * k); for (let i = 0; i < 12; i++) j.P[i].lerpVectors(B.from[i], j.P[i], e); if (k >= 1) j.blend = null; j.vel.x *= .8; j.vel.z *= .8 } } }
 if (me.rag && me.ragT > 2.5 && me.still > 1.2 && mode === 'play' && autoUp) me.getUp();
 if (net.on) { net.send(ts); net.tick(dt) }
 for (const j of johns) j.draw();
 // camera
 if (mode === 'menu') { mA += dt * .1; cam.position.set(Math.sin(mA) * 26, 12, Math.cos(mA) * 26); cam.lookAt(0, 2, 0) }
 else { const t = me.rag ? me.P[2] : _v.set(me.pos.x, me.pos.y + 1.6, me.pos.z); camT.lerp(t, Math.min(1, dt * 10)); const cp = Math.cos(camPitch); cam.position.set(camT.x + Math.sin(camYaw) * camDist * cp, camT.y + Math.sin(camPitch) * camDist + 1, camT.z + Math.cos(camYaw) * camDist * cp); cam.lookAt(camT.x, camT.y + .6, camT.z) }
 renderer.render(scene, cam);
 if (mode === 'play') $('#pushes').textContent = `${pushes} pushes`;
}
let autoUp = true; $('#autoC').checked = autoUp = LS.get('bj_rag_auto', true); $('#autoC').onchange = e => { autoUp = e.target.checked; LS.set('bj_rag_auto', autoUp) };
setBots(true); $('#loading').classList.add('hidden'); menuUI(); $('#menu').classList.remove('hidden'); requestAnimationFrame(frame);
window.__rag = { me, get johns() { return johns }, get mode() { return mode }, start, push, toggleRag, net, get bots() { return bots } };
