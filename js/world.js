'use strict';
// ===== Mondo: entità, raccolta, altari, portale, illuminazione =====
class Pickup {
  constructor(kind, x, y, still = false) {
    this.kind = kind; this.x = x; this.y = y; this.dead = false; this.t = rand(0, 6); this.age = 0;
    this.vx = still ? 0 : rand(-50, 50); this.vy = still ? 0 : rand(-120, -50);
  }
  update(dt) {
    this.t += dt; this.age += dt;
    this.x += this.vx * dt; this.y += this.vy * dt;
    const k = Math.max(0, 1 - 3 * dt); this.vx *= k; this.vy *= k;
    const p = World.player; if (p.dead) return;
    const dx = midX(p) - this.x, dy = midY(p) - this.y, d = Math.hypot(dx, dy) || 1;
    const need = this.kind === 'hp' ? p.hp < PL.maxHp : p.mana < PL.maxMana - 0.5;
    if (need && this.age > 0.35 && d < 60) { const s = (60 - d) * 4 + 40; this.x += dx / d * s * dt; this.y += dy / d * s * dt; }
    if (need && d < 10) {
      this.dead = true; Sfx.play('pick'); Game.score += 10;
      if (this.kind === 'hp') { p.heal(1); FX.text(this.x, this.y - 6, '+1', '#ff9db0'); }
      else { p.addMana(30); FX.text(this.x, this.y - 6, '+30', '#c9a6ff'); }
      FX.burst(this.x, this.y, 10, { speed: [20, 80], life: [0.2, 0.5], size: [1, 2], colors: this.kind === 'hp' ? ['#ff9db0', '#ff4d6d'] : ['#e4d8ff', '#9a7bff'] });
    }
    if (Math.random() < dt * 6) FX.add({ x: this.x + rand(-3, 3), y: this.y + rand(-3, 3), vx: 0, vy: rand(-14, -4), life: 0.5, size: 1, color: this.kind === 'hp' ? '#ff9db0' : '#c9a6ff', add: true });
  }
  light() { FX.light(this.x, this.y, 30, 0.8, this.kind === 'hp' ? 'rgba(255,80,120,0.4)' : 'rgba(150,110,255,0.45)'); }
  draw(c, cx, cy) {
    const x = Math.round(this.x - cx), y = Math.round(this.y - cy + Math.sin(this.t * 3) * 1.5);
    if (x < -20 || x > W + 20) return;
    c.save(); c.translate(x, y); c.globalCompositeOperation = 'lighter';
    const hp = this.kind === 'hp', g = c.createRadialGradient(0, 0, 0, 0, 0, 11);
    g.addColorStop(0, hp ? 'rgba(255,90,130,0.65)' : 'rgba(150,110,255,0.7)'); g.addColorStop(1, 'rgba(0,0,0,0)');
    c.fillStyle = g; c.fillRect(-11, -11, 22, 22);
    c.globalCompositeOperation = 'source-over';
    if (hp) {
      ['.XX.XX.', 'XXXXXXX', 'XXXXXXX', '.XXXXX.', '..XXX..', '...X...'].forEach((r, j) => {
        for (let i = 0; i < 7; i++) if (r[i] === 'X') { c.fillStyle = j < 2 && i < 3 ? '#ffd0da' : '#ff4d6d'; c.fillRect(i - 3, j - 3, 1, 1); }
      });
    } else {
      c.fillStyle = '#9a7bff'; c.beginPath(); c.moveTo(0, -4); c.lineTo(3, 0); c.lineTo(0, 4); c.lineTo(-3, 0); c.fill();
      c.fillStyle = '#fff'; c.fillRect(-1, -1, 2, 2);
    }
    c.restore();
  }
}

