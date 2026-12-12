# Course: CSC410 Data Warehousing and Data Mining
# Unit 6: Bayesian classification with Laplace smoothing
# Naive Bayes on the buys_computer data: P(C) and P(x_k | C) from counts;
# classifies X = (youth, medium, student, fair) as in the textbook and
# shows how the Laplacian correction avoids zero probabilities. Numeric
# attributes would use a Gaussian density (shown for an age value).
# Run: python3 dm_naive_bayes_laplace.py

import math
from collections import Counter

ATTRS = ["age", "income", "student", "credit_rating"]
DATA = [
    ("youth", "high", "no", "fair", "no"), ("youth", "high", "no", "excellent", "no"),
    ("middle_aged", "high", "no", "fair", "yes"), ("senior", "medium", "no", "fair", "yes"),
    ("senior", "low", "yes", "fair", "yes"), ("senior", "low", "yes", "excellent", "no"),
    ("middle_aged", "low", "yes", "excellent", "yes"), ("youth", "medium", "no", "fair", "no"),
    ("youth", "low", "yes", "fair", "yes"), ("senior", "medium", "yes", "fair", "yes"),
    ("youth", "medium", "yes", "excellent", "yes"), ("middle_aged", "medium", "no", "excellent", "yes"),
    ("middle_aged", "high", "yes", "fair", "yes"), ("senior", "medium", "no", "excellent", "no"),
]


def p_cond(a, v, c, rows, laplace):
    in_c = [r for r in rows if r[-1] == c]
    k = len({r[a] for r in DATA})                      # number of values of attribute a
    num = sum(r[a] == v for r in in_c) + (1 if laplace else 0)
    return num / (len(in_c) + (k if laplace else 0))


def classify(x, rows, laplace=False, verbose=True):
    classes = Counter(r[-1] for r in rows)
    post = {}
    for c, n in classes.items():
        p = n / len(rows)
        terms = [p_cond(a, v, c, rows, laplace) for a, v in enumerate(x)]
        post[c] = p * math.prod(terms)
        if verbose:
            print(f"   P({c}) = {p:.3f}; " + " ".join(f"P({ATTRS[a]}={v}|{c})={t:.3f}"
                                                       for (a, v), t in zip(enumerate(x), terms)))
            print(f"   P(X|{c})P({c}) = {post[c]:.4f}")
    return max(post, key=post.get), post


if __name__ == "__main__":
    x = ("youth", "medium", "yes", "fair")
    print("X =", dict(zip(ATTRS, x)))
    label, _ = classify(x, DATA)
    print(f"Prediction: buys_computer = {label}\n")
    # Remove all 'middle_aged & no' (none exist) -> P(age=middle_aged | no) = 0
    x2 = ("middle_aged", "low", "no", "excellent")
    print("X2 =", dict(zip(ATTRS, x2)), "without smoothing:")
    label, post = classify(x2, DATA)
    print(f"   -> {label}; P(X2|no) is 0 because no 'no' tuple is middle_aged")
    print("With Laplace (add-one) smoothing:")
    label, post = classify(x2, DATA, laplace=True)
    print(f"   -> {label}; no probability is zero any more")
    mu, sd, age = 38.0, 12.0, 30
    g = math.exp(-(age - mu) ** 2 / (2 * sd * sd)) / (math.sqrt(2 * math.pi) * sd)
    print(f"\nContinuous attribute: P(age={age} | yes) with N(mu={mu}, sigma={sd}) = {g:.4f}")
