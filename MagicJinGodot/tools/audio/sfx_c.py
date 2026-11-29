"""Effetti nuovi: interfaccia, Passo d'ombra e salto a muro, fucile, anime erranti, corvi, pipistrelli, reliquie."""
import numpy as np

import dsp
from dsp import *


def _seed(s):
    """Ogni suono parte da un seme suo: il risultato non dipende dall'ordine di generazione."""
    dsp.rng = np.random.default_rng(s)


def ui_move():
    _seed(101)
    out = silence(0.08)
    place(out, click(0.02, 2500, 7000, 260), 0.0, 0.8)
    place(out, bell(1568, 0.08, 9.0) * 0.25, 0.0)
    return normalize(fade(out), 0.28)


def ui_ok():
    _seed(102)
    n = 0.4
    out = silence(n)
    place(out, bell(660, n, 5.0) * 0.6, 0.0)
    place(out, bell(990, n, 6.0) * 0.4, 0.04)
    place(out, click(0.015, 1500, 6000, 300), 0.0, 0.5)
    return normalize(fade(out), 0.33)


def dash():
    _seed(103)
    n = 0.3
    t = t_axis(n)
    wh = hp(sweep_lp(noise(n), 500, 5500) * np.minimum(t / 0.012, 1.0) * np.exp(-t * 9.0), 300)
    thump = np.sin(sweep_phase(160, 50, n)) * np.exp(-t * 22.0) * 0.7
    shim = bp(noise(n), 3000, 9000) * env_ad(n, 0.01, 12) * 0.2
    return normalize(fade(wh + thump + shim), 0.5)


def scrape():
    _seed(104)
    n = 0.13
    x = bp(noise(n), 1800, 7000) * env_ad(n, 0.004, 14)
    x += lp(noise(n), 400) * env_ad(n, 0.003, 25) * 0.4
    return normalize(fade(x), 0.3)


def walljump():
    _seed(105)
    n = 0.26
    ph = sweep_phase(300, 760, n)
    out = (np.sin(ph) + 0.25 * np.sin(2 * ph)) * env_ad(n, 0.006, 11) * 0.6
    place(out, click(0.03, 800, 5000, 150), 0.0, 0.9)
    return normalize(fade(out), 0.45)


def dodge():
    _seed(106)
    n = 0.7
    out = silence(n)
    place(out, bell(1175, 0.6, 3.2) * 0.6, 0.0)
    place(out, bell(1760, 0.55, 3.6) * 0.45, 0.06)
    rev = hp(noise(0.25), 3500) * np.linspace(0.0, 1.0, int(0.25 * SR)) ** 2 * 0.25
    place(out, rev, 0.0)
    return normalize(fade(out, 0.003, 0.15), 0.4)


def shot():
    _seed(107)
    n = 1.1
    t = t_axis(n)
    crack = hp(noise(n), 800) * np.exp(-t * 55.0)
    crack2 = bp(noise(n), 2500, 9000) * np.exp(-t * 120.0) * 0.8
    boom = np.sin(sweep_phase(120, 38, n)) * np.exp(-t * 11.0) * 1.1
    body = lp(noise(n), 700) * np.exp(-t * 9.0) * 0.9
    tail = lp(noise(n), 500) * env_bell(n, 0.05, 0.6) * np.exp(-t * 3.0) * 0.35
    x = sat(crack + crack2 + boom + body + tail, 1.6)
    return normalize(fade(x, 0.001, 0.08), 0.8)


def cock():
    _seed(108)
    n = 0.4
    out = silence(n)
    place(out, click(0.012, 2000, 7500, 400), 0.0, 0.9)
    place(out, bell(2200, 0.15, 14.0) * 0.18, 0.0)
    place(out, click(0.016, 1200, 6000, 300), 0.16, 1.0)
    place(out, bell(1500, 0.2, 12.0) * 0.2, 0.16)
    place(out, click(0.01, 3000, 8000, 500), 0.27, 0.6)
    return normalize(fade(out), 0.5)


