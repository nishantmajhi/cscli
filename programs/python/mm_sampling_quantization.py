# Course: CSC330 Multimedia Computing
# Unit 2: Sound/audio system - sampling (Nyquist, aliasing) and quantization
# Samples tones at different rates to show aliasing (apparent frequency),
# quantizes a sine with 3..16 bits and measures the signal-to-quantization-
# noise ratio against the rule SQNR = 6.02 N + 1.76 dB, and computes the
# data rate of CD, telephone and DVD audio.
# Run: python3 mm_sampling_quantization.py

import math


def alias(f, fs):
    """Apparent frequency of a tone f sampled at fs (folding about fs/2)."""
    f = f % fs
    return min(f, fs - f)


def quantize(x, bits):
    """Uniform mid-rise quantizer for x in [-1, 1)."""
    levels = 2 ** bits
    step = 2 / levels
    q = math.floor(x / step) + 0.5
    q = max(-levels / 2 + 0.5, min(levels / 2 - 0.5, q))
    return q * step


if __name__ == "__main__":
    print("Aliasing: tone f sampled at fs appears at the folded frequency")
    for f, fs in ((1000, 8000), (3900, 8000), (5000, 8000), (7000, 8000),
                  (15000, 44100), (25000, 44100), (30000, 44100)):
        ok = "OK" if f < fs / 2 else "ALIASED"
        print(f"  f={f:6d} Hz  fs={fs:6d} Hz  Nyquist={fs // 2:6d}  "
              f"heard at {alias(f, fs):6.0f} Hz  {ok}")

    print("\nA 5 kHz tone sampled at 8 kHz gives the same samples as a 3 kHz tone:")
    for n in range(6):
        a = math.cos(2 * math.pi * 5000 * n / 8000)
        b = math.cos(2 * math.pi * 3000 * n / 8000)
        print(f"  n={n}: cos5k={a:+.4f}  cos3k={b:+.4f}")

    print("\nQuantization of a full-scale sine (N bits):")
    print(f"  {'bits':>4} {'levels':>7} {'SQNR measured':>14} {'6.02N+1.76':>11}")
    samples = [0.999 * math.sin(2 * math.pi * 997 * n / 48000) for n in range(48000)]
    ps = sum(x * x for x in samples) / len(samples)
    for bits in (3, 4, 8, 12, 16):
        pn = sum((x - quantize(x, bits)) ** 2 for x in samples) / len(samples)
        print(f"  {bits:4d} {2 ** bits:7d} {10 * math.log10(ps / pn):11.2f} dB "
              f"{6.02 * bits + 1.76:8.2f} dB")

    print("\n8 samples of a 1 kHz sine at 8 kHz, quantized to 3 bits:")
    for n in range(8):
        x = math.sin(2 * math.pi * 1000 * n / 8000)
        q = quantize(x, 3)
        code = int((q + 1) / (2 / 8))
        print(f"  n={n} x={x:+.4f} -> level {code} ({code:03b}) value {q:+.3f}")

    print("\nData rates of PCM audio:")
    for name, fs, bits, ch in (("telephone", 8000, 8, 1), ("CD audio", 44100, 16, 2),
                               ("DVD audio", 96000, 24, 2), ("DAT", 48000, 16, 2)):
        rate = fs * bits * ch
        print(f"  {name:10} {fs:6d} Hz x {bits:2d} bit x {ch} ch = {rate / 1000:8.1f} kbit/s, "
              f"{rate * 60 / 8 / 1e6:6.2f} MB per minute")
