# Course: CSC482 Geographical Information System
# Unit 2: Coordinate systems - conversion among coordinate systems
# Converts decimal degrees <-> degrees-minutes-seconds, geodetic (lat, lon,
# h) <-> Earth-centred Earth-fixed (ECEF) XYZ on WGS84 (iterative inverse),
# ECEF -> local East-North-Up, and applies a 7-parameter Helmert datum
# transformation; round trips are checked.
# Run: python3 gis_coordinate_conversion.py

import math

A, F = 6378137.0, 1 / 298.257223563
E2 = F * (2 - F)


def dd_to_dms(dd):
    sign = "-" if dd < 0 else ""
    dd = abs(dd)
    d = int(dd)
    m = int((dd - d) * 60)
    s = (dd - d - m / 60) * 3600
    return f"{sign}{d}d {m:02d}' {s:06.3f}\""


def dms_to_dd(d, m, s, hemi="N"):
    v = d + m / 60 + s / 3600
    return -v if hemi in "SW" else v


def geodetic_to_ecef(lat, lon, h):
    la, lo = math.radians(lat), math.radians(lon)
    N = A / math.sqrt(1 - E2 * math.sin(la) ** 2)       # prime vertical radius
    return ((N + h) * math.cos(la) * math.cos(lo), (N + h) * math.cos(la) * math.sin(lo),
            (N * (1 - E2) + h) * math.sin(la))


def ecef_to_geodetic(x, y, z):
    lon = math.atan2(y, x)
    p = math.hypot(x, y)
    lat = math.atan2(z, p * (1 - E2))
    for _ in range(10):                                 # iterate latitude and height
        N = A / math.sqrt(1 - E2 * math.sin(lat) ** 2)
        h = p / math.cos(lat) - N
        lat = math.atan2(z, p * (1 - E2 * N / (N + h)))
    return math.degrees(lat), math.degrees(lon), h


def ecef_to_enu(xyz, ref_lat, ref_lon, ref_h):
    x0, y0, z0 = geodetic_to_ecef(ref_lat, ref_lon, ref_h)
    dx, dy, dz = xyz[0] - x0, xyz[1] - y0, xyz[2] - z0
    la, lo = math.radians(ref_lat), math.radians(ref_lon)
    e = -math.sin(lo) * dx + math.cos(lo) * dy
    n = -math.sin(la) * math.cos(lo) * dx - math.sin(la) * math.sin(lo) * dy + math.cos(la) * dz
    u = math.cos(la) * math.cos(lo) * dx + math.cos(la) * math.sin(lo) * dy + math.sin(la) * dz
    return e, n, u


def helmert(xyz, tx, ty, tz, s_ppm, rx_sec, ry_sec, rz_sec):
    """7-parameter similarity transform (small-angle, position vector convention)."""
    rx, ry, rz = (math.radians(v / 3600) for v in (rx_sec, ry_sec, rz_sec))
    k = 1 + s_ppm * 1e-6
    x, y, z = xyz
    return (tx + k * (x - rz * y + ry * z), ty + k * (rz * x + y - rx * z),
            tz + k * (-ry * x + rx * y + z))


if __name__ == "__main__":
    everest = (27.988056, 86.925278, 8848.86)
    print("Mt Everest:", everest)
    print("  DMS:", dd_to_dms(everest[0]), "N,", dd_to_dms(everest[1]), "E")
    print("  back to DD:", round(dms_to_dd(27, 59, 17), 6), round(dms_to_dd(86, 55, 31), 6))
    xyz = geodetic_to_ecef(*everest)
    print("  ECEF XYZ (m): (%.3f, %.3f, %.3f)" % xyz)
    lat, lon, h = ecef_to_geodetic(*xyz)
    print(f"  ECEF -> geodetic: ({lat:.8f}, {lon:.8f}, {h:.3f} m)  round-trip OK: "
          f"{abs(lat - everest[0]) < 1e-9 and abs(h - everest[2]) < 1e-4}")

    ktm = (27.7172, 85.3240, 1400.0)
    e, n, u = ecef_to_enu(xyz, *ktm)
    print(f"\nEverest seen from Kathmandu (local ENU): east {e / 1000:.2f} km, "
          f"north {n / 1000:.2f} km, up {u / 1000:.2f} km")
    elev = math.degrees(math.atan2(u, math.hypot(e, n)))
    drop = math.hypot(e, n) ** 2 / (2 * A) / 1000
    print(f"  elevation angle {elev:.3f} deg; Earth curvature hides {drop:.2f} km of "
          "height at this distance, yet the peak stays above the horizon")

    shifted = helmert(xyz, 0.1, -0.2, 0.15, 0.5, 0.01, -0.02, 0.03)
    moved = math.dist(xyz, shifted)
    print(f"\nHelmert datum shift (small parameters) moves the point by {moved:.3f} m")
    print("  new geodetic:", tuple(round(v, 7) for v in ecef_to_geodetic(*shifted)))
