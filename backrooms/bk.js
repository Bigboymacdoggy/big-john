/* Big John's Backrooms: endless rooms, one Big John, no way out except the tapes. */
import { THREE, makeJohn, $, LS, mobile, needWebGL, makeRenderer, tex, lam, A, soundOn, setSound, fullscreen } from '../3d-common.js';
needWebGL($('#loading'));
const { renderer, addCam } = makeRenderer($('#gl'), $('#stage'));
renderer.toneMapping = THREE.ACESFilmicToneMapping; renderer.toneMappingExposure = 1.1;
const scene = new THREE.Scene();
const cam = new THREE.PerspectiveCamera(72, 1.6, .05, 60); cam.rotation.order = 'YXZ'; addCam(cam); scene.add(cam);
const V = (x = 0, y = 0, z = 0) => new THREE.Vector3(x, y, z);
const C = 4, H = 3, CH = 6; // cell size, ceiling height, cells per chunk

/* ================= levels ================= */
const grime = (g, w, h, n, a) => { for (let i = 0; i < n; i++) { g.fillStyle = `rgba(40,30,10,${Math.random() * a})`; g.beginPath(); g.ellipse(Math.random() * w, Math.random() * h, 4 + Math.random() * 30, 3 + Math.random() * 20, Math.random() * 3, 0, 7); g.fill() } };
const LEVELS = [
 { name: 'Level 0', sub: 'The Yellow Rooms', fog: 0xb8a65a, fogN: 3, fogF: 24, amb: 0xfff2b0, ambI: .55, wall: 0.38, hall: .22, lit: .6, light: 0xfff4c8, lightI: 7, chase: 5.0, walk: 2.3, tapes: 5, dark: false,
  wallT: () => tex(256, 256, (g, w, h) => { g.fillStyle = '#d9c97a'; g.fillRect(0, 0, w, h); for (let x = 0; x < w; x += 16) { g.fillStyle = 'rgba(150,130,50,.18)'; g.fillRect(x, 0, 3, h) } g.strokeStyle = 'rgba(140,120,40,.22)'; g.lineWidth = 2; for (let y = 10; y < h; y += 32) for (let x = 0; x < w; x += 32) { g.beginPath(); g.moveTo(x, y + 8); g.lineTo(x + 8, y); g.lineTo(x + 16, y + 8); g.stroke() } grime(g, w, h, 40, .12); g.fillStyle = 'rgba(80,60,20,.25)'; g.fillRect(0, h - 14, w, 14) }),
  floorT: () => tex(256, 256, (g, w, h) => { g.fillStyle = '#9c8a4a'; g.fillRect(0, 0, w, h); for (let i = 0; i < 5000; i++) { g.fillStyle = `rgba(${Math.random() < .5 ? '60,50,20' : '190,170,100'},.25)`; g.fillRect(Math.random() * w, Math.random() * h, 2, 2) } grime(g, w, h, 30, .22) }),
  ceilT: () => tex(256, 256, (g, w, h) => { g.fillStyle = '#e8e2c8'; g.fillRect(0, 0, w, h); g.strokeStyle = '#a8a088'; g.lineWidth = 4; for (let i = 0; i <= 2; i++) { g.beginPath(); g.moveTo(i * 128, 0); g.lineTo(i * 128, h); g.stroke(); g.beginPath(); g.moveTo(0, i * 128); g.lineTo(w, i * 128); g.stroke() } for (let i = 0; i < 2000; i++) { g.fillStyle = 'rgba(0,0,0,.12)'; g.fillRect(Math.random() * w, Math.random() * h, 1, 1) } grime(g, w, h, 8, .15) }),
  pillarT: null },
 { name: 'Level 1', sub: 'The Car Park', fog: 0x08090b, fogN: 2, fogF: 20, amb: 0x8090a0, ambI: .12, wall: 0.25, hall: .5, lit: .22, light: 0xd8e8ff, lightI: 6, chase: 5.5, walk: 2.6, tapes: 5, dark: true,
  wallT: () => tex(256, 256, (g, w, h) => { g.fillStyle = '#6e6f72'; g.fillRect(0, 0, w, h); for (let i = 0; i < 3000; i++) { g.fillStyle = `rgba(${Math.random() < .5 ? '0,0,0' : '255,255,255'},.06)`; g.fillRect(Math.random() * w, Math.random() * h, 2, 2) } for (let i = 0; i < 6; i++) { g.fillStyle = 'rgba(30,25,20,.18)'; g.fillRect(Math.random() * w, 0, 6 + Math.random() * 10, h * Math.random()) } g.fillStyle = '#d8b21a'; g.fillRect(0, h - 40, w, 22); g.fillStyle = '#1a1a1a'; for (let x = -40; x < w; x += 40) { g.save(); g.translate(x, h - 40); g.beginPath(); g.moveTo(0, 22); g.lineTo(20, 0); g.lineTo(36, 0); g.lineTo(16, 22); g.fill(); g.restore() } }),
  floorT: () => tex(256, 256, (g, w, h) => { g.fillStyle = '#2c2d30'; g.fillRect(0, 0, w, h); for (let i = 0; i < 5000; i++) { g.fillStyle = `rgba(255,255,255,${Math.random() * .06})`; g.fillRect(Math.random() * w, Math.random() * h, 2, 2) } g.fillStyle = 'rgba(230,220,200,.55)'; g.fillRect(0, 0, 6, h); g.fillRect(0, 0, w, 6); grime(g, w, h, 12, .3) }),
  ceilT: () => tex(128, 128, (g, w, h) => { g.fillStyle = '#4a4b4e'; g.fillRect(0, 0, w, h); for (let i = 0; i < 1500; i++) { g.fillStyle = 'rgba(0,0,0,.15)'; g.fillRect(Math.random() * w, Math.random() * h, 2, 2) } }) },
 { name: 'Level 2', sub: 'The Pool Rooms', fog: 0xcfe8f0, fogN: 4, fogF: 28, amb: 0xe0f4ff, ambI: .9, wall: 0.33, hall: .35, lit: .7, light: 0xffffff, lightI: 6, chase: 6.0, walk: 2.8, tapes: 5, dark: false, water: true,
  wallT: () => tex(256, 256, (g, w, h) => { g.fillStyle = '#eef6f8'; g.fillRect(0, 0, w, h); g.strokeStyle = '#b8ccd2'; g.lineWidth = 2; for (let x = 0; x <= w; x += 32) { g.beginPath(); g.moveTo(x, 0); g.lineTo(x, h); g.stroke() } for (let y = 0; y <= h; y += 32) { g.beginPath(); g.moveTo(0, y); g.lineTo(w, y); g.stroke() } g.fillStyle = 'rgba(90,170,200,.25)'; g.fillRect(0, h - 48, w, 48); for (let i = 0; i < 10; i++) { g.fillStyle = 'rgba(160,140,90,.07)'; g.fillRect(Math.random() * w, Math.random() * h, 32, 32) } }),
  floorT: () => tex(256, 256, (g, w, h) => { g.fillStyle = '#9fd3e0'; g.fillRect(0, 0, w, h); g.strokeStyle = '#7fb6c4'; g.lineWidth = 2; for (let x = 0; x <= w; x += 32) { g.beginPath(); g.moveTo(x, 0); g.lineTo(x, h); g.stroke() } for (let y = 0; y <= h; y += 32) { g.beginPath(); g.moveTo(0, y); g.lineTo(w, y); g.stroke() } }),
  ceilT: () => tex(256, 256, (g, w, h) => { g.fillStyle = '#f4fbfc'; g.fillRect(0, 0, w, h); g.strokeStyle = '#cfe0e4'; g.lineWidth = 2; for (let x = 0; x <= w; x += 32) { g.beginPath(); g.moveTo(x, 0); g.lineTo(x, h); g.stroke() } for (let y = 0; y <= h; y += 32) { g.beginPath(); g.moveTo(0, y); g.lineTo(w, y); g.stroke() } }) }
];
let LV = LEVELS[0], lvI = 0, seed = 1;
const hash = (x, z, s) => { let h = (x * 374761393 + z * 668265263 + s * 2246822519 + seed * 3266489917) | 0; h = Math.imul(h ^ (h >>> 13), 1274126177); h ^= h >>> 16; return (h >>> 0) / 4294967296 };
const hall = (cx, cz) => hash(Math.floor(cx / 5), Math.floor(cz / 5), 9) < LV.hall;
const safe = (cx, cz) => Math.abs(cx) <= 1 && Math.abs(cz) <= 1;
// wall on the east side of a cell (between cx and cx+1) and on the south side (between cz and cz+1)
function wallE(cx, cz) { if (safe(cx, cz) && safe(cx + 1, cz)) return false; if (hall(cx, cz) && hall(cx + 1, cz)) return hash(cx, cz, 1) < .06; return hash(cx, cz, 1) < LV.wall }
function wallS(cx, cz) { if (safe(cx, cz) && safe(cx, cz + 1)) return false; if (hall(cx, cz) && hall(cx, cz + 1)) return hash(cx, cz, 2) < .06; return hash(cx, cz, 2) < LV.wall }
const pillar = (cx, cz) => hall(cx, cz) && hash(cx, cz, 3) < .5 && !safe(cx, cz);
const lightAt = (cx, cz) => { const r = hash(cx, cz, 4); return r < LV.lit ? (hash(cx, cz, 5) < .12 ? 2 : 1) : 0 }; // 0 off, 1 on, 2 flickering
const blocked = (ax, az, bx, bz) => bx === ax + 1 ? wallE(ax, az) : bx === ax - 1 ? wallE(bx, az) : bz === az + 1 ? wallS(ax, az) : wallS(ax, bz);

