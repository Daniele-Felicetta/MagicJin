"""Musica ciclica: ambient cupo per l'esplorazione e un tema incalzante per il boss (22050 Hz)."""
import numpy as np

from dsp import *

SRM = 22050


def pad_note(freq, sec, att, rel, cutoff=700.0, sr=SRM, trem=0.0):
    t = t_axis(sec, sr)
    y = np.zeros_like(t)
    for d in (-0.004, 0.0, 0.004):
        y += saw(phase(np.full_like(t, freq * (1 + d)), sr)) / 3.0
    y = lp(y, cutoff, sr) + 0.4 * np.sin(2 * np.pi * freq * t)
    if trem > 0:
        y *= 1.0 - trem + trem * np.sin(2 * np.pi * 6.0 * t) ** 2
    return y * env_bell(sec, att, rel, sr)


def periodic_noise(sec, lo, hi, sr=SRM):
    """Rumore filtrato continuo ai bordi: si filtra su una copia estesa e si taglia."""
    x = noise(sec, sr)
    pad = int(sr * 0.5)
    xx = np.concatenate([x[-pad:], x, x[:pad]])
    return bp(xx, lo, hi, sr)[pad:-pad]


def periodic_lfo(sec, cycles, sr=SRM):
    t = t_axis(sec, sr)
    y = np.zeros_like(t)
    for c in cycles:
        y += np.sin(2 * np.pi * c * t / sec + rng.uniform(0, 6.28))
    return y / len(cycles)


def build_dark():
    loop = 40.0
    tail = 4.0
    n = loop + tail
    out = silence(n, SRM)
    chords = [(110.0, 130.8, 164.8), (87.3, 110.0, 130.8), (73.4, 87.3, 110.0), (82.4, 103.8, 123.5)]
    for i, ch in enumerate(chords):
        for f in ch:
            place(out, pad_note(f, 13.0, 3.0, 3.0), i * 10.0, 0.22, SRM)
    for at in (4.0, 17.5, 31.0):
        place(out, bell(110.0, 9.0, 0.45, SRM), at, 0.3, SRM)
    for at, f in ((7.0, 659.3), (14.0, 880.0), (23.5, 523.3), (33.5, 784.0)):
        tt = t_axis(6.0, SRM)
        y = np.sin(phase(f * (1 + 0.005 * np.sin(2 * np.pi * 5 * tt)), SRM)) * env_bell(6.0, 2.5, 3.0, SRM)
        place(out, y, at, 0.06, SRM)
    for k in range(5):
        at = 2.0 + 8.0 * k
        for j, g in enumerate((1.0, 0.7)):
            place(out, np.sin(sweep_phase(55, 38, 0.4, SRM)) * np.exp(-t_axis(0.4, SRM) * 8), at + j * 0.35, 0.22 * g, SRM)
    out = wrap_loop(out, loop, SRM)
    t = t_axis(loop, SRM)
    out += (np.sin(2 * np.pi * 55 * t) + 0.3 * np.sin(2 * np.pi * 110 * t)) * (0.65 + 0.35 * np.sin(2 * np.pi * t / 20.0)) * 0.3
    wind = periodic_noise(loop, 180, 1400)
    mod = 0.5 + 0.5 * periodic_lfo(loop, [2, 3, 5])
    out += wind * mod * 0.9
    return normalize(lp(out, 9000, SRM), 0.8)


def kick(sr=SRM):
    n = 0.3
    t = t_axis(n, sr)
    return (np.sin(sweep_phase(130, 42, n, sr)) * np.exp(-t * 13) + lp(noise(n, sr), 900, sr) * np.exp(-t * 80) * 0.5) * 0.95


def tom(f, sr=SRM):
    n = 0.45
    t = t_axis(n, sr)
    return np.sin(sweep_phase(f * 1.35, f, n, sr)) * np.exp(-t * 8) * 0.8


def snare(sr=SRM):
    n = 0.3
    t = t_axis(n, sr)
    return bp(noise(n, sr), 1200, 6000, sr) * np.exp(-t * 17) * 0.5 + np.sin(2 * np.pi * 180 * t) * np.exp(-t * 28) * 0.3


def bass_note(f, dur=0.26, sr=SRM):
    t = t_axis(dur, sr)
    y = saw(phase(np.full_like(t, f), sr)) * 0.6 + np.sin(2 * np.pi * f * t) * 0.8
    return lp(y, 300, sr) * np.minimum(t / 0.004, 1.0) * np.exp(-t * 7)


def stab(freqs, dur=0.7, sr=SRM):
    t = t_axis(dur, sr)
    y = np.zeros_like(t)
    for f in freqs:
        y += saw(phase(np.full_like(t, f), sr)) + saw(phase(np.full_like(t, f * 1.006), sr))
    return lp(y, 1900, sr) * np.minimum(t / 0.01, 1.0) * np.exp(-t * 4.5) / len(freqs)


def build_boss():
    bpm = 120.0
    beat = 60.0 / bpm
    bars = 16
    loop = bars * 4 * beat
    tail = 3.0
    n = loop + tail
    out = silence(n, SRM)
    roots = [55.0, 43.65, 73.4, 41.2]
    chords = [(110.0, 130.8, 164.8), (87.3, 110.0, 130.8), (73.4, 87.3, 110.0), (82.4, 103.8, 123.5)]
    accent = [1.0, 0.0, 0.7, 0.0, 1.0, 0.0, 0.7, 0.5]
    for b in range(bars):
        t0 = b * 4 * beat
        sec = b // 4
        for step in range(8):
            if accent[step] > 0:
                place(out, bass_note(roots[sec]), t0 + step * beat / 2, 0.55 * accent[step], SRM)
        place(out, kick(), t0, 0.9, SRM)
        place(out, kick(), t0 + 2 * beat, 0.85, SRM)
        place(out, snare(), t0 + beat, 0.6, SRM)
        place(out, snare(), t0 + 3 * beat, 0.6, SRM)
        if b % 4 == 3:
            for j in range(4):
                place(out, tom(150.0 - j * 18.0), t0 + 3 * beat + j * beat / 4, 0.7, SRM)
            place(out, kick(), t0 + 3.5 * beat, 0.7, SRM)
        if b % 4 == 0:
            place(out, stab((220.0, 233.1) if sec != 3 else (164.8, 207.7)), t0, 0.2, SRM)
        if b % 4 == 0:
            for f in chords[sec]:
                place(out, pad_note(f * 2, 4 * beat * 4 + 3.0, 2.0, 3.0, 1500.0, SRM, 0.3), t0, 0.1, SRM)
    for b in (7, 15):
        t0 = b * 4 * beat + 2 * beat
        r = bp(noise(2 * beat, SRM), 500, 6000, SRM) * np.linspace(0.0, 1.0, int(2 * beat * SRM)) ** 2
        place(out, r, t0, 0.35, SRM)
    out = wrap_loop(out, loop, SRM)
    return normalize(lp(out, 10000, SRM), 0.82)


ALL = {"music_dark": build_dark, "music_boss": build_boss}
