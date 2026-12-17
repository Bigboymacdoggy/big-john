/* John Theft Auto: an open city full of Johns, their cars, and the police who want them back. */
import { THREE, makeJohn, $, LS, mobile, needWebGL, makeRenderer, tex, lam, A, soundOn, setSound, fullscreen } from '../3d-common.js';
import { Rig } from '../ragrig.js';
needWebGL($('#loading'));
const { renderer, addCam } = makeRenderer($('#gl'), $('#stage'));
renderer.toneMapping = THREE.ACESFilmicToneMapping; renderer.toneMappingExposure = 1.05;
const scene = new THREE.Scene();
scene.background = tex(4, 256, (g) => { const gr = g.createLinearGradient(0, 0, 0, 256); gr.addColorStop(0, '#2f6fd6'); gr.addColorStop(.55, '#ffb36b'); gr.addColorStop(.8, '#ff7a59'); gr.addColorStop(1, '#ffd9a8'); g.fillStyle = gr; g.fillRect(0, 0, 4, 256) });
scene.fog = new THREE.Fog(0xffc08a, 70, mobile ? 150 : 210);
const cam = new THREE.PerspectiveCamera(62, 1.6, .1, 500); addCam(cam);
scene.add(new THREE.HemisphereLight(0xfff0dd, 0x55606a, 1.25)); const sun = new THREE.DirectionalLight(0xffe0b8, 1.6); sun.position.set(-120, 160, 60); scene.add(sun);
const V = (x = 0, y = 0, z = 0) => new THREE.Vector3(x, y, z);
const hypot = Math.hypot, rnd = (a, b) => a + Math.random() * (b - a), pick = a => a[Math.floor(Math.random() * a.length)];
const wrapA = a => { while (a > Math.PI) a -= 6.2832; while (a < -Math.PI) a += 6.2832; return a };

/* ================= the city ================= */
const N = 8, B = 40, W = 12, S = B + W, CITY = N * S, LANE = 3, CURB = .12;
const SPECIAL = { pizza: [1, 1], police: [5, 2], respray: [2, 5], race: [4, 4] };
const PARKS = [[3, 1], [6, 5], [1, 6], [4, 6], [6, 1]];
const isPark = (i, j) => PARKS.some(p => p[0] === i && p[1] === j);
const boxes = [], trees = [], ramps = [], markers = {};
const uvBox = (w, h, d, s = 4) => { const g = new THREE.BoxGeometry(w, h, d); const uv = g.attributes.uv; const dims = [[d, h], [d, h], [w, d], [w, d], [w, h], [w, h]]; for (let f = 0; f < 6; f++) for (let k = 0; k < 4; k++) { const i = f * 4 + k; uv.setXY(i, uv.getX(i) * dims[f][0] / s, uv.getY(i) * dims[f][1] / s) } return g };
const winT = tex(64, 64, (g) => { g.fillStyle = '#fff'; g.fillRect(0, 0, 64, 64); g.fillStyle = 'rgba(0,0,0,.08)'; g.fillRect(0, 60, 64, 4); for (const [x, y] of [[8, 10], [36, 10], [8, 36], [36, 36]]) { g.fillStyle = Math.random() < .25 ? '#ffe7a0' : '#3a5a7a'; g.fillRect(x, y, 20, 18); g.fillStyle = 'rgba(255,255,255,.3)'; g.fillRect(x, y, 20, 3) } });
winT.wrapS = winT.wrapT = THREE.RepeatWrapping; winT.anisotropy = 4;
const facades = [0xe8dcc8, 0xc9d6e3, 0xd98c6a, 0x9fb7a2, 0xe0c27a, 0xb8a3c9, 0xf0f0f0, 0x8fa0b5].map(c => new THREE.MeshLambertMaterial({ color: c, map: winT }));
const roofM = lam(0x55585e);
function building(x, z, w, d, h, mat) { const m = new THREE.Mesh(uvBox(w, h, d), mat); m.position.set(x, h / 2, z); scene.add(m); const r = new THREE.Mesh(new THREE.BoxGeometry(w + .4, .5, d + .4), roofM); r.position.set(x, h + .25, z); scene.add(r); boxes.push({ x0: x - w / 2, x1: x + w / 2, z0: z - d / 2, z1: z + d / 2, h }); return m }
const blockX = i => i * S + W / 2, center = i => i * S + W / 2 + B / 2;
{
 const ground = new THREE.Mesh(new THREE.PlaneGeometry(CITY + 400, CITY + 400), lam(0x3a3d42)); ground.rotation.x = -Math.PI / 2; ground.position.set(CITY / 2, -.01, CITY / 2); scene.add(ground);
 const sea = new THREE.Mesh(new THREE.PlaneGeometry(2000, 2000), new THREE.MeshPhongMaterial({ color: 0x2d8fc0, shininess: 80 })); sea.rotation.x = -Math.PI / 2; sea.position.set(CITY / 2, -.4, CITY / 2); scene.add(sea);
 const shore = new THREE.Mesh(new THREE.PlaneGeometry(CITY + 80, CITY + 80), lam(0xe8d29a)); shore.rotation.x = -Math.PI / 2; shore.position.set(CITY / 2, -.02, CITY / 2); scene.add(shore);
 const road = new THREE.Mesh(new THREE.PlaneGeometry(CITY + W, CITY + W), lam(0x3a3d42)); road.rotation.x = -Math.PI / 2; road.position.set(CITY / 2, 0, CITY / 2); scene.add(road);
 const dash = tex(16, 128, (g) => { g.fillStyle = '#3a3d42'; g.fillRect(0, 0, 16, 128); g.fillStyle = '#f2f2e6'; g.fillRect(6, 0, 4, 64) }); dash.wrapS = dash.wrapT = THREE.RepeatWrapping; dash.repeat.set(1, (CITY + W) / 6);
 const dm = new THREE.MeshLambertMaterial({ map: dash, transparent: false });
 for (let i = 0; i <= N; i++) { const a = new THREE.Mesh(new THREE.PlaneGeometry(.35, CITY + W), dm); a.rotation.x = -Math.PI / 2; a.position.set(i * S, .02, CITY / 2); scene.add(a); const b = a.clone(); b.rotation.z = Math.PI / 2; b.position.set(CITY / 2, .021, i * S); scene.add(b) }
 const walkM = lam(0xb9b5ab), grassT = tex(64, 64, (g) => { g.fillStyle = '#5aa84a'; g.fillRect(0, 0, 64, 64); for (let i = 0; i < 300; i++) { g.fillStyle = Math.random() < .5 ? '#4e9a40' : '#68b855'; g.fillRect(Math.random() * 64, Math.random() * 64, 2, 3) } }, [8, 8]);
 const grassM = lam(0xffffff, { map: grassT }), trunkM = lam(0x7a5230), leafM = lam(0x2f9d55);
 const lampM = lam(0x333333), bulbM = new THREE.MeshBasicMaterial({ color: 0xfff2c8 });
 for (let i = 0; i < N; i++) for (let j = 0; j < N; j++) {
  const x0 = blockX(i), z0 = blockX(j), cx = x0 + B / 2, cz = z0 + B / 2;
  const base = new THREE.Mesh(new THREE.BoxGeometry(B, CURB, B), walkM); base.position.set(cx, CURB / 2, cz); scene.add(base);
  for (let k = 0; k < 4; k++) { const lp = new THREE.Group(); const pole = new THREE.Mesh(new THREE.CylinderGeometry(.08, .1, 5, 6), lampM); pole.position.y = 2.5; lp.add(pole); const bulb = new THREE.Mesh(new THREE.BoxGeometry(.7, .2, .3), bulbM); bulb.position.set(0, 5, 0); lp.add(bulb); lp.position.set(k < 2 ? x0 + 1 : x0 + B - 1, 0, k % 2 ? z0 + 1 : z0 + B - 1); scene.add(lp) }
  const inner = 3, ix0 = x0 + inner, iz0 = z0 + inner, iw = B - inner * 2;
  if (isPark(i, j)) {
   const gr = new THREE.Mesh(new THREE.PlaneGeometry(iw, iw), grassM); gr.rotation.x = -Math.PI / 2; gr.position.set(cx, CURB + .01, cz); scene.add(gr);
   for (let t = 0; t < 7; t++) { const tx = ix0 + 3 + Math.random() * (iw - 6), tz = iz0 + 3 + Math.random() * (iw - 6); if (Math.abs(tx - cx) < 7 && Math.abs(tz - cz) < 9) continue; const tr = new THREE.Mesh(new THREE.CylinderGeometry(.3, .4, 3, 6), trunkM); tr.position.set(tx, 1.5, tz); scene.add(tr); const lf = new THREE.Mesh(new THREE.IcosahedronGeometry(1.9, 0), leafM); lf.position.set(tx, 4, tz); scene.add(lf); trees.push({ x: tx, z: tz, r: .6 }) }
   // a stunt ramp in the middle of the park, launching toward the road
   const along = (i + j) % 2 ? 'x' : 'z'; ramps.push({ cx, cz, along, len: 12, wid: 5, rise: 3.2, dir: 1 });
   continue;
  }
  const sp = Object.entries(SPECIAL).find(([, p]) => p[0] === i && p[1] === j);
  if (sp) { special(sp[0], i, j, cx, cz, x0, z0); continue }
  const tall = 1 - hypot(cx - CITY / 2, cz - CITY / 2) / (CITY * .7);
  const lots = Math.random() < .3 ? 1 : Math.random() < .5 ? 2 : 4; const gap = 2.4;
  const cells = lots === 1 ? [[0, 0, 1, 1]] : lots === 2 ? (Math.random() < .5 ? [[0, 0, .5, 1], [.5, 0, 1, 1]] : [[0, 0, 1, .5], [0, .5, 1, 1]]) : [[0, 0, .5, .5], [.5, 0, 1, .5], [0, .5, .5, 1], [.5, .5, 1, 1]];
  for (const [a0, b0, a1, b1] of cells) { const w = (a1 - a0) * iw - gap, d = (b1 - b0) * iw - gap; const h = Math.max(6, (8 + Math.random() * 30) * (.5 + tall * 1.6)); building(ix0 + (a0 + a1) / 2 * iw, iz0 + (b0 + b1) / 2 * iw, w, d, h, pick(facades)) }
 }
}
function signTex(text, bg, fg, w = 512, h = 128, font = 70) { return tex(w, h, (g) => { g.fillStyle = bg; g.fillRect(0, 0, w, h); g.fillStyle = fg; g.font = `400 ${font}px "Archivo Black",Impact,sans-serif`; g.textAlign = 'center'; g.textBaseline = 'middle'; g.fillText(text, w / 2, h / 2 + 4) }) }
function special(kind, i, j, cx, cz, x0, z0) {
 const front = V(cx, 0, z0 - 1.5); // the side facing the road to the north
 if (kind === 'pizza') { const m = building(cx, cz + 4, 26, 22, 9, new THREE.MeshLambertMaterial({ color: 0xc8102e, map: winT })); const s = new THREE.Mesh(new THREE.PlaneGeometry(16, 4), new THREE.MeshBasicMaterial({ map: signTex("BIG JOHN'S PIZZA", '#fff7e0', '#c8102e') })); s.position.set(cx, 7, cz + 4 - 11.05); s.rotation.y = Math.PI; scene.add(s); markers.pizza = V(cx, 0, cz + 4 - 13) }
 if (kind === 'police') { building(cx, cz + 3, 30, 24, 11, new THREE.MeshLambertMaterial({ color: 0x2b4a8a, map: winT })); const s = new THREE.Mesh(new THREE.PlaneGeometry(14, 3), new THREE.MeshBasicMaterial({ map: signTex('POLICE', '#173063', '#ffffff') })); s.position.set(cx, 8.5, cz + 3 - 12.05); s.rotation.y = Math.PI; scene.add(s); markers.police = V(cx, 0, z0 - 4) }
 if (kind === 'respray') { building(cx - 8, cz + 6, 14, 18, 7, facades[3]); building(cx + 8, cz + 6, 14, 18, 7, facades[3]); building(cx, cz + 13, 6, 4, 7, facades[3]); const roof = new THREE.Mesh(new THREE.BoxGeometry(6, .6, 14), roofM); roof.position.set(cx, 7, cz + 4); scene.add(roof); const s = new THREE.Mesh(new THREE.PlaneGeometry(10, 2.5), new THREE.MeshBasicMaterial({ map: signTex("JOHN'S RESPRAY", '#2a2a2a', '#ffe14a') })); s.position.set(cx, 8.5, cz - 3.1); s.rotation.y = Math.PI; scene.add(s); markers.respray = V(cx, 0, cz + 2) }
 if (kind === 'race') { const pl = new THREE.Mesh(new THREE.BoxGeometry(B - 6, .05, B - 6), lam(0x2a2a2a)); pl.position.set(cx, CURB + .03, cz); scene.add(pl); for (let k = 0; k < 6; k++) { const st = new THREE.Mesh(new THREE.BoxGeometry(2, .04, 2), lam(k % 2 ? 0xffffff : 0x111111)); st.position.set(cx - 5 + k * 2, CURB + .07, cz); scene.add(st) } markers.race = V(cx, 0, cz) }
}
// ramps
const rampM = new THREE.MeshLambertMaterial({ color: 0xffe14a, map: tex(64, 64, (g) => { g.fillStyle = '#ffe14a'; g.fillRect(0, 0, 64, 64); g.fillStyle = '#111'; for (let k = -64; k < 64; k += 16) { g.beginPath(); g.moveTo(k, 64); g.lineTo(k + 8, 64); g.lineTo(k + 72, 0); g.lineTo(k + 64, 0); g.fill() } }, [2, 4]) });
for (const r of ramps) { const L = hypot(r.len, r.rise), ang = Math.atan2(r.rise, r.len); const m = new THREE.Mesh(new THREE.BoxGeometry(r.along === 'x' ? L : r.wid, .3, r.along === 'x' ? r.wid : L), rampM); m.position.set(r.cx, r.rise / 2 + CURB, r.cz); if (r.along === 'x') m.rotation.z = ang; else m.rotation.x = -ang; scene.add(m); const sup = new THREE.Mesh(new THREE.BoxGeometry(r.along === 'x' ? .6 : r.wid, r.rise, r.along === 'x' ? r.wid : .6), lam(0x555555)); sup.position.set(r.cx + (r.along === 'x' ? r.len / 2 - .3 : 0), r.rise / 2, r.cz + (r.along === 'z' ? r.len / 2 - .3 : 0)); scene.add(sup) }
function groundH(x, z) {
 let g = 0; const i = Math.floor((x - W / 2) / S), j = Math.floor((z - W / 2) / S);
 if (i >= 0 && j >= 0 && i < N && j < N) { const bx = x - blockX(i), bz = z - blockX(j); if (bx >= 0 && bx <= B && bz >= 0 && bz <= B) g = CURB }
 for (const r of ramps) { const u = r.along === 'x' ? x - r.cx : z - r.cz, v = r.along === 'x' ? z - r.cz : x - r.cx; if (Math.abs(v) < r.wid / 2 && Math.abs(u) < r.len / 2) g = Math.max(g, CURB + (u + r.len / 2) / r.len * r.rise) }
 return g;
}
// invisible city edge
const EDGE0 = -18, EDGE1 = CITY + 18;

