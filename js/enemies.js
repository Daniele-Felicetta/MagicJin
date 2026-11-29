'use strict';
// ===== Nemici scheletrici =====
class Enemy {
  constructor(x, y, w, h) {                       // x,y = piedi (centro, base)
    this.w = w; this.h = h; this.x = x - w / 2; this.y = y - h;
    this.vx = 0; this.vy = 0; this.face = -1; this.onGround = false; this.wallDir = 0;
    this.hp = this.maxHp = 8; this.dead = false; this.untargetable = false;
    this.flash = 0; this.stun = 0; this.burnT = 0; this.burnTick = 0; this.barT = 0;
    this.score = 100; this.rise = 0; this.t = rand(0, 10); this.lootMana = 0.6; this.lootHp = 0.12;
    this.kbMul = 1; this.stunMul = 1; this.burnMul = 1;
  }
  // o: fromX, kb, stun, burn (secondi), pierce (ignora lo scudo), dot (danno da fuoco)
  hurt(dmg, o = {}) {
    if (this.dead || this.rise > 0) return 'ignored';
    this.hp -= dmg; this.flash = 0.1; this.barT = 2.2;
    const mx = midX(this), my = midY(this);
    if (o.dot) FX.text(mx + rand(-3, 3), this.y - 2, String(dmg), '#ff8a3d');
    else {
      const dir = sign(mx - (o.fromX === undefined ? mx : o.fromX)) || 1, kb = (o.kb === undefined ? 1 : o.kb) * this.kbMul;
      if (kb > 0) { this.vx = dir * 85 * kb; if (kb > 0.4) this.vy = Math.min(this.vy, -50 * kb); }
      this.stun = Math.max(this.stun, (o.stun === undefined ? 0.15 : o.stun) * this.stunMul);
      Sfx.play('hit');
      FX.burst(mx, my, 5, { speed: [20, 90], life: [0.2, 0.45], size: [1, 2], colors: ['#ece5cd', '#b5ac91'], add: false, grav: 220, coll: true });
      FX.text(mx, this.y - 2, String(dmg), '#ffe08a');
    }
    if (o.burn) this.burnT = Math.max(this.burnT, o.burn * this.burnMul);
    if (this.hp <= 0) { this.die(o); return 'kill'; }
    return 'hit';
  }
  tickBurn(dt) {
    if (this.burnT <= 0) return;
    this.burnT -= dt; this.burnTick -= dt;
    if (this.burnTick <= 0) { this.burnTick = 0.5; this.hurt(1, { dot: true }); if (this.dead) return; }
    if (Math.random() < dt * 40) FX.add({ x: midX(this) + rand(-4, 4), y: this.y + rand(2, this.h), vx: rand(-8, 8), vy: rand(-45, -15), life: rand(0.25, 0.5), size: rand(1, 3), color: pick(['#ffb02e', '#ff6a1e', '#ffd36e']), add: true });
  }
  die(o = {}) {
    this.dead = true;
    Game.kills++; Game.score += this.score;
    Sfx.play('rattle'); FX.shake(1.5, 0.12);
    const mx = midX(this), my = midY(this), push = sign(mx - (o.fromX === undefined ? mx : o.fromX)) * 40;
    for (let i = 0; i < 12; i++) FX.add({ x: mx + rand(-3, 3), y: my + rand(-6, 6), vx: rand(-90, 90) + push, vy: rand(-150, -30), life: rand(1.2, 2.2), w: randi(2, 4), h: randi(1, 2), color: pick(['#ece5cd', '#b5ac91', '#d8d0b4']), grav: 520, coll: true, shrink: false, add: false });
    FX.add({ x: mx, y: this.y + 4, vx: rand(-40, 40) + push, vy: -120, life: 2, w: 5, h: 5, color: '#ece5cd', grav: 520, coll: true, shrink: false, add: false });
    FX.burst(mx, my, 12, { speed: [20, 90], life: [0.3, 0.7], size: [1, 2], colors: ['#7dff9b', '#b66bff'], grav: -30 });
    World.drop(mx, my, Math.random() < this.lootMana, Math.random() < this.lootHp);
  }
}

