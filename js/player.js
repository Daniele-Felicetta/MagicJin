'use strict';
// ===== Il Mago (Jin) =====
const PL = { w: 10, h: 18, run: 105, accel: 820, airAccel: 620, fric: 980, jumpV: 332, grav: 980, maxFall: 420, coyote: 0.1, buffer: 0.12, maxHp: 6, maxMana: 100 };

class Player {
  constructor(x, y) { this.w = PL.w; this.h = PL.h; this.spawn(x, y); }
  // x,y = piedi (centro, base)
  spawn(x, y) {
    this.x = x - this.w / 2; this.y = y - this.h; this.vx = 0; this.vy = 0;
    this.face = 1; this.onGround = false; this.wallDir = 0;
    this.hp = PL.maxHp; this.mana = PL.maxMana; this.dead = false; this.deadT = 0;
    this.inv = 1; this.kbT = 0; this.coyote = 0; this.jumpBuf = 0; this.airJumps = 1; this.dropT = 0;
    this.cd = { fire: 0, arcane: 0 }; this.charging = false; this.charge = 0; this.chargeMouse = false;
    this.castT = 0; this.aim = { x: 1, y: 0 }; this.lastSpell = 'fire'; this.noManaT = 0;
    this.t = 0; this.run = 0; this.squash = 0; this.safe = { x, y }; this.safeT = 0;
  }
  hand() { return { x: midX(this) + this.aim.x * 10, y: this.y + 8 + this.aim.y * 10 }; }

  // ---------- mira ----------
  aimVec(viaMouse) {
    const sx = midX(this), sy = this.y + 8;
    if (viaMouse) {
      const dx = Input.mouse.x + World.cam.x - sx, dy = Input.mouse.y + World.cam.y - sy, d = Math.hypot(dx, dy) || 1;
      this.face = dx >= 0 ? 1 : -1;
      return { x: dx / d, y: dy / d };
    }
    let best = null, bd = 1e9;                         // tastiera: mira assistita sul nemico più vicino davanti a noi
    for (const e of World.enemies) {
      if (e.dead || e.untargetable) continue;
      const ex = midX(e), ey = midY(e), dx = ex - sx, dy = ey - sy, d = Math.hypot(dx, dy);
      if (sign(dx) !== this.face || d > 280 || d < 6) continue;
      if (Math.atan2(Math.abs(dy), Math.abs(dx)) > 0.8 || Level.ray(sx, sy, ex, ey)) continue;
      if (d < bd) { bd = d; best = { x: dx / d, y: dy / d }; }
    }
    return best || { x: this.face, y: 0 };
  }
  spells(dt) {
    const M = Input.mouse, fk = Input.held('fire'), ak = Input.held('arcane'), arcWant = ak || M.r;
    const F = SPELLS.fire, A = SPELLS.arcane;
    this.noManaT -= dt;
    if ((fk || M.l) && this.cd.fire <= 0 && !this.charging) {
      if (this.mana >= F.mana) {
        this.aim = this.aimVec(!fk); this.mana -= F.mana; this.cd.fire = F.cd;
        this.castT = 0.22; this.lastSpell = 'fire'; F.cast(this, this.aim, 0);
      } else if (this.noManaT <= 0) { this.noManaT = 0.7; FX.text(midX(this), this.y - 6, 'Mana!', '#9a7bff'); }
    }
    if (!this.charging) {
      if (arcWant && this.cd.arcane <= 0) {
        if (this.mana >= A.mana) { this.charging = true; this.charge = 0; this.chargeMouse = !ak; this.mana -= A.mana; this.lastSpell = 'arcane'; Sfx.play('charge'); }
        else if (this.noManaT <= 0) { this.noManaT = 0.7; FX.text(midX(this), this.y - 6, 'Mana!', '#9a7bff'); }
      }
    } else {
      this.aim = this.aimVec(this.chargeMouse);
      if (arcWant) {
        if (this.charge < 1 && this.mana > 0) { this.charge = Math.min(1, this.charge + dt / A.charge); this.mana = Math.max(0, this.mana - 24 * dt); }
        const h = this.hand(), a = rand(0, TAU), r = 12 + this.charge * 6;     // particelle risucchiate verso la mano
        if (Math.random() < dt * 45) FX.add({ x: h.x + Math.cos(a) * r, y: h.y + Math.sin(a) * r, vx: -Math.cos(a) * r * 5, vy: -Math.sin(a) * r * 5, life: 0.2, size: 1, color: pick(['#d9b3ff', '#8a4dff', '#fff']), add: true });
      } else {
        A.cast(this, this.aim, this.charge < 0.18 ? 0 : this.charge);
        this.charging = false; this.charge = 0; this.cd.arcane = A.cd; this.castT = 0.25;
      }
    }
    if (!this.charging) this.mana = Math.min(PL.maxMana, this.mana + 14 * dt);
  }