/* ================= cars ================= */
const faceT = tex(64, 64, (g) => { g.fillStyle = '#fff'; g.fillRect(0, 0, 64, 64); g.fillStyle = '#111'; g.fillRect(14, 18, 10, 12); g.fillRect(40, 18, 10, 12); g.fillRect(18, 42, 28, 6) });
const CAR_COLS = [0xc8102e, 0x2f6fd6, 0xf5c518, 0x3ddc84, 0xffffff, 0x222222, 0xff8a2a, 0xb04fe0, 0x8c8c96, 0x35c9f0];
const glassM = new THREE.MeshPhongMaterial({ color: 0x1b2a3a, shininess: 90, specular: 0x88aacc });
const tyreM = lam(0x151515), lightF = new THREE.MeshBasicMaterial({ color: 0xfff6d0 }), lightB = new THREE.MeshBasicMaterial({ color: 0xff2030 });
const cars = [];
class Car {
 constructor(kind = 'car', color) {
  this.kind = kind; const g = new THREE.Group(); this.g = g; this.body = new THREE.Group(); g.add(this.body);
  const col = kind === 'cop' ? 0xf4f4f4 : kind === 'taxi' ? 0xf5c518 : color ?? pick(CAR_COLS); this.mat = new THREE.MeshPhongMaterial({ color: col, shininess: 60 });
  const long = kind === 'sport' ? 4.6 : 4.4, low = kind === 'sport' ? .2 : 0;
  const lower = new THREE.Mesh(new THREE.BoxGeometry(2, .7, long), this.mat); lower.position.y = .65; this.body.add(lower);
  const cab = new THREE.Mesh(new THREE.BoxGeometry(1.8, .7 - low, 2.2), this.mat); cab.position.set(0, 1.33 - low / 2, -.2); this.body.add(cab);
  const gl = new THREE.Mesh(new THREE.BoxGeometry(1.84, .5 - low, 2.0), glassM); gl.position.set(0, 1.35 - low / 2, -.2); this.body.add(gl);
  if (kind === 'cop') { const door = new THREE.Mesh(new THREE.BoxGeometry(2.02, .3, 2.2), lam(0x173063)); door.position.set(0, .7, 0); this.body.add(door); this.siren = []; for (const s of [-1, 1]) { const l = new THREE.Mesh(new THREE.BoxGeometry(.6, .18, .3), new THREE.MeshBasicMaterial({ color: s < 0 ? 0xff2030 : 0x2060ff })); l.position.set(s * .35, 1.78, -.2); this.body.add(l); this.siren.push(l) } }
  if (kind === 'taxi') { const t = new THREE.Mesh(new THREE.BoxGeometry(.8, .25, .35), new THREE.MeshBasicMaterial({ map: signTex('TAXI', '#111', '#ffe14a', 128, 48, 30) })); t.position.set(0, 1.82, -.2); this.body.add(t) }
  this.brakeM = lightB.clone(); for (const s of [-1, 1]) { const f = new THREE.Mesh(new THREE.BoxGeometry(.4, .2, .05), lightF); f.position.set(s * .65, .75, long / 2 + .01); this.body.add(f); const b = new THREE.Mesh(new THREE.BoxGeometry(.4, .2, .05), this.brakeM); b.position.set(s * .65, .75, -long / 2 - .01); this.body.add(b) }
  // the driver's door swings open (driver sits on the -x side)
  this.door = new THREE.Group(); this.door.position.set(-1.02, 0, .75); this.body.add(this.door); const dp = new THREE.Mesh(new THREE.BoxGeometry(.08, .62, 1.35), this.mat); dp.position.set(0, .72, -.68); this.door.add(dp); const dh = new THREE.Mesh(new THREE.BoxGeometry(.04, .06, .2), lam(0x222222)); dh.position.set(-.05, .82, -1.15); this.door.add(dh); this.doorA = 0;
  this.pitchA = 0; this.lastVf = 0; this.by = 0; this.bv = 0; this.smokeT = 0;
  this.wheels = []; for (const [x, z] of [[-1, 1.4], [1, 1.4], [-1, -1.4], [1, -1.4]]) { const w = new THREE.Mesh(new THREE.CylinderGeometry(.42, .42, .3, 12), tyreM); w.rotation.z = Math.PI / 2; const p = new THREE.Group(); p.position.set(x, .42, z); p.add(w); g.add(p); this.wheels.push(p) }
  // a little head behind the wheel
  this.headFace = new THREE.MeshLambertMaterial({ map: faceT }); this.head = new THREE.Mesh(new THREE.BoxGeometry(.5, .45, .45), lam(0xc8102e)); this.head.position.set(-.42, 1.35, 0); this.body.add(this.head);
  this.x = 0; this.z = 0; this.y = 0; this.vy = 0; this.h = 0; this.vx = 0; this.vz = 0; this.air = false; this.airT = 0; this.health = 100; this.driver = null; this.steer = 0; this.crashT = 0; this.stuckT = 0; this.revT = 0; this.ai = null; this.len = long;
  scene.add(g); cars.push(this);
 }
 setDriver(d, color) { this.driver = d; this.head.visible = !!d; if (color != null) { const m = lam(color); this.headFace.color.setHex(color); this.head.material = [m, m, m, m, this.headFace, m] } }
 get speed() { return this.vx * Math.sin(this.h) + this.vz * Math.cos(this.h) }
 remove() { scene.remove(this.g); const i = cars.indexOf(this); if (i >= 0) cars.splice(i, 1) }
}
const MAXV = { car: 30, taxi: 28, sport: 40, cop: 36 };
function drive(c, inp, dt) {
 const fx = Math.sin(c.h), fz = Math.cos(c.h), rx = Math.cos(c.h), rz = -Math.sin(c.h);
 let vf = c.vx * fx + c.vz * fz, vr = c.vx * rx + c.vz * rz;
 const broken = c.health <= 0;
 if (!c.air) {
  const t = broken ? 0 : inp.throttle;
  if (t > 0) vf += t * (c.kind === 'sport' ? 22 : 17) * dt * (1 - Math.max(0, vf) / MAXV[c.kind]);
  else if (t < 0) { if (vf > .5) vf += t * 32 * dt; else vf = Math.max(-9, vf + t * 11 * dt) }
  else vf -= Math.sign(vf) * Math.min(Math.abs(vf), 4 * dt);
  vf -= vf * .12 * dt;
  if (inp.hand) vf -= Math.sign(vf) * Math.min(Math.abs(vf), 9 * dt);
  const grip = inp.hand ? 1.3 : 7.5; vr *= Math.exp(-grip * dt);
  c.steer += ((inp.steer || 0) - c.steer) * Math.min(1, dt * 8);
  c.h += c.steer * Math.min(1, Math.abs(vf) / 5) * 2.1 * dt * Math.sign(vf) * (1 - Math.min(.45, Math.abs(vf) / 70)) * (inp.hand ? 1.4 : 1);
 }
 const nfx = Math.sin(c.h), nfz = Math.cos(c.h), nrx = Math.cos(c.h), nrz = -Math.sin(c.h);
 c.vx = nfx * vf + nrx * vr; c.vz = nfz * vf + nrz * vr;
 c.x += c.vx * dt; c.z += c.vz * dt;
 const g = groundH(c.x, c.z);
 if (c.air) { c.vy -= 30 * dt; c.y += c.vy * dt; c.airT += dt; if (c.y <= g) { c.y = g; c.air = false; c.bv -= Math.min(6, -c.vy * .25); if (c.vy < -12) { hit(c, -c.vy * .6); if (c === P.car) bang(.6) } c.vy = 0; if (c === P.car && c.airT > .9) stunt(c.airT); c.airT = 0 } }
 else if (g >= c.y - .35) { c.vy = (g - c.y) / dt; c.y = g } else { c.air = true; c.airT = 0 }
 // edge of the world
 if (c.x < EDGE0 || c.x > EDGE1) { c.x = Math.max(EDGE0, Math.min(EDGE1, c.x)); c.vx *= -.4 } if (c.z < EDGE0 || c.z > EDGE1) { c.z = Math.max(EDGE0, Math.min(EDGE1, c.z)); c.vz *= -.4 }
 collideWorld(c);
 // looks
 c.g.position.set(c.x, c.y, c.z); c.g.rotation.y = c.h; const pitch = c.air ? Math.max(-.5, Math.min(.5, -c.vy * .03)) : -Math.max(-.4, Math.min(.4, c.vy / Math.max(1, Math.abs(vf))));
 c.g.rotation.x = c.g.rotation.x + (pitch - c.g.rotation.x) * Math.min(1, dt * 10);
 // body: squats when accelerating, dives when braking, leans in corners, bounces on landing
 const accel = (vf - c.lastVf) / dt; c.lastVf = vf; c.pitchA += (Math.max(-.07, Math.min(.07, -accel * .0035)) - c.pitchA) * Math.min(1, dt * 6);
 c.bv += (-c.by * 260 - c.bv * 14) * dt; c.by += c.bv * dt; c.body.rotation.x = c.pitchA; c.body.position.y = c.by;
 c.body.rotation.z += (Math.max(-.12, Math.min(.12, -vr * .025 - c.steer * vf * .004)) - c.body.rotation.z) * Math.min(1, dt * 8);
 c.door.rotation.y = c.doorA;
 const braking = (inp.throttle < 0 && vf > .5) || inp.hand; c.brakeM.color.setHex(braking ? 0xff4040 : 0x8a0a14);
 // tyre smoke when drifting or spinning the wheels, and smoke from a wrecked engine
 c.smokeT -= dt; const near = hypot(c.x - P.x, c.z - P.z) < 60;
 if (near && c.smokeT <= 0 && !c.air) { if (Math.abs(vr) > 5 || (inp.throttle > .8 && vf < 6 && vf > -1 && c === P.car && c.health > 0)) { c.smokeT = .05; for (const s of [-1, 1]) puff(c.x - Math.sin(c.h) * 1.4 + Math.cos(c.h) * s * .9, c.y + .3, c.z - Math.cos(c.h) * 1.4 - Math.sin(c.h) * s * .9, 0xdddddd, .9, .8) } }
 if (near && c.health < 40 && Math.random() < dt * (c.health <= 0 ? 14 : 6)) puff(c.x + Math.sin(c.h) * 1.6, c.y + 1.1, c.z + Math.cos(c.h) * 1.6, c.health <= 0 ? 0x222222 : 0x888888, 1.2, 1.4);
 for (let k = 0; k < 4; k++) { c.wheels[k].children[0].rotation.x += vf * dt / .42; if (k < 2) c.wheels[k].rotation.y = c.steer * .5 }
 if (c.siren) { const on = Math.floor(performance.now() / 150) % 2; c.siren[0].visible = !!on; c.siren[1].visible = !on }
}
const _n = V();
function circleBox(x, z, r, b) { const nx = Math.max(b.x0, Math.min(x, b.x1)), nz = Math.max(b.z0, Math.min(z, b.z1)); const dx = x - nx, dz = z - nz, d = hypot(dx, dz); if (d >= r) return null; if (d < 1e-4) { const l = x - b.x0, rr = b.x1 - x, t = z - b.z0, bo = b.z1 - z, m = Math.min(l, rr, t, bo); return m === l ? [-1, 0, r + l] : m === rr ? [1, 0, r + rr] : m === t ? [0, -1, r + t] : [0, 1, r + bo] } return [dx / d, dz / d, r - d] }
function collideWorld(c) {
 for (const off of [1.25, -1.25]) {
  const px = c.x + Math.sin(c.h) * off, pz = c.z + Math.cos(c.h) * off;
  for (const b of boxes) { if (px < b.x0 - 2 || px > b.x1 + 2 || pz < b.z0 - 2 || pz > b.z1 + 2) continue; if (c.y > b.h) continue; const r = circleBox(px, pz, 1.05, b); if (!r) continue; c.x += r[0] * r[2]; c.z += r[1] * r[2]; const vn = c.vx * r[0] + c.vz * r[1]; if (vn < 0) { c.vx -= r[0] * vn * 1.35; c.vz -= r[1] * vn * 1.35; if (-vn > 4) { hit(c, -vn); if (c === P.car) bang(Math.min(1, -vn / 25)) } } }
  for (const t of trees) { const dx = px - t.x, dz = pz - t.z, d = hypot(dx, dz); if (d < 1.05 + t.r && d > 1e-3) { const k = (1.05 + t.r - d) / d; c.x += dx * k; c.z += dz * k; const nx = dx / d, nz = dz / d, vn = c.vx * nx + c.vz * nz; if (vn < 0) { c.vx -= nx * vn * 1.3; c.vz -= nz * vn * 1.3; if (-vn > 4) { hit(c, -vn); if (c === P.car) bang(Math.min(1, -vn / 25)) } } } }
 }
}
function hit(c, v) { c.health -= v * 1.1; if (c.ai) c.crashT = 2 + Math.random() * 2 }
function carCars() {
 for (let a = 0; a < cars.length; a++) for (let b = a + 1; b < cars.length; b++) {
  const p = cars[a], q = cars[b]; if (Math.abs(p.x - q.x) > 6 || Math.abs(p.z - q.z) > 6 || Math.abs(p.y - q.y) > 2) continue;
  for (const o1 of [1.2, -1.2]) for (const o2 of [1.2, -1.2]) {
   const ax = p.x + Math.sin(p.h) * o1, az = p.z + Math.cos(p.h) * o1, bx = q.x + Math.sin(q.h) * o2, bz = q.z + Math.cos(q.h) * o2; const dx = bx - ax, dz = bz - az, d = hypot(dx, dz); if (d >= 2.1 || d < 1e-4) continue;
   const nx = dx / d, nz = dz / d, push = (2.1 - d) / 2; p.x -= nx * push; p.z -= nz * push; q.x += nx * push; q.z += nz * push;
   const rel = (p.vx - q.vx) * nx + (p.vz - q.vz) * nz; if (rel <= 0) continue; const j = rel * .8; p.vx -= nx * j; p.vz -= nz * j; q.vx += nx * j; q.vz += nz * j;
   if (rel > 3) { hit(p, rel * .5); hit(q, rel * .5); if (p === P.car || q === P.car) { bang(Math.min(1, rel / 20)); const o = p === P.car ? q : p; if (o.kind === 'cop' && performance.now() - (P.ramT || 0) > 4000) { P.ramT = performance.now(); wanted(1, true) } else if (rel > 8 && o.driver) honk(o) } }
  }
 }
}

