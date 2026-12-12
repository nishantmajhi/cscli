# Course: CSC382 Automation and Robotics
# Unit 1/4: Coordinate systems - Rotation matrices and roll-pitch-yaw angles
# Builds the basic rotations Rx, Ry, Rz, composes them (order matters),
# checks orthogonality (R^T R = I, det R = 1) and recovers roll-pitch-yaw
# angles from a rotation matrix.
# Run: python3 robot_rotation_matrices.py

import math


def rot_x(a):
    c, s = math.cos(a), math.sin(a)
    return [[1, 0, 0], [0, c, -s], [0, s, c]]


def rot_y(a):
    c, s = math.cos(a), math.sin(a)
    return [[c, 0, s], [0, 1, 0], [-s, 0, c]]


def rot_z(a):
    c, s = math.cos(a), math.sin(a)
    return [[c, -s, 0], [s, c, 0], [0, 0, 1]]


def matmul(A, B):
    return [[sum(A[i][k] * B[k][j] for k in range(len(B)))
             for j in range(len(B[0]))] for i in range(len(A))]


def transpose(A):
    return [list(r) for r in zip(*A)]


def det3(m):
    return (m[0][0] * (m[1][1] * m[2][2] - m[1][2] * m[2][1])
            - m[0][1] * (m[1][0] * m[2][2] - m[1][2] * m[2][0])
            + m[0][2] * (m[1][0] * m[2][1] - m[1][1] * m[2][0]))


def rpy_matrix(roll, pitch, yaw):
    """R = Rz(yaw) * Ry(pitch) * Rx(roll) (fixed-axis X-Y-Z convention)."""
    return matmul(rot_z(yaw), matmul(rot_y(pitch), rot_x(roll)))


def matrix_to_rpy(R):
    pitch = math.atan2(-R[2][0], math.hypot(R[0][0], R[1][0]))
    yaw = math.atan2(R[1][0], R[0][0])
    roll = math.atan2(R[2][1], R[2][2])
    return roll, pitch, yaw


def show(name, M):
    print(name)
    for row in M:
        print("   [" + " ".join(f"{v:8.4f}" for v in row) + " ]")


if __name__ == "__main__":
    a, b = math.radians(90), math.radians(90)
    show("Rz(90):", rot_z(a))
    AB = matmul(rot_z(a), rot_x(b))
    BA = matmul(rot_x(b), rot_z(a))
    show("Rz(90) * Rx(90):", AB)
    show("Rx(90) * Rz(90):", BA)
    print("Rotations do not commute: the two products differ.\n")

    roll, pitch, yaw = map(math.radians, (10, 20, 30))
    R = rpy_matrix(roll, pitch, yaw)
    show("RPY(10, 20, 30 deg):", R)
    show("R^T * R (should be identity):", matmul(transpose(R), R))
    print(f"det(R) = {det3(R):.6f}")
    print("Recovered roll, pitch, yaw (deg):",
          [round(math.degrees(x), 4) for x in matrix_to_rpy(R)])
    v = [[1], [0], [0]]
    print("R applied to x-axis unit vector:",
          [round(r[0], 4) for r in matmul(R, v)])
