# Course: CSC482 Geographical Information System
# Unit 5: Vector data analysis - overlay analysis (clip and intersect)
# Clips polygons against a convex clip polygon with the Sutherland-Hodgman
# algorithm to perform overlay operations: land-use parcels intersected with
# a flood zone give the flooded area per land-use class; the "erase"
# (difference) area follows from area(A) - area(A intersect B).
# Run: python3 gis_polygon_overlay_clipping.py


def area(poly):
    return abs(sum(x1 * y2 - x2 * y1 for (x1, y1), (x2, y2) in zip(poly, poly[1:] + poly[:1]))) / 2


def inside(p, a, b):
    """True if p is left of (or on) the directed clip edge a->b (anticlockwise clip)."""
    return (b[0] - a[0]) * (p[1] - a[1]) - (b[1] - a[1]) * (p[0] - a[0]) >= 0


def intersect(p, q, a, b):
    x1, y1, x2, y2 = *p, *q
    x3, y3, x4, y4 = *a, *b
    den = (x1 - x2) * (y3 - y4) - (y1 - y2) * (x3 - x4)
    t = ((x1 - x3) * (y3 - y4) - (y1 - y3) * (x3 - x4)) / den
    return x1 + t * (x2 - x1), y1 + t * (y2 - y1)


def clip(subject, clipper):
    out = subject
    for a, b in zip(clipper, clipper[1:] + clipper[:1]):
        inp, out = out, []
        if not inp:
            break
        s = inp[-1]
        for e in inp:
            if inside(e, a, b):
                if not inside(s, a, b):
                    out.append(intersect(s, e, a, b))
                out.append(e)
            elif inside(s, a, b):
                out.append(intersect(s, e, a, b))
            s = e
    return out


if __name__ == "__main__":
    FLOOD_ZONE = [(20, 0), (70, 0), (80, 40), (30, 50)]           # convex, anticlockwise (m x 10)
    PARCELS = {
        "P1 agriculture": [(0, 0), (40, 0), (40, 30), (0, 30)],
        "P2 residential": [(40, 0), (100, 0), (100, 30), (40, 30)],
        "P3 forest":      [(0, 30), (60, 30), (60, 60), (0, 60)],
        "P4 residential": [(60, 30), (100, 30), (100, 60), (60, 60)],
        "P5 school":      [(85, 45), (95, 45), (95, 55), (85, 55)],
    }
    print(f"flood zone area: {area(FLOOD_ZONE):.0f} units^2\n")
    print(f"{'parcel':16} {'area':>7} {'flooded':>8} {'%':>6} {'dry (erase)':>12}")
    by_class = {}
    for name, poly in PARCELS.items():
        part = clip(poly, FLOOD_ZONE)
        a, f = area(poly), area(part) if len(part) >= 3 else 0.0
        by_class[name.split()[1]] = by_class.get(name.split()[1], 0) + f
        print(f"{name:16} {a:7.0f} {f:8.1f} {100 * f / a:5.1f}% {a - f:12.1f}")
    print("\nflooded area by land-use class:")
    for k, v in by_class.items():
        print(f"  {k:12} {v:8.1f}")
    total = sum(by_class.values())
    print(f"sum of flooded parts {total:.1f} = flood zone area within parcels "
          f"(zone fully covered: {abs(total - area(FLOOD_ZONE)) < 1e-6})")
    print("\nclipped geometry of P1:", [tuple(round(c, 2) for c in p) for p in clip(PARCELS["P1 agriculture"], FLOOD_ZONE)])