def aim():
    _seed(109)
    n = 0.9
    t = t_axis(n)
    ph = sweep_phase(260, 1400, n)
    x = np.sin(ph) * (0.5 + 0.5 * np.sin(2 * np.pi * 14 * t)) * np.minimum(t / 0.05, 1.0) * np.minimum((n - t) / 0.05, 1.0)
    x += 0.2 * np.sin(2 * ph)
    return normalize(fade(x * 0.8), 0.22)


def ping():
    _seed(110)
    n = 0.25
    out = silence(n)
    place(out, click(0.01, 2500, 9000, 500), 0.0, 0.8)
    place(out, bell(2600, n, 16.0) * 0.5, 0.0)
    return normalize(fade(out), 0.4)


def soul():
    _seed(111)
    n = 0.7
    t = t_axis(n)
    ph = sweep_phase(180, 520, n)
    voice = (np.sin(ph) + 0.4 * np.sin(2 * ph * 1.003) + 0.2 * np.sin(3 * ph)) * (0.7 + 0.3 * np.sin(2 * np.pi * 8 * t))
    voice *= env_ad(n, 0.12, 3.5)
    air = bp(noise(n), 800, 4000) * env_bell(n, 0.1, 0.4) * 0.25
    return normalize(fade(voice * 0.7 + air + bell(1320, n, 3.5) * 0.22, 0.004, 0.1), 0.5)


def soul_hit():
    _seed(112)
    n = 0.3
    out = silence(n)
    place(out, click(0.012, 1500, 6000, 350), 0.0, 0.8)
    place(out, bell(880, n, 6.0) * 0.5, 0.0)
    place(out, np.sin(sweep_phase(500, 140, 0.22)) * env_ad(0.22, 0.003, 16) * 0.4, 0.0)
    return normalize(fade(out), 0.42)


def caw():
    _seed(113)
    n = 0.6
    out = silence(n)
    for at, dur, f0, f1 in [(0.0, 0.2, 560, 420), (0.27, 0.24, 520, 360)]:
        t = t_axis(dur)
        v = saw(sweep_phase(f0, f1, dur, exp=False)) * (0.6 + 0.4 * np.sin(2 * np.pi * 75 * t))
        v = bp(v + 0.2 * noise(dur), 500, 2800) * env_ad(dur, 0.012, 7)
        place(out, v, at, 1.0)
    return normalize(fade(out), 0.45)


def bat():
    _seed(114)
    n = 0.28
    t = t_axis(n)
    x = np.sin(sweep_phase(5200, 8200, n, exp=False)) * (0.5 + 0.5 * np.sin(2 * np.pi * 32 * t)) * env_ad(n, 0.01, 10)
    x += 0.2 * hp(noise(n), 4000) * env_ad(n, 0.005, 20)
    return normalize(fade(x), 0.25)


def relic():
    _seed(115)
    n = 1.6
    out = silence(n)
    for i, f in enumerate([392, 494, 587, 784, 988]):
        place(out, bell(f, 1.2, 2.6) * (0.55 - i * 0.06), 0.09 * i)
    t = t_axis(n)
    out += (np.sin(2 * np.pi * 196 * t) + 0.5 * np.sin(2 * np.pi * 294 * t)) * env_bell(n, 0.2, 1.0) * 0.18
    return normalize(fade(out, 0.003, 0.2), 0.5)


def fuse():
    _seed(116)
    n = 0.6
    t = t_axis(n)
    x = hp(noise(n), 2500) * (0.5 + 0.5 * np.sin(2 * np.pi * 40 * t)) * env_bell(n, 0.04, 0.3) * 0.5
    return normalize(fade(x), 0.3)


def whisper():
    _seed(117)
    n = 1.0
    t = t_axis(n)
    x = bp(noise(n), 900, 3200) * env_bell(n, 0.3, 0.5) * (0.6 + 0.4 * np.sin(2 * np.pi * 5 * t))
    return normalize(fade(x), 0.22)


ALL = {"ui_move": ui_move, "ui_ok": ui_ok, "dash": dash, "scrape": scrape, "walljump": walljump, "dodge": dodge,
       "shot": shot, "cock": cock, "aim": aim, "ping": ping, "soul": soul, "soul_hit": soul_hit, "caw": caw,
       "bat": bat, "relic": relic, "fuse": fuse, "whisper": whisper}