/* ================= smoke puffs ================= */
const smokeT = tex(64, 64, (g) => { const gr = g.createRadialGradient(32, 32, 0, 32, 32, 32); gr.addColorStop(0, 'rgba(255,255,255,.9)'); gr.addColorStop(1, 'rgba(255,255,255,0)'); g.fillStyle = gr; g.fillRect(0, 0, 64, 64) });
const puffs = []; for (let i = 0; i < (mobile ? 50 : 110); i++) { const s = new THREE.Sprite(new THREE.SpriteMaterial({ map: smokeT, transparent: true, depthWrite: false, opacity: 0 })); s.visible = false; scene.add(s); puffs.push({ s, life: 0, max: 1, vy: 0, grow: 1 }) }
let puffI = 0;
function puff(x, y, z, col, size, life) { const p = puffs[puffI++ % puffs.length]; p.s.position.set(x + rnd(-.2, .2), y, z + rnd(-.2, .2)); p.s.material.color.setHex(col); p.s.scale.setScalar(size); p.size = size; p.life = p.max = life; p.vy = rnd(.6, 1.4); p.s.visible = true }
function puffStep(dt) { for (const p of puffs) { if (p.life <= 0) continue; p.life -= dt; const k = 1 - p.life / p.max; p.s.position.y += p.vy * dt; p.s.scale.setScalar(p.size * (1 + k * 2.2)); p.s.material.opacity = Math.max(0, .55 * (1 - k)); if (p.life <= 0) p.s.visible = false } }

/* ================= people (jointed Johns that walk, wave, and go properly floppy) ================= */
const GRAV = 30, UP = V(0, 1, 0), _cn = V();
const peds = [];
const PED_N = mobile ? 12 : 24;
const pedLook = () => { const c = pick([0xc8102e, 0x2f6fd6, 0xf5c518, 0x3ddc84, 0xe0569b, 0xff8a2a, 0x8c8c96, 0x7b3fd1, 0x1fa8a0, 0x8a5a34]); return { body: c, dark: new THREE.Color(c).multiplyScalar(.6).getHex(), hat: pick(['none', 'none', 'cap', 'beanie', 'tophat', 'cowboy', 'party']), suit: pick(['none', 'none', 'suit', 'hoodie', 'tracksuit']), name: 'x' } };
function newPed(at) {
 const rig = new Rig(scene, at && at.look || pedLook(), .65);
 const bi = at ? at.bi : Math.floor(Math.random() * N), bj = at ? at.bj : Math.floor(Math.random() * N);
 const p = { rig, bi, bj, t: Math.random() * 4, dir: Math.random() < .5 ? 1 : -1, speed: rnd(1.1, 1.6), x: 0, z: 0, y: CURB, yaw: 0, state: 'walk', runT: 0, phase: Math.random() * 6, idleT: rnd(5, 16), look: 0, wave: false, bubble: null, bubbleT: 0 };
 if (at) { p.x = at.x; p.z = at.z; p.y = at.y ?? groundH(at.x, at.z); p.yaw = at.yaw || 0 } else placeOnLoop(p);
 rig.pose({ pos: V(p.x, p.y, p.z), yaw: p.yaw, phase: 0, speed: 0 }); rig.draw();
 peds.push(p); return p;
}
function removePed(p) { p.rig.remove(); if (p.bubble) scene.remove(p.bubble); const i = peds.indexOf(p); if (i >= 0) peds.splice(i, 1) }
function loopPoint(p, t) { const x0 = blockX(p.bi) + 1.4, z0 = blockX(p.bj) + 1.4, L = B - 2.8; const s = ((t % 4) + 4) % 4, f = s % 1; const side = Math.floor(s); return side === 0 ? [x0 + f * L, z0] : side === 1 ? [x0 + L, z0 + f * L] : side === 2 ? [x0 + L - f * L, z0 + L] : [x0, z0 + L - f * L] }
function placeOnLoop(p) { const [x, z] = loopPoint(p, p.t); p.x = x; p.z = z; p.y = CURB }
// what a floppy body bumps into
function worldCollide(p, o, r) {
 let n = null; const g = groundH(p.x, p.z);
 if (p.y - r < g) { p.y = g + r; n = UP }
 for (const b of boxes) { if (p.x < b.x0 - 1 || p.x > b.x1 + 1 || p.z < b.z0 - 1 || p.z > b.z1 + 1 || p.y - r > b.h) continue; const c = circleBox(p.x, p.z, r, b); if (c) { p.x += c[0] * c[2]; p.z += c[1] * c[2]; n = _cn.set(c[0], 0, c[1]) } }
 for (const t of trees) { const dx = p.x - t.x, dz = p.z - t.z, d = hypot(dx, dz); if (d < r + t.r && d > 1e-3 && p.y < 3) { p.x = t.x + dx / d * (r + t.r); p.z = t.z + dz / d * (r + t.r); n = _cn.set(dx / d, 0, dz / d) } }
 for (const c of cars) { if (Math.abs(c.x - p.x) > 4 || Math.abs(c.z - p.z) > 4 || p.y > c.y + 1.75) continue;
  for (const off of [1.2, 0, -1.2]) { const cx = c.x + Math.sin(c.h) * off, cz = c.z + Math.cos(c.h) * off, dx = p.x - cx, dz = p.z - cz, d = hypot(dx, dz); if (d >= 1.05 + r || d < 1e-3) continue;
   if (p.y > c.y + 1.2) { p.y = c.y + 1.75 + r; o.x = p.x - c.vx * STEP; o.z = p.z - c.vz * STEP; return UP } // landed on the roof
   p.x = cx + dx / d * (1.05 + r); p.z = cz + dz / d * (1.05 + r); const sp = hypot(c.vx, c.vz); o.x = p.x - (c.vx + dx / d * sp * .3) * STEP * 1.1; o.z = p.z - (c.vz + dz / d * sp * .3) * STEP * 1.1; if (sp > 3) o.y = p.y - sp * .25 * STEP; return true } }
 return n;
}
function standUp(p, dur = .7) { const g = p.rig.getUp(dur); p.x = g.pos.x; p.z = g.pos.z; p.y = groundH(p.x, p.z); p.yaw = g.yaw; p.state = 'run'; p.runT = 3 + Math.random() * 2; p.rig.face && p.rig.face('normal'); if (dur > .4) setTimeout(() => bubble(p, pick(['Hey!', 'My back!', 'Watch it!', 'Ow.', 'Rude!', 'Unbelievable.'])), 400) }
function pedStep(p, dt, camPos) {
 const r = p.rig, far = hypot(p.x - camPos.x, p.z - camPos.z) > (mobile ? 85 : 120);
 if (p.state === 'rag') {
  p.x = r.P[2].x; p.z = r.P[2].z; p.y = r.P[2].y;
  if (r.caught()) standUp(p, .25); else if ((r.ragT > 2.4 && r.still > .8) || r.ragT > 9) standUp(p);
 } else {
  let sp = 0;
  if (p.state === 'idle') { p.idleT -= dt; p.look = Math.sin(performance.now() / 900 + p.phase) * .9; if (p.wave && hypot(P.x - p.x, P.z - p.z) < 14) { p.yaw += wrapA(Math.atan2(P.x - p.x, P.z - p.z) - p.yaw) * Math.min(1, dt * 4); p.look = 0 } if (p.idleT <= 0) { p.state = 'walk'; p.wave = false; p.idleT = rnd(8, 20) } p.phase += dt * 2 }
  else {
   sp = p.state === 'run' ? 4.6 : p.speed; p.t += p.dir * sp * dt / (B - 2.8); const [tx, tz] = loopPoint(p, p.t);
   const dx = tx - p.x, dz = tz - p.z, d = hypot(dx, dz);
   if (d > .6) { p.x += dx / d * Math.min(d, sp * 1.2 * dt); p.z += dz / d * Math.min(d, sp * 1.2 * dt) } else { p.x = tx; p.z = tz }
   if (d > .01) p.yaw += wrapA(Math.atan2(dx, dz) - p.yaw) * Math.min(1, dt * 10);
   p.phase += dt * sp * 4.2; p.look *= .95;
   if (p.state === 'run') { p.runT -= dt; if (p.runT <= 0) p.state = 'walk' }
   else { p.idleT -= dt; if (p.idleT <= 0) { p.state = 'idle'; p.idleT = rnd(1.5, 4); p.wave = !P.car && hypot(P.x - p.x, P.z - p.z) < 14 && Math.random() < .5; if (p.wave) bubble(p, pick(['Hiya!', 'Nice hat.', 'Alright?', 'Hello!'])) } }
   // jump out of the way of fast cars
   if (p.state !== 'run') for (const c of cars) { const v = hypot(c.vx, c.vz); if (v < 12) continue; const ex = p.x - c.x, ez = p.z - c.z, ed = hypot(ex, ez); if (ed < 10 && (ex * c.vx + ez * c.vz) / (ed * v) > .8) { p.state = 'run'; p.runT = 2; p.dir *= -1; bubble(p, pick(['Whoa!', 'Slow down!', 'Eek!'])); break } }
  }
  p.y = groundH(p.x, p.z);
  if (!far) { r.pose({ pos: V(p.x, p.y, p.z), yaw: p.yaw, phase: p.phase, speed: sp, run: p.state === 'run' ? 1 : 0, look: p.look, wave: p.wave }); r.tickBlend(dt) }
 }
 r.visible = !far; if (!far) r.draw();
 if (p.bubble) { p.bubbleT -= dt; p.bubble.position.set(p.x, (p.state === 'rag' ? r.P[0].y : p.y + 1.6) + 1.1, p.z); if (p.bubbleT <= 0) { scene.remove(p.bubble); p.bubble = null } }
}
function knock(p, vx, vz, up = 6, mild = false) { if (p.state !== 'rag') { p.state = 'rag'; p.rig.ragdoll(V(vx, up, vz), mild ? 1.5 : 4, mild, STEP); p.rig.face && p.rig.face('scream') } else p.rig.ragdoll(V(vx, up, vz), 0, mild, STEP); thump(p) }
function bubble(p, text) { if (p.bubble) scene.remove(p.bubble); const c = document.createElement('canvas'); c.width = 256; c.height = 64; const g = c.getContext('2d'); g.fillStyle = '#fff'; g.beginPath(); g.roundRect(8, 6, 240, 44, 18); g.fill(); g.fillStyle = '#c8102e'; g.font = '900 30px Inter,sans-serif'; g.textAlign = 'center'; g.textBaseline = 'middle'; g.fillText(text, 128, 29); const t = new THREE.CanvasTexture(c); t.colorSpace = THREE.SRGBColorSpace; const s = new THREE.Sprite(new THREE.SpriteMaterial({ map: t, depthTest: false })); s.scale.set(3.4, .85, 1); s.renderOrder = 9; scene.add(s); p.bubble = s; p.bubbleT = 2.2; s.position.set(p.x, p.y + 2.7, p.z) }

