# Course: CSC482 Geographical Information System
# Unit 3: Spatial data structures and geo-database design - spatial indexing
# Implements a point quadtree (region split into four when a node is full)
# with range (window) queries, geohash encoding/decoding (Z-order on
# interleaved lat/lon bits) and a Morton code, and compares the number of
# points examined by the index with a full scan.
# Run: python3 gis_spatial_index_quadtree.py

import random

BASE32 = "0123456789bcdefghjkmnpqrstuvwxyz"


class QuadTree:
    CAP = 4

    def __init__(self, x0, y0, x1, y1):
        self.box, self.points, self.kids = (x0, y0, x1, y1), [], None

    def insert(self, p):
        x0, y0, x1, y1 = self.box
        if not (x0 <= p[0] < x1 and y0 <= p[1] < y1):
            return False
        if self.kids is None:
            if len(self.points) < self.CAP:
                self.points.append(p)
                return True
            mx, my = (x0 + x1) / 2, (y0 + y1) / 2              # split into quadrants
            self.kids = [QuadTree(x0, y0, mx, my), QuadTree(mx, y0, x1, my),
                         QuadTree(x0, my, mx, y1), QuadTree(mx, my, x1, y1)]
            for q in self.points:
                any(k.insert(q) for k in self.kids)
            self.points = []
        return any(k.insert(p) for k in self.kids)

    def query(self, qx0, qy0, qx1, qy1, stats):
        x0, y0, x1, y1 = self.box
        if qx1 < x0 or qx0 >= x1 or qy1 < y0 or qy0 >= y1:
            return []                                          # prune this subtree
        stats[0] += 1
        found = []
        for p in self.points:
            stats[1] += 1
            if qx0 <= p[0] <= qx1 and qy0 <= p[1] <= qy1:
                found.append(p)
        for k in self.kids or []:
            found += k.query(qx0, qy0, qx1, qy1, stats)
        return found

    def depth(self):
        return 1 + max((k.depth() for k in self.kids), default=0) if self.kids else 1


def geohash(lat, lon, precision=8):
    lat_r, lon_r, bits, even = [-90.0, 90.0], [-180.0, 180.0], [], True
    while len(bits) < precision * 5:
        rng, v = (lon_r, lon) if even else (lat_r, lat)
        mid = (rng[0] + rng[1]) / 2
        if v >= mid:
            bits.append(1)
            rng[0] = mid
        else:
            bits.append(0)
            rng[1] = mid
        even = not even
    return "".join(BASE32[int("".join(map(str, bits[i:i + 5])), 2)] for i in range(0, len(bits), 5))


def geohash_decode(gh):
    lat_r, lon_r, even = [-90.0, 90.0], [-180.0, 180.0], True
    for ch in gh:
        for b in format(BASE32.index(ch), "05b"):
            rng = lon_r if even else lat_r
            mid = (rng[0] + rng[1]) / 2
            rng[0 if b == "1" else 1] = mid
            even = not even
    return (sum(lat_r) / 2, sum(lon_r) / 2), (lat_r[1] - lat_r[0]) / 2, (lon_r[1] - lon_r[0]) / 2


def morton(x, y, bits=8):
    return sum(((x >> i) & 1) << (2 * i) | ((y >> i) & 1) << (2 * i + 1) for i in range(bits))


if __name__ == "__main__":
    rng = random.Random(5)
    pts = [(rng.uniform(0, 1000), rng.uniform(0, 1000)) for _ in range(2000)]
    qt = QuadTree(0, 0, 1000, 1000)
    for p in pts:
        qt.insert(p)
    stats = [0, 0]
    window = (400, 400, 450, 480)
    found = qt.query(*window, stats)
    brute = [p for p in pts if window[0] <= p[0] <= window[2] and window[1] <= p[1] <= window[3]]
    print(f"quadtree over {len(pts)} points, depth {qt.depth()}")
    print(f"window {window}: {len(found)} points; index visited {stats[0]} nodes and tested "
          f"{stats[1]} points (full scan tests {len(pts)}); same result: {sorted(found) == sorted(brute)}")

    print("\ngeohash (Z-order cells, prefix = containment):")
    for name, (la, lo) in {"Kathmandu Durbar Sq": (27.7045, 85.3077), "Patan Durbar Sq": (27.6727, 85.3253),
                           "Pokhara Lakeside": (28.2096, 83.9586)}.items():
        gh = geohash(la, lo)
        (dla, dlo), ela, elo = geohash_decode(gh)
        print(f"  {name:20} {gh}  decoded ({dla:.5f}, {dlo:.5f}) +- ({ela:.5f}, {elo:.5f}) deg")
    print("  known value: geohash(57.64911, 10.40744) =", geohash(57.64911, 10.40744, 11),
          "(expected u4pruydqqvj)")
    print("\nMorton (Z-order) codes of a 4x4 grid, row y=3 at top:")
    for y in range(3, -1, -1):
        print("  " + " ".join(f"{morton(x, y):3d}" for x in range(4)))
