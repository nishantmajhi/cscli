# Course: CSC385 Cognitive Science
# Unit 6: Mapping blood flow and oxygen levels - fMRI analysis
# Convolves a block-design stimulus (20 s task / 20 s rest) with the
# canonical double-gamma haemodynamic response function to predict the BOLD
# signal, simulates voxels (active, inactive, weakly active), fits the
# general linear model y = b0 + b1*x by least squares and reports t values.
# Run: python3 cog_fmri_bold_glm.py

import math
import random

TR, SCANS = 2.0, 120                     # 2 s per volume, 4 minutes


def hrf(t):
    """SPM-style double-gamma HRF: peak ~5 s, undershoot ~15 s."""
    if t <= 0:
        return 0.0
    g = lambda t, k: t ** (k - 1) * math.exp(-t) / math.gamma(k)
    return g(t, 6) - g(t, 16) / 6


def regressor():
    stim = [1.0 if (i * TR) % 40 < 20 else 0.0 for i in range(SCANS)]
    h = [hrf(k * TR) for k in range(16)]
    conv = [sum(stim[i - k] * h[k] for k in range(len(h)) if i - k >= 0) for i in range(SCANS)]
    peak = max(conv)
    return stim, [c / peak for c in conv]


def glm(y, x):
    n = len(y)
    mx, my = sum(x) / n, sum(y) / n
    sxx = sum((a - mx) ** 2 for a in x)
    b1 = sum((a - mx) * (b - my) for a, b in zip(x, y)) / sxx
    b0 = my - b1 * mx
    resid = [b - (b0 + b1 * a) for a, b in zip(x, y)]
    sigma2 = sum(r * r for r in resid) / (n - 2)
    return b0, b1, b1 / math.sqrt(sigma2 / sxx)


if __name__ == "__main__":
    rng = random.Random(9)
    stim, x = regressor()
    print("HRF (s: value):", ", ".join(f"{t}:{hrf(t):.3f}" for t in range(0, 21, 2)))
    print("\nscan  stimulus  predicted BOLD")
    for i in range(0, 30, 2):
        print(f"{i:4d}  {stim[i]:8.0f}  {x[i]:6.3f} |{'#' * round(30 * max(0.0, x[i]))}")
    print("\nvoxel                 b1 (% change)    t     active (t > 3.1)?")
    for name, amp in (("visual cortex", 2.0), ("motor cortex", 0.6), ("white matter", 0.0)):
        y = [100 + amp * xi + rng.gauss(0, 1.0) + 0.01 * i for i, xi in enumerate(x)]
        b0, b1, t = glm(y, x)
        print(f"{name:20} {b1:8.2f}       {t:7.2f}   {'yes' if t > 3.1 else 'no'}")
