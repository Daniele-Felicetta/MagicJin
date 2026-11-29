"""Effetti della seconda ondata: Risveglio, doni degli altari, spettri, trappole, colosso e pioggia."""
import numpy as np

import dsp
from dsp import *


def _seed(s):
    dsp.rng = np.random.default_rng(s)


def raise_dead():
    """Risveglio: un boato dalla terra, un coro spettrale e le ossa che si rimettono insieme."""
    _seed(201)
    n = 1.15
    t = t_axis(n)
    out = silence(n)
    out += np.sin(sweep_phase(48, 120, n)) * env_bell(n, 0.5, 0.5) * 0.75
    out += lp(noise(n), 260) * env_bell(n, 0.45, 0.5) * 0.5
    ch = bp(noise(n), 500, 2600) * env_bell(n, 0.55, 0.45) * (0.65 + 0.35 * np.sin(2 * np.pi * 6.5 * t))
    out += ch * 0.45
    for k in range(9):
        at = 0.25 + k * 0.085 + float(dsp.rng.uniform(0, 0.03))
        place(out, click(0.02, 900 + 180 * k, 5200, 260), at, 0.55)
    place(out, bell(660, 0.6, 3.4) * 0.5, 0.62)
    place(out, bell(990, 0.5, 3.8) * 0.3, 0.7)
    return normalize(fade(out, 0.004, 0.12), 0.7)


def boon():
    """Dono dell'altare: un arpeggio di campane su un sottofondo grave."""
    _seed(202)
    n = 1.9
    t = t_axis(n)
    out = silence(n)
    for i, f in enumerate([294, 349, 440, 587, 698]):
        place(out, bell(f, 1.3, 2.2) * (0.5 - i * 0.04), 0.08 * i)
    out += (np.sin(2 * np.pi * 147 * t) + 0.4 * np.sin(2 * np.pi * 220 * t)) * env_bell(n, 0.25, 1.1) * 0.22
    out += hp(noise(n), 5000) * env_bell(n, 0.1, 1.6) * (0.5 + 0.5 * np.sin(2 * np.pi * 14 * t)) * 0.08
    return normalize(fade(out, 0.003, 0.25), 0.5)


def ghost():
    """Lamento dello spettro: un urlo che scende, con vibrato e un po' di respiro."""
    _seed(203)
    n = 1.0
    t = t_axis(n)
    f = 780 * (0.42 ** (t / n)) * (1.0 + 0.04 * np.sin(2 * np.pi * 7 * t))
    ph = phase(f)
    x = (np.sin(ph) + 0.5 * np.sin(2 * ph) + 0.25 * np.sin(3 * ph)) * env_bell(n, 0.12, 0.6)
    x = bp(x, 300, 3000)
    x += bp(noise(n), 1200, 5000) * env_bell(n, 0.1, 0.6) * 0.25
    return normalize(fade(x, 0.003, 0.2), 0.5)


def vent():
    """Getto di fiamma: un ruggito di aria rovente che si spegne."""
    _seed(204)
    n = 1.1
    t = t_axis(n)
    x = sweep_lp(noise(n), 4000, 700) * env_bell(n, 0.05, 0.5)
    x += lp(noise(n), 220) * env_bell(n, 0.06, 0.6) * 1.2
    x *= 0.8 + 0.2 * np.sin(2 * np.pi * 23 * t)
    return normalize(fade(x, 0.003, 0.15), 0.6)


def pendulum():
    """Pendolo: il fruscio di una lama grande che taglia l'aria."""
    _seed(205)
    n = 0.7
    t = t_axis(n)
    env = np.sin(np.pi * t / n) ** 2
    x = sweep_lp(bp(noise(n), 500, 3500) * env, 800, 3200)
    x += np.sin(sweep_phase(120, 80, n)) * env * 0.2
    return normalize(fade(x), 0.4)


def rockfall():
    """Caduta di pietre: un colpo cupo e il tintinnio delle schegge."""
    _seed(206)
    n = 0.8
    t = t_axis(n)
    out = lp(noise(n), 700) * env_ad(n, 0.002, 7)
    for k in range(10):
        place(out, click(0.03, 300, 3000, 140), float(dsp.rng.uniform(0, 0.45)), 0.6)
    out += np.sin(sweep_phase(110, 38, n)) * np.exp(-t * 9) * 0.8
    return normalize(fade(out), 0.7)


def stomp():
    """Colosso: il passo che fa tremare il pavimento."""
    _seed(207)
    n = 0.6
    t = t_axis(n)
    out = np.sin(sweep_phase(90, 28, n)) * np.exp(-t * 8) * 1.0
    out += lp(noise(n), 300) * env_ad(n, 0.002, 12) * 0.7
    place(out, click(0.03, 200, 1800, 120), 0.0, 0.5)
    return normalize(fade(out), 0.8)


def rain():
    """Pioggia: rumore filtrato che si ripete senza stacchi (6 secondi)."""
    _seed(208)
    n = 6.0
    m = n + 0.5
    t = t_axis(m)
    x = bp(noise(m), 2200, 9500) * 0.5 + bp(noise(m), 500, 1800) * 0.25
    x *= 0.8 + 0.2 * np.sin(2 * np.pi * 0.7 * t)
    return normalize(wrap_loop(x, n, SR), 0.35)


ALL = {"raise": raise_dead, "boon": boon, "ghost": ghost, "vent": vent, "pendulum": pendulum,
       "rockfall": rockfall, "stomp": stomp, "rain": rain}
