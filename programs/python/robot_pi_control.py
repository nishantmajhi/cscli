# Course: CSC382 Automation and Robotics
# Unit 5: Process control - Proportional plus integral (PI) control
# Same first-order tank process as the P-control demo; the integral term
# accumulates error and removes the steady-state offset. Includes
# anti-windup (stop integrating when the valve saturates).
# Run: python3 robot_pi_control.py

SET, DT, TAU = 2.0, 0.1, 5.0


def simulate(kp, ki, anti_windup=True, t_end=60.0, umax=1.5):
    level, integ, t, log = 0.0, 0.0, 0.0, []
    while t < t_end + 1e-9:
        e = SET - level
        u_raw = kp * e + ki * integ
        u = max(0.0, min(umax, u_raw))
        if not anti_windup or u == u_raw:
            integ += e * DT
        level += DT * (u - level / SET) / TAU * SET
        log.append((t, level, u))
        t += DT
    return log


if __name__ == "__main__":
    for name, kp, ki in (("P only", 2.0, 0.0), ("PI", 2.0, 0.5)):
        log = simulate(kp, ki)
        print(f"{name:7} Kp={kp} Ki={ki}: final level {log[-1][1]:.4f},"
              f" offset {SET - log[-1][1]:.4f}")
    print("\nPI response (every 4 s):")
    for t, lvl, u in simulate(2.0, 0.5)[::40]:
        print(f"  t={t:5.1f} level={lvl:6.3f} valve={u:5.2f} " + "#" * int(lvl * 20))
    a, b = simulate(2.0, 2.0, True), simulate(2.0, 2.0, False)
    peak = lambda log: max(l for _, l, _ in log)
    print(f"\nWith Ki=2 and valve saturation: overshoot peak {peak(a):.3f} with"
          f" anti-windup, {peak(b):.3f} without")
