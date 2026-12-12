# Course: CSC328 Simulation and Modeling
# Unit 5: Random Variate Generation - discrete distributions
# Inverse transform with a cumulative table (empirical demand), Bernoulli,
# binomial (sum of Bernoullis), geometric (closed form) and Poisson
# (Banks' acceptance-rejection: multiply R's until the product < e^-alpha).
# Run: python3 sim_discrete_random_variates.py

import random
from collections import Counter
from math import ceil, exp, log


def table_lookup(r, values, cumulative):
    """Return the first value whose cumulative probability is >= r."""
    for v, c in zip(values, cumulative):
        if r <= c:
            return v
    return values[-1]


def bernoulli(rng, p):
    return 1 if rng.random() <= p else 0


def binomial(rng, n, p):
    return sum(bernoulli(rng, p) for _ in range(n))


def geometric(rng, p):
    """Number of trials until the first success: X = ceil(ln(1-R) / ln(1-p))."""
    return max(1, ceil(log(1 - rng.random()) / log(1 - p)))


def poisson(rng, alpha):
    """Banks: N = n when R1*R2*...*R(n+1) < e^-alpha <= R1*...*Rn."""
    n, product, limit = 0, rng.random(), exp(-alpha)
    while product >= limit:
        n += 1
        product *= rng.random()
    return n


def show(name, xs, theory_mean):
    c = Counter(xs)
    mean = sum(xs) / len(xs)
    print(f"{name}: sample mean {mean:.3f} (theory {theory_mean:.3f})")
    for v in sorted(c)[:10]:
        print(f"   {v:3}: {c[v] / len(xs):.3f} {'#' * (c[v] * 120 // len(xs))}")


def main():
    rng = random.Random(4)
    n = 10000

    demand, prob = [0, 1, 2, 3], [0.1, 0.5, 0.3, 0.1]
    cum = [sum(prob[:i + 1]) for i in range(len(prob))]
    print("Empirical demand table: values", demand, "cumulative", [round(c, 2) for c in cum])
    for r in (0.07, 0.45, 0.61, 0.95):
        print(f"   R = {r:.2f} -> demand {table_lookup(r, demand, cum)}")
    print()
    show("Empirical demand", [table_lookup(rng.random(), demand, cum) for _ in range(n)],
         sum(d * p for d, p in zip(demand, prob)))
    show("Bernoulli(p=0.3)", [bernoulli(rng, 0.3) for _ in range(n)], 0.3)
    show("Binomial(n=10, p=0.3)", [binomial(rng, 10, 0.3) for _ in range(n)], 3.0)
    show("Geometric(p=0.25)", [geometric(rng, 0.25) for _ in range(n)], 4.0)

    print("Poisson(alpha=0.2), step by step:")
    for _ in range(3):
        n_, product = 0, rng.random()
        steps = [f"{product:.4f}"]
        while product >= exp(-0.2):
            n_ += 1
            product *= rng.random()
            steps.append(f"{product:.4f}")
        print(f"   products {' -> '.join(steps)} (e^-0.2 = {exp(-0.2):.4f}) -> N = {n_}")
    show("Poisson(alpha=3)", [poisson(rng, 3) for _ in range(n)], 3.0)


if __name__ == "__main__":
    main()
