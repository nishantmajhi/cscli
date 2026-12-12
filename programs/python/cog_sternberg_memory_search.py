# Course: CSC385 Cognitive Science
# Unit 2/3: Information-processing models in psychology - Sternberg's
# short-term memory scanning task. Simulates participants under serial
# exhaustive, serial self-terminating and parallel search models, fits
# RT = a + b * set size by least squares for "yes" and "no" probes, and
# shows which model gives Sternberg's parallel lines (~38 ms per item).
# Run: python3 cog_sternberg_memory_search.py

import random

BASE, COMPARE, NOISE = 400.0, 38.0, 40.0      # ms


def rt(model, set_size, present, rng):
    if model == "serial exhaustive":
        n = set_size                                         # always scan every item
    elif model == "serial self-terminating":
        n = rng.randint(1, set_size) if present else set_size
    else:                                                    # parallel, unlimited capacity
        n = 1
    return BASE + COMPARE * n + rng.gauss(0, NOISE)


def fit(xs, ys):
    n = len(xs)
    mx, my = sum(xs) / n, sum(ys) / n
    b = sum((x - mx) * (y - my) for x, y in zip(xs, ys)) / sum((x - mx) ** 2 for x in xs)
    return my - b * mx, b


if __name__ == "__main__":
    rng = random.Random(42)
    sizes = [1, 2, 3, 4, 5, 6]
    for model in ("serial exhaustive", "serial self-terminating", "parallel"):
        print(f"{model} search:")
        print("  set size:  " + " ".join(f"{s:6d}" for s in sizes))
        fits = {}
        for present in (True, False):
            means = []
            for s in sizes:
                trials = [rt(model, s, present, rng) for _ in range(400)]
                means.append(sum(trials) / len(trials))
            a, b = fit(sizes, means)
            fits[present] = b
            label = "yes probes" if present else "no probes "
            print(f"  {label} " + " ".join(f"{m:6.0f}" for m in means)
                  + f"   RT = {a:.0f} + {b:.1f} * size")
        ratio = f"{fits[False] / fits[True]:.2f}" if fits[True] > 5 else "undefined (flat lines)"
        print(f"  slope ratio no/yes = {ratio}\n")
    print("Sternberg (1966) found equal slopes (~38 ms/item) for yes and no probes:")
    print("the serial exhaustive model; self-terminating predicts a 2:1 slope ratio.")
