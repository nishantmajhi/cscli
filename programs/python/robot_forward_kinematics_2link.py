# Course: CSC382 Automation and Robotics
# Unit 4: Kinematics - Forward kinematics of a 2-link planar arm
# Given joint angles (theta1, theta2) and link lengths (L1, L2), computes
# the elbow and tool positions and the tool orientation; tabulates a
# sweep of theta2.
# Run: python3 robot_forward_kinematics_2link.py

import math

L1, L2 = 1.0, 0.7   # link lengths in metres


def forward(t1, t2):
    """Angles in radians -> (elbow, tool, phi)."""
    ex, ey = L1 * math.cos(t1), L1 * math.sin(t1)
    x = ex + L2 * math.cos(t1 + t2)
    y = ey + L2 * math.sin(t1 + t2)
    return (ex, ey), (x, y), t1 + t2


if __name__ == "__main__":
    t1, t2 = math.radians(30), math.radians(45)
    elbow, tool, phi = forward(t1, t2)
    print(f"L1 = {L1} m, L2 = {L2} m, theta1 = 30 deg, theta2 = 45 deg")
    print(f"Elbow position : ({elbow[0]:.4f}, {elbow[1]:.4f})")
    print(f"Tool position  : ({tool[0]:.4f}, {tool[1]:.4f})")
    print(f"Tool angle phi : {math.degrees(phi):.1f} deg")
    print("\nSweep of theta2 with theta1 = 0:")
    print(f"  {'theta2':>7} {'x':>8} {'y':>8} {'reach':>8}")
    for d in range(0, 181, 30):
        _, (x, y), _ = forward(0.0, math.radians(d))
        print(f"  {d:7} {x:8.4f} {y:8.4f} {math.hypot(x, y):8.4f}")
    print(f"Reach ranges from |L1-L2| = {abs(L1-L2)} to L1+L2 = {L1+L2}")
