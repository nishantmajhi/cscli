# Course: CSC482 Geographical Information System
# Unit 5: Spatial analysis - nearest neighbour search and point patterns
# Builds a 2-d tree over facility locations, answers nearest-facility and
# k-nearest queries for demand points (checked against brute force), finds
# all facilities within a radius, and computes the Clark-Evans nearest
# neighbour index R to tell clustered, random and dispersed patterns apart.
# Run: python3 gis_nearest_neighbour_kdtree.py

import heapq
import math
import random


class Node:
    __slots__ = ("point", "name", "axis", "left", "right")

    def __init__(self, point, name, axis, left, right):
        self.point, self.name, self.axis, self.left, self.right = point, name, axis, left, right


def build(items, depth=0):
    if not items:
        return None
    axis = depth % 2
    items = sorted(items, key=lambda it: it[0][axis])
    mid = len(items) // 2
    return Node(items[mid][0], items[mid][1], axis,
                build(items[:mid], depth + 1), build(items[mid + 1:], depth + 1))


def knn(root, q, k):
    heap, visited = [], [0]           # max-heap of (-dist, name)

    def search(node):
        if node is None:
            return
        visited[0] += 1
        d = math.dist(q, node.point)
        if len(heap) < k:
            heapq.heappush(heap, (-d, node.name))
        elif d < -heap[0][0]:
            heapq.heapreplace(heap, (-d, node.name))
        diff = q[node.axis] - node.point[node.axis]
        near, far = (node.left, node.right) if diff < 0 else (node.right, node.left)
        search(near)
        if len(heap) < k or abs(diff) < -heap[0][0]:   # could the far side be closer?
            search(far)
    search(root)
    return sorted((-d, n) for d, n in heap), visited[0]


def clark_evans(points, area):
    nn = [min(math.dist(p, q) for q in points if q is not p) for p in points]
    observed = sum(nn) / len(nn)
    expected = 0.5 / math.sqrt(len(points) / area)
    return observed / expected


if __name__ == "__main__":
    rng = random.Random(42)
    facilities = [((rng.uniform(0, 10000), rng.uniform(0, 10000)), f"clinic{i:03d}") for i in range(300)]
    tree = build(facilities)
    for q in ((5000, 5000), (120, 9800), (9999, 1)):
        res, visited = knn(tree, q, 3)
        brute = sorted((math.dist(q, p), n) for p, n in facilities)[:3]
        print(f"query {q}: nearest 3 = " + ", ".join(f"{n} ({d:.0f} m)" for d, n in res)
              + f"  | nodes visited {visited}/300, matches brute force: {res == brute}")
    within = [n for p, n in facilities if math.dist(p, (5000, 5000)) <= 800]
    print(f"clinics within 800 m of the centre: {within}\n")

    area = 10000 * 10000
    pts_random = [p for p, _ in facilities]
    pts_clustered = [(rng.gauss(cx, 300), rng.gauss(cy, 300)) for cx, cy in
                     ((2000, 2000), (7000, 3000), (5000, 8000)) for _ in range(100)]
    pts_regular = [(x * 577 + 288, y * 577 + 288) for x in range(17) for y in range(17)]
    for name, pts in (("random", pts_random), ("clustered", pts_clustered), ("regular grid", pts_regular)):
        print(f"Clark-Evans R for {name:12}: {clark_evans(pts, area):.2f}  "
              "(R<1 clustered, R~1 random, R>1 dispersed)")
