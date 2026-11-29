'use strict';
// ===== Incantesimi =====
// Data-driven: per aggiungere una magia basta una nuova voce in SPELLS
// (cast riceve il mago, la direzione {x,y} normalizzata e la potenza 0..1 della carica).
const SPELLS = {
  fire: {
    id: 'fire', name: 'Fuoco', color: '#ff9a2e', cd: 0.32, mana: 10,
    cast(p, d) {
      const h = p.hand();
      World.projs.push(new Proj({ kind: 'fire', x: h.x, y: h.y, vx: d.x * 235, vy: d.y * 235, r: 4, dmg: 3, life: 1.5 }));
      FX.burst(h.x, h.y, 8, { ang: Math.atan2(d.y, d.x), spread: 0.9, speed: [30, 110], life: [0.15, 0.35], size: [1, 3], colors: ['#fff2b0', '#ffb02e', '#ff6a1e'] });
      FX.pulse(h.x, h.y, 50, 0.15, 'rgba(255,140,40,0.6)');
      Sfx.play('fire');
    },
  },
  arcane: {
    id: 'arcane', name: 'Energia Viola', color: '#b66bff', cd: 0.28, mana: 8, charge: 0.9,
    cast(p, d, power) {
      const h = p.hand(), big = power >= 0.85, r = 3 + power * 6;
      World.projs.push(new Proj({
        kind: 'arcane', x: h.x, y: h.y, vx: d.x * (420 + power * 60), vy: d.y * (420 + power * 60), r, power,
        dmg: 4 + Math.round(power * 8), pierce: big ? Infinity : power > 0.45 ? 4 : 2, life: 0.9,
      }));
      FX.burst(h.x, h.y, 8 + Math.round(power * 14), { ang: Math.atan2(d.y, d.x), spread: 1.2, speed: [30, 140], life: [0.15, 0.4], size: [1, 2 + power * 2], colors: ['#fff', '#d9b3ff', '#8a4dff'] });
      FX.pulse(h.x, h.y, 55 + power * 40, 0.2, 'rgba(160,90,255,0.65)');
      if (big) FX.shake(2.5, 0.2);
      Sfx.play(big ? 'arcaneBig' : 'arcane');
    },
  },
};

// ===== Proiettile (incantesimi del mago e colpi dei nemici) =====
// kind: 'fire' | 'arcane' (owner player) — 'arrow' | 'skull' | 'wave' (owner enemy)
class Proj {
  constructor(o) {
    Object.assign(this, { owner: 'player', r: 3, dmg: 1, life: 2, grav: 0, pierce: 0, power: 0, shootable: false }, o);
    this.dead = false; this.t = 0; this.acc = 0; this.hitSet = new Set();
  }
  get emissive() { return this.kind !== 'arrow'; }

