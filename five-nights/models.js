/* 3D models for 5 Nights at John's: the animatronic Johns, and the pizzeria. */
import * as THREE from './vendor/three.min.js';
import { RoundedBoxGeometry } from './vendor/three.min.js';

export const CREW = {
 bj:     { name: 'Big John',       body: 0xc8102e, dark: 0x7a0a1c, hat: 'none' },
 party:  { name: 'Jumbo Janice',   body: 0xe0569b, dark: 0x8a2a5c, hat: 'bow', scale: 1.14 },
 chef:   { name: 'Johnny Johnson', body: 0xe8b31a, dark: 0x8f6a0a, hat: 'chef' },
 cowboy: { name: 'Jeff',           body: 0x2f9d55, dark: 0x1a5c31, hat: 'cap' }
};

const hex = n => '#' + n.toString(16).padStart(6, '0');
const texCache = {};
function canvasTex(w, h, draw, key) {
 if (key && texCache[key]) return texCache[key];
 const c = document.createElement('canvas'); c.width = w; c.height = h; const g = c.getContext('2d'); draw(g, w, h);
 const t = new THREE.CanvasTexture(c); t.colorSpace = THREE.SRGBColorSpace; t.anisotropy = 4;
 if (key) texCache[key] = t; return t;
}
function grime(g, w, h, n = 40, a = .18) {
 for (let i = 0; i < n; i++) { g.fillStyle = `rgba(20,10,5,${Math.random() * a})`; g.beginPath(); g.ellipse(Math.random() * w, Math.random() * h, 2 + Math.random() * 14, 2 + Math.random() * 10, Math.random() * 3, 0, 7); g.fill() }
}
/* Faces: normal (smile), creepy (glowing pupils), scream (mouth open, teeth). Returns {map, emissive}. */
function faceTextures(color, mode) {
 const key = color + mode;
 const map = canvasTex(256, 256, (g, w, h) => {
  g.fillStyle = hex(color); g.fillRect(0, 0, w, h);
  const grd = g.createRadialGradient(128, 110, 20, 128, 128, 180); grd.addColorStop(0, 'rgba(255,255,255,.12)'); grd.addColorStop(1, 'rgba(0,0,0,.35)'); g.fillStyle = grd; g.fillRect(0, 0, w, h);
  grime(g, w, h, 30, .2);
  g.fillStyle = '#0b0b0b';
  if (mode === 'scream') {
   g.beginPath(); g.ellipse(84, 96, 26, 34, 0, 0, 7); g.ellipse(172, 96, 26, 34, 0, 0, 7); g.fill();
   g.beginPath(); g.ellipse(128, 190, 70, 52, 0, 0, 7); g.fill();
   g.fillStyle = '#efe6d2';
   for (let i = 0; i < 9; i++) { const x = 66 + i * 15.5; g.beginPath(); g.moveTo(x, 146); g.lineTo(x + 15, 146); g.lineTo(x + 7.5, 168); g.fill(); g.beginPath(); g.moveTo(x, 236); g.lineTo(x + 15, 236); g.lineTo(x + 7.5, 214); g.fill() }
   g.fillStyle = '#ff2a2a'; g.beginPath(); g.arc(84, 98, 6, 0, 7); g.arc(172, 98, 6, 0, 7); g.fill();
  } else {
   g.beginPath(); g.ellipse(88, 100, 16, 24, 0, 0, 7); g.ellipse(168, 100, 16, 24, 0, 0, 7); g.fill();
   g.lineWidth = 12; g.lineCap = 'round'; g.strokeStyle = '#0b0b0b'; g.beginPath();
   g.moveTo(58, 160); g.quadraticCurveTo(128, 236, 200, 150); g.stroke();
   if (mode === 'creepy') { g.fillStyle = '#fff'; g.beginPath(); g.arc(90, 104, 5, 0, 7); g.arc(166, 104, 5, 0, 7); g.fill() }
  }
 }, 'face' + key);
 const emissive = canvasTex(256, 256, (g, w, h) => {
  g.fillStyle = '#000'; g.fillRect(0, 0, w, h);
  if (mode === 'creepy') { g.fillStyle = '#fff'; g.beginPath(); g.arc(90, 104, 6, 0, 7); g.arc(166, 104, 6, 0, 7); g.fill() }
  if (mode === 'scream') { g.fillStyle = '#ff2a2a'; g.beginPath(); g.arc(84, 98, 8, 0, 7); g.arc(172, 98, 8, 0, 7); g.fill() }
 }, 'emi' + mode);
 return { map, emissive };
}
const lam = (c, o = {}) => new THREE.MeshLambertMaterial(Object.assign({ color: c }, o));
const metal = lam(0x6d6f75), metalDark = lam(0x3c3d42);

