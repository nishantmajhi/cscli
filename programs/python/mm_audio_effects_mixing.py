# Course: CSC330 Multimedia Computing
# Unit 2/9: Sound system and media preparation - basic audio editing
# Applies gain in dB, normalization, fade in/out, echo (feedback delay),
# mixing of two tracks with clipping protection, resampling by linear
# interpolation and stereo panning to sample lists, printing measurements
# (peak, RMS) after each step.
# Run: python3 mm_audio_effects_mixing.py

import math

RATE = 8000


def tone(f, sec, amp=0.5):
    return [amp * math.sin(2 * math.pi * f * i / RATE) for i in range(int(RATE * sec))]


def stats(x):
    peak = max(abs(v) for v in x)
    rms = math.sqrt(sum(v * v for v in x) / len(x))
    db = lambda v: 20 * math.log10(v) if v > 0 else float("-inf")
    return f"len={len(x):5d} peak={peak:.3f} ({db(peak):6.2f} dBFS) rms={rms:.3f}"


def gain(x, db):
    g = 10 ** (db / 20)
    return [v * g for v in x]


def normalize(x, target=0.99):
    peak = max(abs(v) for v in x)
    return [v * target / peak for v in x]


def fade(x, fin, fout):
    n, a, b = len(x), int(fin * RATE), int(fout * RATE)
    return [v * min(1.0, i / a if a else 1, (n - 1 - i) / b if b else 1) for i, v in enumerate(x)]


def echo(x, delay, decay, repeats=3):
    d = int(delay * RATE)
    y = x + [0.0] * d * repeats
    for i in range(d, len(y)):
        y[i] += decay * y[i - d]          # feedback comb filter
    return y


def mix(a, b):
    n = max(len(a), len(b))
    a, b = a + [0.0] * (n - len(a)), b + [0.0] * (n - len(b))
    m = [p + q for p, q in zip(a, b)]
    peak = max(abs(v) for v in m)
    return [v / peak for v in m] if peak > 1 else m   # avoid clipping


def resample(x, new_rate):
    ratio = RATE / new_rate
    out, t = [], 0.0
    while t < len(x) - 1:
        i = int(t)
        out.append(x[i] + (x[i + 1] - x[i]) * (t - i))
        t += ratio
    return out


def pan(x, p):
    """Constant-power pan, p = -1 (left) .. +1 (right)."""
    th = (p + 1) * math.pi / 4
    return [v * math.cos(th) for v in x], [v * math.sin(th) for v in x]


if __name__ == "__main__":
    a = tone(440, 1.0)
    print("original 440 Hz      :", stats(a))
    print("gain -6 dB           :", stats(gain(a, -6)))
    print("normalized           :", stats(normalize(a)))
    f = fade(a, 0.2, 0.3)
    print("fade in 0.2/out 0.3 s:", stats(f), f"first={f[1]:.4f} last={f[-1]:.4f}")
    e = echo(tone(660, 0.1), 0.25, 0.5)
    print("echo 250 ms decay 0.5:", stats(e))
    for k in range(4):
        seg = e[int(k * 0.25 * RATE):int((k * 0.25 + 0.1) * RATE)]
        print(f"   echo {k}: peak {max(abs(v) for v in seg):.3f}")
    m = mix(tone(440, 1.0, 0.7), tone(550, 0.5, 0.7))
    print("mix 440+550 Hz       :", stats(m), "(scaled to avoid clipping)")
    r = resample(a, 11025)
    print("resampled to 11025 Hz:", stats(r))
    left, right = pan(a, 0.5)
    print(f"pan +0.5: left rms {math.sqrt(sum(v * v for v in left) / len(left)):.3f}, "
          f"right rms {math.sqrt(sum(v * v for v in right) / len(right)):.3f} "
          "(total power unchanged)")
