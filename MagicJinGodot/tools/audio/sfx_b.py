"""Effetti degli incantesimi, del boss e dell'ambiente."""
import numpy as np

from dsp import *


def fire():
    n = 0.45
    t = t_axis(n)
    wh = hp(sweep_lp(noise(n), 500, 5200), 250) * env_ad(n, 0.02, 7)
    cr = silence(n)
    for _ in range(40):
        at = rng.uniform(0.0, 0.35)
        place(cr, click(rng.uniform(0.003, 0.01), 2500, 9000, 600), at, rng.uniform(0.15, 0.6) * (1 - at / 0.5))
    th = np.sin(sweep_phase(120, 55, n)) * env_ad(n, 0.004, 14) * 0.7
    return normalize(fade(wh * 0.8 + cr * 0.6 + th), 0.55)


def arcane():
    n = 0.36
    t = t_axis(n)
    fc = 900 * (1500 / 900) ** (t / n)
    mod = np.sin(phase(fc * 2.01)) * 5.0 * np.exp(-t * 14)
    y = np.sin(phase(fc) + mod) * env_ad(n, 0.004, 9)
    y += np.sin(2 * np.pi * 3100 * t) * np.exp(-t * 20) * 0.15
    return normalize(fade(y), 0.5)


def arcane_big():
    n = 1.0
    t = t_axis(n)
    fc = 260 * (90 / 260) ** (t / n)
    mod = np.sin(phase(fc * 2.0)) * 8.0 * np.exp(-t * 5)
    y = np.sin(phase(fc) + mod) * env_ad(n, 0.006, 4.5)
    sub = np.sin(sweep_phase(90, 38, n)) * env_ad(n, 0.004, 4.0) * 0.9
    wh = sweep_lp(noise(n), 4000, 300) * env_ad(n, 0.01, 5) * 0.5
    sh = (np.sin(2 * np.pi * 1760 * t) + np.sin(2 * np.pi * 2637 * t) * 0.6) * np.exp(-t * 4) * 0.12
    return normalize(fade(y * 0.7 + sub + wh + sh, 0.003, 0.15), 0.62)


def charge():
    n = 1.2
    t = t_axis(n)
    f = 90 * (360 / 90) ** (t / n)
    ph = phase(f)
    trem = 0.65 + 0.35 * np.sin(phase(6 + 12 * t / n))
    y = (saw(ph) * 0.3 + np.sin(ph) * 0.7) * trem
    sw = bp(noise(n), 600, 3000) * (t / n) ** 2 * 0.25
    return normalize(fade((y + sw) * (0.25 + 0.75 * t / n), 0.02, 0.1), 0.42)


def boom():
    n = 1.1
    t = t_axis(n)
    body = lp(noise(n), 600) * np.exp(-t * 5) * 1.2
    sub = np.sin(sweep_phase(80, 28, n)) * np.exp(-t * 4.5)
    cr = hp(noise(n), 2500) * np.exp(-t * 90) * 0.5
    return normalize(fade(body + sub + cr, 0.001, 0.2), 0.7)


def slam():
    n = 0.7
    t = t_axis(n)
    sub = np.sin(sweep_phase(70, 30, n)) * np.exp(-t * 7)
    ns = lp(noise(n), 400) * np.exp(-t * 9) * 1.2
    out = sub + ns
    for _ in range(14):
        at = rng.uniform(0.04, 0.5)
        place(out, click(rng.uniform(0.01, 0.02), 400, 2500, 200), at, rng.uniform(0.1, 0.3))
    return normalize(fade(out, 0.001, 0.15), 0.72)


def roar():
    n = 1.8
    t = t_axis(n)
    f = 75 * (48 / 75) ** (t / n) * (1 + 0.03 * np.sin(2 * np.pi * 5 * t))
    ph = phase(f)
    y = saw(ph) * (0.55 + 0.45 * np.sin(2 * np.pi * 28 * t))
    fm = bp(y, 300, 520) * 1.2 + bp(y, 780, 1100) * 0.8 + lp(y, 200) * 0.9
    br = bp(noise(n), 300, 2200) * 0.35
    out = np.tanh((fm + br) * 2.4)
    return normalize(fade(out * env_bell(n, 0.08, 0.9), 0.003, 0.2), 0.75)


def summon():
    n = 1.1
    t = t_axis(n)
    y = np.zeros_like(t)
    for d in (-0.012, -0.005, 0.0, 0.006, 0.013):
        f = 180 * (520 / 180) ** (t / n) * (1 + d)
        y += np.sin(phase(f)) * (0.6 + 0.4 * np.sin(2 * np.pi * (8 + d * 200) * t))
    wh = bp(noise(n), 1500, 6000) * env_bell(n, 0.4, 0.4) * 0.35
    return normalize(fade((y * 0.2 + wh) * env_bell(n, 0.35, 0.45), 0.01, 0.1), 0.5)


def gate():
    n = 1.9
    t = t_axis(n)
    rum = lp(noise(n), 220) * 3
    gr = bp(noise(n), 300, 1200) * (0.5 + 0.5 * signal.sawtooth(2 * np.pi * 9 * t)) * 0.6
    out = (rum + gr) * env_bell(n, 0.15, 0.4)
    for _ in range(22):
        place(out, click(rng.uniform(0.008, 0.02), 1500, 6000, 250), rng.uniform(0.0, n - 0.1), rng.uniform(0.2, 0.5))
    return normalize(fade(out, 0.01, 0.15), 0.6)


def thunder():
    n = 3.4
    t = t_axis(n)
    am = np.clip(lp(noise(n), 3) * 28, 0.0, 1.0) ** 1.5
    rum = lp(noise(n), 170) * 5 * (0.35 + 0.65 * am) * env_ad(n, 0.05, 1.05)
    out = rum.copy()
    place(out, hp(noise(0.5), 1500) * np.exp(-t_axis(0.5) * 30) * 0.7, 0.0)
    place(out, lp(noise(1.2), 140) * 3 * env_ad(1.2, 0.1, 2.6), 0.7, 0.5)
    place(out, lp(noise(1.2), 110) * 3 * env_ad(1.2, 0.15, 2.4), 1.4, 0.4)
    return normalize(fade(out, 0.002, 0.5), 0.7)


def win():
    n = 5.0
    out = silence(n)
    for i, f in enumerate([220.0, 329.6, 440.0, 523.3, 659.3, 880.0]):
        place(out, bell(f, 2.4, 1.3) * 0.7, i * 0.19)
    for f in (440.0, 554.4, 659.3):
        place(out, bell(f, 3.2, 1.0) * 0.55, 1.45)
    t = t_axis(n)
    pad = (np.sin(2 * np.pi * 220 * t) + 0.5 * np.sin(2 * np.pi * 277.2 * t) + 0.5 * np.sin(2 * np.pi * 329.6 * t)) * env_bell(n, 1.5, 2.0) * 0.12
    return normalize(fade(out + pad, 0.003, 0.5), 0.6)


ALL = {"fire": fire, "arcane": arcane, "arcane_big": arcane_big, "charge": charge, "boom": boom, "slam": slam,
       "roar": roar, "summon": summon, "gate": gate, "thunder": thunder, "win": win}
