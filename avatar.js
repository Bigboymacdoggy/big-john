/* "Your John": the player's own avatar, shared by every Big John game.
   Saved in localStorage as bj_avatar = {color:'#rrggbb', hat:'none', suit:'none'}.
   BJAvatar.ready(cb)       run cb once the head picture has loaded
   BJAvatar.head()          canvas: your head with your hat (transparent, square)
   BJAvatar.headURL()       same as a data: URL (for CSS / <img>)
   BJAvatar.bust(size)      canvas: head + shoulders + suit (for previews)
   BJAvatar.get()/set(cfg)  read / save the settings
   BJAvatar.onChange(cb)    called after set() */
(function () {
 const KEY = 'bj_avatar';
 const COLORS = [['Big John red', '#c8102e'], ['Pink', '#e0569b'], ['Orange', '#f26b1d'], ['Yellow', '#e8b31a'], ['Lime', '#7cc63a'], ['Green', '#2f9d55'], ['Teal', '#1fa8a0'], ['Blue', '#2f6fd6'], ['Purple', '#7b3fd1'], ['Brown', '#8a5a34'], ['Grey', '#8c8c96'], ['Black', '#2a2a30']];
 const HATS = [['none', 'No hat'], ['tophat', 'Top hat'], ['crown', 'Crown'], ['cap', 'Cap'], ['cowboy', 'Cowboy hat'], ['party', 'Party hat'], ['chef', 'Chef hat'], ['bow', 'Bow'], ['beanie', 'Beanie'], ['halo', 'Halo']];
 const SUITS = [['none', 'Just John'], ['suit', 'Suit and tie'], ['tux', 'Tuxedo'], ['hoodie', 'Hoodie'], ['tracksuit', 'Tracksuit'], ['football', 'Football kit']];
 const DEF = { color: '#c8102e', hat: 'none', suit: 'none' };
 const get = () => { try { return Object.assign({}, DEF, JSON.parse(localStorage.getItem(KEY) || '{}')) } catch (e) { return Object.assign({}, DEF) } };
 const base = (document.currentScript && document.currentScript.src) || location.href;
 const src = new Image(); src.src = new URL('head.png', base).href;
 let ready = false; const waiting = [], listeners = []; let cacheKey = '', cacheHead = null, cacheURL = '';
 src.onload = () => { ready = true; waiting.splice(0).forEach(f => f()) };
 const hexRGB = h => { const n = parseInt(h.slice(1), 16); return [n >> 16, n >> 8 & 255, n & 255] };
 const S = 180;
 /* head picture recoloured; returns the canvas and where the head sits */
 function drawHead(cfg, size = S, headFrac = .64) {
  const c = document.createElement('canvas'); c.width = c.height = size; const g = c.getContext('2d');
  const hw = size * headFrac, hh = hw * src.height / src.width, x = (size - hw) / 2, y = size - hh - size * .01;
  g.drawImage(src, x, y, hw, hh);
  const col = hexRGB(cfg.color);
  if (cfg.color.toLowerCase() !== '#c8102e') {
   const d = g.getImageData(0, 0, size, size), p = d.data;
   for (let i = 0; i < p.length; i += 4) {
    const r = p[i], gg = p[i + 1], b = p[i + 2]; if (!p[i + 3]) continue;
    if (r > 55 && r > gg * 1.6 && r > b * 1.6) { const k = Math.min(1.25, r / 205), hl = Math.max(0, (Math.min(gg, b) - 20) / 235); for (let j = 0; j < 3; j++)p[i + j] = Math.min(255, Math.max(28, col[j]) * k + 255 * hl) }
   }
   g.putImageData(d, 0, 0);
  }
  return { c, g, top: y, x, hw, hh, size };
 }
 function drawHat(s, hat) {
  const { g, top, hw, size } = s, cx = size / 2, u = size / 180; g.lineWidth = 3 * u; g.strokeStyle = '#1d1416'; g.lineJoin = 'round';
  const P = (f) => { g.beginPath(); f(); g.fill(); g.stroke() };
  if (hat === 'tophat') { g.fillStyle = '#18161c'; P(() => g.ellipse(cx, top + 12 * u, hw * .5, 9 * u, 0, 0, 7)); P(() => g.rect(cx - 28 * u, top - 46 * u, 56 * u, 58 * u)); g.fillStyle = '#c8102e'; g.fillRect(cx - 27 * u, top - 2 * u, 54 * u, 10 * u) }
  else if (hat === 'crown') { g.fillStyle = '#f5c518'; P(() => { g.moveTo(cx - 38 * u, top + 14 * u); g.lineTo(cx - 38 * u, top - 22 * u); g.lineTo(cx - 19 * u, top - 4 * u); g.lineTo(cx, top - 30 * u); g.lineTo(cx + 19 * u, top - 4 * u); g.lineTo(cx + 38 * u, top - 22 * u); g.lineTo(cx + 38 * u, top + 14 * u); g.closePath() }); for (const [dx, c] of [[-19, '#e8364f'], [0, '#2f6fd6'], [19, '#3ddc84']]) { g.fillStyle = c; P(() => g.arc(cx + dx * u, top + 4 * u, 4.5 * u, 0, 7)) } }
  else if (hat === 'cap') { g.fillStyle = '#1d4ed8'; P(() => { g.ellipse(cx, top + 16 * u, hw * .46, 26 * u, 0, Math.PI, 0); g.closePath() }); P(() => g.ellipse(cx + hw * .42, top + 15 * u, 26 * u, 7 * u, -.08, 0, 7)); g.fillStyle = '#fff'; g.beginPath(); g.arc(cx, top - 10 * u, 5 * u, 0, 7); g.fill() }
  else if (hat === 'cowboy') { g.fillStyle = '#7a4a25'; P(() => g.ellipse(cx, top + 8 * u, hw * .62, 11 * u, 0, 0, 7)); P(() => { g.moveTo(cx - 30 * u, top + 6 * u); g.quadraticCurveTo(cx - 32 * u, top - 34 * u, cx - 10 * u, top - 30 * u); g.quadraticCurveTo(cx, top - 22 * u, cx + 10 * u, top - 30 * u); g.quadraticCurveTo(cx + 32 * u, top - 34 * u, cx + 30 * u, top + 6 * u); g.closePath() }); g.fillStyle = '#2a1a0e'; g.fillRect(cx - 29 * u, top - 2 * u, 58 * u, 7 * u) }
  else if (hat === 'party') { g.save(); g.beginPath(); g.moveTo(cx - 22 * u, top + 12 * u); g.lineTo(cx + 4 * u, top - 46 * u); g.lineTo(cx + 26 * u, top + 12 * u); g.closePath(); g.clip(); for (let i = 0; i < 8; i++) { g.fillStyle = i % 2 ? '#ff3d7f' : '#ffd23f'; g.fillRect(cx - 30 * u, top - 50 * u + i * 8 * u, 64 * u, 8 * u) } g.restore(); g.beginPath(); g.moveTo(cx - 22 * u, top + 12 * u); g.lineTo(cx + 4 * u, top - 46 * u); g.lineTo(cx + 26 * u, top + 12 * u); g.closePath(); g.stroke(); g.fillStyle = '#fff'; P(() => g.arc(cx + 4 * u, top - 46 * u, 6 * u, 0, 7)) }
  else if (hat === 'chef') { g.fillStyle = '#fff'; P(() => g.rect(cx - 30 * u, top - 4 * u, 60 * u, 18 * u)); g.beginPath(); g.arc(cx - 18 * u, top - 14 * u, 16 * u, 0, 7); g.arc(cx + 18 * u, top - 14 * u, 16 * u, 0, 7); g.arc(cx, top - 24 * u, 18 * u, 0, 7); g.fill(); g.beginPath(); g.arc(cx - 18 * u, top - 14 * u, 16 * u, Math.PI * .55, Math.PI * 1.75); g.stroke(); g.beginPath(); g.arc(cx + 18 * u, top - 14 * u, 16 * u, -Math.PI * .75, Math.PI * .45); g.stroke(); g.beginPath(); g.arc(cx, top - 24 * u, 18 * u, Math.PI * 1.1, Math.PI * 1.9); g.stroke() }
  else if (hat === 'bow') { g.fillStyle = '#ff2f8f'; for (const sx of [-1, 1]) P(() => { g.moveTo(cx, top + 10 * u); g.quadraticCurveTo(cx + sx * 34 * u, top - 26 * u, cx + sx * 40 * u, top + 2 * u); g.quadraticCurveTo(cx + sx * 34 * u, top + 26 * u, cx, top + 10 * u) }); P(() => g.arc(cx, top + 9 * u, 8 * u, 0, 7)) }
  else if (hat === 'beanie') { g.fillStyle = '#e8364f'; P(() => { g.ellipse(cx, top + 18 * u, hw * .5, 34 * u, 0, Math.PI, 0); g.closePath() }); g.fillStyle = '#b0172f'; P(() => g.rect(cx - hw * .5, top + 8 * u, hw, 13 * u)); g.fillStyle = '#fff'; P(() => g.arc(cx, top - 18 * u, 9 * u, 0, 7)) }
  else if (hat === 'halo') { g.strokeStyle = '#ffd84a'; g.lineWidth = 7 * u; g.shadowColor = '#ffe680'; g.shadowBlur = 12 * u; g.beginPath(); g.ellipse(cx, top - 14 * u, hw * .36, 9 * u, 0, 0, 7); g.stroke(); g.shadowBlur = 0 }
 }
 function key(cfg) { return cfg.color + cfg.hat }
 function head() { const cfg = get(); if (!ready) return null; if (key(cfg) !== cacheKey) { const s = drawHead(cfg); drawHat(s, cfg.hat); cacheHead = s.c; cacheURL = s.c.toDataURL('image/png'); cacheKey = key(cfg) } return cacheHead }
 function headURL() { head(); return cacheURL }
 /* head + shoulders + suit, for the avatar page and profile cards */
 function bust(size = 240, cfg = get()) {
  const c = document.createElement('canvas'); c.width = c.height = size; const g = c.getContext('2d'); const u = size / 240;
  const body = cfg.color, cx = size / 2, shY = size * .7;
  const suitCol = { none: body, suit: '#22232b', tux: '#111114', hoodie: shade(body, -40), tracksuit: '#1d3fa8', football: '#ffffff' }[cfg.suit];
  // shoulders / torso
  g.fillStyle = suitCol; g.strokeStyle = '#1d1416'; g.lineWidth = 3 * u;
  g.beginPath(); g.moveTo(cx - 92 * u, size); g.lineTo(cx - 92 * u, shY + 26 * u); g.quadraticCurveTo(cx - 90 * u, shY - 4 * u, cx - 50 * u, shY - 8 * u); g.lineTo(cx + 50 * u, shY - 8 * u); g.quadraticCurveTo(cx + 90 * u, shY - 4 * u, cx + 92 * u, shY + 26 * u); g.lineTo(cx + 92 * u, size); g.closePath(); g.fill(); g.stroke();
  if (cfg.suit === 'suit' || cfg.suit === 'tux') {
   g.fillStyle = '#fff'; g.beginPath(); g.moveTo(cx - 24 * u, shY - 8 * u); g.lineTo(cx + 24 * u, shY - 8 * u); g.lineTo(cx, size); g.closePath(); g.fill();
   g.fillStyle = suitCol; g.beginPath(); g.moveTo(cx - 24 * u, shY - 8 * u); g.lineTo(cx - 6 * u, size * .93); g.lineTo(cx - 36 * u, shY + 30 * u); g.closePath(); g.fill(); g.stroke(); g.beginPath(); g.moveTo(cx + 24 * u, shY - 8 * u); g.lineTo(cx + 6 * u, size * .93); g.lineTo(cx + 36 * u, shY + 30 * u); g.closePath(); g.fill(); g.stroke();
   if (cfg.suit === 'suit') { g.fillStyle = '#c8102e'; g.beginPath(); g.moveTo(cx - 6 * u, shY - 6 * u); g.lineTo(cx + 6 * u, shY - 6 * u); g.lineTo(cx + 8 * u, shY + 44 * u); g.lineTo(cx, shY + 56 * u); g.lineTo(cx - 8 * u, shY + 44 * u); g.closePath(); g.fill() }
   else { g.fillStyle = '#111'; for (const sx of [-1, 1]) { g.beginPath(); g.moveTo(cx, shY); g.lineTo(cx + sx * 16 * u, shY - 8 * u); g.lineTo(cx + sx * 16 * u, shY + 8 * u); g.closePath(); g.fill() } g.beginPath(); g.arc(cx, shY, 4 * u, 0, 7); g.fill() }
  } else if (cfg.suit === 'hoodie') { g.fillStyle = shade(body, -60); g.beginPath(); g.ellipse(cx, shY - 4 * u, 60 * u, 14 * u, 0, 0, 7); g.fill(); g.strokeStyle = '#eee'; g.lineWidth = 3 * u; for (const sx of [-1, 1]) { g.beginPath(); g.moveTo(cx + sx * 12 * u, shY + 4 * u); g.lineTo(cx + sx * 14 * u, shY + 40 * u); g.stroke() } g.fillStyle = shade(body, -55); g.fillRect(cx - 40 * u, size - 34 * u, 80 * u, 30 * u) }
  else if (cfg.suit === 'tracksuit') { g.fillStyle = '#fff'; for (const sx of [-1, 1]) g.fillRect(cx + sx * 78 * u - 4 * u, shY + 10 * u, 8 * u, size - shY); g.strokeStyle = '#ddd'; g.lineWidth = 3 * u; g.beginPath(); g.moveTo(cx, shY - 6 * u); g.lineTo(cx, size); g.stroke() }
  else if (cfg.suit === 'football') { g.fillStyle = '#c8102e'; g.fillRect(cx - 92 * u, shY + 30 * u, 184 * u, 16 * u); g.fillStyle = '#1d1416'; g.font = `900 ${34 * u}px Impact, Arial Black, sans-serif`; g.textAlign = 'center'; g.fillText('10', cx, size - 8 * u) }
  // head on top
  const h = drawHead(cfg, size, .46); drawHat(h, cfg.hat);
  g.drawImage(h.c, 0, -size * .18);
  return c;
 }
 function shade(h, a) { const [r, g, b] = hexRGB(h).map(v => Math.max(0, Math.min(255, v + a))); return `rgb(${r},${g},${b})` }
 /* draw your head (hat included) so the head itself is centred on cx,cy and is w wide */
 function drawOn(ctx, cx, cy, w, rot = 0) { const c = head(); if (!c) return false; const D = w / .64; ctx.save(); ctx.translate(cx, cy); if (rot) ctx.rotate(rot); ctx.drawImage(c, -D / 2, -D * .636, D, D); ctx.restore(); return true }
 window.BJAvatar = {
  COLORS, HATS, SUITS, get, head, headURL, bust, drawOn,
  set(cfg) { const n = Object.assign(get(), cfg); try { localStorage.setItem(KEY, JSON.stringify(n)) } catch (e) { } cacheKey = ''; listeners.forEach(f => f(n)) },
  onChange(f) { listeners.push(f) },
  ready(f) { ready ? f() : waiting.push(f) },
  get isReady() { return ready },
  isDefault() { const c = get(); return c.color.toLowerCase() === '#c8102e' && c.hat === 'none' && c.suit === 'none' }
 };
 addEventListener('storage', e => { if (e.key === KEY) { cacheKey = ''; listeners.forEach(f => f(get())) } });
})();