/* ================= chunks ================= */
let mats = null; const chunks = new Map();
function levelMats() {
 if (mats) for (const m of Object.values(mats)) { m.map && m.map.dispose(); m.dispose() }
 const w = LV.wallT(); w.wrapS = w.wrapT = THREE.RepeatWrapping; w.repeat.set(1, .75); w.anisotropy = 4;
 const f = LV.floorT(); f.wrapS = f.wrapT = THREE.RepeatWrapping; f.repeat.set(CH, CH);
 const c = LV.ceilT(); c.wrapS = c.wrapT = THREE.RepeatWrapping; c.repeat.set(CH * 2, CH * 2);
 mats = { wall: new THREE.MeshLambertMaterial({ map: w }), floor: new THREE.MeshLambertMaterial({ map: f }), ceil: new THREE.MeshLambertMaterial({ map: c }), panel: new THREE.MeshBasicMaterial({ color: LV.light }), off: new THREE.MeshLambertMaterial({ color: 0x777766 }), pillar: new THREE.MeshLambertMaterial({ map: w }) };
 if (LV.water) mats.water = new THREE.MeshPhongMaterial({ color: 0x6fc4dc, transparent: true, opacity: .35, shininess: 120, specular: 0xffffff });
}
const wallGeo = new THREE.BoxGeometry(C + .2, H, .2), wallGeoZ = new THREE.BoxGeometry(.2, H, C + .2), pillarGeo = new THREE.BoxGeometry(.7, H, .7), panelGeo = new THREE.BoxGeometry(1.2, .04, .6), chunkPlane = new THREE.PlaneGeometry(C * CH, C * CH);
const _o = new THREE.Object3D();
function buildChunk(kx, kz) {
 const g = new THREE.Group(); const x0 = kx * CH * C, z0 = kz * CH * C;
 const fl = new THREE.Mesh(chunkPlane, mats.floor); fl.rotation.x = -Math.PI / 2; fl.position.set(x0 + CH * C / 2, 0, z0 + CH * C / 2); g.add(fl);
 const ce = new THREE.Mesh(chunkPlane, mats.ceil); ce.rotation.x = Math.PI / 2; ce.position.set(x0 + CH * C / 2, H, z0 + CH * C / 2); g.add(ce);
 if (mats.water) { const wa = new THREE.Mesh(chunkPlane, mats.water); wa.rotation.x = -Math.PI / 2; wa.position.set(x0 + CH * C / 2, .12, z0 + CH * C / 2); g.add(wa) }
 const we = [], ws = [], pil = [], on = [], off = [];
 for (let i = 0; i < CH; i++) for (let j = 0; j < CH; j++) { const cx = kx * CH + i, cz = kz * CH + j; if (wallE(cx, cz)) we.push([cx, cz]); if (wallS(cx, cz)) ws.push([cx, cz]); if (pillar(cx, cz)) pil.push([cx, cz]); const l = lightAt(cx, cz); (l ? on : off).push([cx, cz, l]) }
 const inst = (geo, mat, list, place) => { if (!list.length) return null; const m = new THREE.InstancedMesh(geo, mat, list.length); list.forEach((it, k) => { place(it); _o.updateMatrix(); m.setMatrixAt(k, _o.matrix) }); g.add(m); return m };
 _o.rotation.set(0, 0, 0); _o.scale.set(1, 1, 1);
 inst(wallGeoZ, mats.wall, we, ([cx, cz]) => _o.position.set((cx + 1) * C, H / 2, cz * C + C / 2));
 inst(wallGeo, mats.wall, ws, ([cx, cz]) => _o.position.set(cx * C + C / 2, H / 2, (cz + 1) * C));
 inst(pillarGeo, mats.pillar, pil, ([cx, cz]) => _o.position.set(cx * C, H / 2, cz * C));
 const panels = inst(panelGeo, mats.panel, on, ([cx, cz]) => _o.position.set(cx * C + C / 2, H - .02, cz * C + C / 2));
 inst(panelGeo, mats.off, off, ([cx, cz]) => _o.position.set(cx * C + C / 2, H - .02, cz * C + C / 2));
 scene.add(g); return { g, on, panels };
}
function updateChunks(px, pz) {
 const kx = Math.floor(px / (C * CH)), kz = Math.floor(pz / (C * CH)); const want = new Set();
 for (let i = -2; i <= 2; i++) for (let j = -2; j <= 2; j++) { const k = (kx + i) + ',' + (kz + j); want.add(k); if (!chunks.has(k)) chunks.set(k, buildChunk(kx + i, kz + j)) }
 for (const [k, c] of chunks) if (!want.has(k)) { scene.remove(c.g); c.g.traverse(o => { if (o.isInstancedMesh) o.dispose() }); chunks.delete(k) }
}
function clearChunks() { for (const c of chunks.values()) { scene.remove(c.g); c.g.traverse(o => { if (o.isInstancedMesh) o.dispose() }) } chunks.clear() }
/* real lights: the nearest working ceiling lights */
const NL = mobile ? 4 : 7; const pls = []; for (let i = 0; i < NL; i++) { const l = new THREE.PointLight(0xffffff, 0, 9, 1.4); scene.add(l); pls.push(l) }
const hemi = new THREE.HemisphereLight(0xffffff, 0x333322, .5); scene.add(hemi);
const flash = new THREE.SpotLight(0xfff6e0, 0, 22, .45, .5, 1.2); cam.add(flash); flash.position.set(.15, -.12, 0); flash.target.position.set(0, -.1, -1); cam.add(flash.target);
let lastLightCell = null;
function updateLights(px, pz, t) {
 const cx = Math.floor(px / C), cz = Math.floor(pz / C), key = cx + ',' + cz;
 if (key !== lastLightCell) {
  lastLightCell = key; const list = [];
  for (let i = -4; i <= 4; i++) for (let j = -4; j <= 4; j++) { const l = lightAt(cx + i, cz + j); if (l) list.push([cx + i, cz + j, l, i * i + j * j]) }
  list.sort((a, b) => a[3] - b[3]); pls.forEach((p, k) => { const it = list[k]; p.userData = it || null; if (it) p.position.set(it[0] * C + C / 2, H - .3, it[1] * C + C / 2) });
 }
 for (const p of pls) { const it = p.userData; if (!it) { p.intensity = 0; continue } let k = 1; if (it[2] === 2) k = Math.sin(t * 23 + it[0]) > .2 || Math.random() < .1 ? 1 : .05; if (bj.hunt && hypot(p.position.x - bj.pos.x, p.position.z - bj.pos.z) < 6 && Math.random() < .3) k *= .1; p.intensity = LV.lightI * k; p.color.set(LV.light) }
}
const hypot = Math.hypot;

/* ================= collision ================= */
const PR = .32;
function collide(p) {
 const cx = Math.floor(p.x / C), cz = Math.floor(p.z / C);
 for (let i = -1; i <= 1; i++) for (let j = -1; j <= 1; j++) {
  const x = cx + i, z = cz + j;
  if (wallE(x, z)) pushBox(p, (x + 1) * C, z * C + C / 2, .1, C / 2 + .1);
  if (wallS(x, z)) pushBox(p, x * C + C / 2, (z + 1) * C, C / 2 + .1, .1);
  if (pillar(x, z)) pushBox(p, x * C, z * C, .35, .35);
 }
}
function pushBox(p, bx, bz, hx, hz) { const nx = Math.max(bx - hx, Math.min(p.x, bx + hx)), nz = Math.max(bz - hz, Math.min(p.z, bz + hz)); const dx = p.x - nx, dz = p.z - nz, d = hypot(dx, dz); if (d < PR) { if (d < 1e-5) { p.x += PR; return } p.x = nx + dx / d * PR; p.z = nz + dz / d * PR } }
function sees(a, b, maxD) { // line of sight across the grid
 const dx = b.x - a.x, dz = b.z - a.z, d = hypot(dx, dz); if (d > maxD) return false; const n = Math.ceil(d / .3);
 let pcx = Math.floor(a.x / C), pcz = Math.floor(a.z / C);
 for (let i = 1; i <= n; i++) { const x = a.x + dx * i / n, z = a.z + dz * i / n, cx = Math.floor(x / C), cz = Math.floor(z / C);
  if (cx !== pcx || cz !== pcz) { if (cx !== pcx && cz !== pcz) { if ((blocked(pcx, pcz, cx, pcz) || blocked(cx, pcz, cx, cz)) && (blocked(pcx, pcz, pcx, cz) || blocked(pcx, cz, cx, cz))) return false } else if (blocked(pcx, pcz, cx, cz)) return false; pcx = cx; pcz = cz }
  if (pillar(Math.round(x / C), Math.round(z / C)) && Math.abs(x - Math.round(x / C) * C) < .35 && Math.abs(z - Math.round(z / C) * C) < .35) return false }
 return true;
}
function bfs(sx, sz, R, stop) { // flood out from a cell; returns map of key -> [cx,cz,dist,prevKey]
 const seen = new Map(), q = [[sx, sz]]; seen.set(sx + ',' + sz, [sx, sz, 0, null]);
 while (q.length) { const [x, z] = q.shift(); const cur = seen.get(x + ',' + z); if (stop && stop(x, z, cur[2])) return { seen, end: x + ',' + z };
  for (const [nx, nz] of [[x + 1, z], [x - 1, z], [x, z + 1], [x, z - 1]]) { if (Math.abs(nx - sx) > R || Math.abs(nz - sz) > R) continue; const k = nx + ',' + nz; if (seen.has(k) || blocked(x, z, nx, nz)) continue; seen.set(k, [nx, nz, cur[2] + 1, x + ',' + z]); q.push([nx, nz]) } }
 return { seen, end: null };
}

