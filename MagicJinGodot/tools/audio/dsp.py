"""Sintesi audio procedurale: primitive di base (numpy + scipy)."""
import wave

import numpy as np
from scipy import signal

SR = 44100
rng = np.random.default_rng(7)


def t_axis(sec, sr=SR):
    return np.arange(int(sec * sr)) / sr


def silence(sec, sr=SR):
    return np.zeros(int(sec * sr))


def noise(sec, sr=SR):
    return rng.uniform(-1.0, 1.0, int(sec * sr))


def lp(x, fc, sr=SR, order=2):
    return signal.sosfilt(signal.butter(order, min(fc, sr * 0.45), "low", fs=sr, output="sos"), x)


def hp(x, fc, sr=SR, order=2):
    return signal.sosfilt(signal.butter(order, fc, "high", fs=sr, output="sos"), x)


def bp(x, lo, hi, sr=SR, order=2):
    return lp(hp(x, lo, sr, order), hi, sr, order)


def sweep_lp(x, f0, f1, sr=SR, block=256):
    """Passa-basso con taglio che scorre da f0 a f1 (esponenziale), a blocchi con stato."""
    out = np.zeros_like(x)
    n = len(x)
    zi = None
    for s in range(0, n, block):
        f = f0 * (f1 / f0) ** (s / max(n, 1))
        sos = signal.butter(2, min(f, sr * 0.45), "low", fs=sr, output="sos")
        if zi is None:
            zi = np.zeros((sos.shape[0], 2))
        out[s:s + block], zi = signal.sosfilt(sos, x[s:s + block], zi=zi)
    return out


def sweep_phase(f0, f1, sec, sr=SR, exp=True):
    t = t_axis(sec, sr)
    f = f0 * (f1 / f0) ** (t / sec) if exp else f0 + (f1 - f0) * t / sec
    return 2.0 * np.pi * np.cumsum(f) / sr


def phase(f, sr=SR):
    """Fase da un array di frequenze istantanee."""
    return 2.0 * np.pi * np.cumsum(f) / sr


def env_ad(sec, attack, decay_k, sr=SR):
    t = t_axis(sec, sr)
    return np.minimum(t / max(attack, 1e-5), 1.0) * np.exp(-t * decay_k)


def env_bell(sec, attack, release, sr=SR):
    """Inviluppo lineare in salita e in discesa (per pad e sibili)."""
    t = t_axis(sec, sr)
    return np.clip(np.minimum(t / attack, (sec - t) / release), 0.0, 1.0)


def saw(ph):
    return signal.sawtooth(ph)


def square(ph, duty=0.5):
    return signal.square(ph, duty)


def tri(ph):
    return signal.sawtooth(ph, 0.5)


def normalize(x, peak=0.9):
    m = np.max(np.abs(x))
    return x * (peak / m) if m > 1e-9 else x


def sat(x, drive=2.0):
    return np.tanh(x * drive) / np.tanh(drive)


def fade(x, fin=0.003, fout=0.01, sr=SR):
    x = x.copy()
    a = int(fin * sr)
    b = int(fout * sr)
    if a > 0:
        x[:a] *= np.linspace(0.0, 1.0, a)
    if b > 0:
        x[-b:] *= np.linspace(1.0, 0.0, b)
    return x


def place(dst, src, at, gain=1.0, sr=SR):
    """Somma src in dst a partire dal secondo 'at' (si ferma alla fine di dst)."""
    i = int(at * sr)
    if i >= len(dst):
        return dst
    n = min(len(src), len(dst) - i)
    dst[i:i + n] += src[:n] * gain
    return dst


def mix(*layers):
    n = max(len(a) for a in layers)
    out = np.zeros(n)
    for a in layers:
        out[:len(a)] += a
    return out


def click(sec=0.012, lo=1500, hi=5000, k=420, sr=SR):
    return bp(noise(sec, sr), lo, hi, sr) * np.exp(-t_axis(sec, sr) * k)


def bell(freq, sec, k=2.4, sr=SR, attack=0.004):
    """Campana: parziali inarmonici con decadimenti diversi."""
    t = t_axis(sec, sr)
    parts = [(0.5, 0.5, 0.7), (1.0, 1.0, 1.0), (2.0, 0.6, 1.5), (2.4, 0.4, 1.9), (3.0, 0.25, 2.4), (4.2, 0.18, 3.2), (5.4, 0.1, 4.0)]
    y = np.zeros_like(t)
    for r, a, d in parts:
        y += a * np.sin(2.0 * np.pi * freq * r * t) * np.exp(-t * k * d)
    return y * np.minimum(t / attack, 1.0)


def wrap_loop(x, loop_sec, sr):
    """Rende il buffer ciclico: la coda oltre loop_sec viene sommata all'inizio."""
    n = int(loop_sec * sr)
    out = x[:n].copy()
    tail = x[n:]
    m = min(len(tail), n)
    out[:m] += tail[:m]
    return out


def save(path, x, sr=SR):
    x = np.clip(x, -1.0, 1.0)
    data = (x * 32767.0).astype("<i2").tobytes()
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(sr)
        w.writeframes(data)
