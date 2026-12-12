# Course: CSC482 Geographical Information System
# Unit 4: Integration of GNSS data into GIS
# Parses NMEA 0183 sentences from a GPS receiver (GGA, RMC, GSA): verifies
# the XOR checksum, converts ddmm.mmmm to decimal degrees, reads fix
# quality, satellites, HDOP, speed and course, then turns the track into
# GIS features (points with attributes, total track length).
# Run: python3 gis_nmea_gps_parser.py

import math
from functools import reduce


def checksum(body):
    return format(reduce(lambda a, ch: a ^ ord(ch), body, 0), "02X")


def make(body):
    return f"${body}*{checksum(body)}"


LOG = [make("GPGGA,061530.00,2742.4560,N,08519.4320,E,1,08,0.9,1335.2,M,-41.5,M,,"),
       make("GPRMC,061530.00,A,2742.4560,N,08519.4320,E,3.2,45.0,091226,,,A"),
       make("GPGSA,A,3,02,05,12,15,18,21,24,29,,,,,1.6,0.9,1.3"),
       make("GPGGA,061540.00,2742.4610,N,08519.4405,E,1,09,0.8,1336.0,M,-41.5,M,,"),
       make("GPGGA,061550.00,2742.4680,N,08519.4480,E,2,10,0.7,1336.4,M,-41.5,M,,"),
       "$GPGGA,061600.00,2742.4750,N,08519.4550,E,1,09,0.8,1337.0,M,-41.5,M,,*00",   # corrupt
       make("GPGGA,061610.00,2742.4820,N,08519.4630,E,1,09,0.8,1337.5,M,-41.5,M,,")]


def dm_to_deg(value, hemi):
    d = int(float(value) // 100)
    deg = d + (float(value) - d * 100) / 60
    deg = round(deg, 7)
    return -deg if hemi in "SW" else deg


def parse(sentence):
    if not sentence.startswith("$") or "*" not in sentence:
        return None, "not NMEA"
    body, cs = sentence[1:].split("*")
    if checksum(body) != cs.upper():
        return None, f"bad checksum (got {cs}, computed {checksum(body)})"
    f = body.split(",")
    kind = f[0][2:]
    if kind == "GGA":
        return {"type": "GGA", "time": f[1], "lat": dm_to_deg(f[2], f[3]), "lon": dm_to_deg(f[4], f[5]),
                "fix": {"0": "invalid", "1": "GPS", "2": "DGPS"}.get(f[6], f[6]), "sats": int(f[7]),
                "hdop": float(f[8]), "alt": float(f[9])}, "ok"
    if kind == "RMC":
        return {"type": "RMC", "time": f[1], "status": f[2], "lat": dm_to_deg(f[3], f[4]),
                "lon": dm_to_deg(f[5], f[6]), "speed_kmh": round(float(f[7]) * 1.852, 2),
                "course": float(f[8]), "date": f[9]}, "ok"
    if kind == "GSA":
        return {"type": "GSA", "mode": f[2] + "D fix", "prns": [p for p in f[3:15] if p],
                "pdop": float(f[15]), "hdop": float(f[16]), "vdop": float(f[17])}, "ok"
    return None, f"unsupported {kind}"


if __name__ == "__main__":
    track = []
    for s in LOG:
        rec, status = parse(s)
        print(s)
        print(f"   -> {status}: {rec}" if rec else f"   -> rejected: {status}")
        if rec and rec["type"] == "GGA":
            track.append(rec)
    length = sum(6371008.8 * math.radians(1) * math.hypot(b["lat"] - a["lat"],
                 (b["lon"] - a["lon"]) * math.cos(math.radians(a["lat"])))
                 for a, b in zip(track, track[1:]))
    print(f"\nGIS point features from GGA fixes: {len(track)}; track length {length:.1f} m")
    for p in track:
        print(f"   POINT ({p['lon']:.6f} {p['lat']:.6f})  time={p['time']} alt={p['alt']} m "
              f"sats={p['sats']} fix={p['fix']}")
