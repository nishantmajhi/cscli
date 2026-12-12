# Course: CSC410 Data Warehousing and Data Mining
# Unit 7: Partitioning methods - k-medoids (PAM)
# Representative objects (medoids) instead of means: BUILD picks initial
# medoids greedily, SWAP tries every (medoid, non-medoid) exchange and
# keeps those that lower the total Manhattan distance. An outlier pulls a
# k-means centre but not a medoid.
# Run: python3 dm_kmedoids_pam.py

POINTS = [(2, 6), (3, 4), (3, 8), (4, 7), (6, 2), (6, 4), (7, 3), (7, 4), (8, 5), (7, 6), (14, 4)]
K = 2


def dist(a, b):
    return abs(a[0] - b[0]) + abs(a[1] - b[1])


def cost(medoids):
    return sum(min(dist(p, POINTS[m]) for m in medoids) for p in POINTS)


def build():
    medoids = []
    for _ in range(K):
        best = min((i for i in range(len(POINTS)) if i not in medoids),
                   key=lambda i: cost(medoids + [i]))
        medoids.append(best)
    return medoids


def swap(medoids):
    improved = True
    while improved:
        improved = False
        for mi in range(K):
            for o in range(len(POINTS)):
                if o in medoids:
                    continue
                trial = medoids[:mi] + [o] + medoids[mi + 1:]
                if cost(trial) < cost(medoids):
                    print(f"   swap {POINTS[medoids[mi]]} -> {POINTS[o]}: cost {cost(medoids)} -> {cost(trial)}")
                    medoids, improved = trial, True
    return medoids


if __name__ == "__main__":
    m = build()
    print("BUILD medoids:", [POINTS[i] for i in m], "cost", cost(m))
    print("SWAP phase:")
    m = swap(m)
    print("Final medoids:", [POINTS[i] for i in m], "total cost", cost(m))
    for j, mi in enumerate(m):
        members = [p for p in POINTS if min(m, key=lambda x: dist(p, POINTS[x])) == mi]
        mean = tuple(round(sum(v) / len(members), 2) for v in zip(*members))
        print(f"   cluster {j}: medoid {POINTS[mi]}, mean would be {mean}, members {members}")
    print("The outlier (14, 4) pulls the mean of its cluster; a medoid stays a real, central object.")
