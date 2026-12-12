# Course: CSC382 Automation and Robotics
# Unit 5: Process control - Proportional control and steady-state offset
# A tank level process (first order with an outflow load) under P control:
# u = Kp * e + u0. Larger Kp reduces the offset (droop) but cannot remove
# it when the load differs from the bias u0.
# Run: python3 robot_proportional_control.py

SET, DT, TAU, GAIN = 2.0, 0.1, 5.0, 1.0   # set point (m), step, time constant


def simulate(kp, u0=0.5, load=1.0, t_end=60.0):
    level, t = 0.0, 0.0
    while t < t_end:
        e = SET - level
        u = max(0.0, min(5.0, u0 + kp * e))        # valve limits
        level += DT * (GAIN * u - load * level / SET) / TAU * SET
        t += DT
    return level


if __name__ == "__main__":
    print(f"Set point {SET} m; bias u0 = 0.5, load needs u = 1.0 at set point")
    print(f"  {'Kp':>5} {'final level':>12} {'offset':>8} {'offset theory':>14}")
    for kp in (0.5, 1, 2, 5, 10, 20):
        lvl = simulate(kp)
        # steady state: u = load*level/SET => u0 + kp(SET-l) = l/SET -> solve
        l_th = (0.5 + kp * SET) / (1 / SET + kp)
        print(f"  {kp:5} {lvl:12.4f} {SET-lvl:8.4f} {SET-l_th:14.4f}")
    print("Offset shrinks as 1/Kp but never reaches zero (needs integral action).")
