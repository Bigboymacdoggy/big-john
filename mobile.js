/* Phones and tablets: mark the page, keep the home button reachable, and ask to rotate when a game needs it. */
(function () {
 if (!matchMedia('(pointer:coarse)').matches) return;
 const html = document.documentElement; html.classList.add('touchdev');
 const top = document.querySelector('.top'), stage = document.getElementById('stage');
 if (stage) html.classList.add('hasstage');
 // a top bar with only the title and the home button can hide in landscape; a small home button floats instead
 const home = top && top.querySelector('.bjhome');
 if (stage && top && home && !top.querySelector('button, .btn, select, input')) {
  html.classList.add('notop'); const f = document.createElement('a'); f.className = 'bjhome bjfloat'; f.href = home.getAttribute('href') || '../'; f.setAttribute('aria-label', 'Back to Big John'); f.innerHTML = '<img src="../head-icon.png" alt="">'; document.body.appendChild(f);
 }
 const setTop = () => { const h = top && getComputedStyle(top).display !== 'none' ? top.getBoundingClientRect().height : 0; html.style.setProperty('--topH', h + 'px') };
 // some games only work one way round
 const want = document.body.dataset.orient; let ov = null;
 if (want) {
  ov = document.createElement('div'); ov.className = 'rotate-ov' + (want === 'portrait' ? ' port' : '');
  ov.innerHTML = `<div class="ph"></div><div>${want === 'landscape' ? 'Turn your phone sideways to play' : 'Turn your phone upright to play'}</div><a href="../">&larr; Big John</a>`; document.body.appendChild(ov);
 }
 const check = () => { setTop(); if (ov) { const land = innerWidth > innerHeight; ov.classList.toggle('on', want === 'landscape' ? !land : land) } setTimeout(() => dispatchEvent(new Event('resize')), 60) };
 addEventListener('orientationchange', () => setTimeout(check, 200)); let last = innerWidth + 'x' + innerHeight; addEventListener('resize', () => { const k = innerWidth + 'x' + innerHeight; if (k !== last) { last = k; check() } });
 // going full screen also locks the screen the right way round where the phone allows it
 document.addEventListener('fullscreenchange', () => { if (document.fullscreenElement && screen.orientation && screen.orientation.lock) screen.orientation.lock(want || (innerWidth > innerHeight ? 'landscape' : 'portrait')).catch(() => { }) });
 // no long-press menus on game screens
 document.addEventListener('contextmenu', e => { if (e.target.closest && e.target.closest('canvas, #stage, .tb, .joy')) e.preventDefault() });
 if (document.readyState === 'complete') check(); else addEventListener('load', check); check();
})();
