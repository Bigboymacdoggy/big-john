/* The John rig, shared by games: a John model split into 6 bones that follow 12 points.
   Standing up, the points come from a walk/run/jump pose. Knocked over, they become a
   Euphoria-style active ragdoll that tries to catch itself, braces, squirms and gets up.
   Points: 0 head, 1 chest, 2 pelvis, 3/4 shoulders, 5/6 hands, 7/8 hips, 9/10 feet, 11 chest front. */
import { THREE, makeJohn } from './3d-common.js';
const V = (x = 0, y = 0, z = 0) => new THREE.Vector3(x, y, z);
const REST0 = [[0, 2.38, 0], [0, 1.78, 0], [0, 1.05, 0], [-.55, 1.78, 0], [.55, 1.78, 0], [-.55, .72, 0], [.55, .72, 0], [-.22, 1.03, 0], [.22, 1.03, 0], [-.22, .06, 0], [.22, .06, 0], [0, 1.4, .26]];
const RAD0 = [.38, .3, .3, .18, .18, .14, .14, .18, .18, .15, .15, .2];
const STICK0 = []; { const torso = [1, 2, 3, 4, 7, 8, 11]; for (let i = 0; i < torso.length; i++) for (let j = i + 1; j < torso.length; j++) STICK0.push([torso[i], torso[j], 1]);
 for (const t of [1, 3, 4, 11]) STICK0.push([0, t, 1]); STICK0.push([3, 5, 1], [4, 6, 1], [7, 9, 1], [8, 10, 1]);
 STICK0.push([5, 11, -.45], [6, 11, -.45], [9, 2, -.55], [10, 2, -.55], [9, 10, -.25], [5, 7, -.3], [6, 8, -.3]); }