const SK = {
  warrior: { hp: 8, patrol: 30, chase: 62, sight: 140, score: 100, mana: 0.6, hpDrop: 0.12, eye: '#8dff7a' },
  archer: { hp: 5, patrol: 18, chase: 40, sight: 215, score: 150, mana: 0.7, hpDrop: 0.18, eye: '#ffd36e' },
  shield: { hp: 14, patrol: 22, chase: 42, sight: 150, score: 250, mana: 0.9, hpDrop: 0.3, eye: '#ff5a5a' },
};

class Skeleton extends Enemy {
  constructor(type, x, y) {
    super(x, y, 10, 22);
    const S = SK[type];
    this.type = type; this.hp = this.maxHp = S.hp; this.score = S.score; this.sight = S.sight;
    this.patrolSpeed = S.patrol; this.chaseSpeed = S.chase; this.lootMana = S.mana; this.lootHp = S.hpDrop; this.eye = S.eye;
    this.face = Math.random() < 0.5 ? -1 : 1;
    this.state = 'idle'; this.stateT = rand(0.2, 1.2); this.atkCd = rand(0.3, 1); this.walkT = rand(0, 6);
    this.hitDone = false; this.turnT = 0; this.lostT = 0; this.flashShield = 0; this.aimAng = 0;
  }
  go(s, t) { this.state = s; this.stateT = t; }
  groundAhead(d) { return Level.isGround(Math.floor((d > 0 ? this.x + this.w + 3 : this.x - 3) / TS), Math.floor((this.y + this.h + 2) / TS)); }
  wallAhead(d) {
    const tx = Math.floor((d > 0 ? this.x + this.w + 2 : this.x - 2) / TS);
    return Level.solid(tx, Math.floor((this.y + this.h - 4) / TS)) || Level.solid(tx, Math.floor((this.y + 2) / TS));
  }
  blocked(d) { return this.wallAhead(d) || !this.groundAhead(d); }
  spot(dx) { this.face = dx > 0 ? 1 : -1; this.go('chase', 0); this.lostT = 0; FX.text(midX(this), this.y - 5, '!', '#ff5a5a'); }

  hurt(dmg, o = {}) {
    if (this.type === 'shield' && !o.pierce && !o.dot && o.fromX !== undefined && this.rise <= 0 && (o.fromX - midX(this)) * this.face > 0) {
      Sfx.play('clang'); this.flashShield = 0.12;
      FX.burst(midX(this) + this.face * 8, midY(this) - 2, 7, { speed: [30, 120], life: [0.1, 0.3], size: [1, 2], colors: ['#fff', '#ffe08a', '#9fb4ff'] });
      FX.text(midX(this), this.y - 2, 'BLOCCATO', '#9fb4ff');
      return 'block';
    }
    const was = this.state, r = super.hurt(dmg, o);
    if (r === 'hit' && !o.dot) {
      if (was === 'windup') { this.go('chase', 0); this.atkCd = Math.max(this.atkCd, 0.6); }
      if (was === 'idle' || was === 'patrol') { this.face = sign((o.fromX === undefined ? midX(World.player) : o.fromX) - midX(this)) || this.face; this.go('chase', 0); }
    }
    return r;
  }

