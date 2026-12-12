# Course: CSC482 Geographical Information System
# Unit 5: Spatial interpolation techniques
# Interpolates rainfall from weather stations onto a grid with inverse
# distance weighting (power 1, 2, 3), nearest neighbour (Thiessen /
# Voronoi) and a linear trend surface fitted by least squares; compares
# them with leave-one-out cross-validation (RMSE) and prints an ASCII map.
# Run: python3 gis_idw_interpolation.py

import math

STATIONS = [  # x km, y km, annual rainfall mm
    (5, 5, 1450), (20, 8, 1720), (35, 4, 2100), (12, 22, 1600), (28, 20, 1950),
    (40, 25, 2380), (6, 38, 1500), (22, 35, 1880), (38, 40, 2450), (16, 14, 1640),
]


def idw(x, y, pts, power=2):
    num = den = 0.0
    for px, py, v in pts:
        d = math.hypot(x - px, y - py)
        if d < 1e-9:
            return v
        w = 1 / d ** power
        num, den = num + w * v, den + w
    return num / den


def nearest(x, y, pts):
    return min(pts, key=lambda p: math.hypot(x - p[0], y - p[1]))[2]


def solve3(A, b):
    """Gaussian elimination for a 3x3 system."""
    M = [row[:] + [bv] for row, bv in zip(A, b)]
    for i in range(3):
        p = max(range(i, 3), key=lambda r: abs(M[r][i]))
        M[i], M[p] = M[p], M[i]
        for r in range(i + 1, 3):
            f = M[r][i] / M[i][i]
            M[r] = [a - f * c for a, c in zip(M[r], M[i])]
    x = [0.0] * 3
    for i in (2, 1, 0):
        x[i] = (M[i][3] - sum(M[i][j] * x[j] for j in range(i + 1, 3))) / M[i][i]
    return x


def trend(pts):
    """Fit z = a + b x + c y (first-order trend surface)."""
    rows = [(1, x, y) for x, y, _ in pts]
    AtA = [[sum(r[i] * r[j] for r in rows) for j in range(3)] for i in range(3)]
    Atb = [sum(r[i] * p[2] for r, p in zip(rows, pts)) for i in range(3)]
    a, b, c = solve3(AtA, Atb)
    return lambda x, y: a + b * x + c * y, (a, b, c)


def loocv(method):
    errs = []
    for i, (x, y, v) in enumerate(STATIONS):
        rest = STATIONS[:i] + STATIONS[i + 1:]
        errs.append(method(x, y, rest) - v)
    return math.sqrt(sum(e * e for e in errs) / len(errs))


if __name__ == "__main__":
    methods = {"IDW p=1": lambda x, y, p: idw(x, y, p, 1), "IDW p=2": lambda x, y, p: idw(x, y, p, 2),
               "IDW p=3": lambda x, y, p: idw(x, y, p, 3), "nearest (Thiessen)": nearest,
               "trend surface": lambda x, y, p: trend(p)[0](x, y)}
    f, (a, b, c) = trend(STATIONS)
    print(f"trend surface: rain = {a:.1f} + {b:.2f} x + {c:.2f} y (mm, x/y in km)\n")
    print("leave-one-out cross-validation:")
    for name, m in methods.items():
        print(f"  {name:20} RMSE {loocv(m):7.1f} mm")
    print(f"\nIDW (p=2) at the town (25, 28): {idw(25, 28, STATIONS):.0f} mm")
    print("\nIDW p=2 rainfall map (columns 2 km, rows 3 km apart; digit d means about 1400 + 120 d mm):")
    for gy in range(42, -1, -3):
        row = ""
        for gx in range(0, 45, 2):
            st = [s for s in STATIONS if abs(s[0] - gx) <= 1 and abs(s[1] - gy) <= 1.5]
            row += "*" if st else str(min(9, max(0, int((idw(gx, gy, STATIONS) - 1400) // 120))))
        print("  " + row)
    print("  (* = station)")
