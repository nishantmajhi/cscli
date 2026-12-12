# Course: CSC330 Multimedia Computing
# Unit 2: Sound/audio system - frequency analysis of sound (DFT / FFT)
# Implements the radix-2 FFT recursively, checks it against a direct DFT,
# and uses it to find the tones in a DTMF telephone key signal and to print
# an ASCII magnitude spectrum of a chord (with a Hann window).
# Run: python3 mm_audio_spectrum_fft.py

import cmath
import math

RATE, N = 8000, 1024
DTMF_LOW, DTMF_HIGH = (697, 770, 852, 941), (1209, 1336, 1477)
KEYS = ["123", "456", "789", "*0#"]


def fft(x):
    n = len(x)
    if n == 1:
        return [complex(x[0])]
    even, odd = fft(x[0::2]), fft(x[1::2])
    tw = [cmath.exp(-2j * math.pi * k / n) * odd[k] for k in range(n // 2)]
    return [even[k] + tw[k] for k in range(n // 2)] + [even[k] - tw[k] for k in range(n // 2)]


def dft(x):
    n = len(x)
    return [sum(x[t] * cmath.exp(-2j * math.pi * k * t / n) for t in range(n)) for k in range(n)]


def spectrum(x):
    w = [0.5 - 0.5 * math.cos(2 * math.pi * i / (len(x) - 1)) for i in range(len(x))]
    X = fft([a * b for a, b in zip(x, w)])
    return [abs(v) for v in X[:len(x) // 2]]


def tones(freqs):
    return [sum(math.sin(2 * math.pi * f * i / RATE) for f in freqs) for i in range(N)]


if __name__ == "__main__":
    test = [math.sin(i) + 0.5 * math.cos(3 * i) for i in range(16)]
    err = max(abs(a - b) for a, b in zip(fft(test), dft(test)))
    print(f"FFT vs direct DFT on 16 points: max difference {err:.2e}")
    print(f"bin width = fs/N = {RATE}/{N} = {RATE / N:.3f} Hz\n")

    for key in "159#":
        r = next(i for i, row in enumerate(KEYS) if key in row)
        c = KEYS[r].index(key)
        mag = spectrum(tones((DTMF_LOW[r], DTMF_HIGH[c])))
        lo = max(DTMF_LOW, key=lambda f: mag[round(f * N / RATE)])
        hi = max(DTMF_HIGH, key=lambda f: mag[round(f * N / RATE)])
        decoded = KEYS[DTMF_LOW.index(lo)][DTMF_HIGH.index(hi)]
        print(f"key {key}: tones {DTMF_LOW[r]}+{DTMF_HIGH[c]} Hz -> "
              f"detected {lo}+{hi} Hz -> '{decoded}'")

    print("\nSpectrum of a C major chord (C4 262, E4 330, G4 392 Hz), 200-450 Hz:")
    mag = spectrum(tones((261.63, 329.63, 392.0)))
    top = max(mag)
    for k in range(int(200 * N / RATE), int(450 * N / RATE), 2):
        m = max(mag[k], mag[k + 1])
        print(f"  {k * RATE / N:6.1f} Hz |{'#' * round(40 * m / top)}")
