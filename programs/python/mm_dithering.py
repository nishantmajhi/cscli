# Course: CSC330 Multimedia Computing
# Unit 3: Images and graphics - image representation: halftoning/dithering
# Converts a grayscale gradient-and-disc image to 1 bit per pixel with
# fixed thresholding, random dithering, ordered (4x4 Bayer) dithering and
# Floyd-Steinberg error diffusion; prints each result as ASCII art and the
# mean brightness error of local 4x4 averages.
# Run: python3 mm_dithering.py

import random

W, H = 64, 24
BAYER4 = [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]


def image():
    img = []
    for y in range(H):
        row = []
        for x in range(W):
            v = x / (W - 1)                                    # left-right ramp
            if (x - 48) ** 2 / 4 + (y - 12) ** 2 < 49:         # darker disc
                v = 0.25
            row.append(v)
        img.append(row)
    return img


def threshold(img):
    return [[1 if v >= 0.5 else 0 for v in row] for row in img]


def random_dither(img, seed=3):
    rng = random.Random(seed)
    return [[1 if v > rng.random() else 0 for v in row] for row in img]


def ordered(img):
    return [[1 if v > (BAYER4[y % 4][x % 4] + 0.5) / 16 else 0
             for x, v in enumerate(row)] for y, row in enumerate(img)]


def floyd_steinberg(img):
    buf = [row[:] for row in img]
    out = [[0] * W for _ in range(H)]
    for y in range(H):
        for x in range(W):
            old = buf[y][x]
            new = 1 if old >= 0.5 else 0
            out[y][x] = new
            err = old - new                                      # push error forward
            for dx, dy, w in ((1, 0, 7), (-1, 1, 3), (0, 1, 5), (1, 1, 1)):
                if 0 <= x + dx < W and y + dy < H:
                    buf[y + dy][x + dx] += err * w / 16
    return out


def block_error(img, bits):
    errs = []
    for by in range(0, H, 4):
        for bx in range(0, W, 4):
            a = sum(img[y][x] for y in range(by, by + 4) for x in range(bx, bx + 4)) / 16
            b = sum(bits[y][x] for y in range(by, by + 4) for x in range(bx, bx + 4)) / 16
            errs.append(abs(a - b))
    return sum(errs) / len(errs)


if __name__ == "__main__":
    img = image()
    for name, fn in (("fixed threshold", threshold), ("random dither", random_dither),
                     ("ordered 4x4 Bayer", ordered), ("Floyd-Steinberg", floyd_steinberg)):
        bits = fn(img)
        print(f"{name}  (mean 4x4 brightness error {block_error(img, bits):.3f})")
        for row in bits[::2]:
            print("  " + "".join("#" if b else " " for b in row))   # '#' = white dot
        print()
