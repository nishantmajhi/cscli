# Course: CSC482 Geographical Information System
# Unit 4: Introduction to global navigation satellite systems (GNSS)
# Computes a receiver position and clock bias from pseudoranges to several
# satellites (ECEF coordinates) by iterative least squares (Gauss-Newton),
# shows the effect of measurement noise, and computes the dilution of
# precision (GDOP/PDOP) of the satellite geometry.
# Run: python3 gis_gnss_positioning.py

import math
import random

C = 299792458.0
A, F = 6378137.0, 1 / 298.257223563
E2 = F * (2 - F)


def geodetic_to_ecef(lat, lon, h):
    la, lo = math.radians(lat), math.radians(lon)
    n = A / math.sqrt(1 - E2 * math.sin(la) ** 2)
    return ((n + h) * math.cos(la) * math.cos(lo), (n + h) * math.cos(la) * math.sin(lo),
            (n * (1 - E2) + h) * math.sin(la))


def ecef_to_geodetic(x, y, z):
    lon, p = math.atan2(y, x), math.hypot(x, y)
    lat = math.atan2(z, p * (1 - E2))
    for _ in range(10):
        n = A / math.sqrt(1 - E2 * math.sin(lat) ** 2)
        h = p / math.cos(lat) - n
        lat = math.atan2(z, p * (1 - E2 * n / (n + h)))
    return math.degrees(lat), math.degrees(lon), h


def solve(M, v):
    n = len(v)
    A_ = [row[:] + [x] for row, x in zip(M, v)]
    for i in range(n):
        p = max(range(i, n), key=lambda r: abs(A_[r][i]))
        A_[i], A_[p] = A_[p], A_[i]
        for r in range(n):
            if r != i:
                f = A_[r][i] / A_[i][i]
                A_[r] = [a - f * c for a, c in zip(A_[r], A_[i])]
    return [A_[i][n] / A_[i][i] for i in range(n)]


def inverse(M):
    n = len(M)
    return [list(col) for col in zip(*[solve(M, [1.0 if i == j else 0.0 for i in range(n)])
                                       for j in range(n)])]


def position(sats, rho, iters=10):
    x = [0.0, 0.0, 0.0, 0.0]                          # start at Earth's centre, zero bias
    for _ in range(iters):
        H, dz = [], []
        for s, r in zip(sats, rho):
            d = math.dist(s, x[:3])
            H.append([(x[0] - s[0]) / d, (x[1] - s[1]) / d, (x[2] - s[2]) / d, 1.0])
            dz.append(r - (d + x[3]))
        HtH = [[sum(h[i] * h[j] for h in H) for j in range(4)] for i in range(4)]
        Htz = [sum(h[i] * z for h, z in zip(H, dz)) for i in range(4)]
        dx = solve(HtH, Htz)
        x = [a + b for a, b in zip(x, dx)]
    Q = inverse(HtH)
    return x, Q


if __name__ == "__main__":
    truth = (27.7172, 85.3240, 1400.0)               # receiver in Kathmandu
    rx = geodetic_to_ecef(*truth)
    clock_bias_m = 85_000.0                           # receiver clock error ~0.28 ms
    # satellites at 20200 km altitude in different directions
    sat_dirs = [(60, 85), (30, 40), (35, 130), (15, 85), (70, 10), (25, 160), (45, 60)]
    sats = [geodetic_to_ecef(la, lo, 20_200_000) for la, lo in sat_dirs]
    rng = random.Random(3)
    for noise in (0.0, 3.0):
        rho = [math.dist(s, rx) + clock_bias_m + rng.gauss(0, noise) for s in sats]
        x, Q = position(sats, rho)
        lat, lon, h = ecef_to_geodetic(*x[:3])
        err = math.dist(x[:3], rx)
        print(f"pseudorange noise {noise} m: position ({lat:.6f}, {lon:.6f}, {h:.1f} m), "
              f"error {err:.2f} m, clock bias {x[3] / C * 1e3:.4f} ms (true {clock_bias_m / C * 1e3:.4f})")
    gdop = math.sqrt(sum(Q[i][i] for i in range(4)))
    pdop = math.sqrt(sum(Q[i][i] for i in range(3)))
    print(f"\n{len(sats)} satellites: GDOP {gdop:.2f}, PDOP {pdop:.2f}")
    x, Q = position(sats[:4], [math.dist(s, rx) + clock_bias_m for s in sats[:4]])
    print(f"with only 4 satellites (minimum for x, y, z, clock): PDOP "
          f"{math.sqrt(sum(Q[i][i] for i in range(3))):.2f}")
    print("position error ~ PDOP x range error; more, well-spread satellites give lower DOP.")
