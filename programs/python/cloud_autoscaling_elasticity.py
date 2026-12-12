# Course: CSC481 Introduction to Cloud Computing
# Unit 1/2: Characteristics of cloud computing - elasticity and auto-scaling
# Drives a web tier with a daily load curve plus a flash crowd and compares
# fixed provisioning (peak and average) with a threshold-based auto-scaler
# (scale out above 70% CPU, in below 30%, with boot delay and cool-down),
# reporting cost in instance-hours and minutes of SLA violation.
# Run: python3 cloud_autoscaling_elasticity.py

import math

CAP = 100              # requests/s one instance can serve at 100% CPU
BOOT, COOLDOWN = 3, 5  # minutes


def load(minute):
    """Requests/s: daily sine pattern + flash crowd at 14:00-14:40."""
    hour = minute / 60
    base = 450 + 350 * math.sin(2 * math.pi * (hour - 9) / 24)
    if 14 * 60 <= minute < 14 * 60 + 40:
        base += 600
    return max(50.0, base)


def fixed(n):
    viol = sum(1 for m in range(1440) if load(m) > n * CAP)
    return n * 24, viol


def autoscale(lo=0.3, hi=0.7, min_n=2, max_n=20):
    running, booting, last_change = 2, [], -COOLDOWN
    hours = viol = 0.0
    trace = []
    for m in range(1440):
        running += sum(1 for b in booting if b == m)        # instances finishing boot
        booting = [b for b in booting if b > m]
        util = load(m) / (running * CAP)
        if util > 1:
            viol += 1
        if m - last_change >= COOLDOWN:
            if util > hi and running + len(booting) < max_n:
                need = math.ceil(load(m) / (CAP * hi)) - running - len(booting)
                booting += [m + BOOT] * max(1, need)
                last_change = m
            elif util < lo and running > min_n:
                running -= 1
                last_change = m
        hours += (running + len(booting)) / 60                # billed while booting too
        if m % 120 == 0 or 838 <= m <= 850 and m % 3 == 0:
            trace.append((m, load(m), running, util))
    return hours, viol, trace


if __name__ == "__main__":
    peak = max(load(m) for m in range(1440))
    avg = sum(load(m) for m in range(1440)) / 1440
    print(f"load: average {avg:.0f} req/s, peak {peak:.0f} req/s, capacity {CAP} req/s per instance\n")
    print(f"{'strategy':28} {'instance-hours':>14} {'SLA violation min':>18}")
    for name, n in (("fixed for peak", math.ceil(peak / CAP)), ("fixed for average", math.ceil(avg / CAP))):
        h, v = fixed(n)
        print(f"{name + f' ({n} VMs)':28} {h:14.1f} {v:18d}")
    h, v, trace = autoscale()
    print(f"{'auto-scaling 30%-70%':28} {h:14.1f} {v:18.0f}")
    print("\nauto-scaler trace:")
    for m, l, n, u in trace:
        print(f"  {m // 60:02d}:{m % 60:02d} load {l:6.0f} req/s  instances {n:2d}  util {u:5.0%}")
