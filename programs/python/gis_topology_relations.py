# Course: CSC482 Geographical Information System
# Unit 3: Spatial relationships and topology
# Segment intersection (orientation test), line-line crossing points, and
# simplified topological predicates between polygons - disjoint, touches,
# overlaps, contains, within, equals - plus a topology check that finds
# self-intersections and the shared edges (adjacency) of parcels.
# Run: python3 gis_topology_relations.py


def orient(a, b, c):
    v = (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0])
    return (v > 0) - (v < 0)


def on_seg(a, b, p):
    return min(a[0], b[0]) <= p[0] <= max(a[0], b[0]) and min(a[1], b[1]) <= p[1] <= max(a[1], b[1])


def seg_intersects(a, b, c, d):
    o1, o2, o3, o4 = orient(a, b, c), orient(a, b, d), orient(c, d, a), orient(c, d, b)
    if o1 != o2 and o3 != o4:
        return True
    return any(o == 0 and on_seg(p, q, r) for o, p, q, r in
               ((o1, a, b, c), (o2, a, b, d), (o3, c, d, a), (o4, c, d, b)))


def intersection_point(a, b, c, d):
    den = (a[0] - b[0]) * (c[1] - d[1]) - (a[1] - b[1]) * (c[0] - d[0])
    if den == 0:
        return None
    t = ((a[0] - c[0]) * (c[1] - d[1]) - (a[1] - c[1]) * (c[0] - d[0])) / den
    return a[0] + t * (b[0] - a[0]), a[1] + t * (b[1] - a[1])


def edges(poly):
    return list(zip(poly, poly[1:] + poly[:1]))


def inside(p, poly):
    x, y, ins = p[0], p[1], False
    for (x1, y1), (x2, y2) in edges(poly):
        if (y1 > y) != (y2 > y) and x < x1 + (y - y1) * (x2 - x1) / (y2 - y1):
            ins = not ins
    return ins


def on_boundary(p, poly):
    return any(orient(a, b, p) == 0 and on_seg(a, b, p) for a, b in edges(poly))


def interior(p, poly):
    return inside(p, poly) and not on_boundary(p, poly)


def relate(A, B):
    if sorted(A) == sorted(B):
        return "equals"
    proper = any(seg_intersects(a, b, c, d) and orient(a, b, c) * orient(a, b, d) < 0
                 and orient(c, d, a) * orient(c, d, b) < 0 for a, b in edges(A) for c, d in edges(B))
    a_in_b = [inside(p, B) or on_boundary(p, B) for p in A]
    b_in_a = [inside(p, A) or on_boundary(p, A) for p in B]
    touching = any(seg_intersects(a, b, c, d) for a, b in edges(A) for c, d in edges(B))
    if not proper and all(a_in_b):
        return "within"
    if not proper and all(b_in_a):
        return "contains"
    if proper or any(interior(p, B) for p in A) or any(interior(p, A) for p in B):
        return "overlaps"
    return "touches" if touching else "disjoint"


if __name__ == "__main__":
    road, river = ((0, 0), (10, 8)), ((0, 6), (10, 2))
    print("road x river intersect:", seg_intersects(*road, *river),
          "at", tuple(round(v, 3) for v in intersection_point(*road, *river)))
    print("parallel segments intersect:", seg_intersects((0, 0), (5, 0), (0, 1), (5, 1)))

    P = {"A": [(0, 0), (4, 0), (4, 4), (0, 4)], "B": [(4, 0), (8, 0), (8, 4), (4, 4)],
         "C": [(1, 1), (3, 1), (3, 3), (1, 3)], "D": [(3, 3), (6, 3), (6, 6), (3, 6)],
         "E": [(10, 10), (12, 10), (12, 12)]}
    print("\nrelations between polygons:")
    for x, y in (("A", "B"), ("A", "C"), ("C", "A"), ("A", "D"), ("A", "E"), ("A", "A")):
        print(f"  {x} {relate(P[x], P[y]):9} {y}")

    print("\nadjacency (shared edges) between parcels:")
    names = list(P)
    for i, x in enumerate(names):
        for y in names[i + 1:]:
            shared = [e for e in edges(P[x]) if e in edges(P[y]) or e[::-1] in edges(P[y])]
            if shared:
                print(f"  {x}-{y} share edge(s) {shared}")

    bowtie = [(0, 0), (4, 4), (4, 0), (0, 4)]
    bad = [(i, j) for i, (a, b) in enumerate(edges(bowtie)) for j, (c, d) in enumerate(edges(bowtie))
           if j > i + 1 and not (i == 0 and j == len(bowtie) - 1) and seg_intersects(a, b, c, d)]
    print("\ntopology error check, self-intersecting edges in a bow-tie polygon:", bad)