/* One animatronic John. ~2.3 m tall, feet at y=0, facing +z. */
/* makeJohn(kind) for the crew, or makeJohn('me', {body, dark, hat, suit}) for a custom John */
export function makeJohn(kind, custom) {
 const def = custom || CREW[kind];
 const root = new THREE.Group(); root.name = kind;
 const fur = lam(def.body), furDark = lam(def.dark);
 // legs
 for (const sx of [-1, 1]) {
  const thigh = new THREE.Mesh(new RoundedBoxGeometry(.36, .5, .38, 2, .06), furDark); thigh.position.set(sx * .22, .78, 0); root.add(thigh);
  const knee = new THREE.Mesh(new THREE.CylinderGeometry(.07, .07, .3, 8), metal); knee.rotation.z = Math.PI / 2; knee.position.set(sx * .22, .5, 0); root.add(knee);
  const shin = new THREE.Mesh(new RoundedBoxGeometry(.34, .44, .36, 2, .06), furDark); shin.position.set(sx * .22, .26, 0); root.add(shin);
  const foot = new THREE.Mesh(new RoundedBoxGeometry(.4, .12, .52, 2, .05), metalDark); foot.position.set(sx * .22, .06, .06); root.add(foot);
 }
 // torso + belly
 const hip = new THREE.Mesh(new THREE.CylinderGeometry(.08, .08, .6, 8), metal); hip.rotation.z = Math.PI / 2; hip.position.y = 1.05; root.add(hip);
 const torso = new THREE.Mesh(new RoundedBoxGeometry(.9, .8, .52, 3, .12), fur); torso.position.y = 1.48; root.add(torso);
 const belly = new THREE.Mesh(new RoundedBoxGeometry(.6, .5, .06, 2, .03), lam(0xe9dcc4)); belly.position.set(0, 1.42, .27); root.add(belly);
 // a tear in the suit showing the endoskeleton
 var tear; tear = new THREE.Mesh(new THREE.CircleGeometry(.09, 10), lam(0x111111)); tear.position.set(.28, 1.66, .265); root.add(tear);
 var wire; wire = new THREE.Mesh(new THREE.CylinderGeometry(.012, .012, .2, 5), lam(0xb85c1e)); wire.position.set(.28, 1.6, .27); wire.rotation.z = .4; root.add(wire);
 // arms (shoulder pivots so they can sway)
 const arms = [], armMeshes = [];
 for (const sx of [-1, 1]) {
  const sh = new THREE.Group(); sh.position.set(sx * .55, 1.78, 0); root.add(sh);
  const joint = new THREE.Mesh(new THREE.SphereGeometry(.1, 10, 8), metal); sh.add(joint);
  const up = new THREE.Mesh(new RoundedBoxGeometry(.26, .48, .28, 2, .05), fur); up.position.y = -.3; sh.add(up); armMeshes.push(up);
  const el = new THREE.Mesh(new THREE.SphereGeometry(.07, 8, 6), metal); el.position.y = -.58; sh.add(el);
  const fore = new THREE.Mesh(new RoundedBoxGeometry(.22, .42, .24, 2, .05), fur); fore.position.set(0, -.82, .04); sh.add(fore); armMeshes.push(fore);
  const hand = new THREE.Mesh(new RoundedBoxGeometry(.2, .18, .2, 2, .05), metalDark); hand.position.set(0, -1.08, .06); sh.add(hand);
  sh.rotation.x = -.15; sh.rotation.z = sx * .08; arms.push(sh);
 }
 // neck + head (head is the classic rounded block)
 const neck = new THREE.Mesh(new THREE.CylinderGeometry(.09, .12, .2, 8), metal); neck.position.y = 1.96; root.add(neck);
 const headPivot = new THREE.Group(); headPivot.position.y = 2.02; root.add(headPivot);
 const f = { normal: faceTextures(def.body, 'normal'), creepy: faceTextures(def.body, 'creepy'), scream: faceTextures(def.body, 'scream') };
 const faceMat = new THREE.MeshLambertMaterial({ map: f.normal.map, emissive: 0xffffff, emissiveMap: f.normal.emissive, emissiveIntensity: 1 });
 const head = new THREE.Mesh(new RoundedBoxGeometry(.78, .66, .7, 4, .2), [fur, fur, fur, fur, faceMat, fur]); head.position.y = .36; headPivot.add(head);
 // hats
 if (def.hat === 'bow') {
  const pink = lam(0xff2f8f);
  for (const sx of [-1, 1]) { const loop = new THREE.Mesh(new THREE.SphereGeometry(.17, 12, 10), pink); loop.scale.set(1.2, .8, .5); loop.position.set(sx * .17, .78, -.02); loop.rotation.z = sx * .35; headPivot.add(loop) }
  const knot = new THREE.Mesh(new THREE.SphereGeometry(.08, 10, 8), pink); knot.position.set(0, .76, 0); headPivot.add(knot);
  // lipstick smile marks and lashes make her look extra unsettling
  const lash = lam(0x111111); for (const sx of [-1, 1]) for (let i = 0; i < 3; i++) { const l = new THREE.Mesh(new THREE.BoxGeometry(.012, .07, .012), lash); l.position.set(sx * (.12 + i * .03), .55, .356); l.rotation.z = sx * (-.4 + i * .3); headPivot.add(l) }
 } else if (def.hat === 'cap') {
  const capM = lam(0x1d4ed8); const crown = new THREE.Mesh(new THREE.SphereGeometry(.45, 20, 12, 0, Math.PI * 2, 0, Math.PI / 2), capM); crown.position.y = .64; crown.scale.set(.95, .5, .88); headPivot.add(crown);
  const brim = new THREE.Mesh(new THREE.CylinderGeometry(.24, .24, .03, 16, 1, false, 0, Math.PI), capM); brim.position.set(0, .68, -.42); brim.rotation.y = Math.PI / 2; brim.scale.set(1, 1, 1.4); headPivot.add(brim);
  const btn = new THREE.Mesh(new THREE.SphereGeometry(.04, 8, 6), lam(0xffffff)); btn.position.y = .91; headPivot.add(btn);
 } else if (def.hat === 'party') {
  const t = canvasTex(64, 64, (g) => { g.fillStyle = '#ffd23f'; g.fillRect(0, 0, 64, 64); g.fillStyle = '#ff3d7f'; for (let i = 0; i < 8; i++) g.fillRect(0, i * 8, 64, 4) }, 'partyhat');
  const hat = new THREE.Mesh(new THREE.ConeGeometry(.22, .5, 16), lam(0xffffff, { map: t })); hat.position.set(.08, .93, 0); hat.rotation.z = -.18; headPivot.add(hat);
  const pom = new THREE.Mesh(new THREE.SphereGeometry(.06, 8, 6), lam(0xffffff)); pom.position.set(.13, 1.18, 0); headPivot.add(pom);
 } else if (def.hat === 'chef') {
  const band = new THREE.Mesh(new THREE.CylinderGeometry(.3, .3, .18, 16), lam(0xf4f1ea)); band.position.y = .78; headPivot.add(band);
  for (const [x, z] of [[-.12, 0], [.12, 0], [0, .1], [0, -.1], [0, 0]]) { const p = new THREE.Mesh(new THREE.SphereGeometry(.2, 12, 10), lam(0xf8f6f0)); p.position.set(x, 1.0, z); headPivot.add(p) }
  // holds a pizza
  const pizza = new THREE.Group(); const base = new THREE.Mesh(new THREE.CylinderGeometry(.26, .26, .03, 20), lam(0xd9a05b)); pizza.add(base);
  const top = new THREE.Mesh(new THREE.CylinderGeometry(.22, .22, .035, 20), lam(0xc0392b)); top.position.y = .005; pizza.add(top);
  for (let i = 0; i < 6; i++) { const pp = new THREE.Mesh(new THREE.CylinderGeometry(.035, .035, .04, 8), lam(0x8e1b1b)); const a = i / 6 * 6.28; pp.position.set(Math.cos(a) * .12, .01, Math.sin(a) * .12); pizza.add(pp) }
  pizza.position.set(0, -1.1, .2); pizza.rotation.x = .3; arms[1].add(pizza); arms[1].rotation.x = -.9;
 } else if (def.hat === 'cowboy') {
  const brim = new THREE.Mesh(new THREE.CylinderGeometry(.52, .52, .04, 20), lam(0x6b4423)); brim.position.y = .72; brim.scale.z = .85; headPivot.add(brim);
  const crown = new THREE.Mesh(new THREE.CylinderGeometry(.26, .3, .32, 16), lam(0x6b4423)); crown.position.y = .9; headPivot.add(crown);
  const bandc = new THREE.Mesh(new THREE.CylinderGeometry(.305, .305, .06, 16), lam(0x2a1a0e)); bandc.position.y = .78; headPivot.add(bandc);
 } else if (def.hat === 'tophat') {
  const blk = lam(0x18161c); const brim = new THREE.Mesh(new THREE.CylinderGeometry(.5, .5, .04, 24), blk); brim.position.y = .7; headPivot.add(brim);
  const crown = new THREE.Mesh(new THREE.CylinderGeometry(.3, .3, .5, 24), blk); crown.position.y = .96; headPivot.add(crown);
  const band = new THREE.Mesh(new THREE.CylinderGeometry(.305, .305, .1, 24), lam(0xc8102e)); band.position.y = .77; headPivot.add(band);
 } else if (def.hat === 'crown') {
  const gold = lam(0xf5c518, { emissive: 0x3a2a00 }); const ring = new THREE.Mesh(new THREE.CylinderGeometry(.34, .34, .16, 20, 1, true), gold); ring.position.y = .76; headPivot.add(ring);
  for (let i = 0; i < 6; i++) { const a = i / 6 * 6.283, sp = new THREE.Mesh(new THREE.ConeGeometry(.07, .2, 6), gold); sp.position.set(Math.cos(a) * .32, .93, Math.sin(a) * .32); headPivot.add(sp); const gem = new THREE.Mesh(new THREE.SphereGeometry(.035, 8, 6), lam([0xe8364f, 0x2f6fd6, 0x3ddc84][i % 3])); gem.position.set(Math.cos(a) * .345, .76, Math.sin(a) * .345); headPivot.add(gem) }
 } else if (def.hat === 'beanie') {
  const knit = lam(0xe8364f); const top = new THREE.Mesh(new THREE.SphereGeometry(.42, 20, 12, 0, 6.283, 0, Math.PI / 2), knit); top.position.y = .62; top.scale.set(1, .7, .92); headPivot.add(top);
  const cuff = new THREE.Mesh(new THREE.CylinderGeometry(.43, .43, .14, 20), lam(0xb0172f)); cuff.position.y = .66; cuff.scale.z = .92; headPivot.add(cuff);
  const pom = new THREE.Mesh(new THREE.SphereGeometry(.1, 10, 8), lam(0xffffff)); pom.position.y = .98; headPivot.add(pom);
 } else if (def.hat === 'halo') {
  const halo = new THREE.Mesh(new THREE.TorusGeometry(.3, .04, 8, 28), new THREE.MeshBasicMaterial({ color: 0xffe066 })); halo.rotation.x = Math.PI / 2; halo.position.y = 1.0; headPivot.add(halo);
 }
 if ((!def.hat || def.hat === 'none' || !['bow', 'party', 'chef', 'cowboy', 'cap'].includes(def.hat) || custom) && (!def.suit || def.suit === 'none')) {
  const bow = new THREE.Group();
  for (const sx of [-1, 1]) { const w = new THREE.Mesh(new THREE.ConeGeometry(.1, .2, 4), lam(0x111111)); w.rotation.z = sx * Math.PI / 2; w.position.x = sx * .1; bow.add(w) }
  bow.position.set(0, 1.86, .28); if (def.hat === 'none' || !def.hat || custom) root.add(bow);
 }
 // suits
 if (def.suit && def.suit !== 'none') {
  const sc = { suit: 0x22232b, tux: 0x111114, hoodie: new THREE.Color(def.body).multiplyScalar(.6).getHex(), tracksuit: 0x1d3fa8, football: 0xffffff }[def.suit];
  const sm = lam(sc); torso.material = sm; armMeshes.forEach(m => m.material = sm); belly.visible = false; tear.visible = false; wire.visible = false;
  if (def.suit === 'suit' || def.suit === 'tux') {
   const shirt = new THREE.Mesh(new THREE.BoxGeometry(.26, .5, .02), lam(0xffffff)); shirt.position.set(0, 1.62, .265); root.add(shirt);
   for (const sx of [-1, 1]) { const lap = new THREE.Mesh(new THREE.BoxGeometry(.12, .42, .03), sm); lap.position.set(sx * .16, 1.62, .27); lap.rotation.z = sx * .25; root.add(lap) }
   if (def.suit === 'suit') { const tie = new THREE.Mesh(new THREE.BoxGeometry(.08, .38, .03), lam(0xc8102e)); tie.position.set(0, 1.6, .28); root.add(tie) }
   else { for (const sx of [-1, 1]) { const w = new THREE.Mesh(new THREE.ConeGeometry(.07, .14, 4), lam(0x111111)); w.rotation.z = sx * Math.PI / 2; w.position.set(sx * .07, 1.82, .29); root.add(w) } }
  } else if (def.suit === 'hoodie') {
   const hood = new THREE.Mesh(new THREE.TorusGeometry(.3, .1, 8, 20), sm); hood.position.set(0, 1.9, -.05); hood.rotation.x = Math.PI / 2.4; root.add(hood);
   const pocket = new THREE.Mesh(new THREE.BoxGeometry(.5, .18, .03), lam(new THREE.Color(sc).multiplyScalar(.8).getHex())); pocket.position.set(0, 1.25, .27); root.add(pocket);
   for (const sx of [-1, 1]) { const st = new THREE.Mesh(new THREE.CylinderGeometry(.012, .012, .3, 5), lam(0xeeeeee)); st.position.set(sx * .08, 1.7, .28); root.add(st) }
  } else if (def.suit === 'tracksuit') {
   armMeshes.forEach(m => { const st = new THREE.Mesh(new THREE.BoxGeometry(.04, .44, .3), lam(0xffffff)); st.position.copy(m.position); st.position.x += .12; m.parent.add(st) });
   const zip = new THREE.Mesh(new THREE.BoxGeometry(.03, .78, .03), lam(0xdddddd)); zip.position.set(0, 1.48, .27); root.add(zip);
  } else if (def.suit === 'football') {
   const band = new THREE.Mesh(new THREE.BoxGeometry(.92, .14, .54), lam(0xc8102e)); band.position.y = 1.62; root.add(band);
  }
 }
 if (def.scale) root.scale.setScalar(def.scale);
 root.traverse(o => { if (o.isMesh) { o.castShadow = false; o.receiveShadow = false } });
 return {
  root, head: headPivot, arms, kind,
  face(mode) { const t = f[mode] || f.normal; faceMat.map = t.map; faceMat.emissiveMap = t.emissive; faceMat.needsUpdate = true },
  twitch(t) { headPivot.rotation.z = Math.sin(t * 13) * .02; },
 };
}
/* Spare head on a shelf */
export function spareHead(kind) {
 const def = CREW[kind]; const t = faceTextures(def.body, Math.random() < .5 ? 'creepy' : 'normal');
 const m = new THREE.MeshLambertMaterial({ map: t.map, emissive: 0xffffff, emissiveMap: t.emissive });
 const fur = lam(def.body);
 return new THREE.Mesh(new RoundedBoxGeometry(.78, .66, .7, 3, .2), [fur, fur, fur, fur, m, fur]);
}