  // ---------- aggiornamento ----------
  update(dt) {
    this.t += dt;
    if (this.dead) { this.deadT += dt; return; }
    this.inv = Math.max(0, this.inv - dt); this.kbT = Math.max(0, this.kbT - dt);
    this.castT = Math.max(0, this.castT - dt); this.dropT = Math.max(0, this.dropT - dt);
    this.squash *= Math.max(0, 1 - dt * 14);
    this.cd.fire = Math.max(0, this.cd.fire - dt); this.cd.arcane = Math.max(0, this.cd.arcane - dt);

    const dir = (Input.held('right') ? 1 : 0) - (Input.held('left') ? 1 : 0);
    if (this.kbT <= 0) {
      const acc = dir ? (this.onGround ? PL.accel : PL.airAccel) : (this.onGround ? PL.fric : PL.airAccel * 0.4);
      this.vx = approach(this.vx, dir * PL.run * (this.charging ? 0.55 : 1), acc * dt);
      if (dir) this.face = dir;
    }
    // salto: coyote time, buffer, doppio salto, discesa dalle piattaforme
    const jp = Input.pressed('jump');
    this.jumpBuf = jp ? PL.buffer : this.jumpBuf - dt;
    if (this.onGround) { this.coyote = PL.coyote; this.airJumps = 1; } else this.coyote -= dt;
    if (jp && Input.held('down') && this.onGround && this.onThinPlat()) { this.dropT = 0.22; this.onGround = false; this.coyote = 0; this.jumpBuf = 0; this.y += 1; }
    else if (this.jumpBuf > 0 && this.coyote > 0) {
      this.vy = -PL.jumpV; this.jumpBuf = 0; this.coyote = 0; this.onGround = false; this.squash = -0.22; Sfx.play('jump');
      this.dust(4);
    } else if (jp && !this.onGround && this.airJumps > 0 && this.coyote <= 0) {
      this.airJumps--; this.vy = -PL.jumpV * 0.95; this.squash = -0.2; Sfx.play('djump');
      FX.burst(midX(this), this.y + this.h, 14, { ang: Math.PI / 2, spread: Math.PI * 1.3, speed: [30, 90], life: [0.25, 0.5], size: [1, 2], colors: ['#d9b3ff', '#8a4dff', '#fff'], drag: 3 });
      FX.pulse(midX(this), this.y + this.h, 40, 0.2, 'rgba(160,90,255,0.6)');
    }
    if (Input.released('jump') && this.vy < -120) this.vy *= 0.5;       // salto variabile
    this.vy = Math.min(this.vy + (this.vy > 0 ? PL.grav * 1.2 : PL.grav) * dt, PL.maxFall);

    const wasGround = this.onGround, pvy = this.vy;
    moveEntity(this, dt);
    if (this.onGround && !wasGround && pvy > 140) { this.squash = Math.min(0.3, pvy / 1500); Sfx.play('land'); this.dust(5); }
    this.run += Math.abs(this.vx) * dt * 0.2;
    if (this.onGround && Math.abs(this.vx) > 60 && Math.random() < dt * 9) this.dust(1);

    this.spells(dt);
    if (this.charging || this.castT > 0) this.face = this.aim.x >= 0 ? 1 : -1;

    // ultimo punto sicuro (per risalire dopo una caduta)
    if (this.onGround && this.edgesSolid()) { this.safeT += dt; if (this.safeT > 0.4) this.safe = { x: midX(this), y: this.y + this.h }; } else this.safeT = 0;
    if (this.inv <= 0 && Level.spikeAt(this)) { this.hurt(1, { fromX: midX(this) }); this.vy = -230; }
    if (this.y > Level.h * TS + 24) this.fall();
    // aura spettrale
    if (Math.random() < dt * 16) FX.add({ x: midX(this) + rand(-5, 5), y: this.y + rand(8, 17), vx: rand(-6, 6), vy: rand(-24, -8), life: rand(0.5, 0.9), size: 1, color: pick(['#b66bff', '#8a4dff', '#d9b3ff']), add: true });
  }
  dust(n) { FX.burst(midX(this), this.y + this.h, n, { ang: -Math.PI / 2, spread: Math.PI * 0.9, speed: [15, 45], life: [0.2, 0.4], size: [1, 2], colors: ['#8d84b5', '#5b5380'], add: false, grav: 30 }); }
  tilesBelow() { const ty = Math.floor((this.y + this.h + 1) / TS), a = []; for (let tx = Math.floor(this.x / TS); tx <= Math.floor((this.x + this.w - 0.01) / TS); tx++) a.push(Level.get(tx, ty)); return a; }
  onThinPlat() { const a = this.tilesBelow(); return a.includes(T.PLAT) && !a.includes(T.SOLID); }
  edgesSolid() { const a = this.tilesBelow(); return a.length > 0 && a.every(v => v === T.SOLID); }