/* ================= player, tapes, exit ================= */
const P = { pos: V(C / 2, 0, C / 2), yaw: 0, pitch: 0, stam: 1, batt: 1, light: false, bob: 0, noise: 0 };
let mode = 'menu', tapes = [], got = 0, exitDoor = null, deaths = 0, timeT = 0, progress = LS.get('bj_back_prog', { lv: 0, best: null });
const tapeGeo = new THREE.BoxGeometry(.38, .07, .22);
const tapeMat = new THREE.MeshLambertMaterial({ color: 0x1a1a1a, emissive: 0x111111 });
const labelMat = new THREE.MeshBasicMaterial({ map: tex(64, 32, (g) => { g.fillStyle = '#fff'; g.fillRect(0, 0, 64, 32); g.fillStyle = '#c8102e'; g.font = '900 13px Inter,sans-serif'; g.textAlign = 'center'; g.fillText('BIG JOHN', 32, 14); g.fillStyle = '#333'; g.font = '700 9px Inter,sans-serif'; g.fillText('DO NOT TAPE OVER', 32, 26) }) });
function makeTape(cx, cz, k) {
 const g = new THREE.Group(); const b = new THREE.Mesh(tapeGeo, tapeMat); g.add(b); const l = new THREE.Mesh(new THREE.PlaneGeometry(.26, .13), labelMat); l.rotation.x = -Math.PI / 2; l.position.y = .036; g.add(l);
 const glow = new THREE.PointLight(0xff3050, 1.2, 3, 2); glow.position.y = .4; g.add(glow);
 g.position.set(cx * C + C / 2 + (hash(cx, cz, 7) - .5) * 1.6, .06, cz * C + C / 2 + (hash(cx, cz, 8) - .5) * 1.6); g.rotation.y = hash(cx, cz, 6) * 6; scene.add(g); return { g, cx, cz, k };
}
function spreadTapes() {
 const pc = cell(P.pos); const { seen } = bfs(pc[0], pc[1], 26); const far = [...seen.values()].filter(c => c[2] >= 7 && c[2] <= 22);
 const pick = []; for (let tries = 0; tries < 400 && pick.length < LV.tapes; tries++) { const c = far[Math.floor(Math.random() * far.length)]; if (c && pick.every(q => Math.abs(q[0] - c[0]) + Math.abs(q[1] - c[1]) > 6)) pick.push(c) }
 return pick.map(c => [c[0], c[1]]);
}
let tapeCells = [], collected = new Set();
function buildTapes(cells, col) { for (const t of tapes) scene.remove(t.g); tapeCells = cells; collected = new Set(col || []); tapes = cells.map((c, k) => collected.has(k) ? null : makeTape(c[0], c[1], k)).filter(Boolean); got = collected.size }
function collectTape(k, who) {
 if (collected.has(k)) return; collected.add(k); got = collected.size; const i = tapes.findIndex(t => t.k === k); if (i >= 0) { scene.remove(tapes[i].g); tapes.splice(i, 1) }
 [880, 1320].forEach((q, j) => blip(q, q, .15, 'triangle', .1, 0, j * .08)); const by = who ? who + ' found' : 'Tape'; say(got < LV.tapes ? `${who ? by + ' a tape' : 'Tape'} ${got} of ${LV.tapes}.` : 'All tapes found.');
 if (got >= LV.tapes && !exitDoor && (!mp || mp.host)) { openExit(); if (mp) mp.sendState() } else if (got >= 2 && bj.state === 'wander' && (!mp || mp.host)) { bj.state = 'search'; bj.searchT = 6; bj.lastSeen = P.pos.clone(); bj.repath = 0 }
}
function openExit(at) {
 if (exitDoor) return; let c = at; if (!c) { const pc = cell(P.pos); const { seen } = bfs(pc[0], pc[1], 26); const far = [...seen.values()].filter(q => q[2] >= 9 && q[2] <= 16); c = far[Math.floor(Math.random() * far.length)] || [pc[0] + 3, pc[1]]; c = [c[0], c[1]] }
 const g = new THREE.Group(); const fr = new THREE.MeshLambertMaterial({ color: 0x555555 });
 const door = new THREE.Mesh(new THREE.BoxGeometry(1.1, 2.1, .08), new THREE.MeshBasicMaterial({ color: 0xffffff })); door.position.y = 1.05; g.add(door);
 for (const s of [-1, 1]) { const post = new THREE.Mesh(new THREE.BoxGeometry(.12, 2.2, .2), fr); post.position.set(s * .6, 1.1, 0); g.add(post) } const top = new THREE.Mesh(new THREE.BoxGeometry(1.32, .12, .2), fr); top.position.y = 2.2; g.add(top);
 const sign = new THREE.Mesh(new THREE.PlaneGeometry(.7, .26), new THREE.MeshBasicMaterial({ map: tex(128, 48, (g2) => { g2.fillStyle = '#063'; g2.fillRect(0, 0, 128, 48); g2.fillStyle = '#7dffb0'; g2.font = '900 34px Inter,sans-serif'; g2.textAlign = 'center'; g2.fillText('EXIT', 64, 37) }) })); sign.position.set(0, 2.5, .01); g.add(sign);
 const l = new THREE.PointLight(0xe8fff0, 6, 8, 1.4); l.position.set(0, 1.4, .8); g.add(l);
 const back = sign.clone(); back.rotation.y = Math.PI; back.position.z = -.01; g.add(back);
 g.position.set(c[0] * C + C / 2, 0, c[1] * C + C / 2); g.rotation.y = hash(c[0], c[1], 11) * 6.28; scene.add(g); exitDoor = { g, cx: c[0], cz: c[1] };
 say('The exit is open. Follow the signal.'); radarSnd(1, 0, 1.5);
}
const cell = p => [Math.floor(p.x / C), Math.floor(p.z / C)];

