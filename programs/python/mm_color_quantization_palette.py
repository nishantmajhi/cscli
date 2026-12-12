# Course: CSC330 Multimedia Computing
# Unit 3: Images and graphics - indexed colour (palette) images, as in GIF
# Reduces a true-colour image to an 8-entry palette with the median-cut
# algorithm and with a uniform 3-3-2 palette, maps every pixel to its
# nearest palette entry and compares storage size and mean colour error.
# Run: python3 mm_color_quantization_palette.py

import math
import random


def make_image(n=600, seed=5):
    """Pixels drawn from a few colour clusters (sky, grass, skin, shadow)."""
    rng = random.Random(seed)
    centres = [(90, 150, 230), (60, 170, 70), (230, 180, 140), (40, 40, 50), (250, 250, 240)]
    return [tuple(max(0, min(255, round(rng.gauss(c, 18)))) for c in rng.choice(centres))
            for _ in range(n)]


def median_cut(pixels, n_colours):
    boxes = [pixels]
    while len(boxes) < n_colours:
        # split the box with the largest range along its widest channel
        def spread(box):
            return max(max(p[c] for p in box) - min(p[c] for p in box) for c in range(3))
        box = max((b for b in boxes if len(b) > 1), key=spread)
        boxes.remove(box)
        ch = max(range(3), key=lambda c: max(p[c] for p in box) - min(p[c] for p in box))
        box = sorted(box, key=lambda p: p[ch])
        mid = len(box) // 2
        boxes += [box[:mid], box[mid:]]
    return [tuple(round(sum(p[c] for p in b) / len(b)) for c in range(3)) for b in boxes]


def uniform_332():
    return [(r * 255 // 7, g * 255 // 7, b * 255 // 3)
            for r in range(8) for g in range(8) for b in range(4)]


def nearest(p, palette):
    return min(range(len(palette)), key=lambda i: sum((a - b) ** 2 for a, b in zip(p, palette[i])))


def evaluate(name, pixels, palette):
    idx = [nearest(p, palette) for p in pixels]
    err = sum(math.dist(p, palette[i]) for p, i in zip(pixels, idx)) / len(pixels)
    bits = max(1, math.ceil(math.log2(len(palette))))
    size = len(pixels) * bits / 8 + 3 * len(palette)
    print(f"{name:22} {len(palette):4d} colours {bits} bits/px  "
          f"size {size:7.0f} B  mean error {err:6.2f}")
    return idx


if __name__ == "__main__":
    pixels = make_image()
    print(f"true colour: {len(pixels)} pixels x 24 bits = {len(pixels) * 3} bytes, "
          f"{len(set(pixels))} distinct colours\n")
    pal = median_cut(pixels, 8)
    idx = evaluate("median cut (8)", pixels, pal)
    evaluate("median cut (16)", pixels, median_cut(pixels, 16))
    evaluate("uniform 3-3-2 (256)", pixels, uniform_332())
    print("\nmedian-cut palette (index: RGB, pixels using it):")
    for i, c in enumerate(pal):
        print(f"  {i}: {c}  {idx.count(i)}")
    print("first 20 indices:", idx[:20])
