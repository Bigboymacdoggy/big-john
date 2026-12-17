/* Shared bits for the 3D Big John games: renderer, your own John, sounds, storage. */
import * as THREE from './five-nights/vendor/three.min.js';
import { makeJohn } from './five-nights/models.js';
export { THREE, makeJohn };
export const $ = s => document.querySelector(s);
export const LS = { get(k, d) { try { const v = localStorage.getItem(k); return v == null ? d : JSON.parse(v) } catch (e) { return d } }, set(k, v) { try { localStorage.setItem(k, JSON.stringify(v)) } catch (e) { } } };
export const mobile = matchMedia('(pointer:coarse)').matches;
export function needWebGL(msgEl) { const tc = document.createElement('canvas'); if (!(tc.getContext('webgl2') || tc.getContext('webgl'))) { if (msgEl) msgEl.textContent = 'This game needs 3D graphics (WebGL), which is turned off in this browser. Try Chrome, Safari or Edge.'; throw new Error('No WebGL') } }
export function makeRenderer(canvas, stage) {
 const r = new THREE.WebGLRenderer({ canvas, antialias: !mobile }); r.setPixelRatio(Math.min(devicePixelRatio || 1, mobile ? 1.25 : 1.75)); r.outputColorSpace = THREE.SRGBColorSpace;
 const cams = []; const fit = () => { const b = stage.getBoundingClientRect(); r.setSize(b.width, b.height, false); cams.forEach(c => { c.aspect = b.width / b.height; c.updateProjectionMatrix() }) };
 addEventListener('resize', () => setTimeout(fit, 50)); document.addEventListener('fullscreenchange', () => setTimeout(fit, 100));
 return { renderer: r, addCam(c) { cams.push(c); fit() }, fit };
}
/* your John from the avatar maker (falls back to Big John) */
export function myJohn() {
 const av = window.BJAvatar ? BJAvatar.get() : { color: '#c8102e', hat: 'none', suit: 'none' }; const col = parseInt(av.color.slice(1), 16);
 return makeJohn('me', { body: col, dark: new THREE.Color(col).multiplyScalar(.6).getHex(), hat: av.hat, suit: av.suit, name: 'You' });
}
export const tex = (w, h, draw, rep) => { const c = document.createElement('canvas'); c.width = w; c.height = h; draw(c.getContext('2d'), w, h); const t = new THREE.CanvasTexture(c); t.colorSpace = THREE.SRGBColorSpace; if (rep) { t.wrapS = t.wrapT = THREE.RepeatWrapping; t.repeat.set(...rep) } t.anisotropy = 4; return t };
export const lam = (c, o = {}) => new THREE.MeshLambertMaterial(Object.assign({ color: c }, o));
/* tiny synth */
let ac = null; export let soundOn = LS.get('bj_3d_sound', true);
export function setSound(v) { soundOn = v; LS.set('bj_3d_sound', v) }
export function A() { if (!ac) { try { ac = new (window.AudioContext || window.webkitAudioContext)() } catch (e) { } } if (ac && ac.state === 'suspended') ac.resume(); return ac }
export function tone(f1, f2, d, type = 'square', v = .08, delay = 0) { if (!soundOn || !A()) return; const o = ac.createOscillator(), g = ac.createGain(), t = ac.currentTime + delay; o.type = type; o.frequency.setValueAtTime(f1, t); o.frequency.exponentialRampToValueAtTime(Math.max(20, f2), t + d); g.gain.setValueAtTime(v, t); g.gain.exponentialRampToValueAtTime(.0001, t + d); o.connect(g).connect(ac.destination); o.start(t); o.stop(t + d + .03) }
export function noise(d, v = .2, lp = 1500) { if (!soundOn || !A()) return; const n = ac.createBuffer(1, ac.sampleRate * d, ac.sampleRate), x = n.getChannelData(0); for (let i = 0; i < x.length; i++)x[i] = (Math.random() * 2 - 1) * (1 - i / x.length); const s = ac.createBufferSource(); s.buffer = n; const f = ac.createBiquadFilter(); f.type = 'lowpass'; f.frequency.value = lp; const g = ac.createGain(); g.gain.value = v; s.connect(f).connect(g).connect(ac.destination); s.start() }
export async function fullscreen(el) { try { if (document.fullscreenElement) await document.exitFullscreen(); else { await el.requestFullscreen(); try { await screen.orientation.lock('landscape') } catch (e) { } } } catch (e) { } }
/* swipes and keys -> 'left' | 'right' | 'up' | 'down' | 'tap' */
export function swipes(el, cb) {
 let s = null;
 el.addEventListener('pointerdown', e => { if (e.target.closest('button,a,input')) return; s = { x: e.clientX, y: e.clientY, t: performance.now(), done: false } });
 el.addEventListener('pointermove', e => { if (!s || s.done) return; const dx = e.clientX - s.x, dy = e.clientY - s.y; if (Math.hypot(dx, dy) > 30) { s.done = true; cb(Math.abs(dx) > Math.abs(dy) ? (dx > 0 ? 'right' : 'left') : (dy > 0 ? 'down' : 'up')) } });
 el.addEventListener('pointerup', () => { if (s && !s.done && performance.now() - s.t < 300) cb('tap'); s = null });
}