/* ================= Big John ================= */
const bjm = makeJohn('bj'); bjm.root.scale.setScalar(1.25); scene.add(bjm.root); bjm.face('creepy');
const bj = { pos: V(), ry: 0, moving: false, speed: 2, spotted: 0, state: 'wander', path: [], repath: 0, target: null, lastSeen: null, searchT: 0, hunt: false, stepT: 0, seenT: 0, spawnT: 0 };
function targets() { const t = []; if (meAlive()) t.push({ pos: P.pos, noise: P.noise, light: P.light }); if (mp) for (const p of mp.peers.values()) if (p.alive && p.inGame) t.push({ pos: p.pos, noise: p.noise, light: p.light }); return t }
const meAlive = () => mode === 'play' || mode === 'paused' || mode === 'intro';
function placeBJ() { const tg = targets(); const from = tg.length ? tg[Math.floor(Math.random() * tg.length)].pos : P.pos; const pc = cell(from); const { seen } = bfs(pc[0], pc[1], 24); const far = [...seen.values()].filter(c => c[2] >= 12 && c[2] <= 18 && tg.every(t => hypot(t.pos.x - (c[0] * C + 2), t.pos.z - (c[1] * C + 2)) > 30)); const c = far[Math.floor(Math.random() * far.length)] || [pc[0] + 10, pc[1]]; bj.pos.set(c[0] * C + C / 2, 0, c[1] * C + C / 2); bj.state = 'wander'; bj.path = []; bj.lastSeen = null; bj.hunt = false; bj.spawnT = 8 }
function pathTo(tx, tz) { const s = cell(bj.pos); const { seen, end } = bfs(s[0], s[1], 22, (x, z) => x === tx && z === tz); if (!end) return []; const out = []; let k = end; while (k) { const c = seen.get(k); out.unshift([c[0], c[1]]); k = c[3] } out.shift(); return out }
function bjAI(dt) {
 bj.spawnT -= dt; const tg = targets(); if (!tg.length) return;
 const eye = V(bj.pos.x, 0, bj.pos.z); let seenT = null, sd = 1e9, heardT = null, hl = 0, near = 1e9;
 for (const t of tg) { const p = V(t.pos.x, 0, t.pos.z), d = eye.distanceTo(p); near = Math.min(near, d); const range = LV.dark ? (t.light ? 26 : 9) : 22;
  if (bj.spawnT <= 0 && d < sd && sees(eye, p, range)) { seenT = p; sd = d }
  if (bj.spawnT <= 0 && d < t.noise && t.noise / Math.max(1, d) > hl) { heardT = p; hl = t.noise / Math.max(1, d) } }
 if (seenT) { bj.seenT += dt; if (bj.seenT > (bj.state === 'chase' ? 0 : .35)) { if (bj.state !== 'chase') { bj.path = []; bj.repath = 0; bj.spotted = (bj.spotted || 0) + 1 } bj.state = 'chase'; bj.lastSeen = seenT.clone() } }
 else { bj.seenT = 0; if (bj.state === 'chase') { bj.state = 'search'; bj.searchT = 7; bj.repath = 0 } }
 if (heardT && bj.state !== 'chase') { if (bj.state !== 'search') bj.path = []; bj.state = 'search'; bj.searchT = 7; bj.lastSeen = heardT.clone(); bj.repath = 0 }
 bj.hunt = bj.state === 'chase'; bj.repath -= dt;
 let speed = LV.walk;
 if (bj.state === 'chase') { speed = LV.chase; const me = bj.lastSeen, pc = cell(me), bc = cell(bj.pos); if (pc[0] === bc[0] && pc[1] === bc[1] || sees(eye, me, 6)) bj.path = [[me.x, me.z, 'raw']]; else if (bj.repath <= 0) { bj.path = pathTo(pc[0], pc[1]); bj.repath = .4 } }
 else if (bj.state === 'search') { bj.searchT -= dt; speed = LV.walk * 1.6; if (bj.repath <= 0) { const c = cell(bj.lastSeen); bj.path = pathTo(c[0], c[1]); bj.repath = 1.5 } if (bj.searchT <= 0) bj.state = 'wander' }
 else { if (!bj.path.length || bj.repath <= 0) { const bc = cell(bj.pos); let nt = tg[0]; for (const t of tg) if (hypot(t.pos.x - bj.pos.x, t.pos.z - bj.pos.z) < hypot(nt.pos.x - bj.pos.x, nt.pos.z - bj.pos.z)) nt = t; // wander, drifting toward the nearest player
   const pc = cell(nt.pos); const tx = Math.round(bc[0] + (pc[0] - bc[0]) * .5 + (Math.random() - .5) * 10), tz = Math.round(bc[1] + (pc[1] - bc[1]) * .5 + (Math.random() - .5) * 10); bj.path = pathTo(tx, tz); bj.repath = 8 } }
 if (near > 70 && bj.state === 'wander') placeBJ();
 const nx = bj.path[0]; bj.moving = !!nx; bj.speed = speed;
 if (nx) { const tx = nx[2] ? nx[0] : nx[0] * C + C / 2, tz = nx[2] ? nx[1] : nx[1] * C + C / 2; const dx = tx - bj.pos.x, dz = tz - bj.pos.z, dd = hypot(dx, dz); if (dd < .25) bj.path.shift(); else { const st = Math.min(dd, speed * dt); bj.pos.x += dx / dd * st; bj.pos.z += dz / dd * st; bj.ry = Math.atan2(dx, dz) } }
}
let lastSpotted = 0;
function bjVisual(dt) {
 const d = hypot(bj.pos.x - P.pos.x, bj.pos.z - P.pos.z);
 if (mp && !mp.host) { const t = mp.bjT; if (t) { const dx = t.x - bj.pos.x, dz = t.z - bj.pos.z, dd = hypot(dx, dz); if (dd > 6) bj.pos.set(t.x, 0, t.z); else { bj.pos.x += dx * Math.min(1, dt * 10); bj.pos.z += dz * Math.min(1, dt * 10) } bj.ry = t.ry; bj.hunt = t.hunt; bj.state = t.state; bj.moving = t.moving; bj.speed = t.hunt ? LV.chase : LV.walk; bj.spotted = t.spotted } }
 if ((bj.spotted || 0) !== lastSpotted) { lastSpotted = bj.spotted || 0; if (meAlive() && d < 30) spotted() }
 let a = (bj.ry || 0) - bjm.root.rotation.y; while (a > Math.PI) a -= 6.283; while (a < -Math.PI) a += 6.283; bjm.root.rotation.y += a * Math.min(1, dt * 8);
 bj.stepT -= dt * (bj.moving ? bj.speed / 2.2 : 0); if (bj.stepT <= 0 && bj.moving) { bj.stepT = .55; stepSnd(d, Math.atan2(bj.pos.x - P.pos.x, bj.pos.z - P.pos.z)) }
 const sw = bj.moving ? Math.sin(performance.now() / (bj.hunt ? 90 : 170)) : 0; bjm.arms[0].rotation.x = bj.hunt ? -1.5 + sw * .3 : sw * .5; bjm.arms[1].rotation.x = bj.hunt ? -1.5 - sw * .3 : -sw * .5;
 bjm.root.position.set(bj.pos.x, Math.abs(sw) * .05, bj.pos.z); bjm.twitch(performance.now() / 1000);
 if (d < 1.05 && mode === 'play') caught();
 return d;
}

/* ================= sound ================= */
let hum = null, chaseS = null;
function humOn() { const a = A(); if (!a || hum || !soundOn) return; const o = a.createOscillator(), o2 = a.createOscillator(), f = a.createBiquadFilter(), g = a.createGain(); o.type = 'sawtooth'; o.frequency.value = 120; o2.type = 'square'; o2.frequency.value = 240.6; f.type = 'bandpass'; f.frequency.value = 900; f.Q.value = 2; g.gain.value = 0; o.connect(f); o2.connect(f); f.connect(g).connect(a.destination); o.start(); o2.start();
 const n = a.createBuffer(1, a.sampleRate * 2, a.sampleRate), dd = n.getChannelData(0); for (let i = 0; i < dd.length; i++)dd[i] = Math.random() * 2 - 1; const ns = a.createBufferSource(); ns.buffer = n; ns.loop = true; const lp = a.createBiquadFilter(); lp.type = 'lowpass'; lp.frequency.value = 180; const ng = a.createGain(); ng.gain.value = 0; ns.connect(lp).connect(ng).connect(a.destination); ns.start();
 const c1 = a.createOscillator(), c2 = a.createOscillator(), cg = a.createGain(), cl = a.createBiquadFilter(); c1.type = 'sawtooth'; c1.frequency.value = 55; c2.type = 'sawtooth'; c2.frequency.value = 58.3; cl.type = 'lowpass'; cl.frequency.value = 400; cg.gain.value = 0; c1.connect(cl); c2.connect(cl); cl.connect(cg).connect(a.destination); c1.start(); c2.start();
 hum = { o, o2, g, ns, ng, c1, c2, cg } }
function humOff() { if (!hum) return; try { for (const k of ['o', 'o2', 'ns', 'c1', 'c2']) hum[k].stop() } catch (e) { } hum = null }
function pan(node, p) { const a = A(); if (a.createStereoPanner) { const s = a.createStereoPanner(); s.pan.value = Math.max(-1, Math.min(1, p)); node.connect(s).connect(a.destination) } else node.connect(a.destination) }
function blip(f1, f2, d, type, v, p = 0, delay = 0) { const a = A(); if (!a || !soundOn) return; const o = a.createOscillator(), g = a.createGain(), t = a.currentTime + delay; o.type = type; o.frequency.setValueAtTime(f1, t); o.frequency.exponentialRampToValueAtTime(Math.max(20, f2), t + d); g.gain.setValueAtTime(v, t); g.gain.exponentialRampToValueAtTime(.0001, t + d); o.connect(g); pan(g, p); o.start(t); o.stop(t + d + .05) }
function thud(v, p, lp = 200) { const a = A(); if (!a || !soundOn) return; const n = a.createBuffer(1, a.sampleRate * .2, a.sampleRate), d = n.getChannelData(0); for (let i = 0; i < d.length; i++)d[i] = (Math.random() * 2 - 1) * Math.pow(1 - i / d.length, 3); const s = a.createBufferSource(); s.buffer = n; const f = a.createBiquadFilter(); f.type = 'lowpass'; f.frequency.value = lp; const g = a.createGain(); g.gain.value = v; s.connect(f).connect(g); pan(g, p); s.start() }
function stepSnd(d, ang) { const v = Math.min(1.2, 5 / Math.max(1, d * d * .25)); if (v < .02) return; const rel = ang - P.yaw - Math.PI; const p = -Math.sin(rel); thud(v, p, 160 + 400 / Math.max(1, d)); blip(70, 45, .15, 'sine', v * .4, p) }
function radarSnd(v, p, f = 1) { blip(1400 * f, 1300 * f, .07, 'square', .03 * v, p) }
function spotted() { blip(60, 35, 1.2, 'sawtooth', .35); thud(1.2, 0, 900); blip(1800, 500, .6, 'sawtooth', .05); say(['He saw you. RUN.', 'RUN.', 'He knows where you are.'][Math.floor(Math.random() * 3)]) }
function ambient() { const r = Math.random(), p = Math.random() * 2 - 1; if (r < .3) { for (let i = 0; i < 3; i++) setTimeout(() => thud(.35, p, 300), i * 330) } else if (r < .55) blip(180, 120, 2.5, 'sawtooth', .015, p); else if (r < .75) { blip(300, 296, 1.8, 'sine', .02, p); blip(302, 299, 1.8, 'sine', .02, -p) } else thud(.6, p, 120) }