class Checkpoint {
  constructor(x, y) { this.x = x; this.y = y; this.on = false; this.t = rand(0, 6); }
  update(dt) {
    this.t += dt;
    const p = World.player;
    if (!this.on && !p.dead && Math.abs(midX(p) - this.x) < 22 && Math.abs(midY(p) - (this.y - 12)) < 30) this.activate();
    if (this.on && Math.random() < dt * 14) FX.add({ x: this.x + rand(-4, 4), y: this.y - 28, vx: rand(-8, 8), vy: rand(-30, -12), life: rand(0.5, 1), size: 1, color: pick(['#c9a6ff', '#8a4dff']), add: true });
  }
  activate() {
    this.on = true; World.respawn = { x: this.x, y: this.y };
    const p = World.player; p.hp = PL.maxHp; p.mana = PL.maxMana;
    Sfx.play('check'); Game.banner('Altare risvegliato', 2.2);
    FX.pulse(this.x, this.y - 24, 120, 0.8, 'rgba(160,90,255,0.7)');
    FX.burst(this.x, this.y - 20, 30, { speed: [20, 110], life: [0.5, 1.1], size: [1, 3], colors: ['#c9a6ff', '#8a4dff', '#fff'], grav: -40, drag: 1.5 });
  }
  draw(c, cx, cy) {
    const x = Math.round(this.x - cx), y = Math.round(this.y - cy);
    if (x < -60 || x > W + 60) return;
    c.fillStyle = '#2f2850'; c.fillRect(x - 9, y - 4, 18, 4); c.fillStyle = '#4a4170'; c.fillRect(x - 4, y - 22, 8, 18);
    c.fillStyle = '#5d5388'; c.fillRect(x - 6, y - 25, 12, 3); c.fillStyle = '#6d62a0'; c.fillRect(x - 4, y - 22, 1, 18);
    c.fillStyle = this.on ? '#d9b3ff' : '#2c2648';
    c.fillRect(x - 1, y - 19, 2, 8); c.fillRect(x - 3, y - 16, 6, 1); c.fillRect(x - 2, y - 12, 4, 1);
    if (this.on) {
      const f = Math.sin(this.t * 12) * 0.5;
      const fl = (col, w, h) => { c.fillStyle = col; c.beginPath(); c.moveTo(x - w, y - 27); c.quadraticCurveTo(x - w - 1, y - 27 - h * 0.6, x + f, y - 27 - h - f * 2); c.quadraticCurveTo(x + w + 1, y - 27 - h * 0.6, x + w, y - 27); c.fill(); };
      fl('#6a35d6', 4, 11); fl('#b27dff', 3, 8); fl('#fff', 1.4, 4);
      FX.light(this.x, this.y - 30, 78, 1, 'rgba(160,90,255,0.5)');
    } else FX.light(this.x, this.y - 20, 22, 0.35, null);
  }
}

class Portal {
  constructor(x, y) { this.x = x; this.y = y; this.active = false; this.grow = 0; this.t = 0; }
  update(dt) {
    this.t += dt;
    if (!this.active) return;
    this.grow = Math.min(1, this.grow + dt * 0.7);
    const a = rand(0, TAU), r = rand(16, 34) * this.grow;
    if (Math.random() < dt * 40) FX.add({ x: this.x + Math.cos(a) * r * 0.6, y: this.y - 22 + Math.sin(a) * r, vx: -Math.cos(a) * 30, vy: -Math.sin(a) * 40, life: 0.5, size: 1.5, color: pick(['#fff', '#c9a6ff', '#8a4dff']), add: true });
    const p = World.player;
    if (this.grow > 0.7 && !p.dead && overlap({ x: this.x - 10, y: this.y - 44, w: 20, h: 44 }, p)) Game.win();
  }
  light() { if (this.grow > 0) FX.light(this.x, this.y - 22, 110 * this.grow, 1, 'rgba(160,90,255,0.55)'); }
  draw(c, cx, cy) {
    if (this.grow <= 0) return;
    const x = Math.round(this.x - cx), y = Math.round(this.y - 22 - cy), s = this.grow;
    if (x < -60 || x > W + 60) return;
    c.save(); c.translate(x, y); c.globalCompositeOperation = 'lighter';
    const g = c.createRadialGradient(0, 0, 0, 0, 0, 26 * s); g.addColorStop(0, 'rgba(255,255,255,0.9)'); g.addColorStop(0.4, 'rgba(170,100,255,0.6)'); g.addColorStop(1, 'rgba(90,30,200,0)');
    c.save(); c.scale(0.55, 1); c.fillStyle = g; c.fillRect(-26 * s, -26 * s, 52 * s, 52 * s); c.restore();
    for (let i = 0; i < 5; i++) {
      c.strokeStyle = i % 2 ? '#d9b3ff' : '#8a4dff'; c.lineWidth = 1.5;
      c.beginPath(); c.ellipse(0, 0, (13 - i * 2) * s, (24 - i * 3.5) * s, 0, this.t * (2 + i) + i, this.t * (2 + i) + i + 3.4); c.stroke();
    }
    c.restore();
  }
}

