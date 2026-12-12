# Course: CSC385 Cognitive Science
# Unit 6: Mapping the brain's electrical activity - EEG
# Synthesizes 2-second EEG epochs (eyes open vs eyes closed, where eyes
# closed adds a strong 10 Hz alpha rhythm), estimates the power spectrum
# with a DFT and reports delta/theta/alpha/beta/gamma band power, then
# computes an event-related potential by averaging noisy trials.
# Run: python3 cog_eeg_band_power.py

import math
import random

FS, SECONDS = 128, 2
N = FS * SECONDS
BANDS = [("delta", 1, 4), ("theta", 4, 8), ("alpha", 8, 13), ("beta", 13, 30), ("gamma", 30, 45)]


def epoch(eyes_closed, rng):
    sig = []
    for n in range(N):
        t = n / FS
        x = 8 * math.sin(2 * math.pi * 2 * t + 0.3)            # slow delta
        x += 4 * math.sin(2 * math.pi * 6 * t + 1.0)           # theta
        x += 3 * math.sin(2 * math.pi * 20 * t + 2.0)          # beta
        if eyes_closed:
            x += 20 * math.sin(2 * math.pi * 10 * t)           # posterior alpha
        sig.append(x + rng.gauss(0, 3))                        # background noise (uV)
    return sig


def power_spectrum(x):
    """One-sided periodogram via the DFT (resolution FS/N = 0.5 Hz)."""
    m = sum(x) / len(x)
    x = [v - m for v in x]
    spec = []
    for k in range(len(x) // 2):
        re = sum(v * math.cos(2 * math.pi * k * n / len(x)) for n, v in enumerate(x))
        im = sum(v * math.sin(2 * math.pi * k * n / len(x)) for n, v in enumerate(x))
        spec.append((k * FS / len(x), (re * re + im * im) / len(x) ** 2))
    return spec


def band_power(spec):
    return {name: sum(p for f, p in spec if lo <= f < hi) for name, lo, hi in BANDS}


if __name__ == "__main__":
    rng = random.Random(5)
    results = {}
    for cond in (False, True):
        results[cond] = band_power(power_spectrum(epoch(cond, rng)))
    print(f"{'band':6} {'range Hz':>9} {'eyes open':>10} {'eyes closed':>12}  (power, uV^2)")
    for name, lo, hi in BANDS:
        print(f"{name:6} {f'{lo}-{hi}':>9} {results[False][name]:10.1f} {results[True][name]:12.1f}")
    ratio = results[True]["alpha"] / results[False]["alpha"]
    print(f"alpha increases {ratio:.0f}x with eyes closed (Berger effect)\n")

    # ERP: a P300-like bump hidden in noise much larger than itself
    def trial():
        return [10 * math.exp(-((n / FS - 0.3) / 0.05) ** 2) + rng.gauss(0, 20) for n in range(FS)]
    for k in (1, 10, 100):
        avg = [sum(col) / k for col in zip(*(trial() for _ in range(k)))]
        peak = max(range(FS), key=lambda i: avg[i])
        print(f"average of {k:3d} trials: peak {avg[peak]:6.2f} uV at {1000 * peak / FS:4.0f} ms, "
              f"noise sd ~ {20 / math.sqrt(k):5.2f} uV")
    print("Averaging N trials shrinks noise by sqrt(N), revealing the ERP at ~300 ms.")