  update(dt) {
    this.t += dt; this.life -= dt;
    if (this.life <= 0) { this.expire(); return; }
    if (this.kind === 'skull') this.steer(dt);
    const n = Math.max(1, Math.ceil(Math.hypot(this.vx, this.vy) * dt / 4));
    for (let i = 0; i < n && !this.dead; i++) {
      this.x += this.vx * dt / n; this.y += this.vy * dt / n;
      if (Level.solid(Math.floor(this.x / TS), Math.floor(this.y / TS))) { this.onWorld(); break; }
      if (this.kind === 'wave' && !Level.isGround(Math.floor(this.x / TS), Math.floor((this.y + 8) / TS))) { this.dead = true; break; }
      this.collide();
    }
    this.vy += this.grav * dt;
    this.trail(dt);
  }
  collide() {
    if (this.owner === 'player') {
      for (const e of World.enemies) {
        if (e.dead || e.untargetable || this.hitSet.has(e)) continue;
        if (circleRect(this.x, this.y, this.r, e)) { this.hitSet.add(e); this.hitEnemy(e); if (this.dead) return; }
      }
      for (const q of World.projs) {      // i teschi del boss si possono abbattere
        if (q.owner === 'enemy' && q.shootable && !q.dead && Math.hypot(q.x - this.x, q.y - this.y) < this.r + q.r) {
          q.shot(); if (this.kind === 'fire') { this.explode(); return; }
        }
      }
    } else {
      const p = World.player;
      if (!p.dead && circleRect(this.x, this.y, this.r, p) && p.hurt(this.dmg, { fromX: this.x - this.vx * 0.02 })) {
        if (this.kind !== 'wave') this.die(true);
      }
    }
  }
  hitEnemy(e) {
    if (this.kind === 'fire') { this.explode(); return; }
    const dir = sign(this.vx) || 1;
    const res = e.hurt(this.dmg, { fromX: this.x - dir * 12, kb: 1.1 + this.power, pierce: true, stun: 0.3 });
    FX.burst(this.x, this.y, 8, { speed: [30, 130], life: [0.15, 0.4], size: [1, 3], colors: ['#fff', '#d9b3ff', '#8a4dff'] });
    FX.pulse(this.x, this.y, 40, 0.15, 'rgba(170,100,255,0.7)');
    if (res === 'kill') FX.freeze(0.04);
    if (this.pierce <= 0) this.die(); else this.pierce--;
  }
  onWorld() {
    if (this.kind === 'fire') { this.explode(); return; }
    const c = this.kind === 'arcane' ? ['#fff', '#d9b3ff', '#8a4dff'] : this.kind === 'arrow' ? ['#d8d0b4', '#8a8498'] : ['#d9ffe6', '#3ddc84'];
    FX.burst(this.x, this.y, this.kind === 'arcane' ? 8 + this.power * 12 : 5, { speed: [20, 110], life: [0.15, 0.4], size: [1, 2], colors: c, grav: 60, add: this.kind !== 'arrow' });
    if (this.kind === 'arcane') { FX.pulse(this.x, this.y, 40 + this.power * 40, 0.2, 'rgba(170,100,255,0.7)'); if (this.power > 0.8) FX.shake(2, 0.15); }
    this.dead = true;
  }
  die(hitPlayer) {
    this.dead = true;
    if (hitPlayer) FX.burst(this.x, this.y, 5, { speed: [20, 90], life: [0.15, 0.35], size: [1, 2], colors: ['#d8d0b4', '#3ddc84'] });
  }
  expire() {
    this.dead = true;
    if (this.kind === 'fire' || this.kind === 'arcane') FX.burst(this.x, this.y, 6, { speed: [10, 50], life: [0.2, 0.5], size: [1, 2], colors: this.kind === 'fire' ? ['#ffb02e', '#ff6a1e'] : ['#d9b3ff', '#8a4dff'], grav: this.kind === 'fire' ? -20 : 0 });
  }
  shot() { this.dead = true; FX.burst(this.x, this.y, 12, { speed: [30, 110], life: [0.2, 0.5], size: [1, 3], colors: ['#d9ffe6', '#3ddc84', '#1d8a52'] }); Sfx.play('hit'); }
  steer(dt) {                             // teschi teleguidati (solo i primi secondi)
    if (this.t > 2.2) return;
    const p = World.player, want = Math.atan2(midY(p) - this.y, midX(p) - this.x), cur = Math.atan2(this.vy, this.vx);
    let diff = want - cur; while (diff > Math.PI) diff -= TAU; while (diff < -Math.PI) diff += TAU;
    const na = cur + clamp(diff, -1.5 * dt, 1.5 * dt), sp = Math.hypot(this.vx, this.vy);
    this.vx = Math.cos(na) * sp; this.vy = Math.sin(na) * sp;
  }
  explode() {
    this.dead = true;
    const R = 32;
    Sfx.play('boom'); FX.shake(2.4, 0.18); FX.pulse(this.x, this.y, 95, 0.4, 'rgba(255,140,40,0.75)');
    FX.burst(this.x, this.y, 16, { speed: [30, 130], life: [0.25, 0.6], size: [2, 4], colors: ['#fff2b0', '#ffb02e', '#ff6a1e'], drag: 3, grav: -20 });
    FX.burst(this.x, this.y, 10, { speed: [20, 100], life: [0.4, 0.9], size: [1, 2], colors: ['#ffb02e', '#ff5a1a'], grav: 130 });
    FX.burst(this.x, this.y, 6, { speed: [10, 40], life: [0.6, 1.1], size: [3, 6], colors: ['#3a2740'], add: false, grav: -25, drag: 1.5 });
    for (const e of World.enemies) {
      if (e.dead || e.untargetable) continue;
      const d = Math.hypot(midX(e) - this.x, midY(e) - this.y), reach = R + e.w / 2;
      if (d > reach) continue;
      const f = 1 - 0.55 * d / reach;
      e.hurt(Math.max(1, Math.round(this.dmg * f)), { fromX: this.x, kb: 0.4 + 0.8 * f, burn: 2.6, stun: 0.2 });
    }
    for (const q of World.projs) if (q.owner === 'enemy' && q.shootable && !q.dead && Math.hypot(q.x - this.x, q.y - this.y) < R) q.shot();
  }

