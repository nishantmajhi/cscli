# Course: CSC330 Multimedia Computing
# Unit 2: Sound/audio system - speech transmission: mu-law / A-law companding
# Compares 8-bit uniform quantization with mu-law (G.711, mu=255) and A-law
# (A=87.6) companding on loud and quiet speech-like signals: companding
# keeps the SNR almost constant over a wide range of levels.
# Run: python3 mm_companding_mu_law.py

import math
import random

MU, A = 255.0, 87.6


def mu_compress(x):
    return math.copysign(math.log1p(MU * abs(x)) / math.log1p(MU), x)


def mu_expand(y):
    return math.copysign((math.pow(1 + MU, abs(y)) - 1) / MU, y)


def a_compress(x):
    ax = abs(x)
    y = A * ax / (1 + math.log(A)) if ax < 1 / A else (1 + math.log(A * ax)) / (1 + math.log(A))
    return math.copysign(y, x)


def a_expand(y):
    ay = abs(y) * (1 + math.log(A))
    x = ay / A if ay < 1 else math.exp(ay - 1) / A
    return math.copysign(x, y)


def quant8(x):
    """Uniform 8-bit mid-rise quantizer on [-1, 1]."""
    q = max(-128, min(127, math.floor(x * 128)))
    return (q + 0.5) / 128


def snr(signal, rebuilt):
    ps = sum(v * v for v in signal)
    pn = sum((a - b) ** 2 for a, b in zip(signal, rebuilt))
    return 10 * math.log10(ps / pn)


if __name__ == "__main__":
    print("Compression curve y = F(x):")
    print(f"{'x':>8} {'mu-law':>8} {'A-law':>8}")
    for x in (0.001, 0.01, 0.05, 0.1, 0.3, 0.5, 1.0):
        print(f"{x:8.3f} {mu_compress(x):8.4f} {a_compress(x):8.4f}")

    rng = random.Random(7)
    base = [math.sin(2 * math.pi * 300 * n / 8000) * (0.6 + 0.4 * math.sin(n / 50))
            + 0.1 * rng.gauss(0, 1) for n in range(8000)]
    peak = max(abs(v) for v in base)
    base = [v / peak for v in base]
    print(f"\n{'level dB':>8} {'uniform':>9} {'mu-law':>9} {'A-law':>9}   (SNR in dB, 8 bits)")
    for level_db in (0, -10, -20, -30, -40):
        g = 10 ** (level_db / 20)
        s = [g * v for v in base]
        uni = [quant8(v) for v in s]
        mu = [mu_expand(quant8(mu_compress(v))) for v in s]
        al = [a_expand(quant8(a_compress(v))) for v in s]
        print(f"{level_db:8d} {snr(s, uni):9.2f} {snr(s, mu):9.2f} {snr(s, al):9.2f}")
    print("\nUniform SNR falls 10 dB per 10 dB of level; companded SNR stays near 35-38 dB,")
    print("so 8-bit companded telephone speech sounds like ~13-bit uniform PCM.")