/* ================= the player ================= */
const av = () => window.BJAvatar ? BJAvatar.get() : { color: '#c8102e', hat: 'none', suit: 'none' };
const myLook = () => { const a = av(), col = parseInt(a.color.slice(1), 16); return { body: col, dark: new THREE.Color(col).multiplyScalar(.6).getHex(), hat: a.hat, suit: a.suit, name: 'You' } };
const me = new Rig(scene, myLook(), .65);
const P = { x: 0, z: 0, y: 0, vy: 0, yaw: 0, car: null, phase: 0, cash: LS.get('bj_jta_cash', 0), stars: 0, heat: 0, evadeT: 0, bustT: 0, ground: true, rag: false, anim: null, landT: 0, speed: 0, run: 0 };
const save = LS.get('bj_jta_save', { heads: [], races: 0, best: null });
function spawnPlayer(at) { P.x = at.x; P.z = at.z; P.y = groundH(at.x, at.z); P.car = null; P.rag = false; P.anim = null; me.rag = false; me.blend = null; me.visible = true; camYaw = 0; P.yaw = Math.PI }
let camYaw = Math.PI, camPitch = .28;
function footStep(dt, inp) {
 if (P.rag || P.anim) return;
 const sp = inp.run ? 8 : 4; const sx = Math.sin(camYaw), cz = Math.cos(camYaw); let mx = -inp.f * sx + inp.r * cz, mz = -inp.f * cz - inp.r * sx; const l = hypot(mx, mz); if (l > 1) { mx /= l; mz /= l }
 P.x += mx * sp * dt; P.z += mz * sp * dt; P.speed = l * sp; P.run = inp.run && l > .1 ? 1 : 0; if (l > .1) { const want = Math.atan2(mx, mz); P.yaw += wrapA(want - P.yaw) * Math.min(1, dt * 12) }
 const g = groundH(P.x, P.z); if (inp.jump && P.ground) { P.vy = 9; P.ground = false; tone(300, 600, .1, 'triangle', .04) } const was = P.vy; P.vy -= 28 * dt; P.y += P.vy * dt; if (P.y <= g) { if (!P.ground && was < -5) P.landT = .18; P.y = g; P.vy = 0; P.ground = true } else if (P.y > g + .05) P.ground = false;
 for (const b of boxes) { if (P.y > b.h) continue; const r = circleBox(P.x, P.z, .45, b); if (r) { P.x += r[0] * r[2]; P.z += r[1] * r[2] } }
 for (const t of trees) { const dx = P.x - t.x, dz = P.z - t.z, d = hypot(dx, dz); if (d < .45 + t.r && d > 1e-3) { const k = (.45 + t.r - d) / d; P.x += dx * k; P.z += dz * k } }
 for (const c of cars) { for (const off of [1.2, -1.2]) { const px = c.x + Math.sin(c.h) * off, pz = c.z + Math.cos(c.h) * off, dx = P.x - px, dz = P.z - pz, d = hypot(dx, dz); if (d < 1.5 && d > 1e-3 && P.y < c.y + 1.4) { const spd = hypot(c.vx, c.vz); if (spd > 6) { flop(c); return } const k = (1.5 - d) / d; P.x += dx * k; P.z += dz * k } } }
 P.x = Math.max(EDGE0, Math.min(EDGE1, P.x)); P.z = Math.max(EDGE0, Math.min(EDGE1, P.z));
 P.phase += dt * P.speed * 2.6;
}
function poseMe(dt) {
 if (P.car && !P.anim) { me.visible = false; return } me.visible = true;
 if (P.rag) { me.draw(); return }
 P.landT = Math.max(0, P.landT - dt);
 me.pose({ pos: V(P.x, P.y, P.z), yaw: P.yaw, phase: P.phase, speed: P.speed, run: P.run, air: !P.ground && !P.anim, push: P.pushA > 0, crouch: P.landT > 0 ? P.landT * 2.5 : 0 }); me.tickBlend(dt); me.draw();
}
// the push from John Ragdoll Engine: shove whoever is in front of you
function push() {
 if (P.car || P.rag || P.anim || mode !== 'play' || (P.pushT || 0) > 0) return; P.pushT = .6; P.pushA = .3; tone(220, 110, .12, 'square', .05);
 const fx = Math.sin(P.yaw), fz = Math.cos(P.yaw); let best = null, bd = 2.4;
 for (const p of peds) { if (p.state === 'rag') continue; const dx = p.x - P.x, dz = p.z - P.z, d = hypot(dx, dz); if (d > bd || d < .01) continue; if ((dx * fx + dz * fz) / d < .35) continue; best = p; bd = d }
 if (!best) return; knock(best, fx * 9 + rnd(-1, 1), fz * 9 + rnd(-1, 1), 4, true); setTimeout(() => bubble(best, pick(['Oi!', 'Rude!', 'Why?!', 'Hey!', 'My hat!'])), 250); noiseB(.15, .35, 1200);
 if (cars.some(o => o.kind === 'cop' && hypot(o.x - P.x, o.z - P.z) < 35)) wanted(1);
}
// hit by a car on foot: you go floppy too
function flop(c) { if (P.rag) return; P.rag = true; me.ragdoll(V(c.vx * 1.1, 6, c.vz * 1.1), 3, false, STEP); bang(.4); say("Watch where you're walking!") }
function playerRag(dt) { if (!P.rag) return; P.x = me.P[2].x; P.z = me.P[2].z; P.y = me.P[2].y; if (me.caught() || (me.ragT > 1.8 && me.still > .6) || me.ragT > 6) { const g = me.getUp(.6); P.rag = false; P.x = g.pos.x; P.z = g.pos.z; P.y = groundH(P.x, P.z); P.yaw = g.yaw; P.vy = 0; P.ground = true } }
function nearestCar(maxD) { let best = null, bd = maxD; for (const c of cars) { const d = hypot(c.x - P.x, c.z - P.z); if (d < bd && Math.abs(c.y - P.y) < 2) { bd = d; best = c } } return best }
const carSide = c => V(Math.cos(c.h), 0, -Math.sin(c.h)); // the car's local +x; the driver sits on the -x side
function enterCar() {
 if (P.anim || P.rag) return; if (P.car) return exitCar(); const c = nearestCar(4.2); if (!c) return;
 if (c.health <= 0) return say('That car is wrecked.');
 if (Math.abs(c.speed) > 6) return say("It's going too fast.");
 const jack = !!c.driver; if (jack) { c.crashT = 3; if (c.ai) c.ai.hold = true }
 P.anim = { kind: 'in', c, t: 0, jack, from: V(P.x, P.y, P.z), done: false };
}
function exitCar() { const c = P.car; if (!c || P.anim) return; if (Math.abs(c.speed) > 8) return say('Slow down first!'); P.anim = { kind: 'out', c, t: 0 }; radioOff(); $('#speedo').classList.add('hidden') }
function animStep(dt) {
 const a = P.anim; if (!a) return; const c = a.c; a.t += dt; const side = carSide(c), doorPos = V(c.x - side.x * 1.75 + Math.sin(c.h) * .3, groundH(c.x, c.z), c.z - side.z * 1.75 + Math.cos(c.h) * .3), seat = V(c.x - side.x * .45, c.y + .2, c.z - side.z * .45);
 const faceCar = Math.atan2(side.x, side.z);
 if (a.kind === 'in') {
  if (a.t < .35) { const k = a.t / .35; P.x = a.from.x + (doorPos.x - a.from.x) * k; P.z = a.from.z + (doorPos.z - a.from.z) * k; P.y = doorPos.y; P.yaw += wrapA(faceCar - P.yaw) * Math.min(1, dt * 14); P.speed = 4; P.phase += dt * 10 }
  else { P.speed = 0; P.yaw = faceCar; c.doorA = Math.min(1.15, (a.t - .35) / .2 * 1.15); if (!a.opened) { a.opened = true; door() } }
  if (a.jack && a.t > .5 && !a.pulled) { a.pulled = true; const col = c.headFace.color.getHex(); c.setDriver(null); const look = pedLook(); look.body = col; look.dark = new THREE.Color(col).multiplyScalar(.6).getHex(); const p = newPed({ x: seat.x, z: seat.z, y: c.y + .25, yaw: c.h + Math.PI / 2, bi: clampBI(c.x), bj: clampBI(c.z), look }); knock(p, -side.x * 7 + c.vx, -side.z * 7 + c.vz, 4.5, false); P.pushA = .25; setTimeout(() => bubble(p, pick(['My car!', 'Hey!!', 'Thief!', 'I just washed that!'])), 350); const wasCop = c.kind === 'cop'; const cop = cars.some(o => o.kind === 'cop' && o !== c && hypot(o.x - P.x, o.z - P.z) < 55); if (wasCop) wanted(2); else if (cop || Math.random() < .25) wanted(1); c.ai = null; c.crashT = 0; noiseB(.2, .3, 900) }
  if (a.t > .62 && a.t < .85) { const k = (a.t - .62) / .23; P.x = doorPos.x + (seat.x - doorPos.x) * k; P.z = doorPos.z + (seat.z - doorPos.z) * k; P.y = doorPos.y + (seat.y - doorPos.y) * k * .6 }
  if (a.t >= .85 && !a.done) { a.done = true; P.car = c; c.setDriver('player', parseInt(av().color.slice(1), 16)); c.ai = null; radioOn(); $('#speedo').classList.remove('hidden'); touchUI() }
  if (a.t > .85) c.doorA = Math.max(0, 1.15 - (a.t - .85) / .2 * 1.15);
  if (a.t > 1.1) { c.doorA = 0; door(); P.anim = null }
 } else {
  if (a.t < .2) c.doorA = a.t / .2 * 1.15; else if (!a.out) { a.out = true; door(); P.car = null; c.setDriver(null); P.x = seat.x; P.z = seat.z; P.y = seat.y; P.yaw = faceCar + Math.PI; touchUI() }
  if (a.t >= .2 && a.t < .5) { const k = (a.t - .2) / .3; P.x = seat.x + (doorPos.x - seat.x) * k; P.z = seat.z + (doorPos.z - seat.z) * k; P.y = seat.y + (doorPos.y - seat.y) * k; P.speed = 4; P.phase += dt * 10 }
  if (a.t >= .5) { P.speed = 0; c.doorA = Math.max(0, 1.15 - (a.t - .5) / .2 * 1.15) }
  if (a.t > .75) { c.doorA = 0; door(); P.anim = null; P.ground = true; P.vy = 0; camYaw = c.h + Math.PI }
 }
}
const clampBI = v => Math.max(0, Math.min(N - 1, Math.floor((v - W / 2) / S)));

