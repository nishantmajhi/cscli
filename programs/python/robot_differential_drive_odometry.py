# Course: CSC382 Automation and Robotics
# Unit 3: Robot motion control - Differential-drive kinematics and odometry
# Converts left/right wheel encoder ticks to the robot's pose (x, y, theta)
# by dead reckoning, and inverse: wheel speeds for a desired (v, omega).
# Drives a square and shows the accumulated drift with a wheel-size error.
# Run: python3 robot_differential_drive_odometry.py

import math

WHEEL_R, BASE = 0.05, 0.30          # wheel radius, distance between wheels (m)
TICKS_PER_REV = 360


def wheel_speeds(v, omega):
    """Inverse kinematics: body (v, omega) -> wheel angular speeds (rad/s)."""
    return (v - omega * BASE / 2) / WHEEL_R, (v + omega * BASE / 2) / WHEEL_R


def odometry_step(pose, ticks_l, ticks_r, r_l=WHEEL_R, r_r=WHEEL_R):
    x, y, th = pose
    dl = 2 * math.pi * r_l * ticks_l / TICKS_PER_REV
    dr = 2 * math.pi * r_r * ticks_r / TICKS_PER_REV
    d, dth = (dl + dr) / 2, (dr - dl) / BASE
    # midpoint integration: move along the average heading
    x += d * math.cos(th + dth / 2)
    y += d * math.sin(th + dth / 2)
    return x, y, (th + dth + math.pi) % (2 * math.pi) - math.pi


def square_ticks(side=1.0):
    """Encoder ticks for: forward side metres, then turn 90 deg in place."""
    fwd = round(side / (2 * math.pi * WHEEL_R) * TICKS_PER_REV)
    turn = round((math.pi / 2) * BASE / 2 / (2 * math.pi * WHEEL_R) * TICKS_PER_REV)
    return [(fwd, fwd), (-turn, turn)] * 4


if __name__ == "__main__":
    wl, wr = wheel_speeds(0.2, 0.5)
    print(f"For v = 0.2 m/s, omega = 0.5 rad/s: wheel speeds L = {wl:.3f}, R = {wr:.3f} rad/s")
    for label, rl in (("exact wheels", WHEEL_R), ("left wheel 1% small", WHEEL_R * 0.99)):
        pose = (0.0, 0.0, 0.0)
        print(f"\nDriving a 1 m square ({label}):")
        for i, (tl, tr) in enumerate(square_ticks()):
            pose = odometry_step(pose, tl, tr, r_l=rl)
            if i % 2 == 1:
                print(f"   corner {i//2 + 1}: x={pose[0]:7.4f} y={pose[1]:7.4f}"
                      f" theta={math.degrees(pose[2]):8.3f} deg")
        print(f"   final position error: {math.hypot(pose[0], pose[1]):.4f} m")
