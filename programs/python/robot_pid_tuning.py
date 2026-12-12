# Course: CSC382 Automation and Robotics
# Unit 5: Process control tuning - Ziegler-Nichols ultimate gain method
# Raises Kp on a third-order process until it oscillates steadily (ultimate
# gain Ku, period Pu), then applies the Ziegler-Nichols table for P, PI and
# PID and compares the closed-loop responses (integral of absolute error).
# Run: python3 robot_pid_tuning.py

DT = 0.01


def plant_step(state, u):
    """Three first-order lags in series, each time constant 1 s."""
    x1, x2, x3 = state
    x1 += DT * (u - x1)
    x2 += DT * (x1 - x2)
    x3 += DT * (x2 - x3)
    return (x1, x2, x3)


def run(kp, ki=0.0, kd=0.0, t_end=40.0):
    s, integ, prev, ys = (0, 0, 0), 0.0, 1.0, []
    for _ in range(int(t_end / DT)):
        e = 1.0 - s[2]
        integ += e * DT
        u = kp * e + ki * integ + kd * (e - prev) / DT
        prev = e
        s = plant_step(s, u)
        ys.append(s[2])
    return ys


def sustained(kp):
    """True if the loop with gain kp oscillates without decaying."""
    ys = run(kp, t_end=120)
    n = len(ys) // 4
    amp = lambda seg: max(seg) - min(seg)
    a3, a4 = amp(ys[2 * n:3 * n]), amp(ys[3 * n:])
    return a3 > 1e-9 and a4 >= a3 * 0.999


def period(ys):
    """Average time between upward crossings of the mean in the last half."""
    half = ys[len(ys) // 2:]
    m = sum(half) / len(half)
    ups = [i for i in range(1, len(half)) if half[i - 1] < m <= half[i]]
    return (ups[-1] - ups[0]) / (len(ups) - 1) * DT


if __name__ == "__main__":
    lo, hi = 1.0, 20.0                  # bisection for the ultimate gain
    while hi - lo > 0.01:
        mid = (lo + hi) / 2
        if sustained(mid):
            hi = mid
        else:
            lo = mid
    ku = hi
    pu = period(run(ku, t_end=120))
    print(f"Ultimate gain Ku = {ku:.2f}, period Pu = {pu:.2f} s"
          f" (continuous-time theory for 1/(s+1)^3: Ku = 8, Pu = {2*3.14159265/3**0.5:.2f} s)")
    table = {"P": (0.5 * ku, None, None),
             "PI": (0.45 * ku, pu / 1.2, None),
             "PID": (0.6 * ku, pu / 2, pu / 8)}
    print(f"\n{'type':5}{'Kp':>8}{'Ti':>8}{'Td':>8}{'IAE':>9}{'overshoot':>11}")
    for name, (p, ti, td) in table.items():
        ki = p / ti if ti else 0.0
        kd = p * td if td else 0.0
        ys = run(p, ki, kd)
        iae = sum(abs(1 - y) for y in ys) * DT
        print(f"{name:5}{p:8.3f}{(ti or 0):8.3f}{(td or 0):8.3f}{iae:9.3f}"
              f"{(max(ys) - 1) * 100:10.1f}%")
