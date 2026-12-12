# Course: CSC482 Geographical Information System
# Unit 5: Raster analysis - local, focal and zonal operations
# Map algebra on small rasters: local operations (reclassify, overlay of
# two layers, conditional suitability), focal operations (3x3 mean and
# majority filters with edge handling) and zonal statistics of an
# elevation raster per land-use zone.
# Run: python3 gis_raster_map_algebra.py

from collections import Counter

ELEV = [[1200, 1210, 1225, 1250, 1290, 1340],
        [1205, 1215, 1230, 1260, 1300, 1355],
        [1210, 1222, 1240, 1275, 1320, 1370],
        [1218, 1230, 1255, 1290, 1335, 1390],
        [1225, 1240, 1270, 1310, 1360, 1410]]
LANDUSE = [[1, 1, 1, 2, 2, 3],            # 1 = farmland, 2 = forest, 3 = settlement
           [1, 1, 2, 2, 2, 3],
           [1, 1, 2, 2, 3, 3],
           [1, 3, 2, 2, 3, 3],
           [1, 1, 1, 2, 2, 3]]
NAMES = {1: "farmland", 2: "forest", 3: "settlement"}


def show(title, r, fmt="{:5}"):
    print(title)
    for row in r:
        print("  " + " ".join(fmt.format(v) for v in row))


def local(a, b, fn):
    return [[fn(x, y) for x, y in zip(ra, rb)] for ra, rb in zip(a, b)]


def focal(r, fn):
    h, w = len(r), len(r[0])
    out = []
    for i in range(h):
        row = []
        for j in range(w):
            win = [r[y][x] for y in range(i - 1, i + 2) for x in range(j - 1, j + 2)
                   if 0 <= y < h and 0 <= x < w]                 # truncated at edges
            row.append(fn(win))
        out.append(row)
    return out


def zonal(values, zones):
    stats = {}
    for rv, rz in zip(values, zones):
        for v, z in zip(rv, rz):
            stats.setdefault(z, []).append(v)
    return {z: (len(v), min(v), max(v), sum(v) / len(v)) for z, v in sorted(stats.items())}


if __name__ == "__main__":
    show("elevation (m):", ELEV)
    show("land use (1 farm, 2 forest, 3 settlement):", LANDUSE, "{:2}")
    reclass = [[1 if v < 1250 else 2 if v < 1320 else 3 for v in row] for row in ELEV]
    show("\nlocal: reclassify elevation into classes 1/2/3:", reclass, "{:2}")
    suit = local(ELEV, LANDUSE, lambda e, lu: 1 if lu == 1 and e < 1260 else 0)
    show("local: suitable for irrigation (farmland AND elevation < 1260):", suit, "{:2}")
    combo = local(reclass, LANDUSE, lambda a, b: a * 10 + b)
    show("local: combine (elev class * 10 + land use):", combo, "{:3}")
    show("\nfocal: 3x3 mean elevation:", focal(ELEV, lambda w: round(sum(w) / len(w))))
    show("focal: 3x3 majority land use (removes the lone settlement cell):",
         focal(LANDUSE, lambda w: Counter(w).most_common(1)[0][0]), "{:2}")
    show("focal: 3x3 range (local relief, m):", focal(ELEV, lambda w: max(w) - min(w)), "{:4}")
    print("\nzonal statistics of elevation by land use:")
    print(f"  {'zone':11} {'cells':>5} {'min':>6} {'max':>6} {'mean':>8}")
    for z, (n, lo, hi, mean) in zonal(ELEV, LANDUSE).items():
        print(f"  {NAMES[z]:11} {n:5d} {lo:6d} {hi:6d} {mean:8.1f}")
