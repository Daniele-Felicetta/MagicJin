'use strict';
// ===== Livello: mappa a tile, collisioni, rendering del terreno =====
const T = { AIR: 0, SOLID: 1, PLAT: 2, SPIKE: 3 };
const G = 19;                                   // riga del terreno principale

const Level = {
  w: 170, h: 24, tiles: null, canvas: null, g: null, gen: 0,
  decor: [], spawns: [], pickups: [], checkpoints: [],
  zones: [[0, 'Il Cimitero Maledetto'], [42, 'Le Catacombe'], [86, 'La Cripta degli Scudi'], [130, 'La Sala del Re delle Ossa']],
  gate: { x0: 131, x1: 132, y0: 8, y1: 18, trigger: 138 * TS, closed: false },

  get(tx, ty) {
    if (tx < 0 || tx >= this.w) return T.SOLID;       // muri invisibili ai lati
    if (ty < 0 || ty >= this.h) return T.AIR;
    return this.tiles[ty * this.w + tx];
  },
  solid(tx, ty) { return this.get(tx, ty) === T.SOLID; },
  isGround(tx, ty) { const v = this.get(tx, ty); return v === T.SOLID || v === T.PLAT; },
  set(tx, ty, v) { if (tx >= 0 && tx < this.w && ty >= 0 && ty < this.h) this.tiles[ty * this.w + tx] = v; },
  fill(x0, y0, x1, y1, v) { for (let y = y0; y <= y1; y++) for (let x = x0; x <= x1; x++) this.set(x, y, v); },
  surface(tx) { for (let y = 0; y < this.h; y++) if (this.get(tx, y) === T.SOLID) return y; return -1; },
  // true se tra i due punti c'è un blocco solido
  ray(x0, y0, x1, y1) {
    const dx = x1 - x0, dy = y1 - y0, n = Math.ceil(Math.hypot(dx, dy) / 4);
    for (let i = 1; i < n; i++) if (this.solid(Math.floor((x0 + dx * i / n) / TS), Math.floor((y0 + dy * i / n) / TS))) return true;
    return false;
  },
  // true se l'area del rettangolo tocca spuntoni
  spikeAt(e) {
    const ty = Math.floor((e.y + e.h - 1) / TS);
    for (let tx = Math.floor(e.x / TS); tx <= Math.floor((e.x + e.w - 1) / TS); tx++)
      if (this.get(tx, ty) === T.SPIKE && e.y + e.h > ty * TS + 6) return true;
    return false;
  },
  zoneAt(px) { let z = this.zones[0]; for (const q of this.zones) if (px >= q[0] * TS) z = q; return z; },

  build() {
    this.tiles = new Uint8Array(this.w * this.h);
    this.gate.closed = false; this.gen++;
    const ground = (a, b, top = G) => this.fill(a, top, b, this.h - 1, T.SOLID);
    const plat = (a, b, y) => this.fill(a, y, b, y, T.PLAT);
    const spikes = (a, b, y) => this.fill(a, y, b, y, T.SPIKE);
    // A — Cimitero (0-41)
    ground(0, 41); plat(21, 25, 16); plat(28, 31, 14);
    // B — Catacombe (42-85): fossa 42-44, scalini, fossa 66-69, spuntoni
    ground(45, 51); ground(52, 55, 18); ground(56, 65, 17); ground(70, 85);
    spikes(74, 76, 18); plat(78, 81, 16);
    // fossa 86-93 con piattaforme sospese
    plat(88, 89, 17); plat(91, 92, 16);
    // C — Cripta (94-129) e D — Arena (130-169)
    ground(94, 169); plat(98, 100, 17); plat(103, 114, 15); spikes(120, 122, 18); plat(124, 127, 15);
    plat(136, 140, 16); plat(158, 162, 16); plat(147, 151, 13);

    // [tipo, colonna, riga della superficie su cui poggia]
    this.spawns = [
      ['warrior', 19, 19], ['warrior', 33, 19],
      ['warrior', 48, 19], ['archer', 61, 17], ['warrior', 72, 19], ['archer', 79, 16],
      ['warrior', 100, 19], ['archer', 106, 15], ['shield', 109, 19], ['archer', 112, 15], ['shield', 118, 19], ['warrior', 123, 19],
    ];
    this.pickups = [
      ['hp', 23, 16], ['mana', 29, 14], ['mana', 30, 14],
      ['hp', 53, 18], ['mana', 63, 17], ['mana', 89, 17], ['hp', 91, 16],
      ['mana', 99, 17], ['mana', 105, 15], ['hp', 113, 15], ['hp', 125, 15], ['mana', 126, 15],
      ['hp', 138, 16], ['mana', 149, 13], ['mana', 160, 16],
    ];
    this.checkpoints = [[38, 19], [84, 19], [127, 19]];
    this.genDecor();
    this.bake();
  },

  genDecor() {
    const rnd = seeded(2024), torches = [8, 20, 37, 49, 60, 74, 83, 96, 107, 119, 127, 134, 146, 158, 168];
    this.decor = [];
    for (const x of torches) { const s = this.surface(x); if (s > 0) this.decor.push({ t: 'torch', x: x * TS + 8, y: s * TS, v: 0, z: 1 }); }
    let last = -9;
    for (let x = 1; x < this.w - 1; x++) {
      const s = this.surface(x);
      if (s < 0 || x - last < 2 || torches.some(t => Math.abs(t - x) < 2)) continue;
      const r = rnd(); let t = null, z = 1;
      if (x < 42) { t = r < 0.14 ? 'tomb' : r < 0.2 ? 'cross' : r < 0.26 ? 'tree' : r < 0.3 ? 'skulls' : null; }
      else if (x < 130) { t = r < 0.08 ? 'tomb' : r < 0.14 ? 'bones' : r < 0.2 ? 'crystal' : r < 0.23 ? 'urn' : null; }
      else { t = r < 0.1 ? 'bones' : r < 0.17 ? 'crystal' : null; }
      if (t === 'tree') z = 0;
      if (t) { this.decor.push({ t, x: x * TS + 8, y: s * TS, v: Math.floor(rnd() * 3), z }); last = x; }
    }
    for (let x = 97; x < 169; x += 9) this.decor.push({ t: 'pillar', x: x * TS + 8, y: G * TS, v: 0, z: 0 });
    this.decor.sort((a, b) => a.z - b.z);
  },

  // ---- gate dell'arena ----
  closeGate() {
    this.gate.closed = true;
    const g = this.gate, gen = this.gen;
    for (let y = g.y1; y >= g.y0; y--) setTimeout(() => {
      if (gen !== this.gen) return;
      for (let x = g.x0; x <= g.x1; x++) { this.set(x, y, T.SOLID); this.refresh(x, y); }
      FX.burst((g.x0 + 1) * TS, y * TS + 8, 6, { speed: [10, 50], life: [0.3, 0.7], colors: ['#8d84b5', '#5b5380'], add: false, grav: 80, size: [1, 3] });
    }, (g.y1 - y) * 55);
  },
  openGate() {
    const g = this.gate, gen = this.gen; g.closed = false;
    for (let y = g.y0; y <= g.y1; y++) setTimeout(() => {
      if (gen !== this.gen) return;
      for (let x = g.x0; x <= g.x1; x++) { this.set(x, y, T.AIR); this.refresh(x, y); }
      FX.burst((g.x0 + 1) * TS, y * TS + 8, 6, { speed: [10, 50], life: [0.3, 0.7], colors: ['#8d84b5', '#5b5380'], add: false, grav: 80, size: [1, 3] });
    }, (y - g.y0) * 55);
  },

  // ---- rendering (il terreno viene disegnato una volta sola su un canvas) ----
  bake() {
    this.canvas = document.createElement('canvas');
    this.canvas.width = this.w * TS; this.canvas.height = this.h * TS;
    this.g = this.canvas.getContext('2d');
    for (let ty = 0; ty < this.h; ty++) for (let tx = 0; tx < this.w; tx++) this.drawTile(this.g, tx, ty);
  },
  refresh(tx, ty) {
    for (let j = ty - 1; j <= ty + 1; j++) for (let i = tx - 1; i <= tx + 1; i++) {
      if (i < 0 || j < 0 || i >= this.w || j >= this.h) continue;
      this.g.clearRect(i * TS, j * TS, TS, TS); this.drawTile(this.g, i, j);
    }
  },
  draw(ctx, cx, cy) {
    cx = clamp(cx, 0, this.w * TS - W); cy = clamp(cy, 0, this.h * TS - H);
    ctx.drawImage(this.canvas, cx, cy, W, H, 0, 0, W, H);
  },
  drawTile(g, tx, ty) {
    const v = this.tiles[ty * this.w + tx], x = tx * TS, y = ty * TS;
    if (v === T.SOLID) this.drawStone(g, tx, ty, x, y);
    else if (v === T.PLAT) this.drawPlat(g, tx, ty, x, y);
    else if (v === T.SPIKE) this.drawSpike(g, x, y);
  },
  drawStone(g, tx, ty, x, y) {
    let d = 0; while (d < 5 && this.solid(tx, ty - 1 - d)) d++;
    g.fillStyle = ['#3d3560', '#352e50', '#2e2846', '#29233d', '#241f36', '#201b31'][d];
    g.fillRect(x, y, TS, TS);
    g.fillStyle = '#15112a';                                     // fughe dei mattoni
    g.fillRect(x, y + 7, TS, 1); g.fillRect(x, y + 15, TS, 1);
    g.fillRect(x + ((ty & 1) ? 8 : 0), y, 1, 7); g.fillRect(x + ((ty & 1) ? 0 : 8), y + 8, 1, 7);
    g.fillStyle = 'rgba(200,180,255,0.07)'; g.fillRect(x, y, TS, 1); g.fillRect(x, y + 8, TS, 1);
    for (let i = 0; i < 4; i++) {
      g.fillStyle = i & 1 ? 'rgba(0,0,0,0.2)' : 'rgba(210,200,255,0.09)';
      g.fillRect(x + Math.floor(hash(tx * 7 + i, ty) * 16), y + Math.floor(hash(tx, ty * 5 + i) * 16), 1, 1);
    }
    if (!this.solid(tx, ty - 1)) {                               // muschio sulla superficie
      g.fillStyle = '#2f5a49'; g.fillRect(x, y, TS, 3);
      for (let i = 0; i < TS; i++) g.fillRect(x + i, y + 2, 1, 1 + Math.floor(hash(tx * 16 + i, ty) * 3));
      g.fillStyle = '#58a874'; g.fillRect(x, y, TS, 1);
      for (let i = 0; i < TS; i++) if (hash(tx * 16 + i, ty + 99) < 0.3) g.fillRect(x + i, y - 1, 1, 1);
    }
    g.fillStyle = 'rgba(8,4,20,0.55)';
    if (!this.solid(tx - 1, ty)) g.fillRect(x, y, 1, TS);
    if (!this.solid(tx + 1, ty)) g.fillRect(x + TS - 1, y, 1, TS);
  },
  drawPlat(g, tx, ty, x, y) {
    g.fillStyle = '#4d3529'; g.fillRect(x, y, TS, 5);
    g.fillStyle = '#80583f'; g.fillRect(x, y, TS, 1);
    g.fillStyle = '#2a1b15'; g.fillRect(x, y + 4, TS, 1);
    g.fillStyle = '#a8957a'; g.fillRect(x + 2, y + 2, 1, 1); g.fillRect(x + 13, y + 2, 1, 1);
    g.fillStyle = '#2a1b15'; g.fillRect(x + 1, y + 5, 2, 2); g.fillRect(x + 13, y + 5, 2, 2);
    if (this.get(tx - 1, ty) !== T.PLAT) { g.fillStyle = '#2a1b15'; g.fillRect(x, y, 1, 5); }
    if (this.get(tx + 1, ty) !== T.PLAT) { g.fillStyle = '#2a1b15'; g.fillRect(x + TS - 1, y, 1, 5); }
  },
  drawSpike(g, x, y) {
    for (let i = 0; i < 3; i++) {
      const sx = x + 1 + i * 5;
      g.fillStyle = '#c4bedb'; g.beginPath(); g.moveTo(sx, y + 16); g.lineTo(sx + 2.5, y + 5); g.lineTo(sx + 5, y + 16); g.fill();
      g.fillStyle = '#6f6890'; g.beginPath(); g.moveTo(sx + 2.5, y + 5); g.lineTo(sx + 5, y + 16); g.lineTo(sx + 2.5, y + 16); g.fill();
    }
    g.fillStyle = '#26203a'; g.fillRect(x, y + 14, TS, 2);
  },
  ascii() {
    const rows = [];
    for (let y = 0; y < this.h; y++) {
      let s = '';
      for (let x = 0; x < this.w; x++) s += ' #=^'[this.tiles[y * this.w + x]];
      rows.push(s);
    }
    return rows.join('\n');
  },
};

