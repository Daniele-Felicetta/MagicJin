'use strict';
// ===== Costanti e utilità comuni =====
const W = 480, H = 270, TS = 16, TAU = Math.PI * 2;
const canvas = document.getElementById('game');
const ctx = canvas.getContext('2d');
canvas.width = W; canvas.height = H;

const clamp = (v, a, b) => v < a ? a : v > b ? b : v;
const lerp = (a, b, t) => a + (b - a) * t;
const rand = (a = 1, b) => b === undefined ? Math.random() * a : a + Math.random() * (b - a);
const randi = (a, b) => Math.floor(rand(a, b + 1));
const pick = arr => arr[Math.floor(Math.random() * arr.length)];
const sign = v => v < 0 ? -1 : v > 0 ? 1 : 0;
const approach = (v, t, s) => v < t ? Math.min(v + s, t) : Math.max(v - s, t);
const midX = e => e.x + e.w / 2;
const midY = e => e.y + e.h / 2;
const overlap = (a, b) => a.x < b.x + b.w && a.x + a.w > b.x && a.y < b.y + b.h && a.y + a.h > b.y;
// cerchio (x,y,r) contro rettangolo
const circleRect = (x, y, r, b) => {
  const px = clamp(x, b.x, b.x + b.w), py = clamp(y, b.y, b.y + b.h);
  return (x - px) * (x - px) + (y - py) * (y - py) < r * r;
};
const hash = (x, y) => {
  let h = (x * 374761393 + y * 668265263) | 0;
  h = (h ^ (h >>> 13)) * 1274126177 | 0;
  return ((h ^ (h >>> 16)) >>> 0) / 4294967295;
};
const seeded = seed => () => {            // mulberry32: random ripetibile per lo scenario
  seed |= 0; seed = seed + 0x6D2B79F5 | 0;
  let t = Math.imul(seed ^ seed >>> 15, 1 | seed);
  t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t;
  return ((t ^ t >>> 14) >>> 0) / 4294967296;
};
const DEBUG = new URLSearchParams(location.search).has('debug');

// ===== Input =====
const BINDS = {
  left: ['ArrowLeft', 'KeyA'], right: ['ArrowRight', 'KeyD'],
  jump: ['Space', 'ArrowUp', 'KeyW'], down: ['ArrowDown', 'KeyS'],
  fire: ['KeyJ', 'KeyZ'], arcane: ['KeyK', 'KeyX'],
  start: ['Enter'], pause: ['KeyP', 'Escape'], mute: ['KeyM'],
};
const Input = {
  keys: {}, down: {}, up: {},
  mouse: { x: W / 2, y: H / 2, l: false, r: false },
  held(a) { return BINDS[a].some(k => this.keys[k]); },
  pressed(a) { return BINDS[a].some(k => this.down[k]); },
  released(a) { return BINDS[a].some(k => this.up[k]); },
  endFrame() { this.down = {}; this.up = {}; },
  consume(a) { BINDS[a].forEach(k => delete this.down[k]); },
};
const GAME_KEYS = new Set(['Space', 'ArrowUp', 'ArrowDown', 'ArrowLeft', 'ArrowRight']);
const unlockAudio = () => { if (typeof Sfx !== 'undefined') Sfx.init(); };
addEventListener('keydown', e => {
  if (GAME_KEYS.has(e.code)) e.preventDefault();
  if (!e.repeat) { Input.keys[e.code] = true; Input.down[e.code] = true; }
  unlockAudio();
});
addEventListener('keyup', e => { Input.keys[e.code] = false; Input.up[e.code] = true; });
addEventListener('blur', () => { Input.keys = {}; Input.mouse.l = Input.mouse.r = false; });
function setMouse(e) {
  const r = canvas.getBoundingClientRect();
  Input.mouse.x = (e.clientX - r.left) * W / r.width;
  Input.mouse.y = (e.clientY - r.top) * H / r.height;
}
addEventListener('mousemove', setMouse);
addEventListener('mousedown', e => {
  setMouse(e);
  if (e.button === 0) Input.mouse.l = true;
  if (e.button === 2) Input.mouse.r = true;
  unlockAudio();
});
addEventListener('mouseup', e => {
  if (e.button === 0) Input.mouse.l = false;
  if (e.button === 2) Input.mouse.r = false;
});
addEventListener('contextmenu', e => e.preventDefault());