/* ================= input ================= */
const K = {}; let locked = false;
addEventListener('keydown', e => { const k = e.key.toLowerCase(); K[k] = true; if (mode !== 'play') return; if (k === 'f') toggleLight(); if (k === 'escape' || k === 'p') pause() });
addEventListener('keyup', e => { K[e.key.toLowerCase()] = false });
const stageEl = $('#stage');
stageEl.addEventListener('click', e => { if (mode === 'play' && !mobile && !locked && !e.target.closest('button,a')) stageEl.requestPointerLock?.() });
document.addEventListener('pointerlockchange', () => { locked = document.pointerLockElement === stageEl; $('#clickHint').classList.toggle('hidden', locked || mobile || mode !== 'play'); if (!locked && mode === 'play' && !mobile) pause() });
document.addEventListener('mousemove', e => { if (!locked || mode !== 'play') return; P.yaw -= e.movementX * .0022; P.pitch = Math.max(-1.3, Math.min(1.3, P.pitch - e.movementY * .0022)) });
let look = null;
stageEl.addEventListener('pointerdown', e => { if (!mobile || mode !== 'play' || e.target.closest('button,a,.joy')) return; look = { id: e.pointerId, x: e.clientX, y: e.clientY } });
addEventListener('pointermove', e => { if (!look || e.pointerId !== look.id) return; P.yaw -= (e.clientX - look.x) * .006; P.pitch = Math.max(-1.3, Math.min(1.3, P.pitch - (e.clientY - look.y) * .006)); look.x = e.clientX; look.y = e.clientY });
addEventListener('pointerup', e => { if (look && e.pointerId === look.id) look = null });
const joy = { active: false, id: null, cx: 0, cy: 0, x: 0, y: 0 }; const jEl = $('#joy'), jKnob = $('#knob');
jEl.addEventListener('pointerdown', e => { e.preventDefault(); e.stopPropagation(); const r = jEl.getBoundingClientRect(); joy.active = true; joy.id = e.pointerId; joy.cx = r.left + r.width / 2; joy.cy = r.top + r.height / 2; jEl.setPointerCapture(e.pointerId); moveJoy(e) });
jEl.addEventListener('pointermove', e => { if (joy.active && e.pointerId === joy.id) moveJoy(e) });
const endJoy = () => { joy.active = false; joy.x = joy.y = 0; jKnob.style.transform = '' }; jEl.addEventListener('pointerup', endJoy); jEl.addEventListener('pointercancel', endJoy);
function moveJoy(e) { const R = jEl.getBoundingClientRect().width / 2; let dx = e.clientX - joy.cx, dy = e.clientY - joy.cy; const l = Math.hypot(dx, dy); if (l > R) { dx *= R / l; dy *= R / l } jKnob.style.transform = `translate(${dx}px,${dy}px)`; joy.x = dx / R; joy.y = -dy / R }
let runHeld = false; const rb = $('#runB'); rb.addEventListener('pointerdown', e => { e.preventDefault(); e.stopPropagation(); runHeld = true; rb.classList.add('on') }); for (const ev of ['pointerup', 'pointercancel', 'pointerleave']) rb.addEventListener(ev, () => { runHeld = false; rb.classList.remove('on') });
$('#lightB').addEventListener('pointerdown', e => { e.preventDefault(); e.stopPropagation(); toggleLight() });
function toggleLight() { if (P.batt <= 0 && !P.light) return say('The torch is dead.'); P.light = !P.light; blip(2200, 2000, .03, 'square', .05) }
let sayT = null; function say(t) { const e = $('#say'); e.textContent = t; e.classList.add('on'); clearTimeout(sayT); sayT = setTimeout(() => e.classList.remove('on'), 2600) }

/* ================= flow ================= */
let inGame = false;
function startLevel(i, o = {}) {
 lvI = i; LV = LEVELS[i]; seed = o.seed ?? ((Math.random() * 1e6) | 0); A(); humOff(); humOn(); inGame = true;
 for (const t of tapes) scene.remove(t.g); tapes = []; if (exitDoor) { scene.remove(exitDoor.g); exitDoor = null } got = 0; timeT = 0;
 scene.fog = new THREE.Fog(LV.fog, LV.fogN, LV.fogF); scene.background = new THREE.Color(LV.fog); hemi.color.set(LV.amb); hemi.groundColor.set(LV.dark ? 0x050505 : 0x554a22); hemi.intensity = LV.ambI;
 clearChunks(); levelMats(); lastLightCell = null;
 const sl = o.slot || 0; P.pos.set(C / 2 + [0, -1.1, 1.1, 0][sl % 4], 0, C / 2 + [0, 0, 0, 1.2][sl % 4]); P.yaw = 0; P.pitch = 0; P.stam = 1; P.batt = 1; P.light = LV.dark;
 updateChunks(P.pos.x, P.pos.z); buildTapes(o.tapes || spreadTapes(), o.col); if (o.exit) openExit(o.exit);
 if (!mp || mp.host) placeBJ(); else { bj.pos.set(1e4, 0, 1e4); mp.bjT = null } bj.spotted = 0; lastSpotted = 0;
 $('#retryB').classList.remove('hidden'); if (mp) { mp.levelStarted(); $('#qc').classList.remove('hidden') } else $('#qc').classList.add('hidden');
 $('#lvName').textContent = `${LV.name}: ${LV.sub}`;
 bjm.face('creepy'); $('#fx').classList.remove('on'); $('#vig').style.opacity = 0; mode = 'intro'; ['menu', 'dead', 'won', 'paused'].forEach(x => $('#' + x).classList.add('hidden')); $('#introN').textContent = LV.name; $('#introS').textContent = LV.sub; $('#intro').classList.remove('hidden');
 setTimeout(() => { $('#intro').classList.add('hidden'); mode = 'play'; $('#hud').classList.remove('hidden'); $('#touch').classList.toggle('hidden', !mobile); $('#clickHint').classList.toggle('hidden', mobile || locked); say(mp ? `Find ${LV.tapes} tapes together. Stick close.` : `Find ${LV.tapes} tapes. Don't let Big John see you.`) }, o.quick ? 600 : 2600);
 progress.lv = Math.max(progress.lv, i); LS.set('bj_back_prog', progress); hud();
}
function hud() { $('#tapes').textContent = exitDoor ? 'Find the EXIT' : `Tapes ${got}/${LV.tapes}`; $('#stam').style.width = (P.stam * 100) + '%'; $('#batt').style.width = (P.batt * 100) + '%' }
let scareT = 0;
function caught() { mode = 'caught'; scareT = 0; deaths++; bjm.face('scream'); humOff(); if (document.pointerLockElement) document.exitPointerLock(); blip(900, 110, 1.2, 'sawtooth', .35); blip(1350, 180, 1.1, 'square', .2); thud(2, 0, 3000); blip(60, 40, 1, 'sine', .6); if (navigator.vibrate) try { navigator.vibrate(500) } catch (e) { }
 $('#hud').classList.add('hidden'); $('#touch').classList.add('hidden'); $('#clickHint').classList.add('hidden'); $('#fx').classList.remove('on'); void $('#fx').offsetWidth; $('#fx').classList.add('on');
 if (mp) { mp.send('e', { t: 'caught' }); if (mp.host) setTimeout(() => mp && mp.checkWipe(), 1700); setTimeout(() => { if (mode !== 'caught') return; $('#fx').classList.remove('on'); bjm.face('creepy'); humOn(); mode = 'spec'; $('#spec').classList.remove('hidden'); specNext() }, 1600); return }
 setTimeout(() => { mode = 'dead'; $('#dead').classList.remove('hidden'); $('#deadT').textContent = ['Big John found you.', 'He was right behind you.', 'Nobody leaves the Backrooms. Except you, next time.', 'Big John says: you were too loud.'][Math.floor(Math.random() * 4)] }, 1500) }