// ===== Illuminazione: oscurità con "buchi" di luce + bagliore colorato =====
const Lighting = {
  c: null, g: null, base: 0.4, ambient: 0.4, target: 0.4,
  init() { this.c = document.createElement('canvas'); this.c.width = W; this.c.height = H; this.g = this.c.getContext('2d'); },
  draw(ctx, cx, cy) {
    const g = this.g;
    this.ambient += (this.target - this.ambient) * 0.03;
    FX.collectPulses();
    g.globalCompositeOperation = 'source-over';
    g.clearRect(0, 0, W, H);
    g.fillStyle = `rgba(12,6,34,${this.ambient})`; g.fillRect(0, 0, W, H);
    g.globalCompositeOperation = 'destination-out';
    for (const l of FX.lights) {
      const x = l.x - cx, y = l.y - cy;
      if (x + l.r < 0 || x - l.r > W || y + l.r < 0 || y - l.r > H) continue;
      const a = Math.min(1, l.a), gr = g.createRadialGradient(x, y, 0, x, y, l.r);
      gr.addColorStop(0, `rgba(0,0,0,${a})`); gr.addColorStop(0.55, `rgba(0,0,0,${a * 0.5})`); gr.addColorStop(1, 'rgba(0,0,0,0)');
      g.fillStyle = gr; g.fillRect(x - l.r, y - l.r, l.r * 2, l.r * 2);
    }
    ctx.drawImage(this.c, 0, 0);
    ctx.globalCompositeOperation = 'lighter';
    for (const l of FX.lights) {
      if (!l.color) continue;
      const x = l.x - cx, y = l.y - cy;
      if (x + l.r < 0 || x - l.r > W || y + l.r < 0 || y - l.r > H) continue;
      const gr = ctx.createRadialGradient(x, y, 0, x, y, l.r);
      gr.addColorStop(0, l.color); gr.addColorStop(1, 'rgba(0,0,0,0)');
      ctx.globalAlpha = Math.min(1, l.a); ctx.fillStyle = gr; ctx.fillRect(x - l.r, y - l.r, l.r * 2, l.r * 2);
    }
    ctx.globalAlpha = 1; ctx.globalCompositeOperation = 'source-over';
    FX.lights.length = 0;
  },
};

