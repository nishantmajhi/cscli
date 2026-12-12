# Course: CSC482 Geographical Information System
# Unit 5: Vector data analysis - buffering and proximity
# Point-to-segment and point-to-polyline distance, a polygon approximation
# of a circular point buffer, selection of features inside a line buffer
# (houses within 100 m of a highway), the area of a buffer estimated by
# Monte Carlo vs the exact formula, and a raster buffer by distance.
# Run: python3 gis_buffer_proximity.py

import math
import random

HIGHWAY = [(0, 0), (300, 100), (600, 80), (900, 300)]
HOUSES = {"H1": (100, 60), "H2": (250, 250), "H3": (450, 40), "H4": (620, 190),
          "H5": (880, 420), "H6": (700, 140), "H7": (50, -120)}


def seg_dist(p, a, b):
    dx, dy = b[0] - a[0], b[1] - a[1]
    t = max(0.0, min(1.0, ((p[0] - a[0]) * dx + (p[1] - a[1]) * dy) / (dx * dx + dy * dy)))
    return math.dist(p, (a[0] + t * dx, a[1] + t * dy))


def line_dist(p, line):
    return min(seg_dist(p, a, b) for a, b in zip(line, line[1:]))


def circle_buffer(c, r, n=16):
    return [(c[0] + r * math.cos(2 * math.pi * k / n), c[1] + r * math.sin(2 * math.pi * k / n))
            for k in range(n)]


def poly_area(poly):
    return abs(sum(x1 * y2 - x2 * y1 for (x1, y1), (x2, y2) in zip(poly, poly[1:] + poly[:1]))) / 2


if __name__ == "__main__":
    print("Houses within 100 m of the highway (line buffer selection):")
    for h, p in HOUSES.items():
        d = line_dist(p, HIGHWAY)
        print(f"  {h} at {p}: {d:6.1f} m  {'IN buffer' if d <= 100 else ''}")

    well = (0, 0)
    for n in (8, 16, 64):
        poly = circle_buffer(well, 50, n)
        print(f"\n50 m buffer around a well as a {n}-gon: area {poly_area(poly):8.1f} m^2"
              f" (true circle {math.pi * 2500:.1f})", end="")
    print()

    # area of the 100 m highway buffer: exact = 2rL + pi r^2 for a polyline without
    # overlapping ends; Monte Carlo estimate as a check
    L = sum(math.dist(a, b) for a, b in zip(HIGHWAY, HIGHWAY[1:]))
    rng = random.Random(1)
    xs, ys = (-100, 1000), (-100, 400)
    box = (xs[1] - xs[0]) * (ys[1] - ys[0])
    n = 40000
    hits = sum(line_dist((rng.uniform(*xs), rng.uniform(*ys)), HIGHWAY) <= 100 for _ in range(n))
    print(f"\nhighway length {L:.1f} m; buffer area 2rL + pi r^2 = {2 * 100 * L + math.pi * 1e4:,.0f} m^2"
          f" (ignores overlap at bends); Monte Carlo {hits / n * box:,.0f} m^2")

    print("\nraster buffer (50 m cells, '#' = within 100 m of the highway, 'H' = house):")
    for row in range(8, -3, -1):
        y = row * 50
        line = ""
        for col in range(-2, 20):
            x = col * 50
            house = any(abs(hx - x) < 25 and abs(hy - y) < 25 for hx, hy in HOUSES.values())
            line += "H" if house else "#" if line_dist((x, y), HIGHWAY) <= 100 else "."
        print("  " + line)
