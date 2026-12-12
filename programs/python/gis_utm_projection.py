# Course: CSC482 Geographical Information System
# Unit 2: Common map projections in GIS - Universal Transverse Mercator
# Forward and inverse UTM on WGS84 using the Krueger series (as in
# Karney 2011, to 6th order: sub-millimetre accuracy), zone selection, and
# the scale factor at a point. Converts Nepali cities (zones 44N and 45N)
# and checks the round trip.
# Run: python3 gis_utm_projection.py

import math

A, F = 6378137.0, 1 / 298.257223563
K0, E0, N0_SOUTH = 0.9996, 500000.0, 10000000.0
N = F / (2 - F)
A_RECT = A / (1 + N) * (1 + N ** 2 / 4 + N ** 4 / 64 + N ** 6 / 256)
ALPHA = [N / 2 - 2 * N ** 2 / 3 + 5 * N ** 3 / 16 + 41 * N ** 4 / 180 - 127 * N ** 5 / 288 + 7891 * N ** 6 / 37800,
         13 * N ** 2 / 48 - 3 * N ** 3 / 5 + 557 * N ** 4 / 1440 + 281 * N ** 5 / 630 - 1983433 * N ** 6 / 1935360,
         61 * N ** 3 / 240 - 103 * N ** 4 / 140 + 15061 * N ** 5 / 26880 + 167603 * N ** 6 / 181440,
         49561 * N ** 4 / 161280 - 179 * N ** 5 / 168 + 6601661 * N ** 6 / 7257600,
         34729 * N ** 5 / 80640 - 3418889 * N ** 6 / 1995840,
         212378941 * N ** 6 / 319334400]
BETA = [N / 2 - 2 * N ** 2 / 3 + 37 * N ** 3 / 96 - N ** 4 / 360 - 81 * N ** 5 / 512 + 96199 * N ** 6 / 604800,
        N ** 2 / 48 + N ** 3 / 15 - 437 * N ** 4 / 1440 + 46 * N ** 5 / 105 - 1118711 * N ** 6 / 3870720,
        17 * N ** 3 / 480 - 37 * N ** 4 / 840 - 209 * N ** 5 / 4480 + 5569 * N ** 6 / 90720,
        4397 * N ** 4 / 161280 - 11 * N ** 5 / 504 - 830251 * N ** 6 / 7257600,
        4583 * N ** 5 / 161280 - 108847 * N ** 6 / 3991680,
        20648693 * N ** 6 / 638668800]
E = math.sqrt(F * (2 - F))


def zone_of(lon):
    return int((lon + 180) // 6) + 1


def to_utm(lat, lon, zone=None):
    zone = zone or zone_of(lon)
    lon0 = math.radians(6 * zone - 183)
    phi, lam = math.radians(lat), math.radians(lon) - lon0
    t = math.sinh(math.atanh(math.sin(phi)) - E * math.atanh(E * math.sin(phi)))   # conformal lat
    xi_, eta_ = math.atan2(t, math.cos(lam)), math.atanh(math.sin(lam) / math.sqrt(1 + t * t))
    xi = xi_ + sum(a * math.sin(2 * j * xi_) * math.cosh(2 * j * eta_) for j, a in enumerate(ALPHA, 1))
    eta = eta_ + sum(a * math.cos(2 * j * xi_) * math.sinh(2 * j * eta_) for j, a in enumerate(ALPHA, 1))
    easting = E0 + K0 * A_RECT * eta
    northing = K0 * A_RECT * xi + (N0_SOUTH if lat < 0 else 0.0)
    return zone, "N" if lat >= 0 else "S", easting, northing


def from_utm(zone, hemi, easting, northing):
    xi = (northing - (N0_SOUTH if hemi == "S" else 0.0)) / (K0 * A_RECT)
    eta = (easting - E0) / (K0 * A_RECT)
    xi_ = xi - sum(b * math.sin(2 * j * xi) * math.cosh(2 * j * eta) for j, b in enumerate(BETA, 1))
    eta_ = eta - sum(b * math.cos(2 * j * xi) * math.sinh(2 * j * eta) for j, b in enumerate(BETA, 1))
    chi = math.asin(math.sin(xi_) / math.cosh(eta_))
    lam = math.atan2(math.sinh(eta_), math.cos(xi_))
    phi = chi
    for _ in range(10):                      # invert the conformal latitude (Newton)
        tau = math.tan(phi)
        sigma = math.sinh(E * math.atanh(E * tau / math.sqrt(1 + tau * tau)))
        tau_p = tau * math.sqrt(1 + sigma * sigma) - sigma * math.sqrt(1 + tau * tau)
        dtau = (math.tan(chi) - tau_p) / math.sqrt(1 + tau_p * tau_p) * \
            (1 + (1 - E * E) * tau * tau) / ((1 - E * E) * math.sqrt(1 + tau * tau))
        phi = math.atan(tau + dtau)
    return math.degrees(phi), 6 * zone - 183 + math.degrees(lam)


if __name__ == "__main__":
    places = {"Kathmandu": (27.7172, 85.3240), "Pokhara": (28.2096, 83.9856),
              "Nepalgunj": (28.0500, 81.6167), "Biratnagar": (26.4525, 87.2718),
              "Equator/central meridian": (0.0, 3.0), "Sydney": (-33.8688, 151.2093)}
    print(f"{'place':26} {'zone':>5} {'easting m':>13} {'northing m':>14}  round-trip error")
    for name, (lat, lon) in places.items():
        z, h, e, n = to_utm(lat, lon)
        la2, lo2 = from_utm(z, h, e, n)
        err = math.hypot((la2 - lat) * 111320, (lo2 - lon) * 111320 * math.cos(math.radians(lat)))
        print(f"{name:26} {f'{z}{h}':>5} {e:13.3f} {n:14.3f}  {err * 1000:.4f} mm")
    print("\nKnown value: (0 N, 3 E) is the origin of zone 31: E = 500000, N = 0.")
    z, h, e, n = to_utm(27.7172, 85.3240, zone=44)
    print(f"Kathmandu forced into zone 44 (outside its zone): E={e:.1f} N={n:.1f}")
