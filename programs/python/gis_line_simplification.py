# Course: CSC482 Geographical Information System
# Unit 2/4: Map scale and representation; data preparation - generalization
# Simplifies a digitized river line with the Douglas-Peucker algorithm
# (perpendicular distance tolerance) and the Visvalingam-Whyatt algorithm
# (effective triangle area), printing vertices kept and the maximum
# deviation for several tolerances, as used when changing map scale.
# Run: python3 gis_line_simplification.py

import math


def river():
    """A meandering digitized line with 60 vertices (metres)."""
    return [(x * 50.0, 400 * math.sin(x / 6) + 80 * math.sin(x * 1.3) + 20 * math.cos(x * 3.1))
            for x in range(60)]


def perp_dist(p, a, b):
    if a == b:
        return math.dist(p, a)
    return abs((b[0] - a[0]) * (a[1] - p[1]) - (a[0] - p[0]) * (b[1] - a[1])) / math.dist(a, b)


def douglas_peucker(pts, tol):
    if len(pts) < 3:
        return pts[:]
    idx, dmax = max(((i, perp_dist(pts[i], pts[0], pts[-1])) for i in range(1, len(pts) - 1)),
                    key=lambda t: t[1])
    if dmax <= tol:
        return [pts[0], pts[-1]]                     # whole span is close enough
    left = douglas_peucker(pts[:idx + 1], tol)       # split at the farthest point
    right = douglas_peucker(pts[idx:], tol)
    return left[:-1] + right


def visvalingam(pts, keep):
    pts = pts[:]

    def area(i):
        a, b, c = pts[i - 1], pts[i], pts[i + 1]
        return abs((b[0] - a[0]) * (c[1] - a[1]) - (c[0] - a[0]) * (b[1] - a[1])) / 2
    while len(pts) > keep:
        i = min(range(1, len(pts) - 1), key=area)    # least significant vertex
        del pts[i]
    return pts


def max_deviation(original, simple):
    def dist_to_line(p):
        return min(perp_seg(p, a, b) for a, b in zip(simple, simple[1:]))
    return max(dist_to_line(p) for p in original)


def perp_seg(p, a, b):
    dx, dy = b[0] - a[0], b[1] - a[1]
    t = max(0.0, min(1.0, ((p[0] - a[0]) * dx + (p[1] - a[1]) * dy) / (dx * dx + dy * dy)))
    return math.dist(p, (a[0] + t * dx, a[1] + t * dy))


if __name__ == "__main__":
    line = river()
    length = sum(math.dist(a, b) for a, b in zip(line, line[1:]))
    print(f"original: {len(line)} vertices, length {length:.0f} m\n")
    print(f"{'Douglas-Peucker tol':>20} {'vertices':>9} {'max dev m':>10} {'length m':>9}")
    for tol in (5, 20, 50, 100, 200):
        s = douglas_peucker(line, tol)
        ln = sum(math.dist(a, b) for a, b in zip(s, s[1:]))
        print(f"{tol:20d} {len(s):9d} {max_deviation(line, s):10.1f} {ln:9.0f}")
    print(f"\n{'Visvalingam keep':>20} {'vertices':>9} {'max dev m':>10}")
    for keep in (30, 15, 8):
        s = visvalingam(line, keep)
        print(f"{keep:20d} {len(s):9d} {max_deviation(line, s):10.1f}")
    print("\nDouglas-Peucker guarantees max deviation <= tolerance.")