// ===== Il mondo di gioco =====
const World = {
  player: null, enemies: [], projs: [], pickups: [], checkpoints: [], portal: null, boss: null, bossState: 0,
  cam: { x: 0, y: 0 }, respawn: { x: 0, y: 0 },

  reset() {
    FX.clear(); Level.build();
    this.enemies = []; this.projs = []; this.pickups = [];
    for (const [t, x, y] of Level.spawns) spawnEnemy(t, x, y);
    for (const [k, x, y] of Level.pickups) this.pickups.push(new Pickup(k, x * TS + 8, y * TS - 10, true));
    this.checkpoints = Level.checkpoints.map(([x, y]) => new Checkpoint(x * TS + 8, y * TS));
    this.respawn = { x: 3 * TS + 8, y: G * TS };
    this.player = new Player(this.respawn.x, this.respawn.y);
    this.portal = new Portal(166 * TS + 8, G * TS);
    this.boss = null; this.bossState = 0;
    Lighting.target = Lighting.ambient = Lighting.base;
    this.updateCamera(0, true);
  },
  drop(x, y, mana, hp) {
    if (mana) this.pickups.push(new Pickup('mana', x, y));
    if (hp) this.pickups.push(new Pickup('hp', x + rand(-6, 6), y));
  },
  resetBoss() {
    this.enemies = this.enemies.filter(e => e !== this.boss && !e.summoned);
    this.projs = this.projs.filter(q => q.owner === 'player');
    Level.openGate(); this.bossState = 0; this.boss = null; Sfx.setMode(0); Lighting.target = Lighting.base;
  },
  respawnPlayer() {
    if (this.bossState === 1) this.resetBoss();
    this.projs = this.projs.filter(q => q.owner === 'player');
    this.player.spawn(this.respawn.x, this.respawn.y);
    this.updateCamera(0, true);
  },

  update(dt) {
    const p = this.player;
    p.update(dt);
    for (const e of this.enemies) e.update(dt);
    this.enemies = this.enemies.filter(e => !e.dead);
    for (const q of this.projs) q.update(dt);
    this.projs = this.projs.filter(q => !q.dead);
    for (const k of this.pickups) k.update(dt);
    this.pickups = this.pickups.filter(k => !k.dead);
    for (const c of this.checkpoints) c.update(dt);
    this.portal.update(dt);
    this.bossLogic();
    this.updateCamera(dt, false);
    FX.update(dt);
    if (Math.random() < dt * 3) FX.add({ x: this.cam.x + rand(0, W), y: this.cam.y + rand(H * 0.3, H), vx: rand(-6, 6), vy: rand(-14, -4), life: rand(3, 6), size: 1, color: pick(['#b66bff', '#7dff9b', '#8a4dff']), add: true, shrink: false });
  },
  bossLogic() {
    if (this.bossState === 0 && !this.player.dead && midX(this.player) > Level.gate.trigger && this.player.onGround) {
      this.bossState = 1; Level.closeGate(); Sfx.play('gate'); FX.shake(3, 0.8);
      this.boss = spawnEnemy('boss', 156, G);
      Game.banner('Il Re delle Ossa', 3); Sfx.setMode(1); Lighting.target = 0.52;
    } else if (this.bossState === 1 && this.boss && this.boss.dead) {
      this.bossState = 2; Level.openGate(); this.portal.active = true; Sfx.setMode(0); Lighting.target = 0.32;
      this.enemies.forEach(e => { if (e.summoned) e.hurt(999, {}); });
      Game.banner('Il portale è aperto', 3.5);
    }
  },
  updateCamera(dt, snap) {
    const p = this.player, cam = this.cam;
    const tx = midX(p) + p.face * 26 - W / 2, ty = p.y + p.h / 2 - H * 0.55;
    if (snap) { cam.x = tx; cam.y = ty; }
    else { cam.x += (tx - cam.x) * Math.min(1, dt * 5); cam.y += (ty - cam.y) * Math.min(1, dt * (ty > cam.y ? 7 : 4)); }
    cam.x = clamp(cam.x, 0, Level.w * TS - W); cam.y = clamp(cam.y, 0, Level.h * TS - H);
  },

  draw(ctx, sx, sy) {
    const t = Game.time;
    Scenery.drawBackground(ctx, sx, sy, t);
    Scenery.drawDecor(ctx, sx, sy, t, 0);
    Level.draw(ctx, sx, sy);
    Scenery.drawDecor(ctx, sx, sy, t, 1);
    for (const c of this.checkpoints) c.draw(ctx, sx, sy);
    for (const e of this.enemies) e.draw(ctx, sx, sy);
    this.player.draw(ctx, sx, sy);
    for (const q of this.projs) if (!q.emissive) q.draw(ctx, sx, sy);
    FX.drawNormal(ctx, sx, sy);
    for (const q of this.projs) q.light();
    for (const k of this.pickups) k.light();
    this.portal.light();
    Lighting.draw(ctx, sx, sy);
    this.portal.draw(ctx, sx, sy);
    for (const k of this.pickups) k.draw(ctx, sx, sy);
    for (const e of this.enemies) e.drawGlow(ctx, sx, sy);
    this.player.drawGlow(ctx, sx, sy);
    for (const q of this.projs) if (q.emissive) q.draw(ctx, sx, sy);
    FX.drawAdd(ctx, sx, sy);
    FX.drawTexts(ctx, sx, sy);
  },
};