const _x = V(), _y = V(), _z = V(), _m = new THREE.Matrix4(), _v = V(), _n = V(), _sc = V();
export class Rig {
 constructor(scene, look, s = 1) {
  this.s = s; this.scene = scene;
  const j = typeof look === 'string' ? makeJohn(look) : makeJohn('me', look); this.mj = j;
  const g = new THREE.Group(); scene.add(g); this.g = g;
  const bone = () => { const b = new THREE.Group(); b.matrixAutoUpdate = false; g.add(b); return b };
  this.b = { torso: bone(), head: bone(), armL: bone(), armR: bone(), legL: bone(), legR: bone() };
  const R = REST0.map(a => V(...a));
  const origin = { torso: R[2], head: V(0, 2.02, 0), armL: R[3], armR: R[4], legL: R[7], legR: R[8] };
  for (const k of [...j.root.children]) {
   let w; if (k === j.head) w = 'head'; else if (k === j.arms[0]) w = 'armL'; else if (k === j.arms[1]) w = 'armR'; else if (k.position.y < .95 && Math.abs(k.position.x) > .05) w = k.position.x < 0 ? 'legL' : 'legR'; else w = 'torso';
   j.root.remove(k); k.position.sub(origin[w]); if (w.startsWith('arm')) k.rotation.set(0, 0, 0); this.b[w].add(k);
  }
  this.REST = R.map(v => v.multiplyScalar(s)); this.RAD = RAD0.map(r => r * s); this.STICKS = STICK0.map(([a, b, k]) => [a, b, k, this.REST[a].distanceTo(this.REST[b])]);
  this.ARM = 1.06 * s; this.LEG = .97 * s;
  this.P = this.REST.map(v => v.clone()); this.O = this.REST.map(v => v.clone());
  this.rag = false; this.ragT = 0; this.still = 0; this.touch = false; this.blend = null; this.pos = V(); this.yaw = 0;
 }
 face(m) { this.mj.face && this.mj.face(m) }
 set visible(v) { this.g.visible = v } get visible() { return this.g.visible }
 remove() { this.scene.remove(this.g) }
 /* o: { pos, yaw, phase, speed (m/s), run (0..1), air, push, look (head turn), wave, crouch } */
 pose(o) {
  const s = this.s, R = this.REST; this.pos.copy(o.pos); this.yaw = o.yaw;
  const amt = Math.min(1, (o.speed || 0) / (4 * s)), run = o.run || 0, ph = o.phase || 0;
  const sw = Math.sin(ph) * (.75 + run * .35) * amt;
  let aL = sw, aR = -sw, lL = -sw * .95, lR = sw * .95;
  if (o.air) { aL = -2.6; aR = -2.4; lL = .5; lR = -.15 }
  if (o.push) aL = aR = -1.55;
  if (o.wave) { aR = -2.9 + Math.sin(ph * 3) * .35 }
  const loc = R.map(v => v.clone());
  const arm = (sh, a, out = 0) => V(sh.x + out * Math.sign(sh.x) * s, sh.y - this.ARM * Math.cos(a), -this.ARM * Math.sin(a));
  loc[5] = arm(R[3], aL, o.air ? .15 : .03); loc[6] = arm(R[4], aR, o.air ? .15 : .03);
  const leg = (hp, a) => V(hp.x, hp.y - this.LEG * Math.cos(a), -this.LEG * Math.sin(a));
  loc[9] = leg(R[7], lL); loc[10] = leg(R[8], lR);
  // the body bobs with each step, leans into a run, and breathes when still
  const bob = Math.abs(Math.cos(ph)) * .07 * s * amt - (o.crouch || 0) * .25 * s, breathe = amt < .1 ? Math.sin(performance.now() / 700) * .015 * s : 0;
  const lean = (.12 + run * .25) * amt + (o.push ? .25 : 0), hipY = R[2].y;
  for (const i of [0, 1, 3, 4, 5, 6, 11]) { const up = loc[i].y - hipY; loc[i].z += up * lean; loc[i].y += breathe * (i === 0 || i === 1 ? 1 : .5) }
  for (let i = 0; i < 12; i++) if (i !== 9 && i !== 10) loc[i].y += bob;
  // feet lift as they swing forward
  loc[9].y += Math.max(0, Math.sin(ph)) * .18 * s * amt; loc[10].y += Math.max(0, -Math.sin(ph)) * .18 * s * amt;
  if (o.look) { loc[0].x += Math.sin(o.look) * .35 * s; loc[0].z += (Math.cos(o.look) - 1) * .2 * s }
  const c = Math.cos(o.yaw), sn = Math.sin(o.yaw);
  for (let i = 0; i < 12; i++) { const l = loc[i]; this.P[i].set(o.pos.x + l.x * c + l.z * sn, o.pos.y + l.y, o.pos.z - l.x * sn + l.z * c) }
  if (this.blend) { const B = this.blend; const k = Math.min(1, B.t / B.dur), e = k * k * (3 - 2 * k); for (let i = 0; i < 12; i++) this.P[i].lerpVectors(B.from[i], this.P[i], e) }
 }
 tickBlend(dt) { if (this.blend) { this.blend.t += dt; if (this.blend.t >= this.blend.dur) this.blend = null } }
 draw() {
  const P = this.P, s = this.s; const right = _x.subVectors(P[4], P[3]).normalize(); _sc.set(s, s, s);
  const place = (b, o, up) => { _y.copy(up).normalize(); _n.copy(right).addScaledVector(_y, -right.dot(_y)); if (_n.lengthSq() < 1e-6) _n.set(1, 0, 0); _n.normalize(); _z.crossVectors(_n, _y); _m.makeBasis(_n, _y, _z); _m.scale(_sc); _m.setPosition(o); b.matrix.copy(_m); b.matrixWorldNeedsUpdate = true };
  place(this.b.torso, P[2], V().subVectors(P[1], P[2]));
  const neck = V().copy(P[1]).add(V().subVectors(P[0], P[1]).normalize().multiplyScalar(.24 * s)); place(this.b.head, neck, V().subVectors(P[0], P[1]));
  place(this.b.armL, P[3], V().subVectors(P[3], P[5])); place(this.b.armR, P[4], V().subVectors(P[4], P[6]));
  place(this.b.legL, P[7], V().subVectors(P[7], P[9])); place(this.b.legR, P[8], V().subVectors(P[8], P[10]));
 }
 /* knock it over: v is the velocity to give it (world units/s) */
 ragdoll(v, spin = 0, mild = false, dt = 1 / 90) {
  if (this.rag) { if (!mild) this.mild = false; for (let i = 0; i < 12; i++) this.O[i].addScaledVector(v, -dt); return }
  this.rag = true; this.ragT = 0; this.still = 0; this.mild = mild; this.recover = mild && Math.random() < .35; this.gy = this.pos.y; this.blend = null;
  for (let i = 0; i < 12; i++) { this.O[i].copy(this.P[i]).addScaledVector(v, -dt); if (spin) { const h = (this.P[i].y - this.pos.y - 1.2 * this.s) * spin * dt; this.O[i].x += h * Math.cos(this.yaw); this.O[i].z -= h * Math.sin(this.yaw) } }
 }
 /* back on its feet: returns where it stands and which way it faces; the pose blends in */
 getUp(dur = .6) {
  const P = this.P; this.blend = { t: 0, dur, from: P.map(v => v.clone()) }; this.rag = false;
  const f = _v.subVectors(P[11], P[2]); const yaw = Math.atan2(f.x, f.z);
  return { pos: V(P[2].x, Math.min(P[9].y, P[10].y, P[2].y) , P[2].z), yaw: isNaN(yaw) ? this.yaw : yaw };
 }
 /* one physics step. collide(p, o, r) pushes a point out of the world and returns the contact normal (or null) */
 step(dt, G, collide) {
  const P = this.P, O = this.O; this.ragT += dt;
  const VMAX = 60 * dt; for (let i = 0; i < 12; i++) { const p = P[i], o = O[i]; let vx = (p.x - o.x) * .998, vy = (p.y - o.y) * .998, vz = (p.z - o.z) * .998; const sp = Math.hypot(vx, vy, vz); if (sp > VMAX) { vx *= VMAX / sp; vy *= VMAX / sp; vz *= VMAX / sp } o.copy(p); p.x += vx; p.y += vy - G * dt * dt; p.z += vz }
  this.muscles(dt, G);
  for (let it = 0; it < 6; it++) for (const [a, b, k, L] of this.STICKS) { const pa = P[a], pb = P[b]; _v.subVectors(pb, pa); const d = _v.length() || 1e-6;
   if (k < 0) { if (d >= L * (1 + k)) continue; const diff = (d - L * (1 + k)) / d * .5; pa.addScaledVector(_v, diff); pb.addScaledVector(_v, -diff); continue }
   const diff = (d - L) / d * .5; pa.addScaledVector(_v, diff); pb.addScaledVector(_v, -diff) }
  let touching = false;
  for (let i = 0; i < 12; i++) { const p = P[i], o = O[i], r = this.RAD[i]; const n = collide(p, o, r); if (!n) continue; touching = true; if (n === true) continue; if (n.y > .6) this.gy = p.y - r;
   const vel = _v.subVectors(p, o); const vn = vel.dot(n); if (vn < 0) vel.addScaledVector(n, -vn * 1.25); vel.multiplyScalar(.8); o.subVectors(p, vel) }
  this.touch = touching; const sp = P[2].distanceTo(O[2]) / dt; if (sp < 1.2 * this.s && touching) this.still += dt; else this.still = 0;
 }
 /* the active part: balance, stepping, bracing, windmilling and squirming */
 muscles(dt, G) {
  const P = this.P, t = this.ragT, dt2 = dt * dt, s = this.s;
  const pull = (i, tx, ty, tz, k, a) => { const p = P[i], f = Math.min(.4, k * dt2); const dx = (tx - p.x) * f, dy = (ty - p.y) * f, dz = (tz - p.z) * f; p.x += dx * .6; p.y += dy * .6; p.z += dz * .6; const q = P[a]; q.x -= dx * .4; q.y -= dy * .4; q.z -= dz * .4 };
  const vel = V().subVectors(P[1], this.O[1]).multiplyScalar(1 / dt);
  const up = V().subVectors(P[1], P[2]).normalize(), right = V().subVectors(P[4], P[3]).normalize(), fwd = V().crossVectors(right, up).normalize();
  const gy = this.gy ?? Math.min(P[9].y, P[10].y);
  pull(0, P[1].x + up.x * .6 * s + fwd.x * .05 * s, P[1].y + up.y * .6 * s, P[1].z + up.z * .6 * s + fwd.z * .05 * s, 260, 1);
  const bal = this.mild ? 1.15 : .3;
  if (t < bal) {
   const f = 1 - t / bal; for (const i of [0, 1, 11, 3, 4]) P[i].y += G * .55 * f * dt2;
   const foot = Math.floor(t / .2) % 2 ? 9 : 10, side = foot === 9 ? -1 : 1; const hv = V(vel.x, 0, vel.z); if (hv.length() > 3 * s) hv.setLength(3 * s);
   pull(foot, P[2].x + hv.x * .15 + right.x * .22 * s * side, Math.max(gy + .08 * s, P[foot].y - .05 * s), P[2].z + hv.z * .15 + right.z * .22 * s * side, 260 * f, foot === 9 ? 7 : 8);
  }
  const falling = vel.y < -1.5 * s, low = P[1].y - gy < 1.7 * s;
  if (falling && low && t < 3.5) {
   const h = V(vel.x, 0, vel.z); if (h.lengthSq() < .5 * s * s) h.set(fwd.x, 0, fwd.z); h.normalize();
   for (const [hand, sh] of [[5, 3], [6, 4]]) pull(hand, P[sh].x + h.x * .55 * s, gy + .15 * s, P[sh].z + h.z * .55 * s, 900, sh);
   pull(0, P[0].x - h.x * .3 * s, P[0].y + .2 * s, P[0].z - h.z * .3 * s, 120, 1);
  } else if (!this.touch && t < 2.5) {
   for (const [hand, sh, ph] of [[5, 3, 0], [6, 4, Math.PI]]) { const a = t * 13 + ph, r = .95 * s; pull(hand, P[sh].x + fwd.x * Math.sin(a) * r + up.x * Math.cos(a) * r, P[sh].y + fwd.y * Math.sin(a) * r + up.y * Math.cos(a) * r, P[sh].z + fwd.z * Math.sin(a) * r + up.z * Math.cos(a) * r, 420, sh) }
   for (const [foot, hip, ph] of [[9, 7, 0], [10, 8, Math.PI]]) { const a = t * 10 + ph; pull(foot, P[hip].x - up.x * .8 * s + fwd.x * Math.sin(a) * .45 * s, P[hip].y - up.y * .8 * s + fwd.y * Math.sin(a) * .45 * s, P[hip].z - up.z * .8 * s + fwd.z * Math.sin(a) * .45 * s, 220, hip) }
  }
  if (this.touch && this.still > .35 && t > 1.2) {
   this.wT = (this.wT || 0) - dt;
   if (this.wT <= 0) { this.wT = .45 + Math.random() * .8; this.wI = [5, 6, 9, 10, 5, 6][Math.floor(Math.random() * 6)]; this.wTar = P[this.wI].clone().add(V((Math.random() - .5) * .7 * s, (.25 + Math.random() * .35) * s, (Math.random() - .5) * .7 * s)) }
   if (this.wT > .2) pull(this.wI, this.wTar.x, this.wTar.y, this.wTar.z, 160, 2);
   if (t > 2.2 && Math.sin(t * 2.1) > .6) { for (const [hand, sh] of [[5, 3], [6, 4]]) pull(hand, P[sh].x, gy + .1 * s, P[sh].z, 220, sh); P[1].y += G * .5 * dt2; P[0].y += G * .5 * dt2 }
  }
 }
 /* did it catch its balance during a stumble? */
 caught() { const P = this.P, s = this.s; return this.rag && this.recover && this.ragT > .55 && this.ragT < 1.3 && P[0].y - Math.min(P[9].y, P[10].y) > 2 * s && P[1].y - P[2].y > .55 * s }
}
