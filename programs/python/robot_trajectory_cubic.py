# Course: CSC382 Automation and Robotics
# Unit 4: Path planning - Joint-space trajectory with cubic polynomials
# q(t) = a0 + a1 t + a2 t^2 + a3 t^3 moves a joint from q0 to qf in time T
# with zero start and end velocity; also a quintic for zero acceleration.
# Prints position, velocity and acceleration tables.
# Run: python3 robot_trajectory_cubic.py


def cubic(q0, qf, T, v0=0.0, vf=0.0):
    a0, a1 = q0, v0
    a2 = (3 * (qf - q0) - (2 * v0 + vf) * T) / T ** 2
    a3 = (-2 * (qf - q0) + (v0 + vf) * T) / T ** 3
    return [a0, a1, a2, a3]


def quintic(q0, qf, T):
    d = qf - q0
    return [q0, 0, 0, 10 * d / T ** 3, -15 * d / T ** 4, 6 * d / T ** 5]


def evaluate(c, t):
    pos = sum(ci * t ** i for i, ci in enumerate(c))
    vel = sum(i * ci * t ** (i - 1) for i, ci in enumerate(c) if i >= 1)
    acc = sum(i * (i - 1) * ci * t ** (i - 2) for i, ci in enumerate(c) if i >= 2)
    return pos, vel, acc


def table(name, c, T, steps=8):
    print(name, " coefficients:", [round(x, 4) for x in c])
    print(f"   {'t':>5} {'q (deg)':>9} {'qdot':>9} {'qddot':>9}")
    for k in range(steps + 1):
        t = T * k / steps
        p, v, a = evaluate(c, t)
        print(f"   {t:5.2f} {p:9.3f} {v:9.3f} {a:9.3f}")


if __name__ == "__main__":
    q0, qf, T = 15.0, 75.0, 3.0
    print(f"Move joint from {q0} to {qf} deg in {T} s\n")
    table("Cubic", cubic(q0, qf, T), T)
    print("   (acceleration jumps at t=0 and t=T: jerky start/stop)\n")
    table("Quintic", quintic(q0, qf, T), T)
    print("   (acceleration is also zero at both ends: smoother)\n")
    # Via point: two cubic segments, continuous velocity at the via point.
    via, t1, t2 = 60.0, 1.5, 1.5
    vvia = ((via - q0) / t1 + (qf - via) / t2) / 2   # heuristic via velocity
    seg1, seg2 = cubic(q0, via, t1, 0, vvia), cubic(via, qf, t2, vvia, 0)
    print(f"Via point {via} deg at t={t1}s with velocity {vvia:.2f} deg/s:")
    for name, c, tt in (("segment 1", seg1, t1), ("segment 2", seg2, t2)):
        p0, v0, _ = evaluate(c, 0)
        p1, v1, _ = evaluate(c, tt)
        print(f"   {name}: start q={p0:.2f} v={v0:.2f}, end q={p1:.2f} v={v1:.2f}")
