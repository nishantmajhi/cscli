# Course: CSC382 Automation and Robotics
# Unit 4: Solution of the inverse kinematics problem - multiple solutions
# Closed-form (geometric) IK of a 2-link planar arm: law of cosines gives
# cos(theta2); the sign of sin(theta2) picks elbow-down or elbow-up, so
# most reachable points have two solutions. Each answer is checked by FK.
# Run: python3 robot_inverse_kinematics_2link.py

import math

L1, L2 = 1.0, 0.7


def forward(t1, t2):
    return (L1 * math.cos(t1) + L2 * math.cos(t1 + t2),
            L1 * math.sin(t1) + L2 * math.sin(t1 + t2))


def inverse(x, y):
    """Return a list of (theta1, theta2) solutions in radians."""
    c2 = (x * x + y * y - L1 * L1 - L2 * L2) / (2 * L1 * L2)
    if c2 < -1 - 1e-12 or c2 > 1 + 1e-12:
        return []                         # outside the work envelope
    c2 = max(-1.0, min(1.0, c2))
    sols = []
    for sign in (+1, -1):                 # elbow-down, elbow-up
        s2 = sign * math.sqrt(1 - c2 * c2)
        t2 = math.atan2(s2, c2)
        t1 = math.atan2(y, x) - math.atan2(L2 * s2, L1 + L2 * c2)
        if not any(abs(t2 - o[1]) < 1e-9 for o in sols):
            sols.append((t1, t2))
    return sols


if __name__ == "__main__":
    targets = [(1.2, 0.5), (0.5, 1.0), (1.7, 0.0), (0.2, 0.0), (2.0, 1.0)]
    for x, y in targets:
        sols = inverse(x, y)
        print(f"Target ({x}, {y}):")
        if not sols:
            print("   unreachable (outside work envelope)")
        for t1, t2 in sols:
            fx, fy = forward(t1, t2)
            kind = "elbow-down" if t2 >= 0 else "elbow-up"
            print(f"   {kind:10} theta1 = {math.degrees(t1):8.3f} deg,"
                  f" theta2 = {math.degrees(t2):8.3f} deg -> FK ({fx:.4f}, {fy:.4f})")
        if len(sols) == 1:
            print("   single solution: arm fully stretched (boundary)")
