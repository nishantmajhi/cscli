# Course: CSC383 Neural Networks
# Unit 4: LMS filtering structure, Wiener filter, learning-rate annealing
# One-step linear prediction of an AR(2) signal x(n) = 1.2x(n-1) - 0.6x(n-2) + v(n)
# with a 2-tap adaptive filter. Compares: the Wiener solution w = R^-1 p
# from the autocorrelation, LMS with a constant step and LMS with a
# search-then-converge annealing schedule eta(n) = eta0 / (1 + n/tau).
# Run: python3 nn_lms_linear_prediction.py

import random

A1, A2 = 1.2, -0.6


def ar2_signal(n, rng):
    x = [0.0, 0.0]
    for _ in range(n):
        x.append(A1 * x[-1] + A2 * x[-2] + rng.gauss(0, 0.5))
    return x[2:]


def wiener(x):
    """Solve R w = p with R the 2x2 autocorrelation matrix of the inputs."""
    n = len(x)
    r = [sum(x[i] * x[i - k] for i in range(k, n)) / n for k in range(3)]
    det = r[0] * r[0] - r[1] * r[1]
    w1 = (r[0] * r[1] - r[1] * r[2]) / det        # [r0 r1; r1 r0] [w1 w2]' = [r1 r2]'
    w2 = (r[0] * r[2] - r[1] * r[1]) / det
    return [w1, w2], r


def lms(x, eta_fn):
    w, trace, sq = [0.0, 0.0], [], 0.0
    for n in range(2, len(x)):
        u = (x[n - 1], x[n - 2])                  # tapped-delay-line input
        y = w[0] * u[0] + w[1] * u[1]             # prediction of x(n)
        e = x[n] - y
        eta = eta_fn(n)
        w = [w[0] + eta * e * u[0], w[1] + eta * e * u[1]]
        sq += e * e
        if n % 1000 == 0:
            trace.append((n, w[:], sq / 1000))
            sq = 0.0
    return w, trace


def main():
    rng = random.Random(2)
    x = ar2_signal(10000, rng)
    wo, r = wiener(x)
    print(f"Signal: x(n) = {A1} x(n-1) {A2:+} x(n-2) + white noise (variance 0.25)")
    print(f"Autocorrelation r(0..2) = {r[0]:.3f}, {r[1]:.3f}, {r[2]:.3f}")
    print(f"Wiener filter w_o = R^-1 p = ({wo[0]:.4f}, {wo[1]:.4f})  (true {A1}, {A2})\n")

    constant = lambda n: 0.01
    annealed = lambda n: 0.05 / (1 + n / 200)
    w1, t1 = lms(x, constant)
    w2, t2 = lms(x, annealed)
    dist = lambda w: ((w[0] - wo[0]) ** 2 + (w[1] - wo[1]) ** 2) ** 0.5
    print(f"{'n':>6} | {'LMS eta = 0.01':^35} | {'annealed 0.05/(1+n/200)':^35}")
    for (n, a, m1), (_, b, m2) in zip(t1, t2):
        print(f"{n:6} | w=({a[0]:+.3f},{a[1]:+.3f}) |w-wo|={dist(a):.3f} MSE {m1:.3f} | "
              f"w=({b[0]:+.3f},{b[1]:+.3f}) |w-wo|={dist(b):.3f} MSE {m2:.3f}")
    print("\nMinimum MSE is the noise variance 0.25. Constant-step LMS keeps")
    print("jittering around w_o (misadjustment); annealing lets it settle.")

    print("\nPredictions with the final LMS weights (last 6 samples):")
    for n in range(len(x) - 6, len(x)):
        pred = w2[0] * x[n - 1] + w2[1] * x[n - 2]
        print(f"   x({n}) = {x[n]:+.3f}   predicted {pred:+.3f}")


if __name__ == "__main__":
    main()
