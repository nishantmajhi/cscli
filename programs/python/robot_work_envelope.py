# Course: CSC382 Automation and Robotics
# Unit 4: Work envelope of a manipulator
# Sweeps the joint ranges of a 2-link planar arm with joint limits and
# draws the reachable region as an ASCII map; estimates its area and
# compares with the annulus area pi((L1+L2)^2 - (L1-L2)^2) for full limits.
# Run: python3 robot_work_envelope.py

import math

L1, L2 = 1.0, 0.6
T1_RANGE = (-90, 90)      # shoulder limits (deg)
T2_RANGE = (-135, 135)    # elbow limits (deg)
CELL = 0.1                # grid cell size (m)


def reachable_cells(t1r, t2r, step=1):
    cells = set()
    for a in range(t1r[0], t1r[1] + 1, step):
        for b in range(t2r[0], t2r[1] + 1, step):
            t1, t2 = math.radians(a), math.radians(b)
            x = L1 * math.cos(t1) + L2 * math.cos(t1 + t2)
            y = L1 * math.sin(t1) + L2 * math.sin(t1 + t2)
            cells.add((round(x / CELL), round(y / CELL)))
    return cells


if __name__ == "__main__":
    cells = reachable_cells(T1_RANGE, T2_RANGE)
    R = int((L1 + L2) / CELL) + 1
    print(f"Work envelope, L1={L1}, L2={L2}, theta1 in {T1_RANGE},"
          f" theta2 in {T2_RANGE}   (B = base, # = reachable)")
    for j in range(R, -R - 1, -1):
        row = ""
        for i in range(-R, R + 1):
            row += "B" if (i, j) == (0, 0) else ("#" if (i, j) in cells else ".")
        print("  " + row)
    print(f"Approximate area with limits : {len(cells) * CELL * CELL:.2f} m^2")
    full = reachable_cells((-180, 180), (-180, 180), step=2)
    exact = math.pi * ((L1 + L2) ** 2 - (L1 - L2) ** 2)
    print(f"Approximate area, no limits  : {len(full) * CELL * CELL:.2f} m^2"
          f" (exact annulus {exact:.2f} m^2)")
    print("Counting whole boundary cells overestimates the area.")
