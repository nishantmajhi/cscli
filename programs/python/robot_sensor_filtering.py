# Course: CSC382 Automation and Robotics
# Unit 2: Sensors - Filtering noisy sensor readings
# A simulated distance sensor (true value + Gaussian noise + occasional
# spikes) is smoothed by a moving average, an exponential (low-pass)
# filter and a median filter; compares their errors.
# Run: python3 robot_sensor_filtering.py

import random
from collections import deque
from statistics import median


def moving_average(data, n):
    win, out = deque(maxlen=n), []
    for x in data:
        win.append(x)
        out.append(sum(win) / len(win))
    return out


def exponential(data, alpha):
    out, y = [], data[0]
    for x in data:
        y = alpha * x + (1 - alpha) * y
        out.append(y)
    return out


def median_filter(data, n):
    win, out = deque(maxlen=n), []
    for x in data:
        win.append(x)
        out.append(median(win))
    return out


def rmse(est, truth):
    return (sum((e - t) ** 2 for e, t in zip(est, truth)) / len(truth)) ** 0.5


if __name__ == "__main__":
    rng = random.Random(42)
    truth = [100 + (20 if k >= 25 else 0) for k in range(50)]   # step at k=25
    raw = []
    for t in truth:
        r = t + rng.gauss(0, 3)
        if rng.random() < 0.08:
            r += rng.choice([-40, 40])                           # spike
        raw.append(r)
    ma, ex, md = moving_average(raw, 5), exponential(raw, 0.3), median_filter(raw, 5)
    print(f"{'k':>3} {'true':>6} {'raw':>7} {'MA5':>7} {'EMA.3':>7} {'MED5':>7}")
    for k in range(0, 50, 2):
        print(f"{k:3} {truth[k]:6} {raw[k]:7.1f} {ma[k]:7.1f} {ex[k]:7.1f} {md[k]:7.1f}")
    print("\nRMS error vs true value:")
    for name, est in (("raw", raw), ("moving average", ma),
                      ("exponential", ex), ("median", md)):
        print(f"   {name:15} {rmse(est, truth):6.2f}")
    print("Median rejects spikes; averaging filters lag behind the step.")