/* ================= traffic and police ================= */
const TRAFFIC_N = mobile ? 9 : 16;
const nodeX = i => i * S;
function laneSpawn(minD, maxD) {
 for (let k = 0; k < 40; k++) { const vertical = Math.random() < .5, line = Math.floor(Math.random() * (N + 1)), along = rnd(10, CITY - 10), dir = Math.random() < .5 ? 1 : -1;
  const x = vertical ? nodeX(line) + dir * LANE : along, z = vertical ? along : nodeX(line) - dir * LANE; const d = hypot(x - P.x, z - P.z); if (d < minD || d > maxD) continue;
  if (cars.some(c => hypot(c.x - x, c.z - z) < 10)) continue; const h = vertical ? (dir > 0 ? 0 : Math.PI) : (dir > 0 ? Math.PI / 2 : -Math.PI / 2); return { x, z, h, vertical, line, dir } }
 return null;
}
function spawnTraffic() { const s = laneSpawn(70, 150); if (!s) return; const c = new Car(Math.random() < .12 ? 'taxi' : Math.random() < .1 ? 'sport' : 'car'); c.x = s.x; c.z = s.z; c.h = s.h; c.setDriver('ai', pedLook().body); c.ai = { tx: 0, tz: 0, dir: dirFromH(s.h) }; nextTarget(c, true); const sp = 9; c.vx = Math.sin(c.h) * sp; c.vz = Math.cos(c.h) * sp }
const DIRS = [[1, 0], [0, 1], [-1, 0], [0, -1]];
const dirFromH = h => { const x = Math.round(Math.sin(h)), z = Math.round(Math.cos(h)); return DIRS.findIndex(d => d[0] === x && d[1] === z) };
function nodeAhead(c) { const d = DIRS[c.ai.dir]; let i = Math.round(c.x / S), j = Math.round(c.z / S); if (d[0]) { i = d[0] > 0 ? Math.floor(c.x / S + .2) + 1 : Math.ceil(c.x / S - .2) - 1 } else { j = d[1] > 0 ? Math.floor(c.z / S + .2) + 1 : Math.ceil(c.z / S - .2) - 1 } return [i, j] }
function nextTarget(c, first) {
 let [i, j] = first ? nodeAhead(c) : [c.ai.ni + DIRS[c.ai.dir][0], c.ai.nj + DIRS[c.ai.dir][1]];
 if (!first) { const opts = [0, 1, 2, 3].filter(k => k !== (c.ai.dir + 2) % 4 && c.ai.ni + DIRS[k][0] >= 0 && c.ai.ni + DIRS[k][0] <= N && c.ai.nj + DIRS[k][1] >= 0 && c.ai.nj + DIRS[k][1] <= N); const k = Math.random() < .55 && opts.includes(c.ai.dir) ? c.ai.dir : pick(opts); c.ai.dir = k; i = c.ai.ni + DIRS[k][0]; j = c.ai.nj + DIRS[k][1] }
 i = Math.max(0, Math.min(N, i)); j = Math.max(0, Math.min(N, j)); c.ai.ni = i; c.ai.nj = j;
}
function trafficAI(c, dt) {
 const ai = c.ai; if (c.crashT > 0) { c.crashT -= dt; return { throttle: 0, steer: 0, hand: true } }
 const d = DIRS[ai.dir], rx = -d[1], rz = d[0]; // right of travel (x,z) -> (-z, x) in this world
 const tx = nodeX(ai.ni) - rx * LANE, tz = nodeX(ai.nj) - rz * LANE;
 // keep in lane: aim at a point ahead on the lane line
 const lx = d[0] ? c.x + d[0] * 8 : nodeX(ai.ni) - rx * LANE, lz = d[1] ? c.z + d[1] * 8 : nodeX(ai.nj) - rz * LANE;
 const dist = d[0] ? (tx - c.x) * d[0] : (tz - c.z) * d[1];
 const ax = dist < 9 ? tx : lx, az = dist < 9 ? tz : lz;
 if (dist < 4) nextTarget(c, false);
 const want = Math.atan2(ax - c.x, az - c.z); const steer = Math.max(-1, Math.min(1, wrapA(want - c.h) * 2.2));
 let target = 11; if (dist < 12) target = 6.5;
 for (const o of cars) { if (o === c) continue; const dx = o.x - c.x, dz = o.z - c.z, dd = hypot(dx, dz); if (dd > 13) continue; const fwd = (dx * Math.sin(c.h) + dz * Math.cos(c.h)) / dd; if (fwd > .85) target = Math.min(target, Math.max(0, dd - 6)) }
 if (!P.car && hypot(P.x - c.x, P.z - c.z) < 9) { const dx = P.x - c.x, dz = P.z - c.z; if ((dx * Math.sin(c.h) + dz * Math.cos(c.h)) / hypot(dx, dz) > .8) { target = 0; if (Math.random() < .01) honk(c) } }
 const sp = c.speed; const throttle = sp < target - 1 ? .7 : sp > target + 1 ? -.6 : 0;
 if (Math.abs(sp) < .4 && target > 3) { c.stuckT += dt; if (c.stuckT > 6) c.dead = true } else c.stuckT = 0;
 return { throttle, steer };
}
function copAI(c, dt) {
 const ai = c.ai; if (c.crashT > 0) { c.crashT -= dt; if (c.crashT < 1) return { throttle: -1, steer: 1 } }
 const tx0 = P.car ? P.car.x + P.car.vx * .4 : P.x, tz0 = P.car ? P.car.z + P.car.vz * .4 : P.z; const dist = hypot(tx0 - c.x, tz0 - c.z);
 let tx = tx0, tz = tz0;
 if (dist > 26) { // follow the roads toward you
  const i = Math.round(c.x / S), j = Math.round(c.z / S), pi = Math.round(tx0 / S), pj = Math.round(tz0 / S);
  const onX = Math.abs(c.z - j * S) < 7, onZ = Math.abs(c.x - i * S) < 7;
  if (onX && (pi !== i || !onZ)) { tx = (pi > i ? i + 1 : pi < i ? i - 1 : i) * S; tz = j * S } else if (onZ) { tz = (pj > j ? j + 1 : pj < j ? j - 1 : j) * S; tx = i * S }
  if (hypot(tx - c.x, tz - c.z) < 7) { tx = tx0; tz = tz0 }
 }
 const want = Math.atan2(tx - c.x, tz - c.z); let steer = Math.max(-1, Math.min(1, wrapA(want - c.h) * 2.5)); let throttle = Math.abs(wrapA(want - c.h)) > 1.6 && dist > 12 ? .4 : 1;
 if (Math.abs(c.speed) < 1 && throttle > 0) { c.stuckT += dt; if (c.stuckT > 1.2) { c.revT = 1.2; c.stuckT = 0 } } else c.stuckT = 0;
 if (c.revT > 0) { c.revT -= dt; return { throttle: -1, steer: -steer } }
 return { throttle, steer, hand: dist < 10 && Math.abs(wrapA(want - c.h)) > .9 };
}
function spawnCop() { const s = laneSpawn(80, 130) || laneSpawn(60, 200); if (!s) return; const c = new Car('cop'); c.x = s.x; c.z = s.z; c.h = Math.atan2(P.x - s.x, P.z - s.z); c.setDriver('cop', 0x173063); c.ai = { cop: true } }
function wanted(n, add) { const was = P.stars; P.stars = Math.min(5, add ? P.stars + n : Math.max(P.stars, n)); if (P.stars > was) { P.evadeT = 0; tone(880, 660, .2, 'square', .05); tone(880, 660, .2, 'square', .05, .25); flashStars() } }
function updatePolice(dt) {
 const cops = cars.filter(c => c.kind === 'cop' && c.ai);
 const want = P.stars ? Math.min(6, P.stars + (P.stars > 2 ? 1 : 0)) : 0;
 if (cops.length < want && Math.random() < dt * 1.2) spawnCop();
 // police that aren't needed drive off
 for (const c of cops) { const d = hypot(c.x - P.x, c.z - P.z); if (!P.stars && d > 60) c.dead = true; if (d > 220) c.dead = true }
 if (!P.stars) { P.bustT = 0; return }
 // lose them: stay out of sight long enough
 const seen = cops.some(c => hypot(c.x - P.x, c.z - P.z) < 55);
 if (seen) P.evadeT = 0; else { P.evadeT += dt; if (P.evadeT > 6 + P.stars * 3.5) { P.stars = 0; P.evadeT = 0; say('You lost them.'); tone(523, 523, .2, 'triangle', .07); tone(784, 784, .3, 'triangle', .07, .15) } }
 // busted?
 const near = cops.some(c => hypot(c.x - (P.car ? P.car.x : P.x), c.z - (P.car ? P.car.z : P.z)) < (P.car ? 6 : 4.5));
 const slow = P.car ? Math.abs(P.car.speed) < 4 || P.car.health <= 0 : true;
 if (near && slow) P.bustT += dt; else P.bustT = Math.max(0, P.bustT - dt * 2);
 if (P.bustT > (P.car ? 2.2 : 1)) busted();
}
function busted() { mode = 'busted'; P.bustT = 0; const lose = Math.min(P.cash, 100 + P.stars * 50); P.cash -= lose; P.stars = 0; failMission(); radioOff(); bigText('BUSTED', `You paid a $${lose} fine.`, '#2f6fd6'); setTimeout(() => { for (const c of cars.filter(c => c.kind === 'cop')) c.remove(); if (P.car) { P.car.setDriver(null); P.car = null } spawnPlayer(markers.police); $('#speedo').classList.add('hidden'); mode = 'play'; touchUI(); saveAll() }, 3000) }

