# Course: CSC383 Neural Networks
# Unit 8: Learning algorithms for recurrent networks - back-propagation
# through time (BPTT) and vanishing gradients. A tanh RNN
# h(t) = tanh(Wx x(t) + Wh h(t-1) + b), y(t) = V h(t) + c is unfolded over
# the sequence and trained to output the input from 2 steps earlier
# (a memory task). Then measures how |dE/dh(t-k)| shrinks with k.
# Run: python3 nn_rnn_backprop_through_time.py

import random
from math import sqrt, tanh

H = 6          # hidden units
DELAY = 2


def init(rng, scale=0.5):
    return {
        "wx": [rng.uniform(-0.5, 0.5) for _ in range(H)],
        "wh": [[rng.uniform(-scale, scale) for _ in range(H)] for _ in range(H)],
        "b": [0.0] * H,
        "v": [rng.uniform(-0.5, 0.5) for _ in range(H)],
        "c": 0.0,
    }


def forward(p, xs):
    hs, ys, h = [[0.0] * H], [], [0.0] * H
    for x in xs:
        h = [tanh(p["wx"][i] * x + sum(p["wh"][i][j] * h[j] for j in range(H)) + p["b"][i])
             for i in range(H)]
        hs.append(h)
        ys.append(sum(v * hi for v, hi in zip(p["v"], h)) + p["c"])
    return hs, ys


def bptt(p, xs, ds):
    """Returns gradients of E = 1/2 sum (y - d)^2 and the |dE/dh(t)| norms."""
    hs, ys = forward(p, xs)
    g = {"wx": [0.0] * H, "wh": [[0.0] * H for _ in range(H)], "b": [0.0] * H,
         "v": [0.0] * H, "c": 0.0}
    dh_next = [0.0] * H                       # gradient flowing back from step t+1
    norms = []
    for t in range(len(xs) - 1, -1, -1):
        e = ys[t] - ds[t]
        g["c"] += e
        h, h_prev = hs[t + 1], hs[t]
        g["v"] = [gv + e * hi for gv, hi in zip(g["v"], h)]
        dh = [e * p["v"][i] + dh_next[i] for i in range(H)]
        norms.append(sqrt(sum(x * x for x in dh)))
        da = [dh[i] * (1 - h[i] ** 2) for i in range(H)]     # through tanh
        for i in range(H):
            g["wx"][i] += da[i] * xs[t]
            g["b"][i] += da[i]
            for j in range(H):
                g["wh"][i][j] += da[i] * h_prev[j]
        dh_next = [sum(da[i] * p["wh"][i][j] for i in range(H)) for j in range(H)]
    return g, sum((y - d) ** 2 for y, d in zip(ys, ds)) / 2, norms[::-1]


def update(p, g, eta):
    clip = 5.0                                 # gradient clipping against explosions
    for key in ("wx", "b", "v"):
        p[key] = [w - eta * max(-clip, min(clip, d)) for w, d in zip(p[key], g[key])]
    p["wh"] = [[w - eta * max(-clip, min(clip, d)) for w, d in zip(rw, rg)]
               for rw, rg in zip(p["wh"], g["wh"])]
    p["c"] -= eta * g["c"]


def sample(rng, n=12):
    xs = [rng.uniform(-1, 1) for _ in range(n)]
    ds = [0.0] * DELAY + xs[:-DELAY]          # target: the input DELAY steps ago
    return xs, ds


def main():
    rng = random.Random(0)
    p = init(rng)
    print(f"Task: y(t) = x(t-{DELAY}); {H} hidden tanh units; BPTT over 12-step sequences")
    for it in range(1, 3001):
        xs, ds = sample(rng)
        g, loss, _ = bptt(p, xs, ds)
        update(p, g, 0.05)
        if it in (1, 100, 500, 1000, 2000, 3000):
            test_loss = sum(bptt(p, *sample(random.Random(k)))[1] for k in range(20)) / 20
            print(f"   iteration {it:4}: test error per sequence {test_loss:.4f}")

    xs, ds = sample(random.Random(123), 8)
    _, ys = forward(p, xs)
    print("\n   t   x(t)   target  output")
    for t, (x, d, y) in enumerate(zip(xs, ds, ys)):
        print(f"   {t}  {x:+.2f}   {d:+.2f}   {y:+.2f}")

    print("\nVanishing gradients: error injected only at the last step of a")
    print("30-step sequence; |dE/dh(t)| as it flows back in time:")
    for scale in (0.3, 1.0, 2.0):
        q = init(random.Random(5), scale)
        r6 = random.Random(6)
        xs = [r6.uniform(-1, 1) for _ in range(30)]
        hs, ys = forward(q, xs)
        ds = ys[:-1] + [ys[-1] - 1.0]          # error of 1 at the final step only
        _, _, norms = bptt(q, xs, ds)
        print(f"   recurrent weights in +-{scale}: " +
              " ".join(f"{norms[t]:.1e}" for t in (29, 25, 20, 15, 10, 5, 0)) +
              "  (k = 0, 4, 9, 14, 19, 24, 29 steps back)")
    print("Small recurrent weights shrink the gradient geometrically, so the")
    print("network cannot learn long-range dependencies; larger weights keep it alive")
    print("longer but risk exploding gradients (hence the clipping in update()).")


if __name__ == "__main__":
    main()