function levelDone(final) {
 if (mp && !final) { if (mode === 'play') { mode = 'exiting'; say('Out you go…'); if (mp.host) mp.nextLevel(); else mp.send('e', { t: 'exit' }) } return }
 inGame = false; $('#spec').classList.add('hidden'); mode = 'won'; humOff(); if (document.pointerLockElement) document.exitPointerLock(); [523, 659, 784, 1047].forEach((f, i) => blip(f, f, .5, 'triangle', .1, 0, i * .15));
 $('#hud').classList.add('hidden'); $('#touch').classList.add('hidden');
 if (lvI < LEVELS.length - 1) { $('#wonH').textContent = 'You got out…'; $('#wonT').textContent = `…into ${LEVELS[lvI + 1].name}: ${LEVELS[lvI + 1].sub}.`; $('#nextB').textContent = 'Keep going'; $('#nextB').dataset.n = lvI + 1; progress.lv = Math.max(progress.lv, lvI + 1) }
 else { $('#wonH').textContent = 'You escaped!'; $('#wonT').textContent = `You got out of the Backrooms. Big John is still in there. Probably. Falls: ${deaths}.`; $('#nextB').textContent = 'Play again'; $('#nextB').dataset.n = 0; progress.done = true }
 LS.set('bj_back_prog', progress); $('#won').classList.remove('hidden');
}
function pause() { if (mode !== 'play') return; mode = 'paused'; $('#paused').classList.remove('hidden'); if (hum) { hum.g.gain.value = 0; hum.ng.gain.value = 0; hum.cg.gain.value = 0 } }
$('#resume').onclick = () => { $('#paused').classList.add('hidden'); mode = 'play'; if (!mobile) stageEl.requestPointerLock?.() };
function toMenu() { mode = 'menu'; humOff(); inGame = false; if (mp) mp.leave(); ['spec', 'qc', 'lobby'].forEach(x => $('#' + x).classList.add('hidden')); ['hud', 'touch', 'dead', 'won', 'paused', 'clickHint'].forEach(x => $('#' + x).classList.add('hidden')); $('#menu').classList.remove('hidden'); menuUI() }
function menuUI() { $('#contB').classList.toggle('hidden', !progress.lv); $('#contB').textContent = `Continue: ${LEVELS[progress.lv].name}`; $('#snd').textContent = 'Sound: ' + (soundOn ? 'on' : 'off'); $('#mDone').textContent = progress.done ? 'You have escaped before. Can you do it again?' : '' }
$('#newB').onclick = () => startLevel(0); $('#contB').onclick = () => startLevel(progress.lv); $('#retryB').onclick = () => startLevel(lvI); $('#nextB').onclick = e => { if (mp) { if (mp.host) mp.startGame(+e.target.dataset.n); else say('Waiting for the host…') } else startLevel(+e.target.dataset.n) };
for (const id of ['menuB', 'menuB2', 'menuB3']) $('#' + id).onclick = toMenu;
$('#full').onclick = () => fullscreen(stageEl); $('#snd').onclick = () => { setSound(!soundOn); menuUI() };

