# Course: CSC482 Geographical Information System
# Unit 5: Geo-processing - minimum bounding geometries
# Computes the convex hull of sample points (Andrew's monotone chain), the
# axis-aligned bounding box (envelope), the minimum-area rotated rectangle
# (rotating the hull edges) and an approximate minimum enclosing circle,
# as used for home ranges, study-area extents and spatial indexes.
# Run: python3 gis_convex_hull_bounding.py

import math
import random


def cross(o, a, b):
    return (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0])


def convex_hull(points):
    pts = sorted(set(points))
    if len(pts) <= 2:
        return pts
    lower, upper = [], []
    for p in pts:
        while len(lower) >= 2 and cross(lower[-2], lower[-1], p) <= 0:
            lower.pop()
        lower.append(p)
    for p in reversed(pts):
        while len(upper) >= 2 and cross(upper[-2], upper[-1], p) <= 0:
            upper.pop()
        upper.append(p)
    return lower[:-1] + upper[:-1]          # anticlockwise


def area(poly):
    return abs(sum(cross((0, 0), a, b) for a, b in zip(poly, poly[1:] + poly[:1]))) / 2


def min_area_rect(hull):
    best = None
    for a, b in zip(hull, hull[1:] + hull[:1]):
        th = math.atan2(b[1] - a[1], b[0] - a[0])
        c, s = math.cos(-th), math.sin(-th)
        rot = [(x * c - y * s, x * s + y * c) for x, y in hull]      # edge along x axis
        xs, ys = [p[0] for p in rot], [p[1] for p in rot]
        ar = (max(xs) - min(xs)) * (max(ys) - min(ys))
        if best is None or ar < best[0]:
            best = (ar, math.degrees(th), max(xs) - min(xs), max(ys) - min(ys))
    return best


def enclosing_circle(points, iters=2000):
    """Badoiu-Clarkson iteration: move the centre toward the farthest point."""
    cx = sum(p[0] for p in points) / len(points)
    cy = sum(p[1] for p in points) / len(points)
    for i in range(1, iters + 1):
        far = max(points, key=lambda p: math.dist(p, (cx, cy)))
        cx += (far[0] - cx) / (i + 1)
        cy += (far[1] - cy) / (i + 1)
    return (cx, cy), max(math.dist(p, (cx, cy)) for p in points)


if __name__ == "__main__":
    rng = random.Random(8)
    # GPS fixes of a collared animal (elongated home range, rotated 30 degrees)
    pts = []
    for _ in range(60):
        u, v = rng.gauss(0, 400), rng.gauss(0, 120)
        pts.append((round(1000 + u * math.cos(0.52) - v * math.sin(0.52), 1),
                    round(2000 + u * math.sin(0.52) + v * math.cos(0.52), 1)))
    hull = convex_hull(pts)
    print(f"{len(pts)} GPS fixes; convex hull has {len(hull)} vertices:")
    print("  ", hull)
    xs, ys = [p[0] for p in pts], [p[1] for p in pts]
    env = (max(xs) - min(xs)) * (max(ys) - min(ys))
    ar, ang, w, h = min_area_rect(hull)
    (cx, cy), r = enclosing_circle(pts)
    print(f"\nconvex hull area (minimum convex polygon home range): {area(hull) / 1e6:.3f} km^2")
    print(f"envelope (axis-aligned box)                         : {env / 1e6:.3f} km^2")
    print(f"minimum-area rotated rectangle {w:.0f} x {h:.0f} m at {ang:.1f} deg: {ar / 1e6:.3f} km^2")
    print(f"enclosing circle centre ({cx:.0f}, {cy:.0f}) radius {r:.0f} m: {math.pi * r * r / 1e6:.3f} km^2")
    print("hull area <= rotated rectangle area <= envelope area:",
          area(hull) <= ar + 1e-6 <= env + 1e-6)
