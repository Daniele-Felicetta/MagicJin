'use strict';
// ===== Scenario: cielo, parallasse, nebbia e decorazioni =====
const Scenery = {
  sky: null, layers: [], stars: [], mist: null,

  init() {
    const rnd = seeded(77);
    for (let i = 0; i < 90; i++) this.stars.push({ x: rnd() * W, y: rnd() * 140, s: rnd() < 0.15 ? 2 : 1, p: rnd() * 6 });
    this.sky = this.makeSky();
    this.layers = [
      { c: this.makeMountains(), f: 0.08, fy: 0.12, y: 130 },
      { c: this.makeCastle(), f: 0.18, fy: 0.2, y: 100 },
      { c: this.makeGraves(), f: 0.36, fy: 0.35, y: 160 },
    ];
    this.mist = this.makeMist();
  },
  canvas(w, h) { const c = document.createElement('canvas'); c.width = w; c.height = h; return c; },

  makeSky() {
    const c = this.canvas(W, H), g = c.getContext('2d');
    const gr = g.createLinearGradient(0, 0, 0, H);
    gr.addColorStop(0, '#05021a'); gr.addColorStop(0.45, '#160a36'); gr.addColorStop(0.75, '#3a184f'); gr.addColorStop(1, '#5e2458');
    g.fillStyle = gr; g.fillRect(0, 0, W, H);
    const mx = 372, my = 62, halo = g.createRadialGradient(mx, my, 6, mx, my, 70);
    halo.addColorStop(0, 'rgba(210,190,255,0.55)'); halo.addColorStop(1, 'rgba(210,190,255,0)');
    g.fillStyle = halo; g.fillRect(mx - 70, my - 70, 140, 140);
    g.fillStyle = '#efe6ff'; g.beginPath(); g.arc(mx, my, 20, 0, TAU); g.fill();
    g.fillStyle = '#d3c6ee';
    [[-6, -5, 5], [7, 4, 4], [-2, 9, 3], [8, -9, 2.5]].forEach(([dx, dy, r]) => { g.beginPath(); g.arc(mx + dx, my + dy, r, 0, TAU); g.fill(); });
    return c;
  },
  makeMountains() {
    const c = this.canvas(960, 170), g = c.getContext('2d');
    g.fillStyle = '#1b1038'; g.beginPath(); g.moveTo(0, 170);
    for (let x = 0; x <= 960; x += 6) {
      const a = x * TAU / 960;
      g.lineTo(x, 95 - Math.sin(a * 2 + 1) * 22 - Math.sin(a * 5 + 2) * 14 - Math.sin(a * 11) * 6 - Math.abs(Math.sin(a * 7)) * 10);
    }
    g.lineTo(960, 170); g.fill();
    return c;
  },
  makeCastle() {
    const c = this.canvas(960, 200), g = c.getContext('2d'), rnd = seeded(5), col = '#130a28';
    let x = 10;
    while (true) {
      const w = 36 + rnd() * 46, h = 50 + rnd() * 80, top = 200 - h;
      if (x + w > 950) break;
      g.fillStyle = col; g.fillRect(x, top, w, h);
      for (let b = 0; b < w - 4; b += 8) g.fillRect(x + b, top - 5, 5, 5);
      if (rnd() < 0.7) {
        const tw = 12 + rnd() * 8, tx = x + rnd() * (w - tw), th = 30 + rnd() * 40;
        g.fillRect(tx, top - th, tw, th);
        g.beginPath(); g.moveTo(tx - 2, top - th); g.lineTo(tx + tw / 2, top - th - 18 - rnd() * 10); g.lineTo(tx + tw + 2, top - th); g.fill();
        g.fillStyle = 'rgba(255,170,80,0.85)'; g.fillRect(tx + tw / 2 - 1, top - th + 8, 2, 5);
      }
      for (let k = 0; k < 2; k++) if (rnd() < 0.55) {
        g.fillStyle = rnd() < 0.5 ? 'rgba(255,170,80,0.7)' : 'rgba(150,90,255,0.6)';
        g.fillRect(x + 6 + rnd() * (w - 14), top + 10 + rnd() * (h - 30), 2, 4);
      }
      x += w + 10 + rnd() * 40;
    }
    return c;
  },
  makeGraves() {
    const c = this.canvas(960, 150), g = c.getContext('2d'), rnd = seeded(9);
    g.fillStyle = g.strokeStyle = '#0b0518'; g.lineCap = 'round';
    g.fillRect(0, 128, 960, 22);
    const branch = (x, y, len, ang, d) => {
      if (d === 0 || len < 3) return;
      const nx = x + Math.cos(ang) * len, ny = y + Math.sin(ang) * len;
      g.lineWidth = d * 0.9; g.beginPath(); g.moveTo(x, y); g.lineTo(nx, ny); g.stroke();
      branch(nx, ny, len * 0.72, ang - 0.2 - rnd() * 0.5, d - 1);
      if (rnd() < 0.8) branch(nx, ny, len * 0.7, ang + 0.2 + rnd() * 0.5, d - 1);
    };
    for (let x = 40; x < 880; x += 70 + rnd() * 90) {
      const k = rnd();
      if (k < 0.5) branch(x, 130, 26 + rnd() * 12, -Math.PI / 2 + (rnd() - 0.5) * 0.3, 5);
      else if (k < 0.8) {
        g.fillRect(x, 100, 34, 30); g.beginPath(); g.moveTo(x - 3, 100); g.lineTo(x + 17, 84); g.lineTo(x + 37, 100); g.fill();
        g.fillStyle = '#26143f'; g.fillRect(x + 13, 112, 8, 18); g.fillStyle = '#0b0518';
      } else for (let i = 0; i < 6; i++) {
        g.fillRect(x + i * 6, 110, 2, 20);
        g.beginPath(); g.moveTo(x + i * 6 - 1, 110); g.lineTo(x + i * 6 + 1, 105); g.lineTo(x + i * 6 + 3, 110); g.fill();
      }
    }
    return c;
  },
  makeMist() {
    const c = this.canvas(960, 70), g = c.getContext('2d'), rnd = seeded(31);
    for (let i = 0; i < 26; i++) {
      const x = rnd() * 960, y = 35 + rnd() * 10, r = 40 + rnd() * 70;
      for (const dx of [-960, 0, 960]) {
        g.setTransform(1, 0, 0, 0.3, 0, y);
        const gr = g.createRadialGradient(x + dx, 0, 0, x + dx, 0, r);
        gr.addColorStop(0, 'rgba(175,145,235,0.11)'); gr.addColorStop(1, 'rgba(175,145,235,0)');
        g.fillStyle = gr; g.fillRect(x + dx - r, -r, r * 2, r * 2);
      }
    }
    g.setTransform(1, 0, 0, 1, 0, 0);
    return c;
  },

  drawBackground(ctx, cx, cy, t) {
    ctx.drawImage(this.sky, 0, 0);
    ctx.fillStyle = '#e8dcff';
    for (const s of this.stars) {
      ctx.globalAlpha = 0.35 + 0.65 * Math.abs(Math.sin(t * 1.6 + s.p));
      ctx.fillRect(Math.round(((s.x - cx * 0.02) % W + W) % W), Math.round(s.y - cy * 0.03), s.s, s.s);
    }
    ctx.globalAlpha = 1;
    for (const L of this.layers) {
      const wd = L.c.width, ox = -((cx * L.f) % wd), oy = Math.round(L.y - cy * L.fy);
      for (let x = ox; x < W; x += wd) ctx.drawImage(L.c, Math.round(x), oy);
      if (L.f === 0.18) this.drawMist(ctx, cx, cy, t, 0.5, 168 - cy * 0.3, -5, 0.9);
    }
    this.drawMist(ctx, cx, cy, t, 0.75, 215 - cy * 0.5, 8, 0.8);
  },
  drawMist(ctx, cx, cy, t, f, y, sp, a) {
    ctx.globalAlpha = a;
    const ox = -((((cx * f + t * sp) % 960) + 960) % 960);
    for (let x = ox; x < W; x += 960) ctx.drawImage(this.mist, Math.round(x), Math.round(y));
    ctx.globalAlpha = 1;
  },

  // ---- decorazioni (z: 0 dietro al terreno, 1 davanti) ----
  drawDecor(ctx, cx, cy, t, z) {
    for (const d of Level.decor) {
      if (d.z !== z) continue;
      const sx = d.x - cx;
      if (sx < -90 || sx > W + 90) continue;
      this['d_' + d.t](ctx, Math.round(sx), Math.round(d.y - cy), d, t);
    }
  },
  d_tomb(c, x, y, d) {
    const v = d.v;
    c.fillStyle = '#3b3557'; c.fillRect(x - 7, y - 2, 14, 2);
    if (v === 0) { c.fillStyle = '#585279'; c.fillRect(x - 5, y - 13, 10, 11); c.fillRect(x - 4, y - 15, 8, 2); c.fillStyle = '#797299'; c.fillRect(x - 5, y - 13, 1, 11); c.fillStyle = '#2e2947'; c.fillRect(x - 1, y - 12, 2, 7); c.fillRect(x - 3, y - 10, 6, 2); }
    else if (v === 1) { c.fillStyle = '#585279'; c.fillRect(x - 6, y - 9, 12, 7); c.fillRect(x - 5, y - 11, 10, 2); c.fillStyle = '#797299'; c.fillRect(x - 6, y - 9, 12, 1); }
    else { c.fillStyle = '#585279'; c.beginPath(); c.moveTo(x - 4, y - 2); c.lineTo(x - 2, y - 20); c.lineTo(x + 2, y - 20); c.lineTo(x + 4, y - 2); c.fill(); c.fillStyle = '#797299'; c.fillRect(x - 3, y - 18, 1, 15); }
  },
  d_cross(c, x, y) { c.fillStyle = '#4a3a50'; c.fillRect(x - 1, y - 15, 2, 15); c.fillRect(x - 5, y - 11, 10, 2); c.fillStyle = '#6b5a70'; c.fillRect(x - 1, y - 15, 1, 15); },
  d_skulls(c, x, y) {
    c.fillStyle = '#d9d2b8'; for (const [dx, dy] of [[-5, 0], [1, 0], [-2, -5]]) { c.fillRect(x + dx, y + dy - 5, 5, 5); }
    c.fillStyle = '#251d30'; for (const [dx, dy] of [[-4, 0], [2, 0], [-1, -5]]) { c.fillRect(x + dx, y + dy - 3, 1, 2); c.fillRect(x + dx + 2, y + dy - 3, 1, 2); }
  },
  d_bones(c, x, y, d) {
    c.fillStyle = '#cfc8ae'; c.fillRect(x - 6, y - 2, 9, 2); c.fillRect(x - 7, y - 3, 2, 2); c.fillRect(x + 3, y - 3, 2, 2);
    if (d.v) { c.fillRect(x - 2, y - 6, 1, 4); c.fillRect(x, y - 7, 1, 5); c.fillRect(x + 2, y - 6, 1, 4); c.fillRect(x - 3, y - 4, 7, 1); }
  },
  d_urn(c, x, y) { c.fillStyle = '#6a4636'; c.fillRect(x - 4, y - 9, 8, 7); c.fillRect(x - 3, y - 11, 6, 2); c.fillRect(x - 3, y - 2, 6, 2); c.fillStyle = '#8c6048'; c.fillRect(x - 4, y - 9, 1, 7); },
  d_crystal(c, x, y, d, t) {
    const pul = 0.7 + 0.3 * Math.sin(t * 2 + x);
    for (const [dx, h, w] of [[-5, 9, 4], [0, 15, 5], [5, 7, 3]]) {
      c.fillStyle = '#7a45d6'; c.beginPath(); c.moveTo(x + dx - w / 2, y); c.lineTo(x + dx, y - h); c.lineTo(x + dx + w / 2, y); c.fill();
      c.fillStyle = '#c9a6ff'; c.beginPath(); c.moveTo(x + dx, y - h); c.lineTo(x + dx + w / 2, y); c.lineTo(x + dx, y); c.fill();
    }
    FX.light(d.x, d.y - 8, 38, 0.6 * pul, 'rgba(150,90,255,0.35)');
  },
  d_tree(c, x, y, d) {
    c.strokeStyle = '#1d1233'; c.lineCap = 'round';
    const br = (bx, by, len, ang, w, n) => {
      const nx = bx + Math.cos(ang) * len, ny = by + Math.sin(ang) * len;
      c.lineWidth = w; c.beginPath(); c.moveTo(bx, by); c.lineTo(nx, ny); c.stroke();
      if (n > 0) { br(nx, ny, len * 0.7, ang - 0.55 - d.v * 0.1, w * 0.7, n - 1); br(nx, ny, len * 0.65, ang + 0.5 + d.v * 0.1, w * 0.7, n - 1); }
    };
    br(x, y, 15, -Math.PI / 2 + (d.v - 1) * 0.12, 3.2, 3);
  },
  d_pillar(c, x, y) {
    c.fillStyle = '#231d3a'; c.fillRect(x - 8, 0, 16, y);
    c.fillStyle = '#2f2850'; c.fillRect(x - 8, 0, 3, y);
    c.fillStyle = '#17122b'; c.fillRect(x + 5, 0, 3, y);
    for (let yy = y - 40; yy > 0; yy -= 48) { c.fillStyle = '#17122b'; c.fillRect(x - 9, yy, 18, 3); }
    c.fillStyle = '#2f2850'; c.fillRect(x - 11, y - 8, 22, 8); c.fillRect(x - 10, y - 10, 20, 2);
  },
  d_torch(c, x, y, d, t) {
    c.fillStyle = '#2a2236'; c.fillRect(x - 1, y - 14, 2, 14); c.fillRect(x - 4, y - 2, 8, 2);
    c.fillStyle = '#51456a'; c.fillRect(x - 4, y - 17, 8, 3); c.fillRect(x - 3, y - 14, 6, 1);
    const f = (Math.sin(t * 13 + d.x) + Math.sin(t * 7.3 + d.x * 2)) * 0.5;
    const flame = (col, w, h) => { c.fillStyle = col; c.beginPath(); c.moveTo(x - w, y - 17); c.quadraticCurveTo(x - w - 1, y - 17 - h * 0.6, x + f * 1.5, y - 17 - h - f * 2); c.quadraticCurveTo(x + w + 1, y - 17 - h * 0.6, x + w, y - 17); c.fill(); };
    flame('#ff5a1a', 4, 12); flame('#ffb02e', 3, 9); flame('#fff2b0', 1.6, 5);
    FX.light(d.x, d.y - 22, 72, 0.95 + f * 0.05, 'rgba(255,140,40,0.42)');
    if (Math.random() < 0.05) FX.burst(d.x + rand(-2, 2), d.y - 26, 1, { speed: [8, 22], ang: -Math.PI / 2, spread: 0.8, life: [0.6, 1.1], size: [1, 1], colors: ['#ffb02e', '#ff6a1e'], grav: -6 });
  },
};
