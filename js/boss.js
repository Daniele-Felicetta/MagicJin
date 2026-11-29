'use strict';
// ===== Il Re delle Ossa (boss finale) =====
class Boss extends Enemy {
  constructor(x, y) {
    super(x, y, 26, 40);
    this.hp = this.maxHp = 150; this.score = 5000; this.kbMul = 0.1; this.stunMul = 0.15; this.burnMul = 0.5;
    this.lootMana = 0; this.lootHp = 0; this.face = -1; this.walkT = 0; this.pattern = 0; this.phase2 = false;
    this.rise = 1.6; this.atkCd = 1.4; this.go('walk', 0); this.lastAtk = '';
    Sfx.play('roar'); FX.shake(4, 1.4);
  }
  go(s, t) { this.state = s; this.stateT = t; this.sT = t; }
  hurt(dmg, o = {}) {
    if (this.state === 'stunned') dmg = Math.ceil(dmg * 1.4);        // stordito: subisce di più
    return super.hurt(dmg, o);
  }
  update(dt) {
    this.t += dt; this.flash = Math.max(0, this.flash - dt);
    if (this.rise > 0) {                                              // emerge dal terreno
      this.rise -= dt;
      if (Math.random() < dt * 60) FX.burst(midX(this) + rand(-14, 14), this.y + this.h, 1, { ang: -Math.PI / 2, spread: 1.2, speed: [20, 80], life: [0.3, 0.8], size: [1, 3], colors: ['#8d84b5', '#5b5380', '#7dff9b'], grav: 140, add: false });
      return;
    }
    this.tickBurn(dt); if (this.dead) return;
    const p = World.player, dx = midX(p) - midX(this), adx = Math.abs(dx);
    if (!this.phase2 && this.hp < this.maxHp * 0.5) {
      this.phase2 = true; this.go('roar', 1.1); Sfx.play('roar'); FX.shake(5, 0.9); FX.flash('#ff3a3a', 0.4); Game.banner('Il Re si infuria!', 2.2);
    }
    this.stateT -= dt; this.atkCd -= dt;
    this.think(dt, p, dx, adx);
    this.vy = Math.min(this.vy + 980 * dt, 420);
    moveEntity(this, dt);
    this.walkT += Math.abs(this.vx) * dt * 0.14;
    if (!p.dead && this.state !== 'stunned' && overlap(this, p)) p.hurt(this.state === 'charge' ? 2 : 1, { fromX: midX(this) });
  }
  think(dt, p, dx, adx) {
    const s = this.state, ph2 = this.phase2;
    if (s === 'walk') {
      this.face = dx > 0 ? 1 : -1;
      this.vx = adx > 32 ? this.face * (ph2 ? 56 : 40) : 0;
      if (this.atkCd <= 0 && !p.dead) this.nextAttack(adx);
    } else if (s === 'roar') { this.vx = 0; if (this.stateT <= 0) this.go('walk', 0); }
    else if (s === 'slam_wind') { this.vx = 0; if (this.stateT <= 0) this.go('slam_hit', 0.12); }
    else if (s === 'slam_hit') { this.vx = 0; if (this.stateT <= 0) { this.slam(); this.rest('slam'); } }
    else if (s === 'skull_wind') { this.vx = 0; this.face = dx > 0 ? 1 : -1; if (this.stateT <= 0) { this.skulls(); this.rest('skulls'); } }
    else if (s === 'summon_wind') { this.vx = 0; if (this.stateT <= 0) { this.summon(); this.rest('summon'); } }
    else if (s === 'charge_wind') { this.vx = 0; if (this.stateT <= 0) { this.go('charge', 1.1); this.vx = this.face * 250; Sfx.play('roar'); } }
    else if (s === 'charge') {
      this.vx = this.face * 250;
      if (Math.random() < dt * 50) FX.burst(midX(this) - this.face * 12, this.y + this.h, 1, { speed: [10, 50], life: [0.2, 0.5], size: [1, 3], colors: ['#8d84b5', '#7dff9b'], grav: -20 });
      if (this.wallDir !== 0) { this.vx = 0; Sfx.play('slam'); FX.shake(6, 0.5); FX.burst(midX(this) + this.face * 14, midY(this), 20, { speed: [30, 120], life: [0.3, 0.8], size: [1, 3], colors: ['#8d84b5', '#5b5380'], add: false, grav: 200 }); this.go('stunned', 1.6); }
      else if (this.stateT <= 0) this.rest('charge');
    }
    else if (s === 'stunned') { this.vx = 0; if (this.stateT <= 0) this.rest('stun'); }
    else if (s === 'recover') { this.vx = 0; if (this.stateT <= 0) this.go('walk', 0); }
  }
  rest(what) { this.lastAtk = what; this.atkCd = this.phase2 ? rand(0.3, 0.8) : rand(0.8, 1.4); this.go('recover', what === 'slam' ? 0.8 : 0.55); }
  nextAttack(adx) {
    const ph2 = this.phase2, cycle = ph2 ? ['slam', 'charge', 'skulls', 'slam', 'summon', 'charge'] : ['slam', 'skulls', 'slam', 'summon'];
    let a = cycle[this.pattern++ % cycle.length];
    if (adx < 38) a = 'slam';
    if (a === 'summon' && World.enemies.filter(e => e.summoned && !e.dead).length >= 3) a = 'skulls';
    if (a === 'slam') this.go('slam_wind', ph2 ? 0.6 : 0.85);
    else if (a === 'skulls') this.go('skull_wind', 0.85);
    else if (a === 'summon') { this.go('summon_wind', 1.1); Sfx.play('summon'); }
    else this.go('charge_wind', 0.65);
  }
  slam() {
    const fx = midX(this), fy = this.y + this.h;
    Sfx.play('slam'); FX.shake(6, 0.5); FX.flash('#ffffff', 0.18); FX.pulse(fx, fy, 110, 0.4, 'rgba(60,220,130,0.6)');
    const hb = { x: this.face > 0 ? this.x + this.w - 4 : this.x - 30, y: this.y + 6, w: 34, h: this.h - 6 };
    if (overlap(hb, World.player)) World.player.hurt(2, { fromX: fx });
    for (const d of [-1, 1]) World.projs.push(new Proj({ kind: 'wave', owner: 'enemy', x: fx + d * 16, y: fy - 7, vx: d * (this.phase2 ? 190 : 150), vy: 0, r: 7, dmg: 1, life: 2.4 }));
    FX.burst(fx + this.face * 22, fy, 24, { ang: -Math.PI / 2, spread: 2.6, speed: [40, 160], life: [0.3, 0.9], size: [1, 3], colors: ['#8d84b5', '#5b5380', '#7dff9b'], add: false, grav: 380, coll: true });
  }
  skulls() {
    const p = World.player, sx = midX(this) + this.face * 6, sy = this.y + 2, n = this.phase2 ? 5 : 3;
    const base = Math.atan2(midY(p) - sy, midX(p) - sx);
    for (let i = 0; i < n; i++) {
      const a = base + (i - (n - 1) / 2) * 0.34;
      World.projs.push(new Proj({ kind: 'skull', owner: 'enemy', shootable: true, x: sx, y: sy, vx: Math.cos(a) * 95, vy: Math.sin(a) * 95, r: 5, dmg: 1, life: 5 }));
    }
    Sfx.play('summon'); FX.pulse(sx, sy, 60, 0.3, 'rgba(60,220,130,0.7)');
  }
  summon() {
    const n = Math.min(2, 4 - World.enemies.filter(e => e.summoned && !e.dead).length);
    for (let i = 0; i < n; i++) {
      const tx = clamp(Math.round((midX(this) + (i ? 1 : -1) * rand(60, 120)) / TS), 135, 166);
      const e = spawnEnemy(this.phase2 && i === 1 ? 'shield' : 'warrior', tx, G);
      e.rise = 0.9; e.summoned = true; e.lootMana = 0.3; e.lootHp = 0.1;
      FX.pulse(tx * TS + 8, G * TS, 60, 0.6, 'rgba(60,220,130,0.6)');
    }
    Sfx.play('summon'); FX.shake(2, 0.3);
  }
  die(o = {}) {
    this.dead = true; Game.kills++; Game.score += this.score;
    Game.slowT = 1.6; FX.freeze(0.25); FX.shake(9, 1.5); FX.flash('#ffffff', 0.9);
    Sfx.play('die'); Sfx.play('roar');
    const mx = midX(this), my = midY(this);
    for (let i = 0; i < 60; i++) FX.add({ x: mx + rand(-12, 12), y: my + rand(-18, 18), vx: rand(-150, 150), vy: rand(-260, -40), life: rand(1.5, 3), w: randi(2, 6), h: randi(1, 3), color: pick(['#ece5cd', '#b5ac91', '#d8d0b4']), grav: 520, coll: true, shrink: false, add: false });
    FX.burst(mx, my, 90, { speed: [40, 260], life: [0.6, 1.8], size: [1, 4], colors: ['#7dff9b', '#d9ffe6', '#b66bff', '#fff'], drag: 1.2, grav: -20 });
    FX.pulse(mx, my, 240, 1.4, 'rgba(120,255,170,0.8)');
    World.drop(mx - 24, my, true, true); World.drop(mx + 24, my, true, true);
  }