  trail(dt) {
    if (this.kind === 'arrow') return;
    this.acc += dt * (this.kind === 'fire' ? 90 : this.kind === 'arcane' ? 110 : 45);
    while (this.acc >= 1) {
      this.acc -= 1;
      const k = this.kind, bx = this.x - this.vx * 0.012 * rand(0, 2), by = this.y - this.vy * 0.012 * rand(0, 2);
      if (k === 'fire') FX.add({ x: bx + rand(-1.5, 1.5), y: by + rand(-1.5, 1.5), vx: -this.vx * 0.08 + rand(-12, 12), vy: rand(-30, -5), life: rand(0.2, 0.45), size: rand(2, 4), color: pick(['#ffb02e', '#ff6a1e', '#ffd36e']), add: true });
      else if (k === 'arcane') { const s = this.r / 3; FX.add({ x: bx + rand(-2, 2) * s, y: by + rand(-2, 2) * s, vx: rand(-14, 14), vy: rand(-14, 14), life: rand(0.2, 0.5), size: rand(1, 2 + this.power * 3), color: pick(['#b66bff', '#d9b3ff', '#8a4dff']), add: true }); }
      else if (k === 'skull') FX.add({ x: bx, y: by, vx: rand(-8, 8), vy: rand(-20, -4), life: rand(0.25, 0.5), size: rand(1, 3), color: pick(['#3ddc84', '#7dff9b', '#1d8a52']), add: true });
      else if (k === 'wave') FX.add({ x: this.x + rand(-5, 5), y: this.y + 6, vx: rand(-10, 10), vy: rand(-50, -15), life: rand(0.2, 0.5), size: rand(1, 3), color: pick(['#3ddc84', '#d9ffe6']), add: true });
    }
  }
  light() {
    if (this.kind === 'fire') FX.light(this.x, this.y, 62, 0.95, 'rgba(255,130,40,0.5)');
    else if (this.kind === 'arcane') FX.light(this.x, this.y, 60 + this.power * 40, 0.95, 'rgba(160,90,255,0.55)');
    else if (this.kind === 'skull' || this.kind === 'wave') FX.light(this.x, this.y, 36, 0.7, 'rgba(60,220,130,0.4)');
  }

