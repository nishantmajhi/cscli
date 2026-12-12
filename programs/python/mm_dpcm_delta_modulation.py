# Course: CSC330 Multimedia Computing
# Unit 5: Data Compression - source coding - DPCM, delta modulation, ADPCM
# Codes an audio-like signal by sending prediction differences instead of
# samples: DPCM with a 4-bit quantized difference, 1-bit delta modulation
# (showing slope overload and granular noise) and an IMA-style ADPCM with
# an adaptive step size; reports bits per sample and SNR of each.
# Run: python3 mm_dpcm_delta_modulation.py

import math

N = 400
SIGNAL = [0.5 * math.sin(2 * math.pi * n / 80) + 0.3 * math.sin(2 * math.pi * n / 23)
          for n in range(N)]


def snr(x, y):
    return 10 * math.log10(sum(a * a for a in x) / sum((a - b) ** 2 for a, b in zip(x, y)))


def dpcm(x, bits=4, step=0.02):
    levels = 2 ** (bits - 1)
    pred, out, codes = 0.0, [], []
    for v in x:
        q = max(-levels, min(levels - 1, round((v - pred) / step)))   # quantized error
        codes.append(q)
        pred += q * step                    # decoder does exactly the same
        out.append(pred)
    return out, codes


def delta_mod(x, step):
    est, out, bits = 0.0, [], []
    for v in x:
        b = 1 if v >= est else 0
        est += step if b else -step
        bits.append(b)
        out.append(est)
    return out, bits


def adpcm(x, bits=4):
    """Step adapts: grows after large codes, shrinks after small ones."""
    levels = 2 ** (bits - 1)
    pred, step, out = 0.0, 0.01, []
    for v in x:
        q = max(-levels, min(levels - 1, round((v - pred) / step)))
        pred += q * step
        out.append(pred)
        step *= (0.9, 0.9, 1.2, 1.6, 2.0, 2.0, 2.4, 2.4, 2.4)[min(abs(q), 8)]
        step = max(0.001, min(0.5, step))
    return out


if __name__ == "__main__":
    for label, g in (("loud signal", 1.0), ("quiet signal (-30 dB)", 0.0316)):
        x = [g * v for v in SIGNAL]
        pcm8 = [round(v * 127) / 127 for v in x]
        rows = [("PCM 8 bit", 8, snr(x, pcm8))]
        d_out, codes = dpcm(x)
        rows.append(("DPCM 4 bit", 4, snr(x, d_out)))
        for step in (0.01, 0.04, 0.12):
            rows.append((f"DM step {step}", 1, snr(x, delta_mod(x, step)[0])))
        rows.append(("ADPCM 4 bit", 4, snr(x, adpcm(x))))
        print(f"{label}:\n  {'method':15} {'bits/sample':>11} {'SNR dB':>8}")
        for name, b, s in rows:
            print(f"  {name:15} {b:11d} {s:8.2f}")
        print()
    print("ADPCM adapts its step to the signal level, so it keeps a useful SNR on")
    print("quiet passages where fixed-step DPCM and PCM lose most of their accuracy.")
    print("\nfirst 12 DPCM difference codes (loud):", dpcm(SIGNAL)[1][:12])
    dm, bits = delta_mod(SIGNAL, 0.01)
    print("\nDelta modulation with a too-small step (slope overload):")
    for n in range(0, 40, 4):
        print(f"  n={n:2d} x={SIGNAL[n]:+.3f} estimate={dm[n]:+.3f} bit={bits[n]}")
    print("Small steps cannot follow steep slopes; large steps add granular noise.")
