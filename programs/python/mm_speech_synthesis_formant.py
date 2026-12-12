# Course: CSC330 Multimedia Computing
# Unit 2: Sound/audio system - speech generation (source-filter model)
# Synthesizes the vowels /a/ /i/ /u/ by passing a glottal impulse train
# (the source) through cascaded two-pole formant resonators (the vocal
# tract filter), checks the formants by finding the filter peaks, and writes
# the result to a WAV file in the temp directory.
# Run: python3 mm_speech_synthesis_formant.py [output.wav]   (default: <tempdir>/mm_vowels.wav)

import cmath
import math
import os
import struct
import sys
import tempfile
import wave

RATE = 10000
VOWELS = {"a": (730, 1090, 2440), "i": (270, 2290, 3010), "u": (300, 870, 2240)}


def resonator(x, freq, bw):
    """Two-pole digital resonator y[n] = A x[n] + B y[n-1] + C y[n-2]."""
    c = -math.exp(-2 * math.pi * bw / RATE)
    b = 2 * math.exp(-math.pi * bw / RATE) * math.cos(2 * math.pi * freq / RATE)
    a = 1 - b - c
    y1 = y2 = 0.0
    out = []
    for v in x:
        y = a * v + b * y1 + c * y2
        out.append(y)
        y1, y2 = y, y1
    return out


def vowel(formants, f0=120, seconds=0.5):
    n = int(RATE * seconds)
    period = RATE // f0
    src = [1.0 if i % period == 0 else 0.0 for i in range(n)]   # glottal pulses
    y = src
    for f, bw in zip(formants, (60, 90, 120)):
        y = resonator(y, f, bw)
    peak = max(abs(v) for v in y)
    return [v / peak for v in y]


def coeffs(freq, bw):
    c = -math.exp(-2 * math.pi * bw / RATE)
    b = 2 * math.exp(-math.pi * bw / RATE) * math.cos(2 * math.pi * freq / RATE)
    return 1 - b - c, b, c


def response_db(formants, f):
    """|H(f)| of the resonator cascade, H(z) = a / (1 - b z^-1 - c z^-2)."""
    z1 = cmath.exp(-2j * math.pi * f / RATE)
    h = 1.0
    for fr, bw in zip(formants, (60, 90, 120)):
        a, b, c = coeffs(fr, bw)
        h *= a / (1 - b * z1 - c * z1 * z1)
    return 20 * math.log10(abs(h))


if __name__ == "__main__":
    audio = []
    for name, formants in VOWELS.items():
        seg = vowel(formants)
        audio += seg + [0.0] * (RATE // 10)
        # formants = local maxima of the vocal-tract response (10 Hz grid)
        grid = [(f, response_db(formants, f)) for f in range(100, 4000, 10)]
        peaks = [grid[i][0] for i in range(1, len(grid) - 1)
                 if grid[i - 1][1] < grid[i][1] > grid[i + 1][1]]
        print(f"/{name}/ target F1..F3 = {formants} Hz; filter peaks at {peaks} Hz")
    path = sys.argv[1] if len(sys.argv) > 1 else os.path.join(tempfile.gettempdir(), "mm_vowels.wav")
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(struct.pack(f"<{len(audio)}h", *(round(28000 * v) for v in audio)))
    print(f"wrote {path} ({len(audio) / RATE:.2f} s): listen for 'ah', 'ee', 'oo'")
