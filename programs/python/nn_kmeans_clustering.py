# Course: CSC383 Neural Networks
# Unit 6: K-Means Clustering (unsupervised learning, used to place RBF centres)
# Lloyd's algorithm: assign each point to the nearest centre, move each
# centre to the mean of its points, repeat until nothing changes. Prints
# the cost J = sum of squared distances per iteration and an ASCII plot.
# Run: python3 nn_kmeans_clustering.py

import random


def dist2(a, b):
    return (a[0] - b[0]) ** 2 + (a[1] - b[1]) ** 2


def kmeans(points, k, rng, max_iter=50):
    centres = rng.sample(points, k)                  # initialise with k data points
    for it in range(1, max_iter + 1):
        clusters = [[] for _ in range(k)]
        for p in points:
            clusters[min(range(k), key=lambda j: dist2(p, centres[j]))].append(p)
        new = [(sum(p[0] for p in c) / len(c), sum(p[1] for p in c) / len(c)) if c else centres[j]
               for j, c in enumerate(clusters)]
        cost = sum(dist2(p, new[j]) for j, c in enumerate(clusters) for p in c)
        print(f"   iteration {it}: J = {cost:8.2f}  centres = "
              + ", ".join(f"({x:5.2f},{y:5.2f})" for x, y in new))
        if new == centres:
            break
        centres = new
    return centres, clusters


def plot(clusters, centres, cols=50, rows=20):
    grid = [[" "] * cols for _ in range(rows)]
    for j, c in enumerate(clusters):
        for x, y in c:
            grid[rows - 1 - int(y / 10 * (rows - 1))][int(x / 10 * (cols - 1))] = "abc"[j]
    for x, y in centres:
        grid[rows - 1 - int(y / 10 * (rows - 1))][int(x / 10 * (cols - 1))] = "#"
    for row in grid:
        print("   |" + "".join(row))


def main():
    rng = random.Random(8)
    true_centres = [(2.5, 7.5), (7.5, 7.0), (5.0, 2.5)]
    points = [(min(9.9, max(0.0, rng.gauss(cx, 0.9))), min(9.9, max(0.0, rng.gauss(cy, 0.9))))
              for cx, cy in true_centres for _ in range(40)]
    print("k-means with k = 3 on 120 points from three Gaussian blobs")
    centres, clusters = kmeans(points, 3, rng)
    print("   true centres:", true_centres)
    plot(clusters, centres)
    print("   (a, b, c = cluster membership, # = final centre)")

    print("\nChoosing k: final cost J for k = 1..6 (look for the 'elbow')")
    for k in range(1, 7):
        r = random.Random(1)
        cs = r.sample(points, k)
        for _ in range(30):
            groups = [[] for _ in range(k)]
            for p in points:
                groups[min(range(k), key=lambda j: dist2(p, cs[j]))].append(p)
            cs = [(sum(p[0] for p in g) / len(g), sum(p[1] for p in g) / len(g)) if g else cs[j]
                  for j, g in enumerate(groups)]
        j_cost = sum(min(dist2(p, c) for c in cs) for p in points)
        print(f"   k = {k}: J = {j_cost:7.1f} {'#' * int(j_cost / 40)}")


if __name__ == "__main__":
    main()
