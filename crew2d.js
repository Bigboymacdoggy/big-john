/* Big John's crew in 2D: Big John's own head, recoloured, with a hat on.
   BJCrew.ready(cb) runs cb once the sprites are made. BJCrew.get(kind) returns a canvas (square, transparent).
   Kinds: bj, party (Jumbo Janice), chef (Johnny Johnson), cowboy (Jeff), partyhat (Party John), scared, scaredFlash. */
(function () {
 const CREW = {
  bj: { col: null, hat: null, name: 'Big John' },
  party: { col: [224, 86, 155], hat: 'bow', name: 'Jumbo Janice' },
  chef: { col: [232, 179, 26], hat: 'chef', name: 'Johnny Johnson' },
  cowboy: { col: [47, 157, 85], hat: 'cap', name: 'Jeff' },
  partyhat: { col: [47, 111, 214], hat: 'party', name: 'Party John' },
  scared: { col: [59, 70, 214], hat: null },
  scaredFlash: { col: [235, 235, 245], hat: null }
 };
 const S = 180; // sprite size
 const src = new Image(); const base = (document.currentScript && document.currentScript.src) || location.href;
 src.src = new URL('head.png', base).href;
 const sprites = {}; let ready = false; const waiting = [];
 function recolour(col) {
  const c = document.createElement('canvas'); c.width = c.height = S; const g = c.getContext('2d');
  // head sits in the lower part so a hat fits on top
  const hw = S * .64, hh = hw * src.height / src.width, x = (S - hw) / 2, y = S - hh - 2;
  g.drawImage(src, x, y, hw, hh);
  if (col) {
   const d = g.getImageData(0, 0, S, S), p = d.data;
   for (let i = 0; i < p.length; i += 4) {
    const r = p[i], gg = p[i + 1], b = p[i + 2], a = p[i + 3]; if (!a) continue;
    if (r > 55 && r > gg * 1.6 && r > b * 1.6) { // red skin: keep its shading, change its colour
     const k = Math.min(1.25, r / 205), hl = Math.max(0, (Math.min(gg, b) - 20) / 235); // highlights stay light
     p[i] = Math.min(255, col[0] * k + 255 * hl); p[i + 1] = Math.min(255, col[1] * k + 255 * hl); p[i + 2] = Math.min(255, col[2] * k + 255 * hl);
    }
   }
   g.putImageData(d, 0, 0);
  }
  return { c, g, top: y, x, hw };
 }
 function hat(s, kind) {
  const { g, top, x, hw } = s, cx = S / 2;
  g.lineWidth = 3; g.strokeStyle = '#1d1416';
  if (kind === 'bow') { // big pink bow on top
   g.fillStyle = '#ff2f8f';
   for (const sx of [-1, 1]) { g.beginPath(); g.moveTo(cx, top + 10); g.quadraticCurveTo(cx + sx * 34, top - 26, cx + sx * 40, top + 2); g.quadraticCurveTo(cx + sx * 34, top + 26, cx, top + 10); g.fill(); g.stroke() }
   g.beginPath(); g.arc(cx, top + 9, 8, 0, 7); g.fill(); g.stroke();
  } else if (kind === 'chef') { // tall white chef hat
   g.fillStyle = '#ffffff'; g.beginPath(); g.rect(cx - 30, top - 4, 60, 18); g.fill(); g.stroke();
   g.beginPath(); g.arc(cx - 18, top - 14, 16, 0, 7); g.arc(cx + 18, top - 14, 16, 0, 7); g.arc(cx, top - 24, 18, 0, 7); g.fill();
   g.beginPath(); g.arc(cx - 18, top - 14, 16, Math.PI * .55, Math.PI * 1.75); g.stroke(); g.beginPath(); g.arc(cx + 18, top - 14, 16, -Math.PI * .75, Math.PI * .45); g.stroke(); g.beginPath(); g.arc(cx, top - 24, 18, Math.PI * 1.1, Math.PI * 1.9); g.stroke();
  } else if (kind === 'cap') { // blue cap with a peak
   g.fillStyle = '#1d4ed8'; g.beginPath(); g.ellipse(cx, top + 16, hw * .46, 26, 0, Math.PI, 0); g.closePath(); g.fill(); g.stroke();
   g.beginPath(); g.ellipse(cx + hw * .42, top + 15, 26, 7, -.08, 0, 7); g.fill(); g.stroke();
   g.fillStyle = '#fff'; g.beginPath(); g.arc(cx, top - 10, 5, 0, 7); g.fill();
  } else if (kind === 'party') { // striped party hat
   g.save(); g.beginPath(); g.moveTo(cx - 22, top + 12); g.lineTo(cx + 4, top - 46); g.lineTo(cx + 26, top + 12); g.closePath(); g.clip();
   for (let i = 0; i < 8; i++) { g.fillStyle = i % 2 ? '#ff3d7f' : '#ffd23f'; g.fillRect(cx - 30, top - 50 + i * 8, 64, 8) } g.restore();
   g.beginPath(); g.moveTo(cx - 22, top + 12); g.lineTo(cx + 4, top - 46); g.lineTo(cx + 26, top + 12); g.closePath(); g.stroke();
   g.fillStyle = '#fff'; g.beginPath(); g.arc(cx + 4, top - 48, 7, 0, 7); g.fill(); g.stroke();
  }
 }
 function scaredFace(s, flash) { // worried wobbly mouth + small eyes over the recoloured head
  const { g, top, hw } = s, cx = S / 2, faceY = top + (S - top) * .5;
  g.fillStyle = flash ? '#c8102e' : '#ffd0d8'; g.strokeStyle = g.fillStyle; g.lineWidth = 5;
  g.beginPath(); g.moveTo(cx - 30, faceY + 22); for (let k = 0; k < 6; k++) g.lineTo(cx - 30 + (k + 1) * 10, faceY + (k % 2 ? 22 : 30)); g.stroke();
 }
 function build() {
  for (const [k, d] of Object.entries(CREW)) { const s = recolour(d.col); if (d.hat) hat(s, d.hat); if (k === 'scared' || k === 'scaredFlash') scaredFace(s, k === 'scaredFlash'); sprites[k] = s.c }
  ready = true; waiting.splice(0).forEach(f => f());
 }
 src.onload = build;
 window.BJCrew = { CREW, get: k => sprites[k], ready: f => ready ? f() : waiting.push(f), get isReady() { return ready } };
})();
