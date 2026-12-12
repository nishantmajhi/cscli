# Course: CSC382 Automation and Robotics
# Unit 1: Dynamic stabilization of robots - balancing an inverted pendulum
# A cart-mounted inverted pendulum (like a balancing robot) is unstable;
# state feedback u = k1 x + k2 xdot + k3 phi + k4 phidot (gains by pole placement
# on the linearised model) keeps it upright; the simulation uses the full
# nonlinear equations with Euler steps. Compares with no control.
# Run: python3 robot_dynamic_stabilization.py

import math

M, m, l, g = 1.0, 0.2, 0.5, 9.81   # cart mass, bob mass, pole length
DT = 0.001
K = (2.676, 4.065, 35.485, 7.532)  # pole placement: poles -2, -2.5, -3, -3.5


def step(s, u):
    x, xd, phi, phid = s
    # Nonlinear cart-pole equations (point mass bob)
    sp, cp = math.sin(phi), math.cos(phi)
    den = M + m * sp * sp
    xdd = (u + m * sp * (l * phid ** 2 - g * cp)) / den
    phidd = (-u * cp - m * l * phid ** 2 * sp * cp + (M + m) * g * sp) / (l * den)
    return (x + xd * DT, xd + xdd * DT, phi + phid * DT, phid + phidd * DT)


def simulate(controlled, t_end=4.0):
    s, t, log = (0.0, 0.0, math.radians(8), 0.0), 0.0, []
    while t <= t_end:
        u = sum(k * v for k, v in zip(K, s)) if controlled else 0.0
        log.append((t, s, u))
        if abs(s[2]) > math.pi / 2:
            log.append((t, s, u))
            break
        s = step(s, u)
        t += DT
    return log


if __name__ == "__main__":
    for controlled in (False, True):
        log = simulate(controlled)
        print("With state feedback:" if controlled else "No control:")
        for t, (x, xd, phi, phid), u in log[::400]:
            print(f"   t={t:4.2f}s cart x={x:7.3f} m  tilt={math.degrees(phi):8.2f} deg"
                  f"  force={u:7.2f} N")
        last = log[-1]
        verdict = "upright and balanced" if abs(last[1][2]) < 0.01 else "fell over"
        print(f"   final tilt {math.degrees(last[1][2]):.3f} deg -> {verdict}\n")
