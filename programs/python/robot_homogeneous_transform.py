# Course: CSC382 Automation and Robotics
# Unit 4: Kinematics - Homogeneous transformation matrices
# 4x4 matrices combine rotation and translation. Chains world -> base ->
# gripper -> object frames, transforms a point, and inverts a transform
# using T^-1 = [R^T, -R^T p; 0 0 0 1].
# Run: python3 robot_homogeneous_transform.py

import math


def transform(R, p):
    return [R[0] + [p[0]], R[1] + [p[1]], R[2] + [p[2]], [0, 0, 0, 1]]


def rot_z(a):
    c, s = math.cos(a), math.sin(a)
    return [[c, -s, 0], [s, c, 0], [0, 0, 1]]


def rot_x(a):
    c, s = math.cos(a), math.sin(a)
    return [[1, 0, 0], [0, c, -s], [0, s, c]]


def matmul(A, B):
    return [[sum(A[i][k] * B[k][j] for k in range(len(B)))
             for j in range(len(B[0]))] for i in range(len(A))]


def inverse(T):
    R = [row[:3] for row in T[:3]]
    p = [T[i][3] for i in range(3)]
    Rt = [list(r) for r in zip(*R)]
    q = [-sum(Rt[i][k] * p[k] for k in range(3)) for i in range(3)]
    return transform(Rt, q)


def apply(T, point):
    v = [[point[0]], [point[1]], [point[2]], [1]]
    return [round(r[0], 4) for r in matmul(T, v)[:3]]


def show(name, T):
    print(name)
    for row in T:
        print("   [" + " ".join(f"{v:8.3f}" for v in row) + " ]")


if __name__ == "__main__":
    # Robot base sits 1 m along world x, rotated 90 deg about z.
    T_world_base = transform(rot_z(math.radians(90)), [1.0, 0.0, 0.0])
    # Gripper is 0.5 m up and 0.3 m forward of the base, tilted 180 about x.
    T_base_grip = transform(rot_x(math.radians(180)), [0.3, 0.0, 0.5])
    # Object is 0.1 m in front of the gripper along its z-axis.
    T_grip_obj = transform(rot_z(0), [0.0, 0.0, 0.1])

    show("T_world_base:", T_world_base)
    show("T_base_gripper:", T_base_grip)
    T_world_obj = matmul(matmul(T_world_base, T_base_grip), T_grip_obj)
    show("T_world_object = T_wb * T_bg * T_go:", T_world_obj)
    print("Object origin in world frame:", apply(T_world_obj, (0, 0, 0)))

    Tinv = inverse(T_world_base)
    show("Inverse of T_world_base:", Tinv)
    show("T * T^-1 (identity):", matmul(T_world_base, Tinv))
    print("World point (1, 1, 0) seen from base frame:",
          apply(Tinv, (1, 1, 0)))