  hurt(n, o = {}) {
    if (this.dead || this.inv > 0) return false;
    this.hp -= n; this.inv = 1.1;
    const dir = sign(midX(this) - (o.fromX === undefined ? midX(this) : o.fromX)) || -this.face;
    this.vx = dir * 150; this.vy = -170; this.kbT = 0.22; this.onGround = false;
    Sfx.play('hurt'); FX.shake(3, 0.25); FX.freeze(0.06); FX.flash('#ff2040', 0.35);
    FX.burst(midX(this), midY(this), 10, { speed: [30, 120], life: [0.2, 0.5], size: [1, 3], colors: ['#ff5a7a', '#d9b3ff'] });
    if (this.hp <= 0) this.die();
    return true;
  }
  fall() {
    this.hp -= 1; Sfx.play('hurt'); FX.shake(3, 0.3); FX.flash('#ff2040', 0.3);
    this.x = this.safe.x - this.w / 2; this.y = this.safe.y - this.h - 1; this.vx = this.vy = 0; this.inv = 1.6;
    FX.burst(midX(this), midY(this), 14, { speed: [30, 120], life: [0.3, 0.7], size: [1, 3], colors: ['#d9b3ff', '#8a4dff'] });
    if (this.hp <= 0) this.die();
  }
  die() {
    if (this.dead) return;
    this.dead = true; this.hp = 0; this.charging = false; this.deadT = 0;
    Sfx.play('die'); FX.shake(5, 0.5); FX.freeze(0.12);
    FX.burst(midX(this), midY(this), 40, { speed: [20, 170], life: [0.5, 1.4], size: [1, 3], colors: ['#d9b3ff', '#8a4dff', '#b66bff', '#fff'], drag: 1.5, grav: -30 });
    FX.pulse(midX(this), midY(this), 110, 0.7, 'rgba(160,90,255,0.7)');
  }
  heal(n) { this.hp = Math.min(PL.maxHp, this.hp + n); }
  addMana(n) { this.mana = Math.min(PL.maxMana, this.mana + n); }

