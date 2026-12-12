# Course: CSC482 Geographical Information System
# Unit 2/5: Coordinate systems and distance measurement
# Computes the distance between places in Nepal and beyond with the
# haversine formula (sphere), the spherical law of cosines, an
# equirectangular approximation and Vincenty's inverse formula on the WGS84
# ellipsoid; also the initial bearing and the destination point.
# Run: python3 gis_geodesic_distance.py

import math

R = 6371.0088                          # mean Earth radius, km
A, F = 6378137.0, 1 / 298.257223563     # WGS84 ellipsoid
B = A * (1 - F)

PLACES = {"Kathmandu": (27.7172, 85.3240), "Pokhara": (28.2096, 83.9856),
          "Biratnagar": (26.4525, 87.2718), "Mt Everest": (27.9881, 86.9250),
          "Delhi": (28.6139, 77.2090), "London": (51.5074, -0.1278)}


def haversine(p, q):
    la1, lo1, la2, lo2 = map(math.radians, (*p, *q))
    a = math.sin((la2 - la1) / 2) ** 2 + math.cos(la1) * math.cos(la2) * math.sin((lo2 - lo1) / 2) ** 2
    return 2 * R * math.asin(math.sqrt(a))


def cosine_law(p, q):
    la1, lo1, la2, lo2 = map(math.radians, (*p, *q))
    c = math.sin(la1) * math.sin(la2) + math.cos(la1) * math.cos(la2) * math.cos(lo2 - lo1)
    return R * math.acos(max(-1.0, min(1.0, c)))


def equirectangular(p, q):
    la1, lo1, la2, lo2 = map(math.radians, (*p, *q))
    x = (lo2 - lo1) * math.cos((la1 + la2) / 2)
    return R * math.hypot(x, la2 - la1)


def vincenty(p, q, iterations=200):
    """Distance on the WGS84 ellipsoid in km (Vincenty 1975 inverse problem)."""
    L = math.radians(q[1] - p[1])
    U1 = math.atan((1 - F) * math.tan(math.radians(p[0])))
    U2 = math.atan((1 - F) * math.tan(math.radians(q[0])))
    sU1, cU1, sU2, cU2 = math.sin(U1), math.cos(U1), math.sin(U2), math.cos(U2)
    lam = L
    for _ in range(iterations):
        sl, cl = math.sin(lam), math.cos(lam)
        s_sig = math.hypot(cU2 * sl, cU1 * sU2 - sU1 * cU2 * cl)
        if s_sig == 0:
            return 0.0
        c_sig = sU1 * sU2 + cU1 * cU2 * cl
        sig = math.atan2(s_sig, c_sig)
        s_alpha = cU1 * cU2 * sl / s_sig
        c2_alpha = 1 - s_alpha ** 2
        c2sm = c_sig - 2 * sU1 * sU2 / c2_alpha if c2_alpha else 0.0
        C = F / 16 * c2_alpha * (4 + F * (4 - 3 * c2_alpha))
        lam_prev = lam
        lam = L + (1 - C) * F * s_alpha * (sig + C * s_sig * (c2sm + C * c_sig * (-1 + 2 * c2sm ** 2)))
        if abs(lam - lam_prev) < 1e-12:
            break
    u2 = c2_alpha * (A * A - B * B) / (B * B)
    Ak = 1 + u2 / 16384 * (4096 + u2 * (-768 + u2 * (320 - 175 * u2)))
    Bk = u2 / 1024 * (256 + u2 * (-128 + u2 * (74 - 47 * u2)))
    d_sig = Bk * s_sig * (c2sm + Bk / 4 * (c_sig * (-1 + 2 * c2sm ** 2) -
                                          Bk / 6 * c2sm * (-3 + 4 * s_sig ** 2) * (-3 + 4 * c2sm ** 2)))
    return B * Ak * (sig - d_sig) / 1000


def bearing(p, q):
    la1, lo1, la2, lo2 = map(math.radians, (*p, *q))
    y = math.sin(lo2 - lo1) * math.cos(la2)
    x = math.cos(la1) * math.sin(la2) - math.sin(la1) * math.cos(la2) * math.cos(lo2 - lo1)
    return (math.degrees(math.atan2(y, x)) + 360) % 360


def destination(p, brg, dist_km):
    la1, lo1, b = math.radians(p[0]), math.radians(p[1]), math.radians(brg)
    d = dist_km / R
    la2 = math.asin(math.sin(la1) * math.cos(d) + math.cos(la1) * math.sin(d) * math.cos(b))
    lo2 = lo1 + math.atan2(math.sin(b) * math.sin(d) * math.cos(la1),
                           math.cos(d) - math.sin(la1) * math.sin(la2))
    return math.degrees(la2), (math.degrees(lo2) + 540) % 360 - 180


if __name__ == "__main__":
    ktm = PLACES["Kathmandu"]
    print(f"{'from Kathmandu to':17} {'haversine':>10} {'cos law':>10} {'equirect':>10} "
          f"{'Vincenty':>10} {'bearing':>8}")
    for name, p in PLACES.items():
        if name == "Kathmandu":
            continue
        print(f"{name:17} {haversine(ktm, p):10.2f} {cosine_law(ktm, p):10.2f} "
              f"{equirectangular(ktm, p):10.2f} {vincenty(ktm, p):10.2f} {bearing(ktm, p):7.1f}d")
    # check against the published Vincenty test: Flinders Peak -> Buninyong = 54972.271 m
    fp, bu = (-37.95103342, 144.42486789), (-37.65282114, 143.92649554)
    print(f"\nVincenty check Flinders Peak-Buninyong: {vincenty(fp, bu) * 1000:.3f} m (published 54972.271 m)")
    dest = destination(ktm, bearing(ktm, PLACES["Pokhara"]), haversine(ktm, PLACES["Pokhara"]))
    print(f"destination from Kathmandu along the bearing to Pokhara: ({dest[0]:.4f}, {dest[1]:.4f})"
          f" = Pokhara {PLACES['Pokhara']}")
