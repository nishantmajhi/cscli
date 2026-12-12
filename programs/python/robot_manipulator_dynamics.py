# Course: CSC382 Automation and Robotics
# Unit 3: Manipulator dynamics and force control
# A single-link arm (rod plus payload) obeys I*thetaddot = tau - m g lc cos(theta)
# - b thetadot. Simulates free fall from horizontal, then holds and moves
# the arm with computed-torque control (gravity compensation + PD).
# Run: python3 robot_manipulator_dynamics.py

import math

M_ROD, M_LOAD, L, B, G = 2.0, 1.0, 0.5, 0.05, 9.81
I = M_ROD * L ** 2 / 3 + M_LOAD * L ** 2          # inertia about the joint
MGL = G * (M_ROD * L / 2 + M_LOAD * L)            # gravity torque coefficient
DT = 0.001


def gravity(theta):
    return MGL * math.cos(theta)


def simulate(controller, theta0, t_end):
    th, w, t, log = theta0, 0.0, 0.0, []
    while t <= t_end + 1e-12:
        tau = controller(t, th, w)
        acc = (tau - gravity(th) - B * w) / I
        w += acc * DT
        th += w * DT
        log.append((t, th, tau))
        t += DT
    return log


if __name__ == "__main__":
    print(f"Inertia about joint I = {I:.4f} kg m^2, max gravity torque {MGL:.3f} N m")
    print("\n1) No torque, released from horizontal (swings like a pendulum):")
    for t, th, _ in simulate(lambda t, th, w: 0.0, 0.0, 2.0)[::250]:
        print(f"   t={t:4.2f}s theta={math.degrees(th):8.2f} deg")
    print("\n2) Static holding torque at various angles (tau = m g lc cos theta):")
    for d in (0, 30, 60, 90):
        print(f"   theta={d:3} deg: {gravity(math.radians(d)):6.3f} N m")
    target = math.radians(60)
    kp, kd = 100.0, 20.0

    def computed_torque(t, th, w):
        # feedback linearisation: cancel gravity and friction, then PD
        return I * (kp * (target - th) - kd * w) + gravity(th) + B * w
    print("\n3) Computed-torque control 0 -> 60 deg (critically damped):")
    for t, th, tau in simulate(computed_torque, 0.0, 1.0)[::100]:
        print(f"   t={t:4.2f}s theta={math.degrees(th):7.3f} deg torque={tau:7.3f} N m")
