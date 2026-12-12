# Course: CSC382 Automation and Robotics
# Unit 4: Kinematics - Denavit-Hartenberg (DH) parameters
# Each link i has (theta, d, a, alpha); A_i = Rz(theta) Tz(d) Tx(a) Rx(alpha).
# Forward kinematics of a 3-DOF articulated arm and a SCARA robot is the
# product A1 A2 ... An; prints each link matrix and the tool pose.
# Run: python3 robot_dh_parameters.py

import math


def dh(theta, d, a, alpha):
    ct, st = math.cos(theta), math.sin(theta)
    ca, sa = math.cos(alpha), math.sin(alpha)
    return [[ct, -st * ca, st * sa, a * ct],
            [st, ct * ca, -ct * sa, a * st],
            [0, sa, ca, d],
            [0, 0, 0, 1]]


def matmul(A, B):
    return [[sum(A[i][k] * B[k][j] for k in range(4)) for j in range(4)]
            for i in range(4)]


def forward(table):
    T = [[1 if i == j else 0 for j in range(4)] for i in range(4)]
    for row in table:
        T = matmul(T, dh(*row))
    return T


def show(name, T):
    print(name)
    for r in T:
        print("   [" + " ".join(f"{v:8.3f}" for v in r) + " ]")


def print_table(table):
    print(f"   {'link':>4} {'theta(deg)':>11} {'d':>7} {'a':>7} {'alpha(deg)':>11}")
    for i, (t, d, a, al) in enumerate(table, 1):
        print(f"   {i:>4} {math.degrees(t):11.1f} {d:7.3f} {a:7.3f} {math.degrees(al):11.1f}")


if __name__ == "__main__":
    r = math.radians
    # Articulated RRR arm: waist (twist 90), shoulder, elbow.
    q = (r(30), r(45), r(-60))
    arm = [(q[0], 0.40, 0.00, r(90)),
           (q[1], 0.00, 0.35, 0.0),
           (q[2], 0.00, 0.30, 0.0)]
    print("3-DOF articulated arm DH table:")
    print_table(arm)
    T = forward(arm)
    show("Tool pose T0_3:", T)
    print("Tool position (x, y, z):", [round(T[i][3], 4) for i in range(3)])
    # Check against the closed form for this arm.
    reach = 0.35 * math.cos(q[1]) + 0.30 * math.cos(q[1] + q[2])
    print("Closed form check     :", [round(reach * math.cos(q[0]), 4),
          round(reach * math.sin(q[0]), 4),
          round(0.40 + 0.35 * math.sin(q[1]) + 0.30 * math.sin(q[1] + q[2]), 4)])

    # SCARA: two revolute joints in a horizontal plane + prismatic d3 (down).
    scara = [(r(20), 0.30, 0.25, 0.0),
             (r(50), 0.00, 0.20, r(180)),
             (0.0, 0.10, 0.00, 0.0)]
    print("\nSCARA DH table:")
    print_table(scara)
    T = forward(scara)
    show("SCARA tool pose:", T)