/* ================= multiplayer: rooms over MQTT, the host runs Big John ================= */
const QC = ['Over here!', 'RUN!', 'Found something', 'Wait for me!'];
let mp = null;
function lookFrom(a) { const [c, h, s] = Array.isArray(a) ? a : []; const col = /^#[0-9a-f]{6}$/i.test(c || '') ? parseInt(c.slice(1), 16) : 0x7b3fd1; const okH = ['none', 'tophat', 'crown', 'cap', 'cowboy', 'party', 'chef', 'bow', 'beanie', 'halo'], okS = ['none', 'suit', 'tux', 'hoodie', 'tracksuit', 'football']; return { body: col, dark: new THREE.Color(col).multiplyScalar(.6).getHex(), hat: okH.includes(h) ? h : 'none', suit: okS.includes(s) ? s : 'none', name: 'x' } }
function tagSprite(text, col = '#fff') { const c = document.createElement('canvas'); c.width = 256; c.height = 48; const g = c.getContext('2d'); g.font = '400 30px VT323,monospace'; const w = Math.min(250, g.measureText(text).width + 20); g.fillStyle = 'rgba(0,0,0,.6)'; g.fillRect((256 - w) / 2, 6, w, 36); g.fillStyle = col; g.textAlign = 'center'; g.textBaseline = 'middle'; g.fillText(text.slice(0, 20), 128, 25); const t = new THREE.CanvasTexture(c); t.colorSpace = THREE.SRGBColorSpace; const s = new THREE.Sprite(new THREE.SpriteMaterial({ map: t, depthTest: false, transparent: true, fog: false })); s.scale.set(1.8, .34, 1); s.renderOrder = 10; return s }
const myAv = () => { const a = window.BJAvatar ? BJAvatar.get() : { color: '#7b3fd1', hat: 'none', suit: 'none' }; return [a.color, a.hat, a.suit] };
const myName = () => (window.BJP ? BJP.full() : 'Player').slice(0, 20);
function makePeer(id, m) {
 const j = makeJohn('me', lookFrom(m.a)); j.root.scale.setScalar(.65); scene.add(j.root);
 const tag = tagSprite(String(m.n || 'Player')); tag.position.y = 2.9 / .65 * .65 + 1.4; j.root.add(tag); tag.position.set(0, 4.3, 0); tag.scale.set(1.8 / .65, .34 / .65, 1);
 const lamp = new THREE.PointLight(0xfff6e0, 0, 7, 1.5); lamp.position.set(0, 3.2, 1.2); j.root.add(lamp);
 return { id, name: String(m.n || 'Player').slice(0, 20), j, tag, lamp, pos: V(m.x || 0, 0, m.z || 0), tPos: V(m.x || 0, 0, m.z || 0), yaw: 0, tYaw: 0, noise: 0, light: false, alive: true, inGame: false, seen: performance.now(), lv: -1, bubble: null, bubbleT: 0, walk: 0 };
}
function createMP(code, isPublic) {
 const net = window.BJNet; if (!net) { say('Online play is not available here.'); return null }
 const me = net.id, R = 'bkr/' + code + '/';
 if (isPublic) net.setWill('bkr/pub/' + code);
 net.start();
 const M = {
  code, me, jt: Date.now(), peers: new Map(), host: false, hostId: me, bjT: null, last: 0, lastH: 0, lastPub: 0, unsub: [], started: false, dead: new Set(), lastState: null, isPublic, joinedAt: performance.now(),
  send(kind, obj) { net.pub(R + kind, obj, false) },
  sendState() { if (!this.host || !inGame) return; this.send('h', { lv: lvI, seed, tapes: tapeCells, col: [...collected], exit: exitDoor ? [exitDoor.cx, exitDoor.cz] : null, bj: [+bj.pos.x.toFixed(2), +bj.pos.z.toFixed(2), +(bj.ry || 0).toFixed(2), bj.hunt ? 1 : 0, bj.state, bj.moving ? 1 : 0, bj.spotted || 0], dead: [...this.dead], players: this.ids() }) },
  ids() { const now = performance.now(); return [[this.jt, me], ...[...this.peers.values()].filter(p => now - p.seen < 5000).map(p => [p.jt || 9e15, p.id])].sort((a, b) => a[0] - b[0] || (a[1] < b[1] ? -1 : 1)).map(q => q[1]) },
  recalcHost() { const ids = this.ids(); const h = ids[0]; const was = this.host; this.hostId = h; this.host = h === me; if (this.host && !was && inGame) { bj.path = []; bj.repath = 0; if (bj.state === 'chase') bj.state = 'search'; if (bj.pos.x > 9000) placeBJ(); say('You are now the host.') } lobbyUI() },
  startGame(lv) { if (!this.host) return; const s0 = (Math.random() * 1e6) | 0; const ids = this.ids(); this.dead.clear();
   // pick tapes with this seed from the spawn room, then tell everyone
   seed = s0; LV = LEVELS[lv]; const cells = (() => { const keep = P.pos.clone(); P.pos.set(C / 2, 0, C / 2); const r = spreadTapes(); P.pos.copy(keep); return r })();
   this.send('e', { t: 'start', lv, seed: s0, tapes: cells, ids }); this.begin({ lv, seed: s0, tapes: cells, ids }) },
  begin(m) { this.started = true; this.dead = new Set(); $('#lobby').classList.add('hidden'); $('#won').classList.add('hidden'); $('#dead').classList.add('hidden'); $('#spec').classList.add('hidden'); const slot = Math.max(0, (m.ids || []).indexOf(me)); startLevel(m.lv, { seed: m.seed, tapes: m.tapes, slot, col: m.col, exit: m.exit, quick: m.quick }) },
  levelStarted() { for (const p of this.peers.values()) { p.alive = true } },
  grab(k) { if (this.grabbed === k) return; this.grabbed = k; if (this.host) { collectTape(k, null); this.send('e', { t: 'got', k, n: myName() }); this.sendState() } else this.send('e', { t: 'grab', k, n: myName() }); setTimeout(() => { if (this.grabbed === k) this.grabbed = null }, 800) },
  leave() { for (const u of this.unsub) u(); if (this.isPublic && this.host) net.clear('bkr/pub/' + code); for (const p of this.peers.values()) scene.remove(p.j.root); this.peers.clear(); mp = null; $('#plist').textContent = '' },
  onP(m) { if (m.from === me) return; let p = this.peers.get(m.from); if (!p) { if (this.peers.size >= 3) return; p = makePeer(m.from, m); this.peers.set(m.from, p); if (this.started || inGame) say(`${p.name} joined.`); this.recalcHost() }
   p.seen = performance.now(); p.jt = m.jt; p.tPos.set(m.x, 0, m.z); p.tYaw = m.yaw; p.noise = m.nz || 0; p.light = !!m.li; p.alive = !!m.al; p.inGame = !!m.ig; p.lv = m.lv; lobbyUI() },
  onH(m) { if (m.from === me) return; if (m.from !== this.hostId) { this.recalcHost(); if (m.from !== this.hostId) return }
   this.lastState = m;
   if (!inGame || m.lv !== lvI || m.seed !== seed) { if (performance.now() - this.joinedAt > 800 && (this.started || !inGame)) { this.begin({ lv: m.lv, seed: m.seed, tapes: m.tapes, ids: m.players, col: m.col, exit: m.exit, quick: true }) } return }
   for (const k of m.col) if (!collected.has(k)) collectTape(k, null);
   if (m.exit && !exitDoor) openExit(m.exit);
   const b = m.bj; this.bjT = { x: b[0], z: b[1], ry: b[2], hunt: !!b[3], state: b[4], moving: !!b[5], spotted: b[6] };
   this.dead = new Set(m.dead) },
  onE(m) { if (m.from === me && m.t !== 'start') return; const p = this.peers.get(m.from), who = p ? p.name : 'Someone';
   if (m.t === 'start' && m.from !== me) this.begin(m);
   else if (m.t === 'grab' && this.host && inGame) { if (!collected.has(m.k)) { collectTape(m.k, who); this.send('e', { t: 'got', k: m.k, n: who }); this.sendState() } }
   else if (m.t === 'got' && !this.host) collectTape(m.k, m.n === myName() ? null : m.n);
   else if (m.t === 'caught') { this.dead.add(m.from); if (p) p.alive = false; say(`Big John got ${who}.`); thud(.8, 0, 300); if (this.host) this.checkWipe() }
   else if (m.t === 'exit' && this.host) { this.nextLevel() }
   else if (m.t === 'qc') { const i = Math.max(0, Math.min(3, m.m | 0)); if (p) bubble(p, QC[i]); say(`${who}: ${QC[i]}`); if (p) { const ang = Math.atan2(p.pos.x - P.pos.x, p.pos.z - P.pos.z) - P.yaw - Math.PI; blip(660, 880, .12, 'triangle', .08, -Math.sin(ang)) } }
   else if (m.t === 'win') { levelDone(true) }
   else if (m.t === 'wipe') { wipe() } },
  nextLevel() { if (lvI >= LEVELS.length - 1) { this.send('e', { t: 'win' }); levelDone(true) } else this.startGame(lvI + 1) },
  checkWipe() { const alive = (meAlive() ? 1 : 0) + [...this.peers.values()].filter(q => q.alive && q.inGame).length; if (alive === 0 && inGame) { this.send('e', { t: 'wipe' }); wipe(); setTimeout(() => { if (mp && mp.host) mp.startGame(lvI) }, 4500) } },
  tick(dt, t) {
   const now = performance.now();
   if (now - this.last > 100) { this.last = now; const al = meAlive(); net.pub(R + 'p/' + me, { n: myName(), a: myAv(), x: +P.pos.x.toFixed(2), z: +P.pos.z.toFixed(2), yaw: +P.yaw.toFixed(2), nz: al ? P.noise : 0, li: P.light ? 1 : 0, jt: this.jt, al: al ? 1 : 0, ig: inGame ? 1 : 0, lv: lvI }, false) }
   if (this.host && now - this.lastH > 100) { this.lastH = now; this.sendState() }
   if (this.isPublic && this.host && now - this.lastPub > 5000) { this.lastPub = now; net.pub('bkr/pub/' + code, { n: this.ids().length, lv: lvI, t: Date.now(), playing: inGame ? 1 : 0 }, true) }
   for (const [id, p] of this.peers) {
    if (now - p.seen > 6000) { scene.remove(p.j.root); this.peers.delete(id); say(`${p.name} left.`); this.recalcHost(); if (this.host) this.checkWipe(); continue }
    const was = p.pos.clone(); p.pos.lerp(p.tPos, Math.min(1, dt * 10)); let a = p.tYaw - p.yaw; while (a > Math.PI) a -= 6.283; while (a < -Math.PI) a += 6.283; p.yaw += a * Math.min(1, dt * 10);
    const sp = was.distanceTo(p.pos) / Math.max(dt, 1e-3); p.walk += sp * dt * 2.2; const sw = sp > .5 ? Math.sin(p.walk) * .7 : 0;
    p.j.root.position.set(p.pos.x, 0, p.pos.z); p.j.root.rotation.y = p.yaw + Math.PI; p.j.arms[0].rotation.x = sw; p.j.arms[1].rotation.x = -sw;
    p.j.root.visible = p.alive && p.inGame && p.lv === lvI; p.lamp.intensity = p.light ? 5 : 0;
    if (p.bubble) { p.bubbleT -= dt; if (p.bubbleT <= 0) { p.j.root.remove(p.bubble); p.bubble = null } }
   }
   if (Math.floor(t * 2) !== this._pl) { this._pl = Math.floor(t * 2); $('#plist').innerHTML = [[myName() + ' (you)', meAlive() || mode === 'exiting', this.host], ...[...this.peers.values()].map(p => [p.name, p.alive, p.id === this.hostId])].map(([n, al, h]) => `<div class="${al ? '' : 'out'}">${al ? '●' : '✕'} ${esc(n)}${h ? ' ★' : ''}</div>`).join('') }
  }
 };
 M.unsub.push(net.on(R + 'p/+', m => M.onP(m)), net.on(R + 'h', m => M.onH(m)), net.on(R + 'e', m => M.onE(m)));
 net.onStatus(n => { $('#netS').textContent = n ? 'Connected' : 'Connecting…' });
 return M;
}
const esc = s => String(s).replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' })[c]);
function bubble(p, text) { if (p.bubble) p.j.root.remove(p.bubble); const s = tagSprite(text, '#ffe14a'); s.position.set(0, 5.1, 0); s.scale.set(2.6, .5, 1); p.j.root.add(s); p.bubble = s; p.bubbleT = 3 }
function quick(i) { if (!mp || !inGame) return; mp.send('e', { t: 'qc', m: i }); say(`You: ${QC[i]}`); blip(660, 880, .12, 'triangle', .06) }
document.querySelectorAll('#qc button').forEach((b, i) => b.addEventListener('pointerdown', e => { e.preventDefault(); e.stopPropagation(); quick(i) }));
addEventListener('keydown', e => { if (mp && inGame && ['1', '2', '3', '4'].includes(e.key)) quick(+e.key - 1) });
function wipe() { inGame = true; mode = 'dead'; $('#spec').classList.add('hidden'); $('#dead').classList.remove('hidden'); $('#deadT').textContent = 'Big John got everyone. Starting the level again…'; $('#retryB').classList.add('hidden') }
// spectating a teammate after you're caught
let specI = 0;
function specNext() { const alive = mp ? [...mp.peers.values()].filter(p => p.alive && p.inGame) : []; if (!alive.length) { $('#specT').textContent = 'Waiting…'; return null } specI = (specI + 1) % alive.length; $('#specT').textContent = `Big John got you. Watching ${alive[specI].name}. You'll be back next level.`; return alive[specI] }
$('#spec').addEventListener('click', () => specNext());
function specCam(dt) { const alive = mp ? [...mp.peers.values()].filter(p => p.alive && p.inGame) : []; const p = alive[specI % Math.max(1, alive.length)]; if (!p) { cam.position.set(bj.pos.x + 3, 2.6, bj.pos.z + 3); cam.lookAt(bj.pos.x, 1.6, bj.pos.z); return } const bx = p.pos.x + Math.sin(p.yaw) * 2.2, bz = p.pos.z + Math.cos(p.yaw) * 2.2; cam.position.lerp(V(bx, 2.3, bz), Math.min(1, dt * 6)); cam.lookAt(p.pos.x - Math.sin(p.yaw) * 2, 1.4, p.pos.z - Math.cos(p.yaw) * 2) }
// lobby
const genCode = () => Array.from({ length: 4 }, () => 'ABCDEFGHJKMNPQRSTUVWXYZ'[Math.floor(Math.random() * 23)]).join('');
function openLobby(code, pub) { if (mp) mp.leave(); mp = createMP(code, pub); if (!mp) return; $('#menu').classList.add('hidden'); $('#mpMenu').classList.add('hidden'); $('#lobby').classList.remove('hidden'); $('#roomCode').textContent = code; lobbyUI(); setTimeout(() => mp && mp.recalcHost(), 1500); const kick = () => { if (!mp) return; mp.tick(.016, performance.now() / 1000); if (!inGame) setTimeout(kick, 100) }; kick() }
function lobbyUI() { if (!mp) return; const ids = mp.ids(); $('#lobbyList').innerHTML = [[myName() + ' (you)', mp.host], ...[...mp.peers.values()].map(p => [p.name, p.id === mp.hostId])].map(([n, h]) => `<li>${esc(n)}${h ? ' <b>host</b>' : ''}</li>`).join(''); $('#lobbyStart').classList.toggle('hidden', !mp.host || performance.now() - mp.joinedAt < 1500); $('#lobbyWait').classList.toggle('hidden', mp.host); $('#lobbyN').textContent = `${ids.length}/4 players` }
$('#mpB').onclick = () => { $('#menu').classList.add('hidden'); $('#mpMenu').classList.remove('hidden'); $('#mpName').textContent = 'Playing as ' + myName() };
$('#mpBack').onclick = () => { $('#mpMenu').classList.add('hidden'); $('#menu').classList.remove('hidden') };
$('#mpCreate').onclick = () => openLobby(genCode(), $('#mpPublic').checked);
$('#mpJoin').onclick = () => { const c = $('#mpCode').value.toUpperCase().replace(/[^A-Z]/g, '').slice(0, 4); if (c.length !== 4) { $('#mpMsg').textContent = 'Room codes are 4 letters.'; return } openLobby(c, false) };
$('#mpQuick').onclick = () => { const net = window.BJNet; if (!net) return; $('#mpMsg').textContent = 'Looking for a room…'; net.start(); const rooms = []; const un2 = net.on('bkr/pub/+', (m, topic) => { if (!m._empty && m.t && Date.now() - m.t < 20000 && m.n < 4) rooms.push({ code: topic.split('/').pop(), m }) });
 setTimeout(() => { un2(); const r = rooms.filter(q => q.code).sort((a, b) => b.m.n - a.m.n)[0]; if (r) openLobby(r.code, true); else openLobby(genCode(), true) }, 1800) };
$('#lobbyStart').onclick = () => { if (mp && mp.host) mp.startGame(0) };
$('#lobbyLeave').onclick = () => { if (mp) mp.leave(); $('#lobby').classList.add('hidden'); toMenu() };
$('#copyCode').onclick = () => { try { navigator.clipboard.writeText(mp ? mp.code : ''); $('#copyCode').textContent = 'Copied' } catch (e) { } };

/* ================= loop ================= */
let last = 0, ambT = 6, radarT = 0, menuA = 0;
function frame(ts) {
 requestAnimationFrame(frame); const dt = Math.min(.05, (ts - last) / 1000 || 0); last = ts; if (document.hidden) return; const t = ts / 1000;
 if (mode === 'play') {
  timeT += dt;
  // move
  let f = (K.w || K.arrowup ? 1 : 0) - (K.s || K.arrowdown ? 1 : 0), r = (K.d ? 1 : 0) - (K.a ? 1 : 0);
  if (K.arrowleft) P.yaw += 2.2 * dt; if (K.arrowright) P.yaw -= 2.2 * dt; // arrows turn to look around if (joy.active) { f = joy.y; r = joy.x }
  const run = (K.shift || runHeld) && P.stam > .02 && (f || r); const sp = run ? 6.3 : 3.4; const l = Math.min(1, Math.hypot(f, r)) || 0; const n = Math.hypot(f, r) || 1;
  const sx = Math.sin(P.yaw), cz = Math.cos(P.yaw); const mx = (-f * sx + r * cz) / n * l, mz = (-f * cz - r * sx) / n * l;
  P.pos.x += mx * sp * dt; P.pos.z += mz * sp * dt; collide(P.pos); collide(P.pos);
  P.stam = Math.max(0, Math.min(1, P.stam + (run ? -dt / 4.5 : dt / 7)));
  P.noise = run ? 20 : l > .1 ? 7 : 2.5;
  if (l > .1) { const was = Math.sin(P.bob); P.bob += dt * sp * 2.2; if (was < 0 && Math.sin(P.bob) >= 0) thud(run ? .25 : .12, 0, 400) }
  if (P.light) { P.batt = Math.max(0, P.batt - dt / (LV.dark ? 140 : 90)); if (P.batt <= 0) { P.light = false; say('The torch is dead.') } }
  flash.intensity = P.light ? 14 * (P.batt < .15 && Math.random() < .2 ? .2 : 1) : 0;
  updateChunks(P.pos.x, P.pos.z); updateLights(P.pos.x, P.pos.z, t);
  // tapes and exit
  for (let i = tapes.length - 1; i >= 0; i--) { const tp = tapes[i]; tp.g.rotation.y += dt; tp.g.position.y = .06 + Math.sin(t * 3 + i) * .02; if (hypot(tp.g.position.x - P.pos.x, tp.g.position.z - P.pos.z) < .9) { if (mp) mp.grab(tp.k); else collectTape(tp.k) } }
  if (exitDoor && hypot(exitDoor.g.position.x - P.pos.x, exitDoor.g.position.z - P.pos.z) < 1) levelDone();
  // radar beeps faster as you get close to a tape or the exit; panned toward it
  const goals = exitDoor ? [exitDoor.g.position] : tapes.map(q => q.g.position); let gd = 1e9, gp = null; for (const g of goals) { const d = hypot(g.x - P.pos.x, g.z - P.pos.z); if (d < gd) { gd = d; gp = g } }
  radarT -= dt; if (gp && radarT <= 0) { radarT = Math.max(.12, Math.min(2.2, gd / 14)); const ang = Math.atan2(gp.x - P.pos.x, gp.z - P.pos.z) - P.yaw - Math.PI; radarSnd(gd < 40 ? 1 : .4, -Math.sin(ang), exitDoor ? 1.3 : 1); $('#sig').style.opacity = 1; setTimeout(() => $('#sig').style.opacity = .25, 90) }
  $('#sigBars').textContent = '▮'.repeat(Math.max(1, 5 - Math.floor(gd / 12))) + '▯'.repeat(Math.min(4, Math.floor(gd / 12)));
  const d = hypot(bj.pos.x - P.pos.x, bj.pos.z - P.pos.z);
  // sound mix: hum, rumble when he's near, chase drone
  if (hum) { const a = A(); hum.g.gain.setTargetAtTime(LV.dark ? .004 : .012, a.currentTime, .3); hum.ng.gain.setTargetAtTime(Math.min(.5, 3 / Math.max(1, d)), a.currentTime, .3); hum.cg.gain.setTargetAtTime(bj.hunt ? .09 : bj.state === 'search' ? .03 : 0, a.currentTime, .4) }
  ambT -= dt; if (ambT <= 0) { ambT = 6 + Math.random() * 10; ambient() }
  $('#vig').style.opacity = bj.hunt ? .9 : Math.max(0, .6 - d / 40); hud();
  // camera
  const bob = l > .1 ? Math.sin(P.bob) * (run ? .07 : .035) : 0;
  cam.position.set(P.pos.x, 1.6 + bob, P.pos.z); cam.rotation.set(P.pitch, P.yaw, bj.hunt ? Math.sin(t * 9) * .01 : 0);
 } else if (mode === 'spec') { specCam(dt) } else if (mode === 'caught') {
  scareT += dt; const dir = V(-Math.sin(P.yaw), 0, -Math.cos(P.yaw)); const to = Math.atan2(bj.pos.x - P.pos.x, bj.pos.z - P.pos.z) + Math.PI; P.yaw += (to - P.yaw) * Math.min(1, dt * 12); P.pitch += (.05 - P.pitch) * Math.min(1, dt * 10);
  const dd = Math.max(.75, 1.4 - scareT * 3); bj.pos.set(P.pos.x - Math.sin(P.yaw) * dd, 0, P.pos.z - Math.cos(P.yaw) * dd); bjm.root.position.set(bj.pos.x, -1.45 + Math.sin(scareT * 40) * .03, bj.pos.z); bjm.root.rotation.y = P.yaw; bjm.arms.forEach((a, i) => a.rotation.x = -1.9 + Math.sin(scareT * 25 + i) * .2);
  cam.position.set(P.pos.x + (Math.random() - .5) * .08, 1.6 + (Math.random() - .5) * .08, P.pos.z); cam.rotation.set(P.pitch, P.yaw, (Math.random() - .5) * .1); flash.intensity = 20;
 } else if (mode === 'menu') { menuA += dt * .08; cam.position.set(C / 2 + Math.sin(menuA) * 3, 1.6, C / 2 + Math.cos(menuA) * 3); cam.rotation.set(0, menuA + Math.PI * .5, 0); updateLights(cam.position.x, cam.position.z, t) }
 if (inGame) { if (!mp || mp.host) { if (mode === 'play' || (mp && mode !== 'menu')) bjAI(dt) } if (mode !== 'caught') bjVisual(dt); if (mp) mp.tick(dt, t) }
 if (mode === 'spec' || mode === 'exiting') { updateChunks(cam.position.x, cam.position.z); updateLights(cam.position.x, cam.position.z, t) }
 renderer.render(scene, cam);
}
// menu backdrop: level 0
seed = 7; levelMats(); scene.fog = new THREE.Fog(LV.fog, LV.fogN, LV.fogF); scene.background = new THREE.Color(LV.fog); hemi.color.set(LV.amb); hemi.intensity = LV.ambI; updateChunks(C / 2, C / 2); bj.pos.set(C / 2 + 9, 0, C / 2 - 1); bjm.root.position.copy(bj.pos); bjm.root.rotation.y = -Math.PI / 2;
$('#loading').classList.add('hidden'); menuUI(); $('#menu').classList.remove('hidden'); requestAnimationFrame(frame);
window.__bk = { get mp() { return mp }, get got() { return got }, get lvI() { return lvI }, P, bj, get mode() { return mode }, get tapes() { return tapes }, get exitDoor() { return exitDoor }, startLevel, sees, collide, wallE, wallS, bfs, cell, levelDone };