/* ---------- the pizzeria ---------- */
export function textTex(lines, o = {}) {
 return canvasTex(o.w || 512, o.h || 256, (g, w, h) => {
  g.fillStyle = o.bg || '#e8e0d0'; g.fillRect(0, 0, w, h); if (o.grime !== false) grime(g, w, h, 25, .15);
  g.textAlign = 'center'; g.textBaseline = 'middle';
  lines.forEach((l, i) => { g.fillStyle = l.c || '#c8102e'; g.font = `${l.w || 900} ${l.s || 60}px ${l.f || 'Impact, Arial Black, sans-serif'}`; g.fillText(l.t, w / 2, (h / (lines.length + 1)) * (i + 1)) })
 });
}
function checker(a, b, n) {
 const t = canvasTex(256, 256, (g) => { const s = 256 / n; for (let y = 0; y < n; y++)for (let x = 0; x < n; x++) { g.fillStyle = (x + y) % 2 ? a : b; g.fillRect(x * s, y * s, s, s) } grime(g, 256, 256, 30, .25) }, 'chk' + a + b + n);
 t.wrapS = t.wrapT = THREE.RepeatWrapping; return t;
}
function wallTex(top, bottom, stripe) {
 const t = canvasTex(256, 256, (g) => {
  g.fillStyle = top; g.fillRect(0, 0, 256, 256); g.fillStyle = bottom; g.fillRect(0, 150, 256, 106);
  g.fillStyle = stripe; g.fillRect(0, 142, 256, 10); for (let x = 0; x < 256; x += 32) { g.fillRect(x, 160, 16, 16); g.fillRect(x + 16, 176, 16, 16) }
  grime(g, 256, 256, 50, .2);
 }, 'wall' + top + bottom); t.wrapS = THREE.RepeatWrapping; return t;
}
export function buildPizzeria(scene) {
 const H = 3.2;
 const floorT = checker('#151515', '#d8d2c4', 8); floorT.repeat.set(30, 30);
 const floor = new THREE.Mesh(new THREE.PlaneGeometry(60, 60), lam(0xffffff, { map: floorT })); floor.rotation.x = -Math.PI / 2; floor.position.set(0, 0, -14); scene.add(floor);
 const ceil = new THREE.Mesh(new THREE.PlaneGeometry(60, 60), lam(0x1a1618)); ceil.rotation.x = Math.PI / 2; ceil.position.set(0, H, -14); scene.add(ceil);
 const wt = wallTex('#3b3440', '#262028', '#c8102e');
 const wallMat = len => { const t = wt.clone(); t.needsUpdate = true; t.repeat.set(Math.max(1, Math.round(len / 2.5)), 1); return lam(0xffffff, { map: t }) };
 // wall along x or z with door gaps
 function wall(x1, z1, x2, z2, gaps = [], h = H, gh = 2.5) {
  const alongX = z1 === z2; const a = alongX ? Math.min(x1, x2) : Math.min(z1, z2), b = alongX ? Math.max(x1, x2) : Math.max(z1, z2);
  const segs = []; let cur = a; for (const [g1, g2] of gaps.sort((p, q) => p[0] - q[0])) { if (g1 > cur) segs.push([cur, g1, 0, h]); segs.push([g1, g2, gh, h]); cur = g2 } if (cur < b) segs.push([cur, b, 0, h]);
  for (const [s1, s2, y1, y2] of segs) {
   const len = s2 - s1, hh = y2 - y1; if (len <= 0 || hh <= 0) continue;
   const m = new THREE.Mesh(new THREE.BoxGeometry(alongX ? len : .2, hh, alongX ? .2 : len), wallMat(len));
   if (alongX) m.position.set((s1 + s2) / 2, y1 + hh / 2, z1); else m.position.set(x1, y1 + hh / 2, (s1 + s2) / 2);
   scene.add(m);
  }
 }
 // office
 wall(-3, -2, 3, -2, [[-1.2, 1.2]], H, 1.1); // window to the dark (lower part solid)
 wall(-3, 3, 3, 3); wall(-3, -2, -3, 3, [[-.9, .9]]); wall(3, -2, 3, 3, [[-.9, .9]]);
 // corridors
 wall(-6, -14, -6, 3); wall(-6, 3, -3, 3); wall(-3, -14, -3, -2);
 wall(6, -14, 6, 3); wall(3, 3, 6, 3); wall(3, -14, 3, -2);
 // dining
 wall(-10, -14, 10, -14, [[-6, -3], [3, 6]]); wall(-10, -30, 10, -30);
 wall(-10, -30, -10, -14, [[-28, -24.5], [-19, -15.5]]); wall(10, -30, 10, -14, [[-28, -24.5]]);
 // backstage, party room, kitchen
 wall(-18, -30, -10, -30); wall(-18, -30, -18, -22); wall(-18, -22, -10, -22);
 wall(-18, -21, -10, -21); wall(-18, -21, -18, -13); wall(-18, -13, -10, -13);
 wall(10, -30, 18, -30); wall(18, -30, 18, -22); wall(10, -22, 18, -22);
 const add = (geo, mat, x, y, z, ry = 0) => { const m = new THREE.Mesh(geo, mat); m.position.set(x, y, z); m.rotation.y = ry; scene.add(m); return m };
 const wood = lam(0x5a3d2a), woodDark = lam(0x3e2a1d), cloth = lam(0xeeeeee), red = lam(0x8a0d1e), steel = lam(0x7d8088);
 // stage
 add(new THREE.BoxGeometry(12, .8, 4), wood, 0, .4, -28);
 add(new THREE.BoxGeometry(12.4, .12, 4.2), lam(0x2a1a10), 0, .82, -28);
 for (const sx of [-1, 1]) for (let i = 0; i < 5; i++) add(new THREE.BoxGeometry(.4, 3.2, .3), red, sx * (6.3 - i * .35), 1.6, -29.6 + i * .05);
 add(new THREE.BoxGeometry(12, .6, .3), red, 0, 2.9, -29.5);
 const sign = add(new THREE.PlaneGeometry(6, 1.2), lam(0xffffff, { map: textTex([{ t: "BIG JOHN'S PIZZERIA", s: 62 }], { bg: '#1d1416', grime: true }) }), 0, 2.3, -29.8);
 sign.material.emissive = new THREE.Color(0x331111);
 for (const x of [-4, 0, 4]) { const st = add(new THREE.CylinderGeometry(.05, .05, .5, 6), metalDark, x, 2.9, -26.5) }
 // dining tables with party hats and plates
 for (let r = 0; r < 3; r++) for (const x of [-6, 0, 6]) {
  const z = -24 + r * 3.2; add(new THREE.BoxGeometry(3.6, .08, 1.3), cloth, x, .78, z); add(new THREE.BoxGeometry(3.4, .76, .1), woodDark, x, .38, z);
  for (let k = 0; k < 4; k++) { const px = x - 1.3 + k * .86; add(new THREE.CylinderGeometry(.16, .16, .02, 12), lam(0xffffff), px, .83, z + .35); const ph = add(new THREE.ConeGeometry(.09, .22, 10), lam([0xff3d7f, 0x3dd1ff, 0xffd23f, 0x7cff6b][(k + r) % 4]), px, .94, z - .3); ph.rotation.z = (Math.random() - .5) * .8 }
  for (const sz of [-1, 1]) add(new THREE.BoxGeometry(3.4, .45, .4), lam(0x8a1b2b), x, .22, z + sz * 1.0);
 }
 // posters & drawings
 const poster = (lines, x, y, z, ry, w = 1.4, h = 1.9, o = {}) => add(new THREE.PlaneGeometry(w, h), lam(0xffffff, { map: textTex(lines, Object.assign({ w: 256, h: 348 }, o)) }), x, y, z, ry);
 poster([{ t: 'CELEBRATE!', s: 44 }, { t: 'with', s: 30, c: '#333' }, { t: 'BIG JOHN', s: 48 }], -9.88, 1.7, -17, Math.PI / 2);
 poster([{ t: 'PIZZA', s: 54 }, { t: 'PARTY', s: 54 }, { t: 'EVERY NIGHT', s: 26, c: '#333' }], 9.88, 1.7, -17, -Math.PI / 2);
 poster([{ t: 'DON’T', s: 50 }, { t: 'LEAVE', s: 50 }, { t: 'THE OFFICE', s: 30, c: '#333' }], -5.88, 1.7, -8, Math.PI / 2);
 poster([{ t: 'SMILE', s: 56 }, { t: 'FOR THE', s: 30, c: '#333' }, { t: 'CAMERAS', s: 46 }], 5.88, 1.7, -8, -Math.PI / 2);
 for (let i = 0; i < 6; i++) { const d = add(new THREE.PlaneGeometry(.5, .4), lam(0xffffff, { map: textTex([{ t: ['JOHN', 'PIZZA!', 'BIG J', ':)', 'HELP', 'FUN!'][i], s: 70, c: ['#c8102e', '#2f6fd6', '#2f9d55', '#e8b31a', '#111', '#c8102e'][i], f: 'Comic Sans MS, cursive' }], { w: 256, h: 200, bg: '#fafafa' }) }), -3.12, 1.4 + (i % 2) * .5, -6 - i * .9, -Math.PI / 2); d.rotation.z = (Math.random() - .5) * .2 }
 // kitchen
 for (let i = 0; i < 3; i++) add(new THREE.BoxGeometry(2.4, .95, .8), steel, 11.8 + i * 2.6, .47, -29.4);
 const oven = add(new THREE.BoxGeometry(2, 1.6, 1), lam(0x333333), 16.8, .8, -25);
 const ovenGlow = add(new THREE.PlaneGeometry(1.2, .5), new THREE.MeshBasicMaterial({ color: 0xff6a1a }), 16.29, .8, -25, -Math.PI / 2);
 for (let i = 0; i < 6; i++) add(new THREE.BoxGeometry(.6, .06, .6), lam(0xd9c39a), 12 + Math.random() * 2, .98 + i * .06, -24 + Math.random() * .2);
 // backstage: shelves with spare heads
 for (let s = 0; s < 3; s++) { add(new THREE.BoxGeometry(5, .08, .9), woodDark, -14, .6 + s * .9, -29.4) }
 const kinds = ['bj', 'party', 'chef', 'cowboy'];
 for (let s = 0; s < 3; s++) for (let i = 0; i < 5; i++) { const h = spareHead(kinds[(s + i) % 4]); h.scale.setScalar(.55); h.position.set(-16 + i * 1, .85 + s * .9, -29.2); h.rotation.y = (Math.random() - .5) * .5; scene.add(h) }
 add(new THREE.BoxGeometry(1.6, .9, 1.6), woodDark, -11.5, .45, -24); // crate
 // party room: little stage with curtain and sign
 add(new THREE.BoxGeometry(4, .5, 3), wood, -16, .25, -17);
 const curtL = add(new THREE.BoxGeometry(2.1, 2.6, .15), lam(0x4b1f6b), -17, 1.8, -15.6), curtR = add(new THREE.BoxGeometry(2.1, 2.6, .15), lam(0x4b1f6b), -15, 1.8, -15.6);
 add(new THREE.PlaneGeometry(1.8, .7), lam(0xffffff, { map: textTex([{ t: 'SORRY!', s: 70 }, { t: 'OUT OF ORDER', s: 40, c: '#111' }], { w: 512, h: 200, bg: '#ffe14a' }) }), -16, 3.0, -15.5);
 for (let i = 0; i < 10; i++) { const st = add(new THREE.OctahedronGeometry(.12), lam(0xffd23f), -17.8 + Math.random() * 7.6, 2.4 + Math.random() * .6, -20.8 + Math.random() * .1) }
 // office
 add(new THREE.BoxGeometry(3.2, .08, 1.1), wood, 0, .9, -.9);
 add(new THREE.BoxGeometry(3.1, .86, .1), woodDark, 0, .45, -1.4);
 const monitor = add(new THREE.BoxGeometry(.8, .55, .45), lam(0x222222), -.8, 1.22, -1.1); const screen = add(new THREE.PlaneGeometry(.66, .42), new THREE.MeshBasicMaterial({ color: 0x0c2a1a }), -.8, 1.24, -.87);
 const monitor2 = add(new THREE.BoxGeometry(.6, .45, .4), lam(0x222222), -.15, 1.16, -1.15);
 const fanBase = add(new THREE.CylinderGeometry(.1, .14, .08, 12), lam(0x2a2a2a), .9, .98, -1); add(new THREE.CylinderGeometry(.025, .025, .35, 6), lam(0x2a2a2a), .9, 1.15, -1);
 const fan = new THREE.Group(); fan.position.set(.9, 1.38, -.95); scene.add(fan);
 const cage = new THREE.Mesh(new THREE.TorusGeometry(.22, .015, 6, 20), lam(0x555555)); fan.add(cage);
 const blades = new THREE.Group(); fan.add(blades); for (let i = 0; i < 3; i++) { const b = new THREE.Mesh(new THREE.BoxGeometry(.05, .19, .01), lam(0x777777)); b.position.y = .1; const p = new THREE.Group(); p.rotation.z = i * 2.094; p.add(b); blades.add(p) }
 add(new THREE.BoxGeometry(.5, .06, .5), lam(0xd9c39a), .3, .97, -.7, .3);
 add(new THREE.CylinderGeometry(.05, .04, .16, 10), lam(0xc8102e), 1.35, 1.02, -.7);
 poster([{ t: 'BIG JOHN', s: 46 }, { t: '& FRIENDS', s: 34, c: '#333' }, { t: 'LIVE!', s: 60 }], -2.2, 1.9, -1.88, 0, 1, 1.35);
 poster([{ t: 'EMPLOYEE', s: 40 }, { t: 'OF THE', s: 30, c: '#333' }, { t: 'MONTH', s: 44 }, { t: '???', s: 40, c: '#333' }], 2.2, 1.9, -1.88, 0, .9, 1.2);
 // the dark window in the office
 const glass = add(new THREE.PlaneGeometry(2.4, 1.4), new THREE.MeshBasicMaterial({ color: 0x05080a, transparent: true, opacity: .8 }), 0, 1.8, -2.09);
 // door shutters
 const shutterMat = lam(0x55595f, { map: canvasTex(64, 256, (g) => { g.fillStyle = '#5a5e64'; g.fillRect(0, 0, 64, 256); g.fillStyle = '#3c3f44'; for (let y = 0; y < 256; y += 24) g.fillRect(0, y, 64, 5); g.fillStyle = '#c8b11a'; for (let x = -64; x < 64; x += 16) { g.save(); g.translate(x, 230); g.rotate(-.6); g.fillRect(0, 0, 8, 60); g.restore() } }, 'shutter') });
 const doorL = add(new THREE.BoxGeometry(.12, 2.5, 1.85), shutterMat, -2.92, 3.7, 0), doorR = add(new THREE.BoxGeometry(.12, 2.5, 1.85), shutterMat, 2.92, 3.7, 0);
 return { fan: blades, doorL, doorR, ovenGlow, screen, curtL, curtR };
}
