# Course: CSC382 Automation and Robotics
# Unit 4: Path planning - Linear segment with parabolic blends (trapezoidal)
# Accelerate at a constant rate, cruise at constant velocity, decelerate:
# the trapezoidal velocity profile used by most industrial controllers.
# Also plans a straight-line Cartesian path for a 2-link arm via IK.
# Run: python3 robot_trajectory_lspb.py

import math


def lspb(q0, qf, T, V):
    """Return function t -> (q, qdot, qddot); V = cruise speed."""
    d = qf - q0
    if not (abs(d) / T < abs(V) <= 2 * abs(d) / T):
        raise ValueError("V must satisfy |d|/T < V <= 2|d|/T")
    V = math.copysign(V, d)
    tb = (q0 - qf + V * T) / V         # blend time
    a = V / tb

    def f(t):
        if t <= tb:
            return q0 + a * t * t / 2, a * t, a
        if t <= T - tb:
            return (qf + q0 - V * T) / 2 + V * t, V, 0.0
        s = T - t
        return qf - a * s * s / 2, a * s, -a
    return f, tb


def ik(x, y, L1=1.0, L2=0.7):
    c2 = (x * x + y * y - L1 * L1 - L2 * L2) / (2 * L1 * L2)
    t2 = math.acos(max(-1, min(1, c2)))
    t1 = math.atan2(y, x) - math.atan2(L2 * math.sin(t2), L1 + L2 * math.cos(t2))
    return math.degrees(t1), math.degrees(t2)


if __name__ == "__main__":
    f, tb = lspb(0.0, 90.0, 4.0, 30.0)
    print(f"LSPB: 0 -> 90 deg in 4 s, cruise 30 deg/s, blend time {tb:.2f} s")
    print(f"   {'t':>4} {'q':>8} {'qdot':>7} {'qddot':>7}  velocity bar")
    for k in range(17):
        t = k * 0.25
        q, v, a = f(t)
        print(f"   {t:4.2f} {q:8.3f} {v:7.2f} {a:7.2f}  " + "*" * int(v))
    print("\nStraight-line Cartesian move (1.2, 0.2) -> (0.4, 1.0), 5 points:")
    for k in range(5):
        s = k / 4
        x, y = 1.2 + s * (0.4 - 1.2), 0.2 + s * (1.0 - 0.2)
        t1, t2 = ik(x, y)
        print(f"   s={s:4.2f} tool ({x:.2f}, {y:.2f}) -> theta1 {t1:7.2f}, theta2 {t2:7.2f}")
