# Course: CSC382 Automation and Robotics
# Unit 3: Grippers - Loads, forces and gripper design considerations
# A two-finger friction gripper must hold a part against weight and the
# robot's acceleration: n * mu * F >= m (g + a) * safety factor. Also
# computes the actuator force for a linkage gripper with lever ratio.
# Run: python3 robot_gripper_force.py

import math

G = 9.81


def grip_force(mass, mu, n_fingers=2, accel=0.0, safety=2.0):
    return mass * (G + accel) * safety / (n_fingers * mu)


def actuator_force(grip, lever_in, lever_out):
    """Lever gripper: F_actuator * lever_in = F_grip * lever_out."""
    return grip * lever_out / lever_in


if __name__ == "__main__":
    parts = [("steel block", 2.0, 0.25), ("plastic bottle", 0.5, 0.40),
             ("glass plate", 1.2, 0.15), ("rubber-coated part", 1.0, 0.80)]
    print("Required finger force (2 fingers, safety factor 2):")
    print(f"  {'part':20}{'mass':>6}{'mu':>6}{'static':>9}{'a=g up':>9}{'a=g/2 dn*':>10}")
    for name, m, mu in parts:
        f_static = grip_force(m, mu)
        f_up = grip_force(m, mu, accel=G)
        f_down = grip_force(m, mu, accel=-G * 0.5)
        print(f"  {name:20}{m:6.1f}{mu:6.2f}{f_static:9.1f}{f_up:9.1f}{f_down:10.1f}")
    print("  (* accelerating downward at g/2 reduces the force needed)")
    f = grip_force(2.0, 0.25, accel=5.0)
    a = actuator_force(f, lever_in=0.03, lever_out=0.08)
    print(f"\nSteel block lifted at 5 m/s^2: grip force {f:.1f} N per finger,")
    print(f"lever 30 mm in / 80 mm out -> actuator must push {a:.1f} N")
    pressure = 6e5   # 6 bar pneumatic supply
    bore = math.sqrt(4 * a / (math.pi * pressure))
    print(f"Pneumatic cylinder bore at 6 bar: at least {bore*1000:.1f} mm")
