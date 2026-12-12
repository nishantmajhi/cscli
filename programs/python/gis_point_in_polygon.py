# Course: CSC482 Geographical Information System
# Unit 3/5: Spatial relationships - point-in-polygon tests
# Tests GPS points against a district boundary polygon (with a hole, e.g. a
# lake) using the ray-casting (even-odd) rule and the winding-number rule,
# handles boundary points explicitly, and counts points per polygon
# (a spatial join of points to areas).
# Run: python3 gis_point_in_polygon.py

DISTRICT = [(0, 0), (10, 0), (12, 6), (8, 11), (3, 9), (-1, 5)]        # outer ring
LAKE = [(4, 3), (7, 3), (7, 6), (4, 6)]                                   # hole
WARDS = {"ward-1": [(0, 0), (6, 0), (6, 10), (-1, 5)],
         "ward-2": [(6, 0), (10, 0), (12, 6), (8, 11), (6, 10)]}


def on_segment(p, a, b, eps=1e-9):
    cross = (b[0] - a[0]) * (p[1] - a[1]) - (b[1] - a[1]) * (p[0] - a[0])
    return abs(cross) < eps and min(a[0], b[0]) - eps <= p[0] <= max(a[0], b[0]) + eps \
        and min(a[1], b[1]) - eps <= p[1] <= max(a[1], b[1]) + eps


def ray_casting(p, poly):
    """Count crossings of a ray going right from p (odd = inside)."""
    x, y = p
    inside = False
    for (x1, y1), (x2, y2) in zip(poly, poly[1:] + poly[:1]):
        if (y1 > y) != (y2 > y):                      # edge straddles the ray's line
            x_cross = x1 + (y - y1) * (x2 - x1) / (y2 - y1)
            if x_cross > x:
                inside = not inside
    return inside


def winding_number(p, poly):
    x, y = p
    wn = 0
    for (x1, y1), (x2, y2) in zip(poly, poly[1:] + poly[:1]):
        is_left = (x2 - x1) * (y - y1) - (x - x1) * (y2 - y1)
        if y1 <= y < y2 and is_left > 0:
            wn += 1                                    # upward crossing, p left of edge
        elif y2 <= y < y1 and is_left < 0:
            wn -= 1
    return wn


def classify(p, outer, holes=()):
    rings = [outer, *holes]
    if any(on_segment(p, a, b) for r in rings for a, b in zip(r, r[1:] + r[:1])):
        return "boundary"
    if not ray_casting(p, outer):
        return "outside"
    if any(ray_casting(p, h) for h in holes):
        return "in hole (lake)"
    return "inside"


if __name__ == "__main__":
    points = {"P1": (2, 2), "P2": (5, 4), "P3": (11, 9), "P4": (10, 0), "P5": (6, 8),
              "P6": (-0.5, 5), "P7": (7, 4.5), "P8": (12, 6.5)}
    print(f"{'point':5} {'xy':>12} {'ray cast':>9} {'winding':>8}  with hole/boundary")
    for name, p in points.items():
        print(f"{name:5} {str(p):>12} {str(ray_casting(p, DISTRICT)):>9} "
              f"{winding_number(p, DISTRICT):8d}  {classify(p, DISTRICT, [LAKE])}")
    # self-intersecting "bow tie": the two rules disagree
    star = [(0, 0), (10, 10), (10, 0), (0, 10)]
    q = (5, 5.5)
    print(f"\nbow-tie polygon, point {q}: even-odd={ray_casting(q, star)}, "
          f"winding={winding_number(q, star)}")
    print("\nspatial join - points per ward:")
    for w, poly in WARDS.items():
        inside = [n for n, p in points.items() if winding_number(p, poly) != 0]
        print(f"  {w}: {len(inside)} points {inside}")