  update(dt) {
    this.t += dt; this.flash = Math.max(0, this.flash - dt); this.flashShield = Math.max(0, this.flashShield - dt); this.barT = Math.max(0, this.barT - dt);
    if (this.rise > 0) {                                   // sbuca dal terreno
      this.rise -= dt;
      if (Math.random() < dt * 30) FX.burst(midX(this) + rand(-6, 6), this.y + this.h, 1, { ang: -Math.PI / 2, spread: 1, speed: [15, 50], life: [0.3, 0.6], size: [1, 3], colors: ['#8d84b5', '#5b5380', '#3d3560'], add: false, grav: 120 });
      return;
    }
    this.tickBurn(dt); if (this.dead) return;
    if (this.stun > 0) this.stun -= dt; else this.think(dt);
    this.vy = Math.min(this.vy + 980 * dt, 420);
    if (this.stun > 0) this.vx = approach(this.vx, 0, 500 * dt);
    moveEntity(this, dt);
    this.walkT += Math.abs(this.vx) * dt * 0.22;
    if (this.y > Level.h * TS + 40) this.dead = true;
  }
  think(dt) {
    const p = World.player, dx = midX(p) - midX(this), dy = midY(p) - midY(this), adx = Math.abs(dx);
    const see = !p.dead && adx < this.sight && Math.abs(dy) < 60 && !Level.ray(midX(this), this.y + 6, midX(p), midY(p));
    this.stateT -= dt; this.atkCd -= dt;
    switch (this.state) {
      case 'idle':
        this.vx = 0;
        if (see) this.spot(dx); else if (this.stateT <= 0) this.go('patrol', rand(2, 4));
        break;
      case 'patrol':
        this.vx = this.face * this.patrolSpeed;
        if (see) this.spot(dx);
        else if (this.blocked(this.face)) { this.face = -this.face; this.vx = 0; this.go('idle', rand(0.4, 1)); }
        else if (this.stateT <= 0) this.go('idle', rand(0.5, 1.2));
        break;
      case 'chase': this.chase(dt, dx, dy, adx, see); break;
      case 'windup':
        this.vx = 0;
        if (this.type === 'archer') { this.face = dx > 0 ? 1 : -1; this.aimAng = Math.atan2(midY(p) - (this.y + 8), Math.max(adx, 1)); }
        if (this.stateT <= 0) {
          if (this.type === 'archer') this.shoot();
          else { this.go('attack', 0.2); this.hitDone = false; this.vx = this.face * 60; Sfx.play('swing'); }
        }
        break;
      case 'attack': {
        this.vx = approach(this.vx, 0, 300 * dt);
        if (!this.hitDone) {
          const bx = this.face > 0 ? this.x + this.w - 2 : this.x - 12;
          if (overlap({ x: bx, y: this.y + 1, w: 14, h: this.h - 3 }, p) && p.hurt(1, { fromX: midX(this) })) this.hitDone = true;
        }
        if (this.stateT <= 0) { this.atkCd = rand(0.7, 1.3); this.go('chase', 0); }
        break;
      }
    }
  }
  chase(dt, dx, dy, adx, see) {
    if (!see) { this.lostT += dt; if (this.lostT > 2.5) { this.go('patrol', 2); return; } } else this.lostT = 0;
    const want = dx > 0 ? 1 : -1;
    if (this.type === 'archer') {
      this.face = want; this.vx = 0;
      if (adx < 64 && this.groundAhead(-this.face) && !this.wallAhead(-this.face)) this.vx = -this.face * this.chaseSpeed;   // indietreggia
      if (see && this.atkCd <= 0) { this.vx = 0; this.go('windup', 0.8); }
      return;
    }
    if (want !== this.face && adx > 5) {
      if (this.type === 'shield') { this.turnT += dt; if (this.turnT > 0.55) { this.face = want; this.turnT = 0; } }   // lo scudo gira lentamente: aggiralo!
      else this.face = want;
    } else this.turnT = 0;
    this.vx = 0;
    const reach = this.type === 'shield' ? 22 : 20;
    if (adx < reach && Math.abs(dy) < 24 && this.atkCd <= 0 && this.face === want) { this.go('windup', this.type === 'shield' ? 0.55 : 0.42); return; }
    if (adx > reach - 6 && !this.blocked(this.face)) this.vx = this.face * this.chaseSpeed;
  }
  shoot() {
    const p = World.player, sx = midX(this) + this.face * 7, sy = this.y + 9, tx = midX(p), ty = midY(p), d = Math.hypot(tx - sx, ty - sy) || 1, sp = 175;
    World.projs.push(new Proj({ kind: 'arrow', owner: 'enemy', x: sx, y: sy, vx: (tx - sx) / d * sp, vy: (ty - sy) / d * sp, r: 2, dmg: 1, life: 2.4 }));
    Sfx.play('arrow'); this.atkCd = rand(1.5, 2.3); this.go('chase', 0);
  }

