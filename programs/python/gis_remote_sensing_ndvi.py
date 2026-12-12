# Course: CSC482 Geographical Information System
# Unit 4: Basics of remote sensing and its integration into GIS
# Works on a small synthetic multispectral image (green, red, NIR bands):
# computes NDVI and NDWI, classifies pixels by thresholds and by a
# supervised minimum-distance classifier trained on sample pixels, builds
# an accuracy assessment (confusion matrix, overall accuracy, kappa) and
# reports class areas for 30 m pixels.
# Run: python3 gis_remote_sensing_ndvi.py

import random

CLASSES = {"water": (0.06, 0.04, 0.02), "forest": (0.07, 0.05, 0.40),
           "crop": (0.10, 0.08, 0.30), "urban": (0.18, 0.20, 0.24)}   # (green, red, NIR) reflectance
SYMBOL = {"water": "~", "forest": "T", "crop": "\"", "urban": "#"}
ROWS, COLS = 12, 24


def truth_map():
    m = []
    for r in range(ROWS):
        row = []
        for c in range(COLS):
            if (c - 4) ** 2 + (r - 8) ** 2 < 10:
                row.append("water")
            elif c > 16 and r < 6:
                row.append("urban")
            elif r < 5 or c < 3:
                row.append("forest")
            else:
                row.append("crop")
        m.append(row)
    return m


def image(truth, rng):
    return [[tuple(max(0.0, v + rng.gauss(0, 0.025)) for v in CLASSES[cls]) for cls in row]
            for row in truth]


def ndvi(px):
    g, r, n = px
    return (n - r) / (n + r) if n + r else 0.0


def ndwi(px):
    g, r, n = px
    return (g - n) / (g + n) if g + n else 0.0


def threshold_class(px):
    if ndwi(px) > 0.2:
        return "water"
    v = ndvi(px)
    return "forest" if v > 0.7 else "crop" if v > 0.4 else "urban"


def train_means(img, truth, rng, n=6):
    means = {}
    for cls in CLASSES:
        cells = [(r, c) for r in range(ROWS) for c in range(COLS) if truth[r][c] == cls]
        sample = rng.sample(cells, min(n, len(cells)))
        means[cls] = tuple(sum(img[r][c][b] for r, c in sample) / len(sample) for b in range(3))
    return means


def min_distance(px, means):
    return min(means, key=lambda k: sum((a - b) ** 2 for a, b in zip(px, means[k])))


def assess(name, pred, truth):
    names = list(CLASSES)
    cm = {a: {b: 0 for b in names} for a in names}
    for pr, tr in zip(pred, truth):
        for p, t in zip(pr, tr):
            cm[t][p] += 1
    n = ROWS * COLS
    po = sum(cm[k][k] for k in names) / n
    pe = sum(sum(cm[k].values()) * sum(cm[t][k] for t in names) for k in names) / n ** 2
    print(f"{name}: overall accuracy {po:.1%}, kappa {(po - pe) / (1 - pe):.3f}")
    print("   truth \\ predicted " + " ".join(f"{k:>7}" for k in names))
    for t in names:
        print(f"   {t:18}" + " ".join(f"{cm[t][p]:7d}" for p in names))


if __name__ == "__main__":
    rng = random.Random(21)
    truth = truth_map()
    img = image(truth, rng)
    print("mean NDVI / NDWI per class:")
    for cls in CLASSES:
        px = [img[r][c] for r in range(ROWS) for c in range(COLS) if truth[r][c] == cls]
        print(f"  {cls:7} NDVI {sum(map(ndvi, px)) / len(px):+.2f}  NDWI {sum(map(ndwi, px)) / len(px):+.2f}")
    thr = [[threshold_class(p) for p in row] for row in img]
    means = train_means(img, truth, rng)
    sup = [[min_distance(p, means) for p in row] for row in img]
    print()
    assess("NDVI/NDWI thresholds", thr, truth)
    assess("minimum-distance supervised", sup, truth)
    print("\nclassified map (~ water, T forest, \" crop, # urban):")
    for row in sup:
        print("  " + "".join(SYMBOL[c] for c in row))
    print("\nclass areas (30 m pixels = 0.09 ha):")
    for cls in CLASSES:
        n = sum(row.count(cls) for row in sup)
        print(f"  {cls:7} {n:4d} pixels = {n * 0.09:6.2f} ha")
