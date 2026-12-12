# Course: CSC482 Geographical Information System
# Unit 4: Geo-referencing and digitization; spatial data quality and accuracy
# Georeferences a scanned map: fits a 6-parameter affine transformation
# from image pixel coordinates to UTM using ground control points (least
# squares via the normal equations), reports residuals and RMSE, uses an
# independent check point for accuracy, and converts digitized pixels.
# Run: python3 gis_georeferencing_affine.py

import math

# Ground truth of the scan (unknown to the fitting): 1 m pixels rotated 0.3 deg.
_T = math.radians(0.3)
TRUE = ((334000.0, math.cos(_T), math.sin(_T)), (3070000.0, math.sin(_T), -math.cos(_T)))
PIXELS = [(120, 95), (1830, 140), (1795, 1620), (150, 1580), (980, 860)]
FIELD_ERR = [(0.4, -0.2), (-0.3, 0.5), (0.2, 0.3), (-0.5, -0.1), (0.1, -0.4)]   # survey errors (m)


def true_xy(c, r):
    (a0, a1, a2), (b0, b1, b2) = TRUE
    return a0 + a1 * c + a2 * r, b0 + b1 * c + b2 * r


# (pixel col, pixel row) -> (UTM easting, northing) of the ground control points
GCPS = [((c, r), (true_xy(c, r)[0] + ex, true_xy(c, r)[1] + ey))
        for (c, r), (ex, ey) in zip(PIXELS, FIELD_ERR)]
CHECK = ((1400, 400), true_xy(1400, 400))              # independent check point


def solve(A, b):
    n = len(b)
    M = [row[:] + [v] for row, v in zip(A, b)]
    for i in range(n):
        p = max(range(i, n), key=lambda r: abs(M[r][i]))
        M[i], M[p] = M[p], M[i]
        for r in range(n):
            if r != i:
                f = M[r][i] / M[i][i]
                M[r] = [a - f * c for a, c in zip(M[r], M[i])]
    return [M[i][n] / M[i][i] for i in range(n)]


def fit_affine(gcps):
    """E = a0 + a1 c + a2 r ;  N = b0 + b1 c + b2 r  (least squares)."""
    rows = [(1.0, c, r) for (c, r), _ in gcps]
    AtA = [[sum(x[i] * x[j] for x in rows) for j in range(3)] for i in range(3)]
    a = solve(AtA, [sum(x[i] * g[1][0] for x, g in zip(rows, gcps)) for i in range(3)])
    b = solve(AtA, [sum(x[i] * g[1][1] for x, g in zip(rows, gcps)) for i in range(3)])
    return a, b


def apply(a, b, c, r):
    return a[0] + a[1] * c + a[2] * r, b[0] + b[1] * c + b[2] * r


if __name__ == "__main__":
    a, b = fit_affine(GCPS)
    print(f"E = {a[0]:.3f} + {a[1]:.5f} col + {a[2]:.5f} row")
    print(f"N = {b[0]:.3f} + {b[1]:.5f} col + {b[2]:.5f} row")
    sx, sy = math.hypot(a[1], b[1]), math.hypot(a[2], b[2])
    rot = math.degrees(math.atan2(b[1], a[1]))
    print(f"pixel size {sx:.4f} x {sy:.4f} m, rotation {rot:.3f} deg\n")
    print(f"{'GCP':4} {'pixel':>12} {'residual E':>11} {'residual N':>11} {'error m':>8}")
    sq = 0.0
    for i, ((c, r), (E, N)) in enumerate(GCPS, 1):
        pe, pn = apply(a, b, c, r)
        err = math.hypot(E - pe, N - pn)
        sq += err * err
        print(f"{i:4d} {str((c, r)):>12} {E - pe:11.3f} {N - pn:11.3f} {err:8.3f}")
    rmse = math.sqrt(sq / len(GCPS))
    print(f"RMSE of control points: {rmse:.3f} m (should be below ~ half a pixel = {sx / 2:.2f} m)")
    (c, r), (E, N) = CHECK
    pe, pn = apply(a, b, c, r)
    print(f"\nindependent check point error: {math.hypot(E - pe, N - pn):.3f} m")
    print("\ndigitized well locations (pixel -> UTM 45N):")
    for c, r in ((500, 500), (1200, 1000), (1700, 300)):
        e, n = apply(a, b, c, r)
        print(f"  pixel ({c:4d}, {r:4d}) -> E {e:.1f}  N {n:.1f}")