  // ---------- disegno ----------
  draw(c, cx, cy) {
    if (this.dead) return;
    const mx = midX(this), x = Math.round(mx - cx), y = Math.round(this.y + this.h - cy);
    if (x < -70 || x > W + 70) return;
    FX.light(mx, midY(this), 75, 0.9, 'rgba(60,220,130,0.3)');
    c.save();
    let yoff = 0;
    if (this.rise > 0) { c.beginPath(); c.rect(x - 40, y - 80, 80, 80); c.clip(); yoff = this.rise / 1.6 * 48; }
    c.translate(x, y + yoff); c.scale(this.face, 1);
    this.sprite(c);
    c.restore();
  }
  pose() {                                         // angolo dell'arma e braccia alzate
    const st = this.state, prog = this.sT > 0 ? clamp(1 - this.stateT / this.sT, 0, 1) : 0;
    let a = -0.55, up = false;
    if (st === 'slam_wind') a = lerp(-0.55, -2.7, 1 - (1 - prog) * (1 - prog)) + Math.sin(this.t * 50) * 0.04;
    else if (st === 'slam_hit') a = lerp(-2.7, 1.3, prog);
    else if (st === 'recover' && this.lastAtk === 'slam') a = lerp(1.3, -0.4, clamp(1 - this.stateT / 0.8, 0, 1));
    else if (st === 'skull_wind' || st === 'summon_wind') { a = -1.4; up = true; }
    else if (st === 'charge_wind') a = -2.3;
    else if (st === 'charge') a = -0.1;
    else if (st === 'stunned') a = 1.0;
    return { a, up, prog };
  }
  sprite(c) {
    const fl = this.flash > 0, bone = fl ? '#fff' : '#ece5cd', shade = fl ? '#fff' : '#b5ac91', dark = '#241c2e', steel = fl ? '#fff' : '#5c5874';
    const st = this.state, { a, up } = this.pose(), moving = Math.abs(this.vx) > 8, sw = moving ? Math.sin(this.walkT) * 3 : 0;
    const crouch = st === 'charge_wind' ? 3 : 0;
    const lag = clamp(-this.vx * this.face * 0.04, -3, 8);
    c.fillStyle = '#3a1230'; c.beginPath();                                   // mantello
    c.moveTo(-8, -34 + crouch); c.lineTo(4, -34 + crouch); c.lineTo(-2 - lag, -4); c.lineTo(-18 - lag + Math.sin(this.t * 5) * 1.5, -3); c.fill();
    c.fillStyle = '#5a1f4a'; c.fillRect(-9, -33 + crouch, 2, 12);
    c.fillStyle = shade;                                                       // gambe
    c.fillRect(-7 + sw, -16, 4, 8); c.fillRect(-7 + sw * 1.2, -8, 4, 6); c.fillRect(-7 + sw * 1.2, -2, 7, 2);
    c.fillRect(3 - sw, -16, 4, 8); c.fillRect(3 - sw * 1.2, -8, 4, 6); c.fillRect(3 - sw * 1.2, -2, 7, 2);
    c.translate(0, crouch);
    c.fillStyle = bone; c.fillRect(-8, -19, 16, 4);                            // bacino
    c.fillStyle = dark; c.fillRect(-8, -33, 16, 14);                           // torace
    c.fillStyle = shade; c.fillRect(-2, -33, 4, 14);
    c.fillStyle = bone; for (let k = 0; k < 4; k++) c.fillRect(-8, -32 + k * 3.5, 16, 1.6);
    c.fillStyle = steel; c.fillRect(-12, -35, 8, 4); c.fillRect(4, -35, 8, 4);  // spallacci
    c.beginPath(); c.moveTo(-10, -35); c.lineTo(-9, -40); c.lineTo(-8, -35); c.moveTo(8, -35); c.lineTo(9, -40); c.lineTo(10, -35); c.fill();
    // braccio sinistro
    c.strokeStyle = shade; c.lineWidth = 3; c.lineCap = 'round'; c.beginPath(); c.moveTo(-8, -32);
    if (up) c.lineTo(-8, -50); else c.lineTo(-10, -18); c.stroke();
    // braccio destro + grande spada
    const hx = 8 + Math.cos(a) * 8, hy = -32 + Math.sin(a) * 8;
    c.beginPath(); c.moveTo(8, -32); c.lineTo(hx, hy); c.stroke();
    c.save(); c.translate(hx, hy); c.rotate(a);
    c.fillStyle = '#6b4a34'; c.fillRect(-4, -1.5, 5, 3); c.fillStyle = '#d9a93a'; c.fillRect(1, -4.5, 2, 9);
    c.fillStyle = fl ? '#fff' : '#8d89a6'; c.fillRect(3, -2, 26, 4); c.fillStyle = '#d3cfe6'; c.fillRect(3, -2, 26, 1.5);
    c.beginPath(); c.moveTo(29, -2); c.lineTo(34, 0); c.lineTo(29, 2); c.fill();
    c.restore();
    c.fillStyle = bone; c.fillRect(-2, -37, 4, 2);                             // collo
    c.fillRect(-6, -47, 12, 10); c.fillRect(-4, -37, 8, 2);                     // teschio e mascella
    c.fillStyle = dark; c.fillRect(-4, -44, 3, 3); c.fillRect(1, -44, 3, 3); c.fillRect(0, -41, 1, 2);
    for (let k = -3; k <= 2; k += 2) c.fillRect(k, -37, 1, 1);
    const eye = this.phase2 ? '#ff6a3a' : '#7dff9b';
    c.fillStyle = eye; c.fillRect(-3, -43, 1, 1); c.fillRect(2, -43, 1, 1);
    c.fillStyle = '#d9a93a'; c.fillRect(-6, -49, 12, 2);                         // corona
    c.beginPath(); for (const k of [-6, -2, 2]) { c.moveTo(k, -49); c.lineTo(k + 2, -55); c.lineTo(k + 4, -49); } c.fill();
    c.fillStyle = '#b66bff'; c.fillRect(-1, -49, 2, 2);
    if (st === 'stunned') {                                                      // stelline sopra la testa
      for (let k = 0; k < 3; k++) { const q = this.t * 5 + k * 2.1; c.fillStyle = '#ffe08a'; c.fillRect(Math.cos(q) * 9 - 1, -58 + Math.sin(q) * 2, 2, 2); }
    }
  }
  drawGlow(c, cx, cy) {
    if (this.dead || this.rise > 0.5) return;
    const x = Math.round(midX(this) - cx), y = Math.round(this.y + this.h - cy);
    if (x < -70 || x > W + 70) return;
    const { up, prog } = this.pose(), crouch = this.state === 'charge_wind' ? 3 : 0;
    c.save(); c.translate(x, y + crouch); c.scale(this.face, 1); c.globalCompositeOperation = 'lighter';
    const col = this.phase2 ? '#ff6a3a' : '#7dff9b';
    const g = (px, py, r, color, al) => { const q = c.createRadialGradient(px, py, 0, px, py, r); q.addColorStop(0, color); q.addColorStop(1, 'rgba(0,0,0,0)'); c.globalAlpha = al; c.fillStyle = q; c.fillRect(px - r, py - r, r * 2, r * 2); };
    g(-2.5, -42.5, 7, col, 0.9); g(2.5, -42.5, 7, col, 0.9); g(0, -48, 6, '#b66bff', 0.7);
    if (up) { const r = 4 + prog * 10; g(-8, -54, r * 1.6, col, 0.85); c.globalAlpha = 1; c.fillStyle = '#fff'; c.fillRect(-9, -55, 2, 2); }
    c.restore();
  }
}
