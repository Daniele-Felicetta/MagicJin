"""Effetti della strega e dei nemici scheletrici."""
import numpy as np

from dsp import *


def jump():
    n = 0.26
    tone = (np.sin(sweep_phase(240, 520, n)) + 0.25 * np.sin(2 * sweep_phase(240, 520, n))) * env_ad(n, 0.008, 12)
    wh = bp(noise(n), 500, 3000) * env_ad(n, 0.04, 10) * 0.25
    return normalize(fade(tone * 0.6 + wh), 0.45)


def djump():
    n = 0.38
    ph = sweep_phase(420, 1100, n)
    tone = np.sin(ph) * env_ad(n, 0.006, 9)
    shim = (np.sin(2 * ph * 1.005) + 0.6 * np.sin(3 * ph * 0.995)) * env_ad(n, 0.02, 7) * 0.3
    sp = bp(noise(n), 3000, 9000) * env_ad(n, 0.01, 16) * 0.2
    return normalize(fade(tone + shim + sp), 0.42)


def land():
    n = 0.22
    body = np.sin(sweep_phase(120, 45, n)) * env_ad(n, 0.002, 22)
    cl = lp(noise(n), 900) * env_ad(n, 0.001, 60) * 0.7
    return normalize(fade(body + cl), 0.5)


def step():
    n = 0.09
    return normalize(fade(lp(noise(n), 1400) * env_ad(n, 0.002, 50)), 0.22)


def hurt():
    n = 0.5
    t = t_axis(n)
    ph = sweep_phase(420, 150, n) + 0.8 * np.sin(2 * np.pi * 34 * t)
    voice = np.round((saw(ph) * 0.5 + np.sin(ph) * 0.5) * 6) / 6 * env_ad(n, 0.004, 6)
    hit = lp(noise(n), 2200) * env_ad(n, 0.001, 35) * 0.7
    return normalize(fade(voice * 0.6 + hit), 0.6)


def die():
    n = 1.6
    t = t_axis(n)
    f = 520 * (90 / 520) ** (t / n) * (1 + 0.012 * np.sin(2 * np.pi * 6 * t))
    ph = phase(f)
    wail = (np.sin(ph) + 0.4 * np.sin(2 * ph) + 0.2 * np.sin(3 * ph)) * (0.7 + 0.3 * np.sin(2 * np.pi * 7 * t))
    wail *= np.minimum(t / 0.03, 1.0) * np.exp(-t * 2.0)
    air = bp(noise(n), 300, 2500) * env_ad(n, 0.05, 2.5) * 0.3
    return normalize(fade(wail + air, 0.003, 0.2), 0.6)


def spot():
    n = 0.38
    hiss = bp(noise(n), 2000, 7000) * env_ad(n, 0.05, 8) * 0.25
    out = hiss.copy()
    place(out, click(), 0.02, 0.9)
    place(out, click(lo=900, hi=3500), 0.10, 0.7)
    return normalize(fade(out), 0.3)


def rattle():
    n = 0.5
    out = silence(n)
    place(out, np.sin(sweep_phase(160, 70, 0.14)) * env_ad(0.14, 0.002, 26), 0.0, 0.6)
    for i in range(16):
        at = 0.02 + i * 0.026 + rng.uniform(-0.008, 0.008)
        place(out, click(rng.uniform(0.008, 0.02), rng.uniform(900, 2200), rng.uniform(3500, 7000), 300), at, 1.0 - i / 20.0)
    return normalize(fade(out), 0.55)


def clang():
    n = 0.45
    t = t_axis(n)
    y = np.zeros_like(t)
    for f, a, k in [(520, 1.0, 9), (837, 0.7, 12), (1310, 0.5, 16), (2040, 0.35, 22), (3010, 0.2, 30)]:
        y += a * np.sin(2 * np.pi * f * t) * np.exp(-k * t)
    y += hp(noise(n), 3000) * np.exp(-t * 90) * 0.5
    return normalize(fade(y), 0.5)


def swing():
    n = 0.28
    x = hp(sweep_lp(noise(n), 400, 3000), 300)
    return normalize(fade(x * np.sin(np.pi * t_axis(n) / n) ** 2), 0.32)


def arrow():
    n = 0.3
    t = t_axis(n)
    pl = np.sin(2 * np.pi * 180 * t * (1 - 0.04 * t)) * np.exp(-t * 22) + 0.4 * np.sin(2 * np.pi * 360 * t) * np.exp(-t * 30)
    sw = hp(noise(n), 2500) * env_ad(n, 0.01, 18) * 0.35
    return normalize(fade(pl + sw), 0.4)


def rise():
    n = 1.2
    t = t_axis(n)
    rum = lp(noise(n), 160) * env_bell(n, 0.2, 0.5) * 3
    out = rum.copy()
    for i in range(34):
        at = rng.uniform(0.05, 1.0)
        place(out, click(rng.uniform(0.01, 0.03), 300, 1800, 160), at, rng.uniform(0.1, 0.35) * (1 - at / 1.4))
    cr = (np.sin(phase(70 + 25 * np.sin(2 * np.pi * 3 * t))) * 0.25) * env_bell(n, 0.3, 0.5)
    return normalize(fade(out + cr), 0.45)


def hit():
    n = 0.16
    cr = bp(noise(n), 1200, 6000) * np.exp(-t_axis(n) * 70)
    bd = np.sin(sweep_phase(220, 90, n)) * np.exp(-t_axis(n) * 40) * 0.8
    return normalize(fade(cr + bd), 0.55)


def pick():
    n = 0.6
    out = silence(n)
    place(out, bell(784, 0.5, 3.0) * 0.8, 0.0)
    place(out, bell(1175, 0.5, 3.4), 0.07)
    place(out, hp(noise(0.2), 5000) * env_ad(0.2, 0.01, 14) * 0.08, 0.0)
    return normalize(fade(out), 0.38)


def check():
    n = 2.4
    out = bell(392, n, 1.4) * 0.8
    t = t_axis(n)
    pad = (np.sin(2 * np.pi * 196 * t) + 0.5 * np.sin(2 * np.pi * 294 * t)) * env_bell(n, 0.5, 1.2) * 0.25
    return normalize(fade(out + pad, 0.003, 0.3), 0.5)


ALL = {"jump": jump, "djump": djump, "land": land, "step": step, "hurt": hurt, "die": die, "spot": spot, "rattle": rattle,
       "clang": clang, "swing": swing, "arrow": arrow, "rise": rise, "hit": hit, "pick": pick, "check": check}
