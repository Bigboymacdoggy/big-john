/* Johnnetry Dash engine: deterministic physics + levels. Units are tiles; y is up; ground is y = 0.
   Works in the browser (window.JD) and in Node (module.exports) so levels can be checked by a bot. */
(function (root) {
const P = { SPEED: 9.6, G: 92, V0: 20.6, PAD: 27.5, ORB: 20.6, SHIP_UP: 46, SHIP_G: 46, SHIP_MAX: 11.5, DT: 1 / 240 };

/* ---------- level builder ---------- */
function builder() {
 const o = []; let x = 0, id = 0;
 const B = {
  get x() { return x }, gap(n) { x += n; return B },
  spike(n = 1, y = 0) { for (let i = 0; i < n; i++)o.push({ t: 's', x: x + i, y }); x += n; return B },
  down(n = 1, y) { for (let i = 0; i < n; i++)o.push({ t: 'd', x: x + i, y }); x += n; return B },
  block(w, h, y = 0) { o.push({ t: 'b', x, y, w, h }); x += w; return B },
  blockAt(dx, y, w, h) { o.push({ t: 'b', x: x + dx, y, w, h }); return B },
  spikeAt(dx, y) { o.push({ t: 's', x: x + dx, y }); return B },
  downAt(dx, y) { o.push({ t: 'd', x: x + dx, y }); return B },
  pad(y = 0) { o.push({ t: 'p', x, y }); x += 1; return B },
  padAt(dx, y) { o.push({ t: 'p', x: x + dx, y }); return B },
  orb(dx, y) { o.push({ t: 'o', x: x + dx, y, id: id++ }); return B },
  portal(mode, ceil = 10) { o.push({ t: 'portal', x, mode, ceil }); x += 1; return B },
  coin(dx, y) { o.push({ t: 'c', x: x + dx, y }); return B },
  end() { x += 6; o.push({ t: 'end', x }); return { objs: o, length: x } }
 };
 return B;
}
function stairs(b, n, h0 = 1, gapAfter = 2) { for (let i = 0; i < n; i++)b.block(2, h0 + i); b.gap(gapAfter); }

const LEVELS = [
 { id: 'start', name: 'Big Start', diff: 'Easy', color: [200, 16, 46], bpm: 128, seed: 3, build() {
  const b = builder(); b.gap(14);
  b.spike(1).gap(7).spike(1).gap(7).spike(2).gap(8).spike(1).gap(5).spike(1).gap(8);
  b.block(3, 1).gap(5).block(3, 1).gap(3).spike(1).gap(7);
  b.block(2, 1).block(2, 2).gap(6).spike(2).gap(8);
  b.pad().gap(1).spike(3).gap(8);
  b.spike(2).gap(6).block(4, 1).spikeAt(-2, 1).gap(6);
  b.spike(1).gap(4).spike(1).gap(4).spike(1).gap(8);
  stairs(b, 3, 1, 3); b.spike(1).gap(8);
  b.block(6, 1).spikeAt(-3, 1).gap(6).spike(2).gap(8);
  b.pad().gap(2).block(3, 3).gap(6).spike(1).gap(6).spike(2).gap(10);
  return b.end();
 } },
 { id: 'pizza', name: 'Pizza Panic', diff: 'Normal', color: [232, 179, 26], bpm: 140, seed: 11, build() {
  const b = builder(); b.gap(14);
  b.spike(2).gap(7).spike(2).gap(7).block(2, 1).gap(3).block(2, 2).gap(3).block(2, 3).gap(6);
  b.spike(1).gap(3).orb(0, 2.2).spike(4).gap(8);
  b.pad().gap(2).spike(3).gap(3).block(3, 2).gap(6).spike(2).gap(8);
  b.block(8, 1).spikeAt(-6, 1).spikeAt(-2, 1).gap(5).spike(2).gap(8);
  b.orb(0, 2.4).spike(4).gap(10);
  // ship section
  b.portal('ship', 9).gap(6);
  for (let i = 0; i < 4; i++) { b.blockAt(0, 0, 2, 2.5).blockAt(0, 6.8, 2, 2.2); b.gap(9); b.blockAt(0, 0, 2, 4).blockAt(0, 8.4, 2, .6); b.gap(9) }
  b.blockAt(0, 4, 6, 1).gap(12);
  b.portal('cube').gap(8);
  b.spike(2).gap(7).spike(2).gap(8).pad().gap(1).spike(3).gap(8);
  stairs(b, 3, 1, 2); b.spike(2).gap(8);
  b.spike(1).gap(5).spike(2).gap(6).spike(2).gap(12);
  return b.end();
 } },
 { id: 'rush', name: 'Revision Rush', diff: 'Hard', color: [47, 111, 214], bpm: 156, seed: 29, build() {
  const b = builder(); b.gap(14);
  b.spike(2).gap(6).spike(3).gap(6).block(2, 1).gap(2).block(2, 2).gap(2).spike(2).gap(5);
  b.orb(0, 2.2).spike(4).gap(2).orb(0, 2.4).spike(4).gap(7);
  b.block(10, 2).spikeAt(-8, 2).spikeAt(-4, 2).gap(4).spike(3).gap(6);
  b.pad().gap(1).spike(4).gap(4).pad().gap(1).spike(4).gap(7);
  stairs(b, 4, 1, 3); b.spike(2).gap(7);
  b.portal('ship', 8).gap(6);
  for (let i = 0; i < 6; i++) { const lo = [1, 2.5, 1.5, 3, 1, 2.5][i]; b.blockAt(0, 0, 2, lo).blockAt(0, lo + 4.5, 2, 8 - lo - 4.5); b.gap(8) }
  b.downAt(0, 7).downAt(1, 7).downAt(2, 7).spikeAt(0, 0).spikeAt(1, 0).spikeAt(2, 0).gap(10);
  b.portal('cube').gap(7);
  b.spike(2).gap(6).orb(0, 2.2).spike(4).gap(6).block(2, 2).gap(2).spike(2).gap(6);
  b.pad().gap(1).spike(4).gap(7).spike(3).gap(7).spike(2).gap(12);
  return b.end();
 } }
];
for (const L of LEVELS) { const r = L.build(); L.objs = r.objs; L.length = r.length; L.endX = r.objs.find(o => o.t === 'end').x }

/* ---------- physics ---------- */
function newState() { return { x: 0, y: 0, vy: 0, mode: 'cube', ceil: 10, ground: true, dead: false, done: false, used: {}, padT: 0, t: 0 } }
function clone(s) { return Object.assign({}, s, { used: Object.assign({}, s.used) }) }
const ov = (a1, a2, b1, b2) => a1 < b2 && a2 > b1;
function step(L, s, hold) {
 if (s.dead || s.done) return s;
 const dt = P.DT; s.t += dt;
 const px0 = s.x, py0 = s.y;
 // orbs and pads (checked before movement)
 for (const o of L.near) {
  if (o.t === 'p' && ov(s.x + .1, s.x + .9, o.x + .1, o.x + .9) && ov(s.y, s.y + .5, o.y, o.y + .35) && s.padT <= 0) { s.vy = P.PAD; s.ground = false; s.padT = .1 }
  if (o.t === 'o' && hold && !s.used[o.id] && ov(s.x, s.x + 1, o.x - .15, o.x + 1.15) && ov(s.y, s.y + 1, o.y - .15, o.y + 1.15)) { s.used[o.id] = 1; s.vy = P.ORB; s.ground = false }
  if (o.t === 'portal' && s.x + 1 > o.x + .4 && px0 + 1 <= o.x + .4 + P.SPEED * dt + 1e-9) { s.mode = o.mode; s.ceil = o.ceil || 10; if (o.mode === 'ship') s.vy = Math.min(s.vy, 4) }
 }
 s.padT -= dt;
 if (s.mode === 'cube') {
  if (s.ground && hold) { s.vy = P.V0; s.ground = false }
  s.vy -= P.G * dt; if (s.vy < -30) s.vy = -30;
 } else {
  s.vy += (hold ? P.SHIP_UP : -P.SHIP_G) * dt; s.vy = Math.max(-P.SHIP_MAX, Math.min(P.SHIP_MAX, s.vy));
 }
 s.x += P.SPEED * dt; s.y += s.vy * dt;
 s.ground = false;
 if (s.y <= 0) { s.y = 0; if (s.vy < 0) s.vy = 0; s.ground = true }
 if (s.mode === 'ship' && s.y + 1 >= s.ceil) { s.y = s.ceil - 1; if (s.vy > 0) s.vy = 0 }
 // blocks
 for (const o of L.near) {
  if (o.t !== 'b') continue;
  if (!ov(s.x + .02, s.x + .98, o.x, o.x + o.w) || !ov(s.y, s.y + 1, o.y, o.y + o.h)) continue;
  const top = o.y + o.h;
  if (py0 >= top - .26 && s.vy <= 0) { s.y = top; s.vy = 0; s.ground = true; continue }
  if (s.mode === 'ship' && py0 + 1 <= o.y + .26 && s.vy >= 0) { s.y = o.y - 1; s.vy = 0; continue }
  s.dead = true; return s;
 }
 // spikes
 for (const o of L.near) {
  if (o.t === 's' && ov(s.x + .24, s.x + .76, o.x + .4, o.x + .6) && ov(s.y + .1, s.y + .86, o.y, o.y + .4)) { s.dead = true; return s }
  if (o.t === 'd' && ov(s.x + .24, s.x + .76, o.x + .4, o.x + .6) && ov(s.y + .14, s.y + .9, o.y + .6, o.y + 1)) { s.dead = true; return s }
 }
 if (s.x >= L.endX) s.done = true;
 return s;
}
/* cache the objects near the player so each step is cheap */
function prepare(L) { L.sorted = [...L.objs].sort((a, b) => a.x - b.x); L.near = []; L._i = 0 }
function updateNear(L, x) { L.near = L.sorted.filter(o => o.x + (o.w || 1) > x - 2 && o.x < x + 3) }
const API = { P, LEVELS, newState, clone, step, prepare, updateNear };
if (typeof module !== 'undefined') module.exports = API; else root.JD = API;
})(typeof window !== 'undefined' ? window : globalThis);