/* ================= missions, stunts, collectibles ================= */
let mission = null;
const ring = (col) => { const g = new THREE.Group(); const c = new THREE.Mesh(new THREE.CylinderGeometry(2.2, 2.2, 3, 24, 1, true), new THREE.MeshBasicMaterial({ color: col, transparent: true, opacity: .35, side: THREE.DoubleSide, depthWrite: false })); c.position.y = 1.5; g.add(c); const b = new THREE.Mesh(new THREE.CylinderGeometry(2.2, 2.2, .1, 24), new THREE.MeshBasicMaterial({ color: col, transparent: true, opacity: .6 })); g.add(b); scene.add(g); return g };
const startMarks = { pizza: ring(0xffc21a), race: ring(0x35c9f0), respray: ring(0x3ddc84) };
for (const [k, g] of Object.entries(startMarks)) g.position.copy(markers[k]).setY(markers[k].y + (k === 'race' ? CURB : 0));
const jobTarget = ring(0xff3b8a); jobTarget.visible = false;
const cpRing = new THREE.Mesh(new THREE.TorusGeometry(5, .4, 8, 30), new THREE.MeshBasicMaterial({ color: 0x35c9f0 })); cpRing.visible = false; scene.add(cpRing);
const cpNext = new THREE.Mesh(new THREE.TorusGeometry(5, .3, 8, 30), new THREE.MeshBasicMaterial({ color: 0x35c9f0, transparent: true, opacity: .35 })); cpNext.visible = false; scene.add(cpNext);
function startPizza() { if (!P.car) { say('Get a car first, the pizzas are hot.'); return } mission = { type: 'pizza', left: 4, done: 0, t: 0 }; nextDelivery(); bigText('PIZZA JOB', 'Deliver 4 pizzas. Fast.', '#ffc21a') }
function nextDelivery() { const i = Math.floor(Math.random() * N), j = Math.floor(Math.random() * N), side = Math.floor(Math.random() * 4); const x0 = blockX(i), z0 = blockX(j), f = rnd(.2, .8) * B; const pt = side === 0 ? [x0 + f, z0 - 1] : side === 1 ? [x0 + B + 1, z0 + f] : side === 2 ? [x0 + f, z0 + B + 1] : [x0 - 1, z0 + f]; const d = hypot(pt[0] - P.x, pt[1] - P.z); if (d < 60 || isPark(i, j)) return nextDelivery(); mission.target = V(pt[0], 0, pt[1]); mission.t = 18 + d / 9; jobTarget.position.copy(mission.target); jobTarget.visible = true }
function startRace() {
 if (!P.car) { say('You need a car to race.'); return } // build a route of crossroads, turning as it goes
 let i = 4, j = 4, dir = 3; const route = []; for (let k = 0; k < 9; k++) { const opts = [0, 1, 2, 3].filter(q => q !== (dir + 2) % 4); let tries = 0; while (tries++ < 20) { const q = pick(opts), len = 1 + Math.floor(Math.random() * 3), ni = i + DIRS[q][0] * len, nj = j + DIRS[q][1] * len; if (ni < 0 || nj < 0 || ni > N || nj > N) continue; i = ni; j = nj; dir = q; route.push(V(i * S, 0, j * S)); break } }
 const start = V(4 * S, 0, 4 * S + 10); P.car.x = start.x + LANE; P.car.z = start.z; P.car.h = Math.PI; P.car.vx = P.car.vz = 0; P.car.y = 0;
 const rivals = []; for (let k = 0; k < 3; k++) { const c = new Car('sport', pick(CAR_COLS)); c.x = start.x + [-LANE, LANE, -LANE][k]; c.z = start.z + [0, 6, 6][k]; c.h = Math.PI; c.setDriver('racer', pedLook().body); c.ai = { racer: true, cp: 0, skill: rnd(.82, .95) }; rivals.push(c) }
 mission = { type: 'race', route, cp: 0, rivals, t: 0, count: 3.5, place: 1 }; bigText('STREET RACE', 'First across the line wins $300.', '#35c9f0'); showCP();
}
function showCP() { const m = mission; if (!m || m.type !== 'race') return; const a = m.route[m.cp], b = m.route[m.cp + 1]; cpRing.visible = !!a; cpNext.visible = !!b; if (a) { cpRing.position.set(a.x, 4, a.z); const prev = m.route[m.cp - 1] || V(4 * S, 0, 4 * S + 10); cpRing.rotation.y = Math.atan2(a.x - prev.x, a.z - prev.z); cpRing.material.color.set(m.cp === m.route.length - 1 ? 0xffe14a : 0x35c9f0) } if (b) { cpNext.position.set(b.x, 4, b.z); cpNext.rotation.y = Math.atan2(b.x - a.x, b.z - a.z) } }
function racerAI(c, dt) { const m = mission; const t = m.route[c.ai.cp]; if (!t) return { throttle: -1, steer: 0, hand: true }; if (m.count > 0) return { throttle: 0, steer: 0 }; const d = hypot(t.x - c.x, t.z - c.z); if (d < 7) { c.ai.cp++; if (c.ai.cp >= m.route.length) c.ai.done = m.t } const n = m.route[c.ai.cp + 1]; const want = Math.atan2(t.x - c.x, t.z - c.z); const steer = Math.max(-1, Math.min(1, wrapA(want - c.h) * 2.4)); let turn = 0; if (n) turn = Math.abs(wrapA(Math.atan2(n.x - t.x, n.z - t.z) - Math.atan2(t.x - c.x, t.z - c.z))); const cap = d < 22 && turn > .6 ? 13 : 38 * c.ai.skill; const sp = c.speed; return { throttle: sp < cap ? 1 : -.8, steer, hand: d < 14 && turn > 1 } }
function missionStep(dt) {
 const m = mission; if (!m) return;
 if (m.type === 'pizza') { m.t -= dt; const pos = P.car || P; $('#mText').textContent = `Deliver the pizza · ${m.done}/${m.done + m.left}`; $('#mTime').textContent = Math.max(0, m.t).toFixed(0) + 's'; if (m.t <= 0) return failMission('The pizza went cold.'); if (hypot(pos.x - m.target.x, pos.z - m.target.z) < 4 && Math.abs(P.car ? P.car.speed : 0) < 8) { const pay = 40 + Math.floor(m.t * 2); cash(pay); m.done++; m.left--; tone(660, 660, .1, 'square', .06); tone(990, 990, .15, 'square', .06, .1); if (m.left <= 0) { jobTarget.visible = false; mission = null; bigText('JOB DONE', 'Big John is proud. Probably.', '#3ddc84'); missionUI() } else { say(`+$${pay}. Next one!`); nextDelivery() } } }
 if (m.type === 'race') {
  if (m.count > 0) { const before = Math.ceil(m.count); m.count -= dt; const now = Math.ceil(m.count); if (now !== before) { now > 0 ? (tone(440, 440, .15, 'square', .07), bigText(String(now), '', '#35c9f0', 700)) : (tone(880, 880, .3, 'square', .08), bigText('GO!', '', '#3ddc84', 800)) } if (P.car) { P.car.vx = P.car.vz = 0 } $('#mText').textContent = 'Get ready…'; $('#mTime').textContent = ''; return }
  m.t += dt; const c = P.car; if (!c) return failMission('You left your car.');
  const t = m.route[m.cp]; if (t && hypot(t.x - c.x, t.z - c.z) < 7) { m.cp++; tone(990, 1320, .12, 'triangle', .07); if (m.cp >= m.route.length) return finishRace(); showCP() }
  const prog = q => q.cp * 1000 - hypot(m.route[Math.min(q.cp, m.route.length - 1)].x - q.x, m.route[Math.min(q.cp, m.route.length - 1)].z - q.z);
  const mine = prog({ cp: m.cp, x: c.x, z: c.z }); m.place = 1 + m.rivals.filter(r => (r.ai.done != null) || prog({ cp: r.ai.cp, x: r.x, z: r.z }) > mine).length;
  $('#mText').textContent = `Checkpoint ${m.cp + 1}/${m.route.length} · ${['', '1st', '2nd', '3rd', '4th'][m.place]}`; $('#mTime').textContent = m.t.toFixed(1) + 's';
 }
}
function finishRace() { const m = mission; const place = 1 + m.rivals.filter(r => r.ai.done != null).length; const pay = [0, 300, 150, 75, 0][place]; cash(pay); if (place === 1) { save.races++; if (!save.best || m.t < save.best) save.best = m.t; saveAll() } bigText(place === 1 ? 'YOU WON!' : ['', '', '2nd place', '3rd place', 'Last place'][place], `${m.t.toFixed(1)}s${pay ? ` · +$${pay}` : ''}`, place === 1 ? '#3ddc84' : '#35c9f0'); endMission() }
function failMission(why) { if (!mission) return; if (why) bigText('MISSION FAILED', why, '#ff3b3b'); endMission() }
function endMission() { if (mission && mission.rivals) for (const r of mission.rivals) { r.ai = null; r.setDriver('ai', r.headFace.color.getHex()); r.ai = { tx: 0, tz: 0, dir: Math.max(0, dirFromH(r.h)) }; nextTarget(r, true) } mission = null; jobTarget.visible = false; cpRing.visible = cpNext.visible = false; missionUI() }
function missionUI() { $('#mission').classList.toggle('hidden', !mission) }
function cash(n) { P.cash += n; $('#cashUp').textContent = (n >= 0 ? '+$' : '-$') + Math.abs(n); $('#cashUp').classList.remove('on'); void $('#cashUp').offsetWidth; $('#cashUp').classList.add('on'); saveAll() }
function stunt(air) { const pay = Math.round(air * 40); cash(pay); bigText('STUNT BONUS', `${air.toFixed(1)}s in the air · +$${pay}`, '#ffe14a', 1600) }
function respray() { if (!P.car) return; if (P.cash < 100) return say('A respray costs $100.'); if (Math.abs(P.car.speed) > 4) return; cash(-100); P.stars = 0; P.evadeT = 0; P.car.health = 100; P.car.mat.color.set(pick(CAR_COLS)); bigText('NEW PAINT', 'The police won\'t recognise you now.', '#3ddc84'); for (const c of cars.filter(c => c.kind === 'cop')) c.dead = true; P.car.vx = P.car.vz = 0; P.car.x = markers.respray.x; P.car.z = markers.respray.z - 10; P.car.h = Math.PI }
// golden Big John heads hidden around the city
const HEADS = []; { let k = 0; const spots = []; for (const [i, j] of PARKS) spots.push([center(i) + 9, center(j) - 9]); for (const r of ramps) spots.push([r.cx + (r.along === 'x' ? r.len / 2 + 11 : 0), r.cz + (r.along === 'z' ? r.len / 2 + 11 : 0), 4]); spots.push([-8, -8], [CITY + 8, -8], [-8, CITY + 8], [CITY + 8, CITY + 8], [CITY / 2, -10]);
 const goldM = new THREE.MeshPhongMaterial({ color: 0xffd23f, emissive: 0x664400, shininess: 100 }), gm2 = new THREE.MeshPhongMaterial({ color: 0x3a2a00 });
 for (const [x, z, y = 1.4] of spots) { const g = new THREE.Group(); const h = new THREE.Mesh(new THREE.BoxGeometry(1.1, .95, 1), goldM); g.add(h); for (const s of [-1, 1]) { const e = new THREE.Mesh(new THREE.BoxGeometry(.18, .18, .05), gm2); e.position.set(s * .22, .1, .51); g.add(e) } g.position.set(x, y + CURB, z); g.k = k; const got = save.heads.includes(k); g.visible = !got; scene.add(g); HEADS.push(g); k++ } }

/* ================= sound and radio ================= */
function pan(node, p = 0) { const a = A(); if (a.createStereoPanner) { const s = a.createStereoPanner(); s.pan.value = Math.max(-1, Math.min(1, p)); node.connect(s).connect(a.destination) } else node.connect(a.destination) }
function tone(f1, f2, d, type = 'square', v = .08, delay = 0, p = 0) { const a = A(); if (!a || !soundOn) return; const o = a.createOscillator(), g = a.createGain(), t = a.currentTime + delay; o.type = type; o.frequency.setValueAtTime(f1, t); o.frequency.exponentialRampToValueAtTime(Math.max(20, f2), t + d); g.gain.setValueAtTime(v, t); g.gain.exponentialRampToValueAtTime(.0001, t + d); o.connect(g); pan(g, p); o.start(t); o.stop(t + d + .05) }
function noiseB(d, v, lp = 800, p = 0, delay = 0) { const a = A(); if (!a || !soundOn) return; const n = a.createBuffer(1, a.sampleRate * d, a.sampleRate), x = n.getChannelData(0); for (let i = 0; i < x.length; i++)x[i] = (Math.random() * 2 - 1) * Math.pow(1 - i / x.length, 2); const s = a.createBufferSource(); s.buffer = n; const f = a.createBiquadFilter(); f.type = 'lowpass'; f.frequency.value = lp; const g = a.createGain(); g.gain.value = v; s.connect(f).connect(g); pan(g, p); s.start(a.currentTime + delay) }
let lastBang = 0; function bang(v) { const t = performance.now(); if (t - lastBang < 120) return; lastBang = t; noiseB(.35, .5 * v + .1, 700); tone(90, 40, .3, 'sine', .4 * v) }
function thump(p) { const d = hypot(p.x - P.x, p.z - P.z); if (d > 40) return; noiseB(.12, .25 * (1 - d / 40), 400); tone(160, 80, .1, 'triangle', .06 * (1 - d / 40)) }
function honk(c) { const d = hypot(c.x - P.x, c.z - P.z); if (d > 60) return; const v = .06 * (1 - d / 60); tone(420, 410, .35, 'square', v); tone(530, 520, .35, 'square', v * .7) }
function door() { noiseB(.08, .3, 1200); tone(200, 120, .08, 'square', .05) }
let engine = null, siren = null;
function sfxOn() { const a = A(); if (!a || engine || !soundOn) return; const o = a.createOscillator(), o2 = a.createOscillator(), f = a.createBiquadFilter(), g = a.createGain(); o.type = 'sawtooth'; o2.type = 'square'; f.type = 'lowpass'; f.frequency.value = 600; g.gain.value = 0; o.connect(f); o2.connect(f); f.connect(g).connect(a.destination); o.start(); o2.start(); engine = { o, o2, f, g };
 const so = a.createOscillator(), sg = a.createGain(), lfo = a.createOscillator(), lg = a.createGain(); so.type = 'triangle'; so.frequency.value = 900; lfo.frequency.value = .9; lg.gain.value = 350; lfo.connect(lg).connect(so.frequency); sg.gain.value = 0; so.connect(sg).connect(a.destination); so.start(); lfo.start(); siren = { so, sg, lfo } }