// ===== Movimento con collisioni contro le tile (assi separati) =====
// e: {x,y,w,h,vx,vy,dropT?}  — imposta onGround, wallDir
function moveEntity(e, dt) {
  e.onGround = false; e.wallDir = 0;
  e.x += e.vx * dt;
  if (e.vx !== 0) {
    const y0 = Math.floor(e.y / TS), y1 = Math.floor((e.y + e.h - 0.01) / TS);
    const tx = e.vx > 0 ? Math.floor((e.x + e.w - 0.01) / TS) : Math.floor(e.x / TS);
    for (let ty = y0; ty <= y1; ty++) {
      if (!Level.solid(tx, ty)) continue;
      e.x = e.vx > 0 ? tx * TS - e.w : (tx + 1) * TS;
      e.wallDir = sign(e.vx); e.vx = 0; break;
    }
  }
  const prevBottom = e.y + e.h;
  e.y += e.vy * dt;
  const x0 = Math.floor(e.x / TS), x1 = Math.floor((e.x + e.w - 0.01) / TS);
  if (e.vy >= 0) {
    const ty = Math.floor((e.y + e.h) / TS);
    for (let tx = x0; tx <= x1; tx++) {
      const v = Level.get(tx, ty);
      if (v === T.SOLID || (v === T.PLAT && !(e.dropT > 0) && prevBottom <= ty * TS + 0.5)) {
        e.y = ty * TS - e.h; e.vy = 0; e.onGround = true; break;
      }
    }
  } else {
    const ty = Math.floor(e.y / TS);
    for (let tx = x0; tx <= x1; tx++) if (Level.solid(tx, ty)) { e.y = (ty + 1) * TS; e.vy = 0; break; }
  }
}