  // ---------- disegno ----------
  draw(c, cx, cy) {
    if (this.dead) return;
    const mx = midX(this), x = Math.round(mx - cx), y = Math.round(this.y + this.h - cy);
    if (x < -40 || x > W + 40) return;
    if (this.burnT > 0) FX.light(mx, midY(this), 40, 0.8, 'rgba(255,130,40,0.4)');
    c.save();
    let yoff = 0;
    if (this.rise > 0) { c.beginPath(); c.rect(x - 24, y - 40, 48, 40); c.clip(); yoff = this.rise / 0.9 * 24; }
    c.translate(x, y + yoff); c.scale(this.face, 1);
    this.sprite(c);
    c.restore();
    if (this.barT > 0 && this.hp < this.maxHp) {
      c.fillStyle = 'rgba(0,0,0,0.7)'; c.fillRect(x - 8, y - 31, 16, 4);
      c.fillStyle = '#ff5a7a'; c.fillRect(x - 7, y - 30, Math.max(0, Math.round(14 * this.hp / this.maxHp)), 2);
    }
  }
  sprite(c) {
    const fl = this.flash > 0, bone = fl ? '#fff' : '#ece5cd', shade = fl ? '#fff' : '#b5ac91', dark = '#241c2e';
    const t = this.type, st = this.state, sw = Math.abs(this.vx) > 6 ? Math.sin(this.walkT) * 2.4 : 0;
    c.fillStyle = shade;                                                     // gambe
    c.fillRect(-2 + sw, -7, 2, 4); c.fillRect(-2 + sw * 1.2, -3, 2, 2); c.fillRect(-2 + sw * 1.2, -1, 4, 1);
    c.fillRect(1 - sw, -7, 2, 4); c.fillRect(1 - sw * 1.2, -3, 2, 2); c.fillRect(1 - sw * 1.2, -1, 4, 1);
    c.fillStyle = bone; c.fillRect(-3, -9, 6, 2);                            // bacino
    c.fillStyle = dark; c.fillRect(-3, -15, 6, 6);                           // torace
    c.fillStyle = shade; c.fillRect(-1, -15, 2, 6);
    c.fillStyle = bone; c.fillRect(-3, -14, 6, 1); c.fillRect(-3, -12, 6, 1); c.fillRect(-2, -10, 5, 1);
    c.fillStyle = shade; c.fillRect(-4, -14, 1, 6);                          // braccio dietro
    if (t === 'warrior') {                                                   // spada
      let a = -0.5;
      if (st === 'windup') a = -2.3 + Math.sin(this.t * 40) * 0.06;
      else if (st === 'attack') a = lerp(-2.3, 1.2, clamp(1 - this.stateT / 0.2, 0, 1));
      const hx = 2 + Math.cos(a) * 4, hy = -13 + Math.sin(a) * 4;
      c.strokeStyle = shade; c.lineWidth = 1.4; c.beginPath(); c.moveTo(2, -13); c.lineTo(hx, hy); c.stroke();
      c.save(); c.translate(hx, hy); c.rotate(a);
      c.fillStyle = '#6b4a34'; c.fillRect(-2, -1, 3, 2); c.fillStyle = '#9a8f78'; c.fillRect(1, -2, 1, 4);
      c.fillStyle = fl ? '#fff' : '#a9a5bd'; c.fillRect(2, -1, 11, 2); c.fillStyle = '#e4e0f0'; c.fillRect(2, -1, 11, 1);
      c.restore();
    } else if (t === 'archer') {                                             // arco
      const aim = st === 'windup', pull = aim ? clamp(1 - this.stateT / 0.8, 0, 1) * 5 : 0;
      c.save(); c.translate(2, -13); c.rotate(aim ? this.aimAng : -0.1);
      c.fillStyle = shade; c.fillRect(0, -1, 7, 1);
      c.strokeStyle = '#8a6a4a'; c.lineWidth = 1.5; c.beginPath(); c.arc(2, 0, 6, -1.2, 1.2); c.stroke();
      c.strokeStyle = '#e8e4f0'; c.lineWidth = 0.7; c.beginPath(); c.moveTo(4.17, -5.59); c.lineTo(4.17 - pull, 0); c.lineTo(4.17, 5.59); c.stroke();
      if (aim) { c.fillStyle = '#d8d0b4'; c.fillRect(4.17 - pull, -0.5, 11, 1); c.fillStyle = '#a8a2b8'; c.fillRect(15.2 - pull, -1.5, 2, 3); }
      c.restore();
    } else {                                                                 // scudo e elmo
      const sx = 5 + (st === 'attack' ? 3 : st === 'windup' ? -2 : 0);
      c.fillStyle = shade; c.fillRect(1, -13, 4, 1);
      c.fillStyle = this.flashShield > 0 ? '#fff' : '#4b3a76'; c.beginPath(); c.ellipse(sx, -9, 4, 9, 0, 0, TAU); c.fill();
      c.strokeStyle = this.flashShield > 0 ? '#fff' : '#b3a6e0'; c.lineWidth = 1; c.beginPath(); c.ellipse(sx, -9, 4, 9, 0, 0, TAU); c.stroke();
      c.fillStyle = '#b66bff'; c.fillRect(sx - 1, -11, 2, 4); c.fillRect(sx - 2, -10, 4, 2);
      c.fillStyle = fl ? '#fff' : '#6a6780'; c.fillRect(-4, -24, 9, 4); c.fillRect(-1, -26, 3, 2);
    }
    c.fillStyle = bone; c.fillRect(-3, -22, 7, 6); c.fillRect(-2, -16, 5, 1);   // teschio
    if (t === 'shield') { c.fillStyle = fl ? '#fff' : '#6a6780'; c.fillRect(-4, -24, 9, 3); c.fillRect(-1, -26, 3, 2); }
    c.fillStyle = dark; c.fillRect(-1, -20, 2, 2); c.fillRect(2, -20, 2, 2); c.fillRect(1, -18, 1, 1);
    c.fillStyle = st === 'windup' ? '#ff4040' : this.eye; c.fillRect(0, -19, 1, 1); c.fillRect(3, -19, 1, 1);
  }
  drawGlow(c, cx, cy) {                                // occhi luminosi sopra l'oscurità
    if (this.dead || this.rise > 0.3) return;
    const x = Math.round(midX(this) - cx), y = Math.round(this.y + this.h - cy);
    if (x < -30 || x > W + 30) return;
    c.save(); c.translate(x, y); c.scale(this.face, 1); c.globalCompositeOperation = 'lighter';
    const col = this.state === 'windup' ? '#ff3030' : this.eye;
    for (const ex of [0.5, 3.5]) {
      const g = c.createRadialGradient(ex, -18.5, 0, ex, -18.5, 4.5); g.addColorStop(0, col); g.addColorStop(1, 'rgba(0,0,0,0)');
      c.globalAlpha = 0.85; c.fillStyle = g; c.fillRect(ex - 4.5, -23, 9, 9);
    }
    c.restore();
  }
}

function spawnEnemy(type, tx, ty) {
  const x = tx * TS + TS / 2, y = ty * TS;
  const e = type === 'boss' ? new Boss(x, y) : new Skeleton(type, x, y);
  World.enemies.push(e);
  return e;
}
