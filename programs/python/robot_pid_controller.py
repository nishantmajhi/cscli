# Course: CSC382 Automation and Robotics
# Unit 5: Three-mode (PID) control - DC motor joint position control
# Simulates a robot joint driven by a DC motor (inertia J, friction b) under
# P, PD and PID control with a constant gravity load. Reports rise time,
# overshoot, settling time and steady-state error.
# Run: python3 robot_pid_controller.py

J, B, LOAD = 0.01, 0.1, 0.05     # kg m^2, N m s/rad, N m disturbance
DT, T_END, TARGET = 0.001, 3.0, 1.0


def simulate(kp, ki, kd):
    th, w, integ, prev_e = 0.0, 0.0, 0.0, TARGET
    log, t = [], 0.0
    while t <= T_END:
        e = TARGET - th
        integ += e * DT
        deriv = (e - prev_e) / DT
        prev_e = e
        torque = kp * e + ki * integ + kd * deriv
        acc = (torque - B * w - LOAD) / J
        w += acc * DT
        th += w * DT
        log.append((t, th))
        t += DT
    return log


def metrics(log):
    final = log[-1][1]
    peak = max(th for _, th in log)
    rise = next((t for t, th in log if th >= 0.9 * TARGET), float("nan"))
    settle = 0.0
    for t, th in log:
        if abs(th - TARGET) > 0.02 * TARGET:
            settle = t
    if settle >= T_END - 2 * DT:
        settle = float("inf")             # never stays inside the 2% band
    return rise, max(0.0, (peak - TARGET) / TARGET * 100), settle, TARGET - final


if __name__ == "__main__":
    print(f"{'controller':22}{'rise(s)':>8}{'overshoot%':>11}{'settle(s)':>10}{'ss error':>10}")
    for name, g in (("P   Kp=2", (2, 0, 0)), ("PD  Kp=2 Kd=0.15", (2, 0, 0.15)),
                    ("PID Kp=2 Ki=2 Kd=0.15", (2, 2, 0.15)),
                    ("PID Kp=5 Ki=5 Kd=0.2", (5, 5, 0.2))):
        r, o, s, e = metrics(simulate(*g))
        print(f"{name:22}{r:8.3f}{o:11.2f}{s:10.3f}{e:10.4f}")
    print("\nPID (Kp=5, Ki=5, Kd=0.2) step response:")
    log = simulate(5, 5, 0.2)
    for k in range(0, len(log), 150):
        t, th = log[k]
        print(f"  t={t:5.2f} theta={th:6.3f} " + "#" * int(th * 40))