  // ---------- disegno ----------
  transform(c, cx, cy) {
    c.translate(Math.round(midX(this) - cx), Math.round(this.y + this.h - cy));
    c.scale(this.face * (1 + this.squash), 1 - this.squash);
  }
  draw(c, cx, cy) {
    if (this.dead) return;
    FX.light(midX(this), midY(this), 78, 0.95, 'rgba(170,110,255,0.28)');
    if (this.charging) { const h = this.hand(); FX.light(h.x, h.y, 26 + this.charge * 34, 0.8, 'rgba(160,90,255,0.45)'); }
    if (this.inv > 0 && Math.floor(this.t * 24) % 2) return;
    const lx = this.aim.x * this.face, ly = this.aim.y, casting = this.castT > 0 || this.charging;
    const col = SPELLS[this.lastSpell].color, t = this.t, vl = this.vx * this.face;
    const air = !this.onGround, moving = !air && Math.abs(this.vx) > 10;
    const bob = !air && !moving ? Math.round(Math.sin(t * 4) * 0.6) : 0;
    c.save(); this.transform(c, cx, cy);
    // bastone con cristallo (dietro)
    c.fillStyle = '#4a3324'; c.fillRect(-8, -24, 1, 24); c.fillStyle = '#6b4a34'; c.fillRect(-8, -24, 1, 3);
    c.fillStyle = col; c.beginPath(); c.moveTo(-7.5, -30); c.lineTo(-5.5, -27); c.lineTo(-7.5, -24); c.lineTo(-9.5, -27); c.fill();
    c.fillStyle = '#fff'; c.fillRect(-8, -28, 1, 2);
    // mantello che segue il movimento
    const tx = -6 - clamp(vl * 0.045, -2, 7) + Math.sin(t * 7) * 0.8, ty = -3 + clamp(-this.vy * 0.025, -5, 5);
    c.fillStyle = '#1b0f46'; c.beginPath(); c.moveTo(-3, -14); c.lineTo(1, -14); c.lineTo(tx + 3, ty); c.lineTo(tx, ty + 1); c.fill();
    // stivali
    const st = moving ? Math.sin(this.run) * 2.5 : 0;
    c.fillStyle = '#120a2e'; c.fillRect(-3 + st, air ? -4 : -2, 3, 2); c.fillRect(1 - st, air ? -4 : -2, 3, 2);
    // tunica
    c.fillStyle = '#2b1a6c'; c.beginPath(); c.moveTo(-4, -14); c.lineTo(4, -14); c.lineTo(6, -2);
    for (let i = 0; i <= 4; i++) c.lineTo(6 - i * 3, -2 - (i % 2) * 2 + Math.sin(t * 9 + i) * 0.5);
    c.lineTo(-6, -2); c.closePath(); c.fill();
    c.fillStyle = '#1a0f4d'; c.beginPath(); c.moveTo(-4, -14); c.lineTo(-1, -14); c.lineTo(-1, -2); c.lineTo(-6, -2); c.fill();
    c.fillStyle = '#7e5ee0'; c.fillRect(4, -13, 1, 9);
    c.fillStyle = '#b27dff'; c.fillRect(-5, -3, 11, 1);
    c.fillStyle = '#8f55ff'; c.fillRect(-4, -8, 9, 1); c.fillStyle = '#ffd37a'; c.fillRect(1, -9, 2, 3);
    // braccio: si tende verso il bersaglio quando lancia
    const hx = casting ? 2 + lx * 9 : 4, hy = casting ? -12 + ly * 9 : -6;
    c.strokeStyle = '#2f1d70'; c.lineWidth = 2; c.beginPath(); c.moveTo(2, -12); c.lineTo(hx, hy); c.stroke();
    c.fillStyle = '#d8c8ff'; c.fillRect(Math.round(hx) - 1, Math.round(hy) - 1, 2, 2);
    // cappuccio con il volto nell'ombra
    c.translate(0, bob);
    c.fillStyle = '#33227f'; c.beginPath();
    [[-5, -13], [-5, -19], [-3, -23], [-7, -26], [0, -24.5], [3, -23], [5, -19], [5, -13]].forEach(([x, y], i) => i ? c.lineTo(x, y) : c.moveTo(x, y));
    c.fill();
    c.fillStyle = '#6a4ed0'; c.fillRect(5, -19, 1, 6); c.fillRect(0, -24, 3, 1); c.fillRect(2, -23, 2, 1);
    c.fillStyle = '#1e1260'; c.fillRect(-5, -19, 1, 5);
    c.fillStyle = '#07040f'; c.fillRect(0, -21, 5, 6);
    c.fillStyle = '#fff'; c.fillRect(1, -19, 1, 1); c.fillRect(3, -19, 1, 1);
    c.restore();
  }
  // parte emissiva: occhi, cristallo, rune orbitanti, carica (disegnata sopra l'oscurità)
  drawGlow(c, cx, cy) {
    if (this.dead || (this.inv > 0 && Math.floor(this.t * 24) % 2)) return;
    const col = SPELLS[this.lastSpell].color, t = this.t, pulse = 0.75 + 0.25 * Math.sin(t * 5);
    c.save(); this.transform(c, cx, cy); c.globalCompositeOperation = 'lighter';
    const g = (x, y, r, a, color) => { const q = c.createRadialGradient(x, y, 0, x, y, r); q.addColorStop(0, color); q.addColorStop(1, 'rgba(0,0,0,0)'); c.globalAlpha = a; c.fillStyle = q; c.fillRect(x - r, y - r, r * 2, r * 2); c.globalAlpha = 1; };
    g(1.5, -18.5, 2.6, 0.75, '#d9b3ff'); g(3.5, -18.5, 2.6, 0.75, '#d9b3ff');
    c.fillStyle = '#fff'; c.fillRect(1, -19, 1, 1); c.fillRect(3, -19, 1, 1);
    g(-7.5, -27, 9, 0.8 * pulse, col);
    const chg = this.charging ? this.charge : 0, rad = 13 - chg * 3;
    for (let k = 0; k < 3; k++) {                                   // rune che orbitano attorno al torso
      const a = t * (2 + chg * 5) + k * TAU / 3, px = Math.cos(a) * rad, py = -9 + Math.sin(a) * 5;
      c.globalAlpha = 0.55 + 0.45 * Math.sin(a); c.fillStyle = '#c9a6ff';
      c.fillRect(Math.round(px) - 1, Math.round(py) - 1, 2, 2); c.fillRect(Math.round(px), Math.round(py) - 2, 1, 4);
    }
    c.globalAlpha = 1;
    if (this.charging || this.castT > 0.12) {                        // sfera di energia nella mano
      const h = this.hand(), full = this.charge >= 1;
      c.restore(); c.save(); c.globalCompositeOperation = 'lighter';
      const r = this.charging ? 2 + this.charge * 5 + (full ? Math.sin(t * 30) * 0.8 : 0) : 4;
      const ox = h.x - cx + (this.charging ? this.aim.x * 3 : 0), oy = h.y - cy + (this.charging ? this.aim.y * 3 : 0);
      const q = c.createRadialGradient(ox, oy, 0, ox, oy, r * 1.7);
      q.addColorStop(0, '#fff'); q.addColorStop(0.3, this.lastSpell === 'fire' ? '#ffb02e' : '#c58bff'); q.addColorStop(1, 'rgba(120,50,255,0)');
      c.globalAlpha = 0.9; c.fillStyle = q; c.fillRect(ox - r * 1.7, oy - r * 1.7, r * 3.4, r * 3.4);
    }
    c.restore();
  }
}
