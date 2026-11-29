'use strict';
// ===== HUD: vita, mana, incantesimi, punteggio, barra del boss, titoli =====
const HUD = {
  bossF: 1, bossShow: 0, lastBoss: null,

  draw(c) {
    const p = World.player;
    if (p.hp <= 2 && !p.dead) {                                  // bordo rosso pulsante a vita bassa
      const g = c.createRadialGradient(W / 2, H / 2, H * 0.35, W / 2, H / 2, H * 0.85);
      g.addColorStop(0, 'rgba(180,0,40,0)'); g.addColorStop(1, `rgba(180,0,40,${0.25 + 0.15 * Math.sin(Game.time * 6)})`);
      c.fillStyle = g; c.fillRect(0, 0, W, H);
    }
    this.hearts(c, p); this.mana(c, p); this.slots(c, p); this.score(c); this.boss(c); this.banner(c);
  },
  text(c, str, x, y, color = '#fff', align = 'left', font = 'bold 8px monospace') {
    c.font = font; c.textAlign = align; c.textBaseline = 'top';
    c.fillStyle = '#000'; c.fillText(str, x + 1, y + 1); c.fillStyle = color; c.fillText(str, x, y);
  },
  hearts(c, p) {
    const rows = ['.XX.XX.', 'XXXXXXX', 'XXXXXXX', '.XXXXX.', '..XXX..', '...X...'];
    for (let h = 0; h < PL.maxHp; h++) {
      const x = 8 + h * 10, y = 8, full = h < p.hp, beat = full && p.hp <= 2 && Math.sin(Game.time * 10) > 0.6 ? 1 : 0;
      for (const [ox, oy, shadow] of [[1, 1, true], [0, 0, false]]) rows.forEach((r, j) => {
        for (let i = 0; i < 7; i++) if (r[i] === 'X') {
          c.fillStyle = shadow ? 'rgba(0,0,0,0.6)' : full ? (j < 2 && i < 3 ? '#ffb3c2' : '#ff4d6d') : '#3a2540';
          c.fillRect(x + i + ox - beat * 0, y + j + oy, 1, 1);
        }
      });
    }
  },
  mana(c, p) {
    const f = p.mana / PL.maxMana;
    c.fillStyle = 'rgba(10,5,25,0.8)'; c.fillRect(7, 19, 88, 8);
    c.strokeStyle = '#6b4fb8'; c.lineWidth = 1; c.strokeRect(7.5, 19.5, 87, 7);
    const g = c.createLinearGradient(8, 0, 94, 0); g.addColorStop(0, '#5a2fd6'); g.addColorStop(1, '#c58bff');
    c.fillStyle = g; c.fillRect(8, 20, Math.round(86 * f), 6);
    c.fillStyle = 'rgba(255,255,255,0.3)'; c.fillRect(8, 20, Math.round(86 * f), 1);
    c.fillStyle = 'rgba(10,5,25,0.55)'; for (let i = 1; i < 5; i++) c.fillRect(8 + Math.round(86 * i / 5), 20, 1, 6);
  },
  slots(c, p) {
    const y = H - 30;
    if (p.charging) {                                            // barra di carica dell'Energia Viola
      const f = p.charge, full = f >= 1;
      c.fillStyle = 'rgba(10,5,25,0.8)'; c.fillRect(7, y - 8, 50, 5);
      c.fillStyle = full ? (Math.sin(Game.time * 40) > 0 ? '#fff' : '#d9b3ff') : '#8a4dff'; c.fillRect(8, y - 7, Math.round(48 * f), 3);
      if (full) this.text(c, 'MAX', 62, y - 9, '#fff');
    }
    this.slot(c, 8, y, 'fire', 'J', p); this.slot(c, 34, y, 'arcane', 'K', p);
  },
  slot(c, x, y, id, key, p) {
    const S = SPELLS[id], active = p.lastSpell === id && (p.castT > 0 || p.charging), cx = x + 11, cy = y + 11;
    c.fillStyle = 'rgba(10,5,25,0.8)'; c.fillRect(x, y, 22, 22);
    c.strokeStyle = active ? S.color : '#4a3b80'; c.lineWidth = 1; c.strokeRect(x + 0.5, y + 0.5, 21, 21);
    if (id === 'fire') {
      c.fillStyle = '#ff6a1e'; c.beginPath(); c.moveTo(cx, cy - 8); c.quadraticCurveTo(cx + 8, cy, cx + 5, cy + 6); c.quadraticCurveTo(cx, cy + 9, cx - 5, cy + 6); c.quadraticCurveTo(cx - 8, cy, cx - 2, cy - 4); c.quadraticCurveTo(cx - 1, cy - 6, cx, cy - 8); c.fill();
      c.fillStyle = '#ffb02e'; c.beginPath(); c.moveTo(cx, cy - 2); c.quadraticCurveTo(cx + 4, cy + 2, cx + 2, cy + 6); c.quadraticCurveTo(cx, cy + 7, cx - 2, cy + 6); c.quadraticCurveTo(cx - 4, cy + 2, cx, cy - 2); c.fill();
      c.fillStyle = '#fff2b0'; c.fillRect(cx - 1, cy + 3, 2, 3);
    } else {
      c.fillStyle = '#8a4dff'; c.beginPath(); c.arc(cx, cy, 6, 0, TAU); c.fill();
      c.fillStyle = '#d9b3ff'; c.beginPath(); c.arc(cx, cy, 3.5, 0, TAU); c.fill();
      c.fillStyle = '#fff'; c.beginPath(); c.arc(cx, cy, 1.8, 0, TAU); c.fill();
      c.fillStyle = '#c9a6ff'; c.fillRect(cx - 1, y + 1, 2, 3); c.fillRect(cx - 1, y + 18, 2, 3); c.fillRect(x + 1, cy - 1, 3, 2); c.fillRect(x + 18, cy - 1, 3, 2);
    }
    const cd = p.cd[id];
    if (cd > 0) { c.fillStyle = 'rgba(0,0,0,0.6)'; c.fillRect(x + 1, y + 1, 20, Math.round(20 * Math.min(1, cd / S.cd))); }
    if (p.mana < S.mana) { c.fillStyle = 'rgba(30,10,70,0.6)'; c.fillRect(x + 1, y + 1, 20, 20); }
    this.text(c, key, x + 2, y + 2, '#e9ddff', 'left', 'bold 7px monospace');
  },
  score(c) {
    this.text(c, 'PUNTI ' + String(Game.score).padStart(6, '0'), W - 8, 8, '#e9ddff', 'right');
    this.text(c, 'SCHELETRI ' + Game.kills, W - 8, 18, '#b9a5e8', 'right');
  },
  boss(c) {
    const b = World.boss, show = World.bossState === 1 && b && !b.dead;
    if (show && this.lastBoss !== b) { this.lastBoss = b; this.bossF = 1; }
    this.bossShow += ((show ? 1 : 0) - this.bossShow) * 0.1;
    if (this.bossShow < 0.02) return;
    if (show) this.bossF += (b.hp / b.maxHp - this.bossF) * 0.15;
    c.save(); c.globalAlpha = this.bossShow;
    const w = 220, x = (W - w) / 2, y = H - 20;
    this.text(c, 'RE DELLE OSSA', W / 2, y - 12, '#e9ddff', 'center');
    c.fillStyle = 'rgba(10,5,25,0.85)'; c.fillRect(x - 1, y - 1, w + 2, 9);
    c.strokeStyle = '#8a5fe0'; c.strokeRect(x - 0.5, y - 0.5, w + 1, 8);
    const g = c.createLinearGradient(x, 0, x + w, 0); g.addColorStop(0, '#7a1c3c'); g.addColorStop(1, '#e0345e');
    c.fillStyle = g; c.fillRect(x, y, Math.max(0, Math.round(w * this.bossF)), 7);
    c.fillStyle = 'rgba(255,255,255,0.25)'; c.fillRect(x, y, Math.max(0, Math.round(w * this.bossF)), 1);
    c.restore();
  },
  banner(c) {
    if (Game.bannerT <= 0) return;
    const a = Math.min(1, (Game.bannerMax - Game.bannerT) / 0.4, Game.bannerT / 0.6);
    c.save(); c.globalAlpha = Math.max(0, a);
    c.font = 'italic 15px Georgia, serif'; c.textAlign = 'center'; c.textBaseline = 'middle';
    c.shadowColor = '#8a3cff'; c.shadowBlur = 8; c.fillStyle = '#f1e4ff';
    c.fillText(Game.bannerText, W / 2, 52);
    c.shadowBlur = 0; c.fillStyle = 'rgba(200,160,255,0.55)';
    const w = c.measureText(Game.bannerText).width / 2 + 12;
    c.fillRect(W / 2 - w - 26, 52, 24, 1); c.fillRect(W / 2 + w + 2, 52, 24, 1);
    c.restore();
  },
};
