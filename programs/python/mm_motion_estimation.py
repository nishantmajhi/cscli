# Course: CSC330 Multimedia Computing
# Unit 5: Data Compression - MPEG inter-frame coding - motion estimation
# Finds motion vectors for 8x8 macroblocks between two frames with a full
# search and with the three-step search (minimizing SAD), forms the motion-
# compensated residual and shows how much smaller it is than the raw
# frame difference.
# Run: python3 mm_motion_estimation.py

import math
import random

W, H, B, R = 32, 32, 8, 7                  # frame size, block size, search range


def make_frames(seed=11):
    rng = random.Random(seed)
    # smooth textured background (natural images are smooth, which is what
    # makes fast searches such as three-step search work)
    bg = [[round(90 + 40 * math.sin(x / 4) + 30 * math.cos(y / 5) + rng.randint(-3, 3))
           for x in range(W + 16)] for y in range(H + 16)]
    ref = [[bg[y][x] for x in range(W)] for y in range(H)]
    # current frame: background pans by (dx=2, dy=1); a bright square moves by (+3, -2)
    cur = [[bg[y + 1][x + 2] if y + 1 < H and x + 2 < W else bg[y][x]
            for x in range(W)] for y in range(H)]
    for y in range(10, 18):
        for x in range(6, 14):
            ref[y][x] = 200 + (x + y) % 7
    for y in range(8, 16):
        for x in range(9, 17):
            cur[y][x] = 200 + (x - 3 + y + 2) % 7
    return ref, cur


def sad(ref, cur, bx, by, dx, dy):
    total = 0
    for y in range(B):
        for x in range(B):
            ry, rx = by + y + dy, bx + x + dx
            if not (0 <= ry < H and 0 <= rx < W):
                return float("inf")
            total += abs(cur[by + y][bx + x] - ref[ry][rx])
    return total


def full_search(ref, cur, bx, by):
    best = (sad(ref, cur, bx, by, 0, 0), 0, 0)
    checks = 1
    for dy in range(-R, R + 1):
        for dx in range(-R, R + 1):
            checks += 1
            best = min(best, (sad(ref, cur, bx, by, dx, dy), dx, dy))
    return best, checks


def three_step(ref, cur, bx, by):
    cx = cy = 0
    best = sad(ref, cur, bx, by, 0, 0)
    checks, step = 1, 4
    while step >= 1:
        cand = (best, cx, cy)
        for dy in (-step, 0, step):
            for dx in (-step, 0, step):
                if dx or dy:
                    checks += 1
                    cand = min(cand, (sad(ref, cur, bx, by, cx + dx, cy + dy), cx + dx, cy + dy))
        best, cx, cy = cand
        step //= 2
    return (best, cx, cy), checks


if __name__ == "__main__":
    ref, cur = make_frames()
    raw = sum(abs(cur[y][x] - ref[y][x]) for y in range(H) for x in range(W))
    total_fs = total_ts = checks_fs = checks_ts = 0
    print("block   full search (mv, SAD)    three-step (mv, SAD)")
    for by in range(0, H, B):
        for bx in range(0, W, B):
            (s1, dx1, dy1), c1 = full_search(ref, cur, bx, by)
            (s2, dx2, dy2), c2 = three_step(ref, cur, bx, by)
            total_fs, total_ts = total_fs + s1, total_ts + s2
            checks_fs, checks_ts = checks_fs + c1, checks_ts + c2
            print(f"({bx:2d},{by:2d})   ({dx1:+d},{dy1:+d}) {s1:6.0f}            "
                  f"({dx2:+d},{dy2:+d}) {s2:6.0f}")
    print(f"\nsum |frame difference| without motion compensation: {raw}")
    print(f"residual after full search : {total_fs:.0f}  ({checks_fs} SAD evaluations)")
    print(f"residual after three-step  : {total_ts:.0f}  ({checks_ts} SAD evaluations)")
    print("A vector (dx,dy) means: this block is found at (x+dx, y+dy) in the reference.")
