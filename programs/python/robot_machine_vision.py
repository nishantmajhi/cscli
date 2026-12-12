# Course: CSC382 Automation and Robotics
# Unit 2: Machine vision - thresholding, blob labelling and part location
# A grey-level image from an overhead camera is thresholded to binary,
# connected regions are labelled (flood fill), and each part's area,
# centroid and orientation (from second moments) is reported for picking.
# Run: python3 robot_machine_vision.py

import math
import random


def make_image(w=32, h=16, seed=3):
    rng = random.Random(seed)
    img = [[rng.randint(10, 60) for _ in range(w)] for _ in range(h)]
    for r in range(3, 7):                    # a rectangle
        for c in range(4, 12):
            img[r][c] = rng.randint(180, 240)
    for r in range(4, 14):                   # a diagonal bar
        for c in range(r + 10, r + 13):
            img[r][c] = rng.randint(180, 240)
    for r in range(1, 5):                    # a small square
        for c in range(26, 30):
            img[r][c] = rng.randint(180, 240)
    return img


def otsu(img):
    hist = [0] * 256
    for row in img:
        for v in row:
            hist[v] += 1
    total = sum(hist)
    sum_all = sum(i * h for i, h in enumerate(hist))
    best, thr, wb, sb = -1, 0, 0, 0
    for t in range(256):
        wb += hist[t]
        if wb == 0 or wb == total:
            continue
        sb += t * hist[t]
        mb, mf = sb / wb, (sum_all - sb) / (total - wb)
        between = wb * (total - wb) * (mb - mf) ** 2
        if between > best:
            best, thr = between, t
    return thr


def label(binary):
    h, w = len(binary), len(binary[0])
    labels = [[0] * w for _ in range(h)]
    n = 0
    for r in range(h):
        for c in range(w):
            if binary[r][c] and not labels[r][c]:
                n += 1
                stack = [(r, c)]
                labels[r][c] = n
                while stack:
                    y, x = stack.pop()
                    for ny, nx in ((y+1, x), (y-1, x), (y, x+1), (y, x-1)):
                        if 0 <= ny < h and 0 <= nx < w and binary[ny][nx] and not labels[ny][nx]:
                            labels[ny][nx] = n
                            stack.append((ny, nx))
    return labels, n


if __name__ == "__main__":
    img = make_image()
    t = otsu(img)
    binary = [[1 if v > t else 0 for v in row] for row in img]
    labels, n = label(binary)
    print(f"Otsu threshold = {t}; {n} objects found")
    for row in labels:
        print("  " + "".join(str(v) if v else "." for v in row))
    for k in range(1, n + 1):
        px = [(r, c) for r, row in enumerate(labels) for c, v in enumerate(row) if v == k]
        a = len(px)
        cy, cx = sum(p[0] for p in px) / a, sum(p[1] for p in px) / a
        mu20 = sum((p[1] - cx) ** 2 for p in px) / a
        mu02 = sum((p[0] - cy) ** 2 for p in px) / a
        mu11 = sum((p[1] - cx) * (p[0] - cy) for p in px) / a
        angle = math.degrees(0.5 * math.atan2(2 * mu11, mu20 - mu02))
        print(f"Object {k}: area {a:3} px, centroid (x={cx:5.2f}, y={cy:5.2f}),"
              f" orientation {angle:6.1f} deg (image y down)")