function sfxTick() { if (!engine) return; const a = A(), t = a.currentTime; if (P.car && mode === 'play') { const sp = Math.abs(P.car.speed), gear = sp < 9 ? sp / 9 : sp < 18 ? (sp - 9) / 9 : sp < 27 ? (sp - 18) / 9 : (sp - 27) / 13; const f = 45 + gear * 70 + sp * 1.2; engine.o.frequency.setTargetAtTime(f, t, .05); engine.o2.frequency.setTargetAtTime(f * .5, t, .05); engine.g.gain.setTargetAtTime(.04 + Math.min(.05, sp * .002), t, .1) } else engine.g.gain.setTargetAtTime(0, t, .1);
 let nd = 1e9; for (const c of cars) if (c.kind === 'cop' && c.ai) nd = Math.min(nd, hypot(c.x - P.x, c.z - P.z)); siren.sg.gain.setTargetAtTime(P.stars && nd < 90 && mode === 'play' ? .045 * (1 - nd / 90) : 0, t, .2) }
// radio: two stations written live in the browser
const STATIONS = [{ name: 'Big John FM', bpm: 120, kind: 'pop' }, { name: 'Lo-Fi Pizza', bpm: 82, kind: 'lofi' }, { name: 'Radio off', bpm: 0 }];
let station = LS.get('bj_jta_radio', 0), radio = { on: false, next: 0, step: 0, timer: null };
const CHORDS = [[0, 4, 7], [7, 11, 14], [9, 12, 16], [5, 9, 12]];
const nf = n => 261.63 * Math.pow(2, n / 12);
function radioOn() { if (radio.on) return; radio.on = true; const a = A(); if (!a) return; radio.next = a.currentTime + .1; radio.step = 0; clearInterval(radio.timer); radio.timer = setInterval(radioTick, 50); if (STATIONS[station].bpm) toast('♪ ' + STATIONS[station].name) }
function radioOff() { radio.on = false; clearInterval(radio.timer) }
function nextStation() { station = (station + 1) % STATIONS.length; LS.set('bj_jta_radio', station); toast(STATIONS[station].bpm ? '♪ ' + STATIONS[station].name : 'Radio off'); radio.step = 0 }
const melodySeed = Array.from({ length: 64 }, () => Math.random());
function radioTick() {
 const a = A(); if (!a || !soundOn || !radio.on) return; const st = STATIONS[station]; if (!st.bpm) { radio.next = a.currentTime + .1; return } const spb = 60 / st.bpm / 4;
 while (radio.next < a.currentTime + .25) {
  const s = radio.step, t = radio.next, bar = Math.floor(s / 16) % 4, beat = s % 16, ch = CHORDS[bar], v = .5;
  const play = (f, d, type, vol) => { const o = a.createOscillator(), g = a.createGain(); o.type = type; o.frequency.value = f; g.gain.setValueAtTime(vol * v, t); g.gain.exponentialRampToValueAtTime(.0001, t + d); o.connect(g).connect(a.destination); o.start(t); o.stop(t + d + .02) };
  const kick = vol => { const o = a.createOscillator(), g = a.createGain(); o.frequency.setValueAtTime(140, t); o.frequency.exponentialRampToValueAtTime(40, t + .15); g.gain.setValueAtTime(vol * v, t); g.gain.exponentialRampToValueAtTime(.0001, t + .2); o.connect(g).connect(a.destination); o.start(t); o.stop(t + .22) };
  const hat = vol => { const n = a.createBuffer(1, a.sampleRate * .05, a.sampleRate), x = n.getChannelData(0); for (let i = 0; i < x.length; i++)x[i] = Math.random() * 2 - 1; const src = a.createBufferSource(); src.buffer = n; const f = a.createBiquadFilter(); f.type = 'highpass'; f.frequency.value = 7000; const g = a.createGain(); g.gain.setValueAtTime(vol * v, t); g.gain.exponentialRampToValueAtTime(.0001, t + .05); src.connect(f).connect(g).connect(a.destination); src.start(t) };
  if (st.kind === 'pop') {
   if (beat % 4 === 0) kick(.5); if (beat % 2 === 1) hat(.08); if (beat === 4 || beat === 12) { hat(.18) }
   if (beat % 2 === 0) play(nf(ch[0] - 24 + (beat % 4 === 2 ? 12 : 0)), spb * 1.8, 'square', .06);
   if (melodySeed[(s % 64)] > .45) play(nf(ch[Math.floor(melodySeed[(s * 7) % 64] * 3)] + 12), spb * 1.5, 'square', .035);
  } else {
   if (beat === 0 || beat === 10) kick(.4); if (beat === 4 || beat === 12) hat(.12); if (beat % 2) hat(.03);
   if (beat === 0) for (const n of ch) play(nf(n), spb * 14, 'triangle', .035);
   if (melodySeed[(s % 64)] > .7 && beat % 2 === 0) play(nf(ch[Math.floor(melodySeed[(s * 5) % 64] * 3)] + 12), spb * 3, 'sine', .04);
  }
  radio.next += spb; radio.step++;
 }
}

/* ================= HUD, minimap, messages ================= */
let toastT = null; function toast(t) { const e = $('#toast'); e.textContent = t; e.classList.add('on'); clearTimeout(toastT); toastT = setTimeout(() => e.classList.remove('on'), 1800) }
let sayT = null; function say(t) { const e = $('#say'); e.textContent = t; e.classList.add('on'); clearTimeout(sayT); sayT = setTimeout(() => e.classList.remove('on'), 2400) }
let bigT = null; function bigText(h, sub, col = '#fff', ms = 2600) { const e = $('#big'); e.innerHTML = `<b style="color:${col}">${h}</b>${sub ? `<span>${sub}</span>` : ''}`; e.classList.remove('on'); void e.offsetWidth; e.classList.add('on'); clearTimeout(bigT); bigT = setTimeout(() => e.classList.remove('on'), ms) }
function flashStars() { $('#stars').classList.remove('flash'); void $('#stars').offsetWidth; $('#stars').classList.add('flash') }
const mm = $('#mini').getContext('2d');
function minimap() {
 const s = 160, sc = .55, cx = P.car ? P.car.x : P.x, cz = P.car ? P.car.z : P.z, rot = P.car ? P.car.h : camYaw + Math.PI;
 mm.save(); mm.clearRect(0, 0, s, s); mm.beginPath(); mm.arc(s / 2, s / 2, s / 2 - 2, 0, 7); mm.clip(); mm.fillStyle = '#7a8c7a'; mm.fillRect(0, 0, s, s);
 mm.translate(s / 2, s / 2); mm.rotate(rot - Math.PI); mm.scale(sc, sc); mm.translate(-cx, -cz);
 mm.fillStyle = '#2d8fc0'; mm.fillRect(-400, -400, CITY + 800, 382); mm.fillRect(-400, CITY + 18, CITY + 800, 400); mm.fillRect(-400, -400, 382, CITY + 800); mm.fillRect(CITY + 18, -400, 400, CITY + 800);
 mm.fillStyle = '#d9d2c0'; for (let i = 0; i < N; i++) for (let j = 0; j < N; j++) { mm.fillStyle = isPark(i, j) ? '#5aa84a' : '#c9c3b5'; mm.fillRect(blockX(i), blockX(j), B, B) }
 const dot = (x, z, c, r = 5) => { mm.fillStyle = c; mm.beginPath(); mm.arc(x, z, r / sc, 0, 7); mm.fill() };
 const icon = (x, z, c, t) => { dot(x, z, c, 8); mm.save(); mm.translate(x, z); mm.rotate(-(rot - Math.PI)); mm.fillStyle = '#fff'; mm.font = `900 ${11 / sc}px Inter,sans-serif`; mm.textAlign = 'center'; mm.textBaseline = 'middle'; mm.fillText(t, 0, 1 / sc); mm.restore() };
 if (!mission) { icon(markers.pizza.x, markers.pizza.z, '#e8a000', 'P'); icon(markers.race.x, markers.race.z, '#1a8fb0', 'R') } icon(markers.respray.x, markers.respray.z, '#1f9d55', '$');
 if (mission && mission.type === 'pizza') icon(mission.target.x, mission.target.z, '#ff3b8a', '!');
 if (mission && mission.type === 'race') { const t = mission.route[mission.cp]; if (t) icon(t.x, t.z, '#35c9f0', '▲'); for (const r of mission.rivals) dot(r.x, r.z, '#ffe14a', 3) }
 const blink = Math.floor(performance.now() / 200) % 2; for (const c of cars) if (c.kind === 'cop' && c.ai) dot(c.x, c.z, blink ? '#ff2030' : '#2060ff', 4);
 mm.restore(); mm.fillStyle = '#fff'; mm.beginPath(); mm.moveTo(s / 2, s / 2 - 8); mm.lineTo(s / 2 + 6, s / 2 + 6); mm.lineTo(s / 2, s / 2 + 3); mm.lineTo(s / 2 - 6, s / 2 + 6); mm.fill(); mm.strokeStyle = 'rgba(0,0,0,.6)'; mm.lineWidth = 3; mm.beginPath(); mm.arc(s / 2, s / 2, s / 2 - 2, 0, 7); mm.stroke();
}
function hud() {
 $('#cash').textContent = '$' + Math.max(0, P.cash).toLocaleString('en-GB');
 const fl = P.stars && P.evadeT > 1 && Math.floor(performance.now() / 250) % 2; $('#stars').innerHTML = [0, 1, 2, 3, 4].map(k => `<i class="${k < P.stars ? (fl ? 'dim' : 'on') : ''}">★</i>`).join('');
 if (P.car) { $('#mph').textContent = Math.round(Math.abs(P.car.speed) * 2.237); $('#hp').style.width = Math.max(0, P.car.health) + '%' }
 const near = nearestCar(4.2); $('#hint').textContent = mode !== 'play' ? '' : P.car ? '' : near ? (near.driver ? (mobile ? 'Tap CAR to steal it' : 'Press E to steal this car') : (mobile ? 'Tap CAR to get in' : 'Press E to get in')) : '';
 const nearM = !mission && (hypot(P.x - markers.pizza.x, P.z - markers.pizza.z) < 4 || (P.car && hypot(P.car.x - markers.pizza.x, P.car.z - markers.pizza.z) < 5));
 if (nearM) $('#hint').textContent = P.car ? 'Pizza job starting…' : 'Pizza job: get a car and drive in';
}
function saveAll() { LS.set('bj_jta_cash', P.cash); LS.set('bj_jta_save', save) }