  draw(c, cx, cy) {
    const x = this.x - cx, y = this.y - cy;
    if (x < -50 || x > W + 50 || y < -50 || y > H + 50) return;
    c.save(); c.translate(Math.round(x), Math.round(y));
    const a = Math.atan2(this.vy, this.vx);
    if (this.kind === 'fire') this.dFire(c, a);
    else if (this.kind === 'arcane') this.dArcane(c, a);
    else if (this.kind === 'arrow') this.dArrow(c, a);
    else if (this.kind === 'skull') this.dSkull(c);
    else this.dWave(c);
    c.restore();
  }
  glow(c, r, c0, c1) {
    const g = c.createRadialGradient(0, 0, 0, 0, 0, r); g.addColorStop(0, c0); g.addColorStop(1, c1);
    c.fillStyle = g; c.fillRect(-r, -r, r * 2, r * 2);
  }
  dFire(c, a) {
    const fl = 0.8 + Math.random() * 0.4;
    c.rotate(a); c.globalCompositeOperation = 'lighter';
    this.glow(c, 15 * fl, 'rgba(255,170,60,0.7)', 'rgba(255,90,20,0)');
    const drop = (r, len, col) => {
      c.fillStyle = col; c.beginPath(); c.arc(0, 0, r, -Math.PI / 2, Math.PI / 2);
      c.quadraticCurveTo(-r * 1.4, r * 0.9, -len * fl, 0); c.quadraticCurveTo(-r * 1.4, -r * 0.9, 0, -r); c.fill();
    };
    drop(3.8, 14, '#ff6a1e'); drop(2.8, 9, '#ffb02e'); drop(1.8, 5, '#fff6c8');
  }
  dArcane(c, a) {
    const s = this.r / 3;
    c.rotate(a); c.globalCompositeOperation = 'lighter'; c.scale(s, s);
    this.glow(c, 18, 'rgba(180,110,255,0.75)', 'rgba(120,50,255,0)');
    c.fillStyle = 'rgba(150,80,255,0.65)'; c.beginPath(); c.moveTo(-26, 0); c.lineTo(1, -3.4); c.lineTo(1, 3.4); c.fill();
    c.fillStyle = '#e4ccff'; c.beginPath(); c.ellipse(0, 0, 5.5, 2.7, 0, 0, TAU); c.fill();
    c.fillStyle = '#fff'; c.beginPath(); c.ellipse(0.5, 0, 3.2, 1.3, 0, 0, TAU); c.fill();
    for (let k = 0; k < 3; k++) { const ph = this.t * 20 + k * 2.1; c.fillStyle = '#e0c2ff'; c.fillRect(-3 - k * 5, Math.sin(ph) * 4.5 - 0.7, 1.6, 1.6); }
  }
  dArrow(c, a) {
    c.rotate(a);
    c.fillStyle = '#d8d0b4'; c.fillRect(-7, -0.5, 11, 1);
    c.fillStyle = '#a8a2b8'; c.beginPath(); c.moveTo(3, -2); c.lineTo(7, 0); c.lineTo(3, 2); c.fill();
    c.fillStyle = '#6a5a7a'; c.fillRect(-8, -2, 3, 1); c.fillRect(-8, 1, 3, 1);
  }
  dSkull(c) {
    c.globalCompositeOperation = 'lighter'; this.glow(c, 13, 'rgba(120,255,160,0.7)', 'rgba(40,200,100,0)');
    c.globalCompositeOperation = 'source-over';
    c.fillStyle = '#e6f5d8'; c.fillRect(-3, -3, 6, 5); c.fillRect(-2, 2, 4, 2);
    c.fillStyle = '#0f2a1a'; c.fillRect(-2, -1, 1, 2); c.fillRect(1, -1, 1, 2);
  }
  dWave(c) {
    c.globalCompositeOperation = 'lighter'; this.glow(c, 14, 'rgba(60,220,130,0.35)', 'rgba(60,220,130,0)');
    for (let i = -1; i <= 1; i++) {
      const hh = (8 + Math.sin(this.t * 30 + i * 2) * 3) * (i === 0 ? 1.4 : 1);
      c.fillStyle = i === 0 ? '#d9ffe6' : '#3ddc84';
      c.beginPath(); c.moveTo(i * 5 - 3, 7); c.lineTo(i * 5, 7 - hh); c.lineTo(i * 5 + 3, 7); c.fill();
    }
  }
}
