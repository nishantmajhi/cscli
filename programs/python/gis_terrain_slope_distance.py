# Course: CSC482 Geographical Information System
# Unit 5: Raster analysis - distance measurement and terrain (DEM) analysis
# From a synthetic DEM computes slope and aspect (Horn's method), a
# hillshade (sun azimuth 315, altitude 45), the D8 flow direction, a
# Euclidean distance raster from river cells and a cost distance surface
# where travel cost grows with slope (Dijkstra over cells).
# Run: python3 gis_terrain_slope_distance.py

import heapq
import math

CELL = 30.0
ROWS, COLS = 8, 10
DEM = [[1000 + 40 * math.exp(-((r - 2) ** 2 + (c - 6) ** 2) / 6) * 5 + 8 * (ROWS - 1 - r) + 3 * c
        for c in range(COLS)] for r in range(ROWS)]
RIVER = {(7, c) for c in range(COLS)}                       # river along the south edge


def get(r, c):
    r, c = min(max(r, 0), ROWS - 1), min(max(c, 0), COLS - 1)   # edge cells repeated
    return DEM[r][c]


def slope_aspect(r, c):
    a, b, cc = get(r - 1, c - 1), get(r - 1, c), get(r - 1, c + 1)
    d, f = get(r, c - 1), get(r, c + 1)
    g, h, i = get(r + 1, c - 1), get(r + 1, c), get(r + 1, c + 1)
    dzdx = ((cc + 2 * f + i) - (a + 2 * d + g)) / (8 * CELL)          # east positive
    dzdy = ((g + 2 * h + i) - (a + 2 * b + cc)) / (8 * CELL)          # south positive
    slope = math.atan(math.hypot(dzdx, dzdy))
    aspect = (math.degrees(math.atan2(dzdx, -dzdy)) + 180) % 360     # downslope direction, 0 = N
    return slope, aspect


def hillshade(slope, aspect, az=315, alt=45):
    zen, azr, asp = math.radians(90 - alt), math.radians(az), math.radians(aspect)
    v = math.cos(zen) * math.cos(slope) + math.sin(zen) * math.sin(slope) * math.cos(azr - asp)
    return max(0, round(255 * v))


def d8(r, c):
    best, arrow = 0.0, "o"
    for dr, dc, sym in ((-1, 0, "^"), (1, 0, "v"), (0, -1, "<"), (0, 1, ">"),
                        (-1, -1, "\\"), (-1, 1, "/"), (1, -1, "/"), (1, 1, "\\")):
        rr, cc = r + dr, c + dc
        if 0 <= rr < ROWS and 0 <= cc < COLS:
            drop = (DEM[r][c] - DEM[rr][cc]) / math.hypot(dr, dc)
            if drop > best:
                best, arrow = drop, sym
    return arrow


def cost_distance(sources):
    dist = {s: 0.0 for s in sources}
    pq = [(0.0, s) for s in sources]
    while pq:
        d, (r, c) = heapq.heappop(pq)
        if d > dist[(r, c)]:
            continue
        for dr in (-1, 0, 1):
            for dc in (-1, 0, 1):
                rr, cc = r + dr, c + dc
                if (dr or dc) and 0 <= rr < ROWS and 0 <= cc < COLS:
                    run = CELL * math.hypot(dr, dc)
                    grade = abs(DEM[rr][cc] - DEM[r][c]) / run
                    nd = d + run * (1 + 10 * grade)                   # steeper = costlier
                    if nd < dist.get((rr, cc), float("inf")):
                        dist[(rr, cc)] = nd
                        heapq.heappush(pq, (nd, (rr, cc)))
    return dist


if __name__ == "__main__":
    print("DEM (m):")
    for row in DEM:
        print("  " + " ".join(f"{v:6.0f}" for v in row))
    print("\nslope (deg) / aspect (deg) / hillshade:")
    for r in range(ROWS):
        print("  " + " ".join("{:4.1f}/{:3.0f}/{:3d}".format(math.degrees(s), a, hillshade(s, a))
                              for s, a in (slope_aspect(r, c) for c in range(COLS))))
    print("\nD8 flow direction:")
    for r in range(ROWS):
        print("  " + " ".join(d8(r, c) for c in range(COLS)))
    print("\nEuclidean distance to river (m) | cost distance (slope-weighted):")
    cost = cost_distance(RIVER)
    for r in range(ROWS):
        eu = [min(CELL * math.hypot(r - rr, c - cc) for rr, cc in RIVER) for c in range(COLS)]
        print("  " + " ".join(f"{v:4.0f}" for v in eu) + "  |  " +
              " ".join(f"{cost[(r, c)]:5.0f}" for c in range(COLS)))
