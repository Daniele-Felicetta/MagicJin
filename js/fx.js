'use strict';
// ===== Effetti: particelle, luci, scossoni, testi fluttuanti =====
const FX = {
  parts: [], texts: [], lights: [], pulses: [],
  shakeAmp: 0, shakeT: 0, shakeMax: 1, freezeT: 0, flashA: 0, flashC: '#fff',

  add(p) {
    if (this.parts.length > 1400) this.parts.splice(0, 100);
    p.max = p.life; p.drag = p.drag || 0; p.grav = p.grav || 0; p.size = p.size || 1;
    this.parts.push(p);
  },
  // n particelle da (x,y). o: speed[min,max] life[min,max] size[min,max] colors grav drag add ang spread coll shrink
  burst(x, y, n, o = {}) {
    const speed = o.speed || [20, 80], life = o.life || [0.3, 0.7], size = o.size || [1, 2];
    const colors = o.colors || ['#fff'], ang = o.ang || 0, spread = o.spread === undefined ? TAU : o.spread;
    for (let i = 0; i < n; i++) {
      const a = ang + (Math.random() - 0.5) * spread, s = rand(speed[0], speed[1]);
      this.add({
        x: x + rand(-1, 1), y: y + rand(-1, 1), vx: Math.cos(a) * s, vy: Math.sin(a) * s,
        life: rand(life[0], life[1]), size: rand(size[0], size[1]), color: pick(colors),
        grav: o.grav || 0, drag: o.drag || 0, add: o.add !== false, coll: !!o.coll,
        shrink: o.shrink !== false, w: o.w, h: o.h,
      });
    }
  },
  text(x, y, str, color = '#fff') { this.texts.push({ x, y, str, color, t: 0, life: 0.9 }); },
  shake(a, t = 0.25) { if (a >= this.shakeAmp * (this.shakeT / this.shakeMax)) { this.shakeAmp = a; this.shakeT = t; this.shakeMax = t; } },
  freeze(t) { this.freezeT = Math.max(this.freezeT, t); },
  flash(c, a) { this.flashC = c; this.flashA = a; },
  light(x, y, r, a = 1, color = null) { this.lights.push({ x, y, r, a, color }); },
  pulse(x, y, r, t, color) { this.pulses.push({ x, y, r, t, max: t, color }); },   // luce temporanea (esplosioni)
  collectPulses() { for (const p of this.pulses) { const f = p.t / p.max; this.light(p.x, p.y, p.r * (0.4 + 0.6 * f), f, p.color); } },
  shakeOffset() {
    if (this.shakeT <= 0) return [0, 0];
    const a = this.shakeAmp * (this.shakeT / this.shakeMax);
    return [Math.round(rand(-a, a)), Math.round(rand(-a, a))];
  },

  update(dt) {
    for (let i = this.parts.length - 1; i >= 0; i--) {
      const p = this.parts[i];
      p.life -= dt;
      if (p.life <= 0) { this.parts[i] = this.parts[this.parts.length - 1]; this.parts.pop(); continue; }
      p.vy += p.grav * dt;
      if (p.drag) { const k = Math.max(0, 1 - p.drag * dt); p.vx *= k; p.vy *= k; }
      let nx = p.x + p.vx * dt, ny = p.y + p.vy * dt;
      if (p.coll) {   // ossa e detriti rimbalzano sul terreno
        if (Level.solid(Math.floor(nx / TS), Math.floor(p.y / TS))) { p.vx *= -0.4; nx = p.x; }
        if (p.vy > 0 && Level.isGround(Math.floor(p.x / TS), Math.floor(ny / TS))) {
          p.vy *= -0.35; p.vx *= 0.7; ny = p.y; if (Math.abs(p.vy) < 14) p.vy = 0;
        }
      }
      p.x = nx; p.y = ny;
    }
    for (let i = this.texts.length - 1; i >= 0; i--) { const t = this.texts[i]; t.t += dt; if (t.t >= t.life) this.texts.splice(i, 1); }
    for (let i = this.pulses.length - 1; i >= 0; i--) { const p = this.pulses[i]; p.t -= dt; if (p.t <= 0) this.pulses.splice(i, 1); }
    if (this.shakeT > 0) this.shakeT -= dt;
    if (this.flashA > 0) this.flashA = Math.max(0, this.flashA - dt * 2.2);
  },

  drawPart(ctx, p, cx, cy) {
    const f = p.life / p.max;
    ctx.globalAlpha = Math.min(1, f * 1.8);
    ctx.fillStyle = p.color;
    if (p.w) { ctx.fillRect(Math.round(p.x - cx), Math.round(p.y - cy), p.w, p.h); return; }
    const s = p.shrink ? Math.max(1, p.size * f) : p.size;
    ctx.fillRect(Math.round(p.x - cx - s / 2), Math.round(p.y - cy - s / 2), Math.ceil(s), Math.ceil(s));
  },
  drawNormal(ctx, cx, cy) {            // detriti: vengono scuriti dall'oscurità
    for (const p of this.parts) if (!p.add) this.drawPart(ctx, p, cx, cy);
    ctx.globalAlpha = 1;
  },
  drawAdd(ctx, cx, cy) {               // scintille e fiamme: emettono luce
    ctx.globalCompositeOperation = 'lighter';
    for (const p of this.parts) if (p.add) this.drawPart(ctx, p, cx, cy);
    ctx.globalCompositeOperation = 'source-over'; ctx.globalAlpha = 1;
  },
  drawTexts(ctx, cx, cy) {
    ctx.font = 'bold 8px monospace'; ctx.textAlign = 'center'; ctx.textBaseline = 'middle';
    for (const t of this.texts) {
      const f = t.t / t.life;
      ctx.globalAlpha = f < 0.65 ? 1 : 1 - (f - 0.65) / 0.35;
      const x = Math.round(t.x - cx), y = Math.round(t.y - cy - f * 14);
      ctx.fillStyle = '#000'; ctx.fillText(t.str, x + 1, y + 1);
      ctx.fillStyle = t.color; ctx.fillText(t.str, x, y);
    }
    ctx.globalAlpha = 1;
  },
  clear() { this.parts.length = 0; this.texts.length = 0; this.pulses.length = 0; this.lights.length = 0; this.shakeT = 0; this.freezeT = 0; this.flashA = 0; },
};
