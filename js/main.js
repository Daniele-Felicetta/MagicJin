'use strict';
// ===== Stato di gioco e ciclo principale =====
const Game = {
  state: 'title', time: 0, score: 0, kills: 0, playTime: 0, zone: '', slowT: 0,
  bannerText: '', bannerT: 0, bannerMax: 1,
  banner(t, d = 2.6) { this.bannerText = t; this.bannerT = d; this.bannerMax = d; },
  win() {
    if (this.state !== 'play') return;
    this.state = 'win'; Sfx.play('win');
    const m = Math.floor(this.playTime / 60), s = Math.floor(this.playTime % 60);
    $('winStats').innerHTML = `Tempo ${m}:${String(s).padStart(2, '0')} · Scheletri distrutti ${this.kills}<br>Punteggio <b>${this.score}</b>`;
    showOverlay('win');
  },
};
const $ = id => document.getElementById(id);
function showOverlay(id) {
  for (const k of ['title', 'pause', 'dead', 'win']) $(k).classList.toggle('show', k === id);
  canvas.style.cursor = id ? 'default' : 'crosshair';
}
function newGame() {
  Sfx.init(); World.reset();
  Game.score = 0; Game.kills = 0; Game.playTime = 0; Game.zone = ''; Game.slowT = 0; Game.bannerT = 0;
  Game.state = 'play'; showOverlay(null); Sfx.startMusic(); Sfx.setMode(0);
  const m = DEBUG && location.hash.match(/tp=(\d+)/);                     // ?debug#tp=100 → parti dalla colonna 100
  if (m) { const tx = +m[1], p = World.player; p.spawn(tx * TS + 8, Level.surface(tx) * TS); World.respawn = { x: tx * TS + 8, y: Level.surface(tx) * TS }; World.updateCamera(0, true); }
}
function respawn() { World.respawnPlayer(); Game.state = 'play'; showOverlay(null); }
$('title').addEventListener('click', newGame);
$('dead').addEventListener('click', respawn);
$('win').addEventListener('click', newGame);
addEventListener('blur', () => { if (Game.state === 'play') { Game.state = 'pause'; showOverlay('pause'); } });

function meta() {
  if (Input.pressed('mute')) { Input.consume('mute'); Sfx.toggleMute(); }
  const st = Game.state, go = Input.pressed('start'), ps = Input.pressed('pause');
  if (go && (st === 'title' || st === 'win')) { Input.consume('start'); newGame(); }
  else if (go && st === 'dead') { Input.consume('start'); respawn(); }
  else if (ps && st === 'play') { Input.consume('pause'); Game.state = 'pause'; showOverlay('pause'); }
  else if (ps && st === 'pause') { Input.consume('pause'); Game.state = 'play'; showOverlay(null); }
}

const STEP = 1 / 60;
let last = performance.now(), acc = 0;
function step(dt) {
  if (FX.freezeT > 0) { FX.freezeT -= dt; return false; }            // hit-stop
  World.update(dt);
  Game.playTime += dt;
  if (Game.bannerT > 0) Game.bannerT -= dt;
  const z = Level.zoneAt(midX(World.player))[1];
  if (z !== Game.zone) { Game.zone = z; if (World.bossState === 0) Game.banner(z); }
  if (World.player.dead && World.player.deadT > 1.6 && Game.state === 'play') { Game.state = 'dead'; showOverlay('dead'); }
  return true;
}
function render() {
  const cam = World.cam, [shx, shy] = FX.shakeOffset();
  const sx = clamp(Math.round(cam.x) + shx, 0, Level.w * TS - W), sy = clamp(Math.round(cam.y) + shy, 0, Level.h * TS - H);
  World.draw(ctx, sx, sy);
  if (Game.state !== 'title') HUD.draw(ctx);
  if (FX.flashA > 0) { ctx.globalAlpha = Math.min(1, FX.flashA); ctx.fillStyle = FX.flashC; ctx.fillRect(0, 0, W, H); ctx.globalAlpha = 1; }
}
function frame(now) {
  const real = Math.min(0.1, (now - last) / 1000); last = now;
  meta();
  Game.time += real;
  if (Game.state === 'play') {
    if (Game.slowT > 0) Game.slowT -= real;
    acc += real * (Game.slowT > 0 ? 0.3 : 1);
    let n = 0;
    while (acc >= STEP && n < 5) { if (step(STEP)) Input.endFrame(); acc -= STEP; n++; }
    if (n === 5) acc = 0;
  } else { FX.update(real); Input.endFrame(); }
  render();
  requestAnimationFrame(frame);
}

Scenery.init(); Lighting.init(); World.reset();
showOverlay('title');
requestAnimationFrame(t => { last = t; frame(t); });
