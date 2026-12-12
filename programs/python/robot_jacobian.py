# Course: CSC382 Automation and Robotics
# Unit 4: Kinematics - The Jacobian, velocity kinematics and singularities
# For a 2-link planar arm, J maps joint rates to tool velocity (v = J qdot).
# Computes J analytically and numerically, its determinant L1 L2 sin(t2)
# (zero = singular), and joint rates for a desired tool velocity.
# Run: python3 robot_jacobian.py

import math

L1, L2 = 1.0, 0.7


def fk(t1, t2):
    return (L1 * math.cos(t1) + L2 * math.cos(t1 + t2),
            L1 * math.sin(t1) + L2 * math.sin(t1 + t2))


def jacobian(t1, t2):
    s1, c1 = math.sin(t1), math.cos(t1)
    s12, c12 = math.sin(t1 + t2), math.cos(t1 + t2)
    return [[-L1 * s1 - L2 * s12, -L2 * s12],
            [L1 * c1 + L2 * c12, L2 * c12]]


def numeric_jacobian(t1, t2, h=1e-6):
    q = [t1, t2]
    J = [[0, 0], [0, 0]]
    for j in range(2):
        qp, qm = q[:], q[:]
        qp[j] += h
        qm[j] -= h
        fp, fm = fk(*qp), fk(*qm)
        for i in range(2):
            J[i][j] = (fp[i] - fm[i]) / (2 * h)
    return J


def solve2(J, v):
    det = J[0][0] * J[1][1] - J[0][1] * J[1][0]
    if abs(det) < 1e-9:
        return None
    return ((J[1][1] * v[0] - J[0][1] * v[1]) / det,
            (-J[1][0] * v[0] + J[0][0] * v[1]) / det)


if __name__ == "__main__":
    t1, t2 = math.radians(30), math.radians(60)
    J = jacobian(t1, t2)
    Jn = numeric_jacobian(t1, t2)
    print("Analytic Jacobian :", [[round(v, 5) for v in r] for r in J])
    print("Numeric Jacobian  :", [[round(v, 5) for v in r] for r in Jn])
    det = J[0][0] * J[1][1] - J[0][1] * J[1][0]
    print(f"det J = {det:.5f}, formula L1*L2*sin(t2) = {L1*L2*math.sin(t2):.5f}")
    qdot = (0.2, -0.1)
    v = [sum(J[i][j] * qdot[j] for j in range(2)) for i in range(2)]
    print(f"Joint rates {qdot} rad/s -> tool velocity ({v[0]:.4f}, {v[1]:.4f}) m/s")
    want = (0.1, 0.0)
    print(f"For tool velocity {want}: joint rates =",
          [round(x, 4) for x in solve2(J, want)])
    print("\ntheta2 (deg)  det J   (near 0 or 180 deg the arm is singular)")
    for d in (0, 5, 30, 90, 150, 175, 180):
        Jd = jacobian(t1, math.radians(d))
        dd = Jd[0][0] * Jd[1][1] - Jd[0][1] * Jd[1][0]
        r = solve2(Jd, want)
        rates = "infinite (singular)" if r is None else f"{r[0]:9.3f} {r[1]:9.3f}"
        print(f"  {d:8}   {dd:7.4f}   rates: {rates}")
