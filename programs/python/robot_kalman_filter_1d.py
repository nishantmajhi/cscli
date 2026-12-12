# Course: CSC382 Automation and Robotics
# Unit 2: Sensors / position sensing - One-dimensional Kalman filter
# A robot moves along a rail at a commanded speed (prediction, with process
# noise Q) and measures its position with a noisy range sensor (update,
# measurement noise R). The filter blends both by the Kalman gain.
# Run: python3 robot_kalman_filter_1d.py

import random

DT, SPEED = 0.5, 1.0      # time step (s), commanded speed (m/s)
Q, R = 0.02, 1.0          # process and measurement noise variances


def kalman(measurements, x0=0.0, p0=10.0):
    x, p, out = x0, p0, []
    for z in measurements:
        # predict: x = x + v dt, uncertainty grows
        x, p = x + SPEED * DT, p + Q
        # update: blend prediction and measurement
        k = p / (p + R)
        x, p = x + k * (z - x), (1 - k) * p
        out.append((x, p, k))
    return out


if __name__ == "__main__":
    rng = random.Random(1)
    true, pos = [], 0.0
    for _ in range(20):
        pos += SPEED * DT + rng.gauss(0, Q ** 0.5)
        true.append(pos)
    meas = [t + rng.gauss(0, R ** 0.5) for t in true]
    est = kalman(meas)
    print(f"{'k':>3} {'true':>7} {'measured':>9} {'estimate':>9} {'variance':>9} {'gain':>6}")
    for k, (t, z, (x, p, g)) in enumerate(zip(true, meas, est)):
        print(f"{k:3} {t:7.3f} {z:9.3f} {x:9.3f} {p:9.4f} {g:6.3f}")
    em = sum((z - t) ** 2 for z, t in zip(meas, true)) / len(true)
    ek = sum((e[0] - t) ** 2 for e, t in zip(est, true)) / len(true)
    print(f"\nMean squared error: measurements {em:.3f}, Kalman {ek:.3f}")
