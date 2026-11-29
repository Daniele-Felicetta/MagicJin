"""Genera tutti i suoni del gioco in ../audio/*.wav (sintesi procedurale, nessun campione esterno).

Uso:  python tools/bake_audio.py            (tutto)
      python tools/bake_audio.py sfx_c      (solo un gruppo: sfx_a, sfx_b, sfx_c, sfx_d, music)
Poi:  Godot --headless --import   (per registrare i nuovi file)
"""
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "audio"))

import dsp  # noqa: E402
import music  # noqa: E402
import sfx_a  # noqa: E402
import sfx_b  # noqa: E402
import sfx_c  # noqa: E402
import sfx_d  # noqa: E402

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "audio")


def main():
    os.makedirs(OUT, exist_ok=True)
    groups = (("sfx_a", sfx_a.ALL, dsp.SR), ("sfx_b", sfx_b.ALL, dsp.SR), ("music", music.ALL, music.SRM), ("sfx_c", sfx_c.ALL, dsp.SR), ("sfx_d", sfx_d.ALL, dsp.SR))
    only = sys.argv[1:]
    for group, table, sr in groups:
        if only and group not in only:
            continue
        for name, fn in table.items():
            x = fn()
            dsp.save(os.path.join(OUT, name + ".wav"), x, sr)
            print("%-12s %6.2fs  peak %.2f" % (name, len(x) / sr, abs(x).max()))


if __name__ == "__main__":
    main()