/* ================= input ================= */
const K = {}; let mode = 'menu';
addEventListener('keydown', e => { const k = e.key.toLowerCase(); if ([' ', 'arrowup', 'arrowdown', 'arrowleft', 'arrowright'].includes(k)) e.preventDefault(); if (K[k]) return; K[k] = true; if (mode !== 'play') return; if (k === 'e' || k === 'enter') enterCar(); if (k === 'f') push(); if (k === 'h' && P.car) honk(P.car); if (k === 'r' && P.car) nextStation(); if (k === 'escape' || k === 'p') pause(); if (k === 'q' && mission) failMission('You quit the job.') });
addEventListener('keyup', e => { K[e.key.toLowerCase()] = false });
const stageEl = $('#stage'); let drag = null;
stageEl.addEventListener('pointerdown', e => { if (e.target.closest('button,a,.joy')) return; drag = { id: e.pointerId, x: e.clientX, y: e.clientY } });
addEventListener('pointermove', e => { if (!drag || e.pointerId !== drag.id) return; camYaw -= (e.clientX - drag.x) * .007; camPitch = Math.max(.05, Math.min(1.1, camPitch + (e.clientY - drag.y) * .005)); drag.x = e.clientX; drag.y = e.clientY; lookT = 2 });
addEventListener('pointerup', e => { if (drag && e.pointerId === drag.id) drag = null });
let lookT = 0;
const joy = { active: false, id: null, cx: 0, cy: 0, x: 0, y: 0 }; const jEl = $('#joy'), jKnob = $('#knob');
jEl.addEventListener('pointerdown', e => { e.preventDefault(); e.stopPropagation(); const r = jEl.getBoundingClientRect(); joy.active = true; joy.id = e.pointerId; joy.cx = r.left + r.width / 2; joy.cy = r.top + r.height / 2; jEl.setPointerCapture(e.pointerId); moveJoy(e) });
jEl.addEventListener('pointermove', e => { if (joy.active && e.pointerId === joy.id) moveJoy(e) });
const endJoy = () => { joy.active = false; joy.x = joy.y = 0; jKnob.style.transform = '' }; jEl.addEventListener('pointerup', endJoy); jEl.addEventListener('pointercancel', endJoy);
function moveJoy(e) { const R = jEl.getBoundingClientRect().width / 2; let dx = e.clientX - joy.cx, dy = e.clientY - joy.cy; const l = hypot(dx, dy); if (l > R) { dx *= R / l; dy *= R / l } jKnob.style.transform = `translate(${dx}px,${dy}px)`; joy.x = dx / R; joy.y = -dy / R }
const held = {}; for (const [id, k] of [['gasB', 'gas'], ['brakeB', 'brake'], ['jumpB', 'jump']]) { const b = $('#' + id); b.addEventListener('pointerdown', e => { e.preventDefault(); e.stopPropagation(); held[k] = true; b.classList.add('on') }); for (const ev of ['pointerup', 'pointercancel', 'pointerleave']) b.addEventListener(ev, () => { held[k] = false; b.classList.remove('on') }) }
$('#carB').addEventListener('pointerdown', e => { e.preventDefault(); e.stopPropagation(); enterCar() });
$('#pushB').addEventListener('pointerdown', e => { e.preventDefault(); e.stopPropagation(); push() });
$('#hornB').addEventListener('pointerdown', e => { e.preventDefault(); e.stopPropagation(); if (P.car) honk(P.car) });
$('#radioB').addEventListener('pointerdown', e => { e.preventDefault(); e.stopPropagation(); if (P.car) nextStation() });
function touchUI() { if (!mobile) return; $('#gasB').classList.toggle('hidden', !P.car); $('#brakeB').classList.toggle('hidden', !P.car); $('#hornB').classList.toggle('hidden', !P.car); $('#radioB').classList.toggle('hidden', !P.car); $('#jumpB').textContent = P.car ? 'DRIFT' : 'JUMP'; $('#pushB').classList.toggle('hidden', !!P.car); $('#carB').textContent = P.car ? 'GET OUT' : 'CAR' }
function input() {
 if (window.__auto) return window.__auto;
 let f = (K.w || K.arrowup ? 1 : 0) - (K.s || K.arrowdown ? 1 : 0), r = (K.d || (P.car && K.arrowright) ? 1 : 0) - (K.a || (P.car && K.arrowleft) ? 1 : 0);
 // on foot the left and right arrows turn the camera, like the Obby (in a car they still steer)
 if (!P.car) { if (K.arrowleft) camYaw += .04; if (K.arrowright) camYaw -= .04 }
 if (joy.active) { r = joy.x; if (!P.car) f = joy.y }
 if (P.car && mobile) { f = (held.gas ? 1 : 0) - (held.brake ? 1 : 0); if (!joy.active) r = 0 }
 return { f, r, run: !!K.shift, jump: !!K[' '] || held.jump, hand: !!K[' '] || held.jump };
}
/* ================= flow ================= */
function start() { A(); sfxOn(); mode = 'play'; $('#menu').classList.add('hidden'); $('#hud').classList.remove('hidden'); $('#touch').classList.toggle('hidden', !mobile); spawnPlayer(V(markers.pizza.x + 6, 0, markers.pizza.z - 4)); touchUI(); toast('Welcome to John City'); setTimeout(() => say(mobile ? 'Walk up to a car and tap CAR.' : 'Walk up to a car and press E.'), 1800) }
function pause() { if (mode !== 'play') return; mode = 'paused'; $('#paused').classList.remove('hidden'); radioOff() }
$('#resume').onclick = () => { $('#paused').classList.add('hidden'); mode = 'play'; if (P.car) radioOn() };
$('#playB').onclick = start; $('#full').onclick = () => fullscreen(stageEl); $('#snd').onclick = () => { setSound(!soundOn); $('#snd').textContent = 'Sound: ' + (soundOn ? 'on' : 'off') };
$('#quitB').onclick = () => { saveAll(); location.href = '../' };
function menuUI() { $('#snd').textContent = 'Sound: ' + (soundOn ? 'on' : 'off'); $('#mStats').textContent = `Cash $${P.cash.toLocaleString('en-GB')} · Golden heads ${save.heads.length}/${HEADS.length} · Races won ${save.races}` }

/* ================= main loop ================= */
let last = 0, acc = 0, menuA = 0; const STEP = 1 / 90;
function frame(ts) {
 requestAnimationFrame(frame); const dt = Math.min(.05, (ts - last) / 1000 || 0); last = ts; if (document.hidden) return;
 // keep the streets busy around you
 const traffic = cars.filter(c => c.driver === 'ai').length; if (traffic < TRAFFIC_N && Math.random() < .2) spawnTraffic();
 for (const c of [...cars]) { const d = hypot(c.x - (P.car ? P.car.x : P.x), c.z - (P.car ? P.car.z : P.z)); if (c !== P.car && (c.dead || (d > 170 && !(mission && mission.rivals && mission.rivals.includes(c))))) c.remove() }
 while (peds.length < PED_N) { const p = newPed(); let tries = 0; while (hypot(p.x - P.x, p.z - P.z) < 50 && tries++ < 5) { p.bi = Math.floor(Math.random() * N); p.bj = Math.floor(Math.random() * N); placeOnLoop(p) } }
 for (let i = peds.length - 1; i >= 0; i--) { const p = peds[i]; const d = hypot(p.x - P.x, p.z - P.z); if (d > 120 && p.state === 'walk') { removePed(p); const np = newPed(); const ang = Math.random() * 6.28; np.bi = clampBI(P.x + Math.cos(ang) * 70); np.bj = clampBI(P.z + Math.sin(ang) * 70); placeOnLoop(np) } }
 if (mode === 'play') {
  const inp = P.anim ? { f: 0, r: 0 } : input(); P.pushT = Math.max(0, (P.pushT || 0) - dt); P.pushA = Math.max(0, (P.pushA || 0) - dt);
  acc += dt; let n = 0;
  while (acc >= STEP && n < 6) { acc -= STEP; n++;
   for (const c of cars) { let ci = { throttle: 0, steer: 0 }; if (c === P.car) ci = P.anim ? { throttle: 0, steer: 0, hand: true } : { throttle: inp.f, steer: -inp.r, hand: inp.hand }; else if (c.ai && c.ai.cop) ci = copAI(c, STEP); else if (c.ai && c.ai.racer && mission) ci = racerAI(c, STEP); else if (c.ai) ci = trafficAI(c, STEP); drive(c, ci, STEP) }
   carCars();
   for (const p of peds) if (p.state === 'rag') p.rig.step(STEP, GRAV, worldCollide);
   if (P.rag) me.step(STEP, GRAV, worldCollide);
   if (!P.car) footStep(STEP, inp);
  }
  if (n === 6) acc = 0;
  // people hit by cars
  for (const p of peds) { if (p.state === 'rag') continue; for (const c of cars) { const sp = hypot(c.vx, c.vz); if (sp < 3.5) continue; for (const off of [1.3, 0, -1.3]) { const px = c.x + Math.sin(c.h) * off, pz = c.z + Math.cos(c.h) * off; if (hypot(p.x - px, p.z - pz) < 1.4 && Math.abs(p.y - c.y) < 1.5) { knock(p, c.vx * 1.05 + rnd(-2, 2), c.vz * 1.05 + rnd(-2, 2), 3 + sp * .3); if (c === P.car) { if (cars.some(o => o.kind === 'cop' && hypot(o.x - c.x, o.z - c.z) < 60) || Math.random() < .3) wanted(1, true) } break } } } }
  for (const p of peds) pedStep(p, dt, cam.position);
  playerRag(dt); animStep(dt); poseMe(dt); puffStep(dt);
  // the player walking into a running pedestrian just bumps them
  if (!P.car) for (const p of peds) { if (p.state !== 'walk') continue; const dx = p.x - P.x, dz = p.z - P.z, d = hypot(dx, dz); if (d < .8 && d > .01 && K.shift) { knock(p, dx / d * 4, dz / d * 4, 3, true); bubble(p, pick(['Oi!', 'Hey!'])) } }
  updatePolice(dt); missionStep(dt);
  // starting things by driving into their circle
  const pos = P.car || P;
  if (!mission && P.car && hypot(pos.x - markers.pizza.x, pos.z - markers.pizza.z) < 4) startPizza();
  if (!mission && P.car && hypot(pos.x - markers.race.x, pos.z - markers.race.z) < 4) startRace();
  if (P.car && hypot(pos.x - markers.respray.x, pos.z - markers.respray.z) < 3.5 && !P.resprayed) { P.resprayed = true; respray() } else if (P.car && hypot(pos.x - markers.respray.x, pos.z - markers.respray.z) > 6) P.resprayed = false;
  for (const g of HEADS) { if (!g.visible) continue; g.rotation.y += dt * 2; if (hypot(g.position.x - pos.x, g.position.z - pos.z) < 2.6 && Math.abs(g.position.y - (pos.y || 0) - 1.2) < 1.8) { g.visible = false; save.heads.push(g.k); cash(100); bigText('GOLDEN BIG JOHN', `${save.heads.length} of ${HEADS.length} found · +$100`, '#ffd23f'); [523, 659, 784, 1047].forEach((f, i) => tone(f, f, .25, 'triangle', .08, i * .08)) } }
  if (P.car && P.car.health <= 0 && !P.car.smoked) { P.car.smoked = true; say('Your car is wrecked. Get out.') }
  // camera
  if (P.car) { const c = P.car; lookT -= dt; const sp = Math.abs(c.speed); if (lookT <= 0) camYaw += wrapA(c.h + Math.PI - camYaw) * Math.min(1, dt * 3.5); const dist = 9 + sp * .12, hgt = 3.6 + sp * .03; const tx = c.x + Math.sin(camYaw) * dist * Math.cos(camPitch * .5), tz = c.z + Math.cos(camYaw) * dist * Math.cos(camPitch * .5); cam.position.lerp(V(tx, c.y + hgt + camPitch * 3, tz), Math.min(1, dt * 8)); cam.lookAt(c.x, c.y + 1.4, c.z); cam.fov += ((62 + sp * .5) - cam.fov) * Math.min(1, dt * 3); cam.updateProjectionMatrix() }
  else { const tx = P.x + Math.sin(camYaw) * 6.5 * Math.cos(camPitch), tz = P.z + Math.cos(camYaw) * 6.5 * Math.cos(camPitch); cam.position.lerp(V(tx, P.y + 1.4 + Math.sin(camPitch) * 6.5, tz), Math.min(1, dt * 10)); cam.lookAt(P.x, P.y + 1.4, P.z); if (cam.fov !== 62) { cam.fov = 62; cam.updateProjectionMatrix() } }
  hud(); minimap(); sfxTick();
 } else if (mode === 'menu') { menuA += dt * .05; cam.position.set(CITY / 2 + Math.sin(menuA) * 150, 70, CITY / 2 + Math.cos(menuA) * 150); cam.lookAt(CITY / 2, 0, CITY / 2); for (const c of cars) if (c.ai) drive(c, trafficAI(c, dt), dt); for (const p of peds) pedStep(p, dt, cam.position) }
 else if (mode === 'busted') { cam.position.y += dt * 2; cam.lookAt(P.car ? P.car.x : P.x, 0, P.car ? P.car.z : P.z); sfxTick() }
 renderer.render(scene, cam);
}
for (let i = 0; i < 6; i++) spawnTraffic();
$('#loading').classList.add('hidden'); menuUI(); $('#menu').classList.remove('hidden'); requestAnimationFrame(frame);
window.__jta = { push, P, cars, peds, markers, get mode() { return mode }, get mission() { return mission }, enterCar, exitCar, wanted, startRace, startPizza, groundH, HEADS, S, N };
