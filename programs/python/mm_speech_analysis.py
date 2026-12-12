# Course: CSC330 Multimedia Computing
# Unit 2: Sound/audio system - speech analysis
# Builds a synthetic utterance (silence, a voiced vowel with a 120 Hz pitch,
# an unvoiced noisy fricative, a voiced vowel at 200 Hz, silence) and
# analyses it frame by frame: short-time energy, zero-crossing rate,
# voiced/unvoiced/silence decision and pitch by autocorrelation.
# Run: python3 mm_speech_analysis.py

import math
import random

RATE, FRAME = 8000, 240                     # 30 ms frames


def voiced(f0, n, formants=(700, 1200)):
    """Glottal pulse train shaped by two resonances (crude vowel)."""
    out = []
    for i in range(n):
        t = i / RATE
        out.append(sum(math.sin(2 * math.pi * k * f0 * t) / k *
                       sum(1 / (1 + ((k * f0 - F) / 120) ** 2) for F in formants)
                       for k in range(1, int(3000 / f0))))
    peak = max(abs(x) for x in out)
    return [0.6 * x / peak for x in out]


def build_signal():
    rng = random.Random(1)
    sil = [rng.gauss(0, 0.003) for _ in range(2 * FRAME)]
    fric = [rng.gauss(0, 0.15) for _ in range(3 * FRAME)]
    return (sil + voiced(120, 4 * FRAME) + fric + voiced(200, 4 * FRAME)
            + [rng.gauss(0, 0.003) for _ in range(2 * FRAME)])


def pitch(frame, fmin=60, fmax=400):
    """Lag of the autocorrelation peak inside the allowed pitch range."""
    lo, hi = RATE // fmax, RATE // fmin
    r0 = sum(x * x for x in frame)
    best, lag = 0.0, 0
    for k in range(lo, hi + 1):
        r = sum(frame[i] * frame[i + k] for i in range(len(frame) - k)) / r0
        if r > best:
            best, lag = r, k
    return RATE / lag if lag else 0.0, best


if __name__ == "__main__":
    s = build_signal()
    print(f"{'frame':>5} {'t(ms)':>6} {'energy':>8} {'ZCR':>6}  class     pitch")
    for k in range(len(s) // FRAME):
        fr = s[k * FRAME:(k + 1) * FRAME]
        energy = sum(x * x for x in fr) / FRAME
        zcr = sum(1 for a, b in zip(fr, fr[1:]) if (a >= 0) != (b >= 0)) / FRAME
        if energy < 1e-3:
            cls, p = "silence", ""
        elif zcr > 0.3:
            cls, p = "unvoiced", ""
        else:
            f0, r = pitch(fr)
            cls, p = "voiced", f"{f0:6.1f} Hz (r={r:.2f})"
        bar = "#" * min(30, int(energy * 300))
        print(f"{k:5d} {k * 30:6d} {energy:8.5f} {zcr:6.3f}  {cls:9} {p:22} {bar}")
    print("\nVoiced speech: high energy, low zero-crossing rate, periodic (pitch).")
    print("Unvoiced speech: lower energy, high zero-crossing rate, noise-like.")
