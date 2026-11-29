'use strict';
// ===== Audio procedurale (WebAudio): nessun file esterno =====
const Sfx = {
  ac: null, out: null, fx: null, noiseBuf: null, muted: false,
  music: false, mode: 0, step: 0, nextT: 0, timer: null,

  init() {
    if (this.ac) { if (this.ac.state === 'suspended') this.ac.resume(); return; }
    try {
      const ac = this.ac = new (window.AudioContext || window.webkitAudioContext)();
      this.out = ac.createGain(); this.out.gain.value = this.muted ? 0 : 0.55; this.out.connect(ac.destination);
      // bus con eco (riverbero della cripta) usato dalla musica
      this.fx = ac.createGain();
      const d = ac.createDelay(1); d.delayTime.value = 0.34;
      const fb = ac.createGain(); fb.gain.value = 0.42;
      const lp = ac.createBiquadFilter(); lp.type = 'lowpass'; lp.frequency.value = 1500;
      this.fx.connect(d); d.connect(lp); lp.connect(fb); fb.connect(d); lp.connect(this.out);
      const n = ac.sampleRate;
      this.noiseBuf = ac.createBuffer(1, n, ac.sampleRate);
      const data = this.noiseBuf.getChannelData(0);
      for (let i = 0; i < n; i++) data[i] = Math.random() * 2 - 1;
    } catch (e) { this.ac = null; }
  },
  toggleMute() {
    this.muted = !this.muted;
    if (this.out) this.out.gain.value = this.muted ? 0 : 0.55;
  },

  tone(type, f0, f1, dur, vol = 0.15, delay = 0, send = 0) {
    const ac = this.ac; if (!ac) return;
    const t = ac.currentTime + delay, o = ac.createOscillator(), g = ac.createGain();
    o.type = type; o.frequency.setValueAtTime(f0, t);
    if (f1 !== f0) o.frequency.exponentialRampToValueAtTime(Math.max(1, f1), t + dur);
    g.gain.setValueAtTime(0.0001, t);
    g.gain.linearRampToValueAtTime(vol, t + 0.008);
    g.gain.exponentialRampToValueAtTime(0.0001, t + dur);
    o.connect(g); g.connect(this.out);
    if (send) { const s = ac.createGain(); s.gain.value = send; g.connect(s); s.connect(this.fx); }
    o.start(t); o.stop(t + dur + 0.05);
  },
  noise(dur, vol, f0, f1, type = 'lowpass', q = 1, delay = 0) {
    const ac = this.ac; if (!ac) return;
    const t = ac.currentTime + delay, s = ac.createBufferSource(), f = ac.createBiquadFilter(), g = ac.createGain();
    s.buffer = this.noiseBuf; s.loop = true;
    f.type = type; f.Q.value = q;
    f.frequency.setValueAtTime(f0, t); f.frequency.exponentialRampToValueAtTime(Math.max(20, f1), t + dur);
    g.gain.setValueAtTime(vol, t); g.gain.exponentialRampToValueAtTime(0.0001, t + dur);
    s.connect(f); f.connect(g); g.connect(this.out);
    s.start(t, Math.random() * 0.5); s.stop(t + dur + 0.05);
  },

  play(n) {
    if (!this.ac || this.muted) return;
    switch (n) {
      case 'jump': this.tone('square', 280, 520, 0.12, 0.05); break;
      case 'djump': this.tone('triangle', 450, 1000, 0.2, 0.1); this.noise(0.14, 0.05, 3000, 7000, 'highpass'); break;
      case 'land': this.noise(0.07, 0.07, 500, 120); break;
      case 'fire': this.noise(0.3, 0.17, 500, 2600, 'bandpass', 0.8); this.tone('sawtooth', 170, 60, 0.25, 0.07); break;
      case 'boom': this.noise(0.45, 0.3, 1000, 70); this.tone('sine', 120, 38, 0.4, 0.28); break;
      case 'arcane': this.tone('sawtooth', 950, 220, 0.28, 0.08); this.tone('square', 1400, 340, 0.2, 0.035); this.noise(0.2, 0.06, 6000, 700, 'highpass'); break;
      case 'arcaneBig': this.tone('sawtooth', 600, 80, 0.7, 0.14); this.tone('square', 1200, 150, 0.5, 0.06); this.noise(0.6, 0.18, 6000, 300, 'bandpass', 0.6); this.tone('sine', 90, 40, 0.5, 0.25); break;
      case 'charge': this.tone('sine', 200, 700, 0.5, 0.05); break;
      case 'hit': this.tone('triangle', 280, 90, 0.1, 0.2); this.noise(0.06, 0.12, 2500, 800, 'bandpass'); break;
      case 'clang': this.tone('square', 1250, 900, 0.1, 0.07); this.tone('triangle', 1900, 1500, 0.18, 0.05); this.noise(0.05, 0.1, 6000, 3000, 'highpass'); break;
      case 'rattle': for (let i = 0; i < 7; i++) this.noise(0.04, 0.13, 2000 + Math.random() * 2500, 900, 'bandpass', 4, i * 0.045); this.tone('triangle', 210, 70, 0.3, 0.12); break;
      case 'hurt': this.tone('sawtooth', 330, 70, 0.32, 0.16); this.noise(0.16, 0.16, 1500, 200); break;
      case 'pick': this.tone('sine', 660, 660, 0.1, 0.09); this.tone('sine', 990, 990, 0.16, 0.09, 0.07); break;
      case 'check': [392, 523, 659, 784].forEach((f, i) => this.tone('triangle', f, f, 0.8, 0.09, i * 0.09, 0.4)); break;
      case 'arrow': this.noise(0.12, 0.08, 3200, 1000, 'bandpass'); this.tone('triangle', 520, 200, 0.12, 0.06); break;
      case 'swing': this.noise(0.13, 0.08, 1800, 500, 'bandpass', 1.5); break;
      case 'slam': this.noise(0.55, 0.38, 600, 40); this.tone('sine', 85, 28, 0.55, 0.38); break;
      case 'roar': this.tone('sawtooth', 95, 45, 1.0, 0.2); this.tone('square', 70, 40, 1.0, 0.08); this.noise(0.9, 0.14, 500, 100); break;
      case 'summon': this.tone('sawtooth', 70, 160, 0.7, 0.1); this.noise(0.6, 0.12, 300, 1500, 'bandpass', 2); break;
      case 'die': this.tone('sawtooth', 300, 40, 1.0, 0.18); this.noise(0.8, 0.15, 1200, 80); break;
      case 'win': [523, 659, 784, 1047, 1319].forEach((f, i) => this.tone('triangle', f, f, 1.2, 0.1, i * 0.14, 0.5)); break;
      case 'gate': this.noise(0.7, 0.3, 300, 50); this.tone('sine', 60, 30, 0.7, 0.3); break;
    }
  },

  // ---- musica generativa: eco di una cripta (Re minore) ----
  startMusic() {
    if (!this.ac || this.music) return;
    this.music = true; this.step = 0; this.nextT = this.ac.currentTime + 0.15;
    this.timer = setInterval(() => this.sched(), 90);
  },
  setMode(m) { this.mode = m; },        // 0 = esplorazione, 1 = boss
  sched() {
    const ac = this.ac; if (!ac) return;
    if (this.muted) { this.nextT = Math.max(this.nextT, ac.currentTime); return; }
    const dur = this.mode ? 0.19 : 0.3;
    while (this.nextT < ac.currentTime + 0.25) { this.note(this.step++, this.nextT - ac.currentTime, dur); this.nextT += dur; }
  },
  note(s, at, dur) {
    const hz = m => 440 * Math.pow(2, (m - 69) / 12);
    const prog = [[50, 53, 57, 62], [46, 50, 53, 58], [43, 46, 50, 55], [45, 49, 52, 57]];
    const ch = prog[Math.floor(s / 8) % 4], i = s % 8, boss = this.mode === 1;
    if (i === 0) this.tone('triangle', hz(ch[0] - 12), hz(ch[0] - 12), dur * 7.5, 0.2, at, 0.15);
    if (boss && i % 2 === 0) this.tone('sawtooth', hz(ch[0] - 24), hz(ch[0] - 24), dur * 1.6, 0.09, at);
    const arp = [0, 1, 2, 3, 2, 1, 2, 1][i];
    if (boss || i % 2 === 0 || Math.random() < 0.3) this.tone('triangle', hz(ch[arp] + 12), hz(ch[arp] + 12), 0.55, boss ? 0.06 : 0.05, at, 0.55);
    if (boss) {
      if (i % 4 === 0) this.tone('sine', 130, 38, 0.18, 0.32, at);
      if (i % 2 === 1) this.noise(0.05, 0.05, 6500, 8000, 'highpass', 1, at);
    }
  },
};
