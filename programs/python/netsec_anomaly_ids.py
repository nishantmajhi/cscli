# Course: CSC416 Network Security
# Unit 7: Intrusion detection - anomaly-based network IDS
# Learns a per-host traffic profile (connections per minute, bytes out,
# distinct destination ports) from a week of normal flow records, then
# flags minutes that deviate more than 3 standard deviations, and detects
# port scans (many distinct ports) and possible data exfiltration.
# Run: python3 netsec_anomaly_ids.py

import random
from statistics import mean, pstdev

rng = random.Random(77)


def normal_minute():
    return {"conns": max(0, round(rng.gauss(20, 4))), "bytes_out": max(0, rng.gauss(50_000, 9_000)),
            "ports": max(1, round(rng.gauss(4, 1)))}


TRAINING = [normal_minute() for _ in range(7 * 24 * 6)]      # a week, sampled every 10 min
TEST = [normal_minute() for _ in range(10)]
TEST[3] = {"conns": 400, "bytes_out": 52_000, "ports": 380}    # port scan from this host
TEST[6] = {"conns": 22, "bytes_out": 2_400_000, "ports": 3}    # exfiltration
TEST[8] = {"conns": 29, "bytes_out": 61_000, "ports": 6}       # busy but normal


def profile(data):
    return {k: (mean(d[k] for d in data), pstdev(d[k] for d in data)) for k in data[0]}


if __name__ == "__main__":
    prof = profile(TRAINING)
    print("Learned profile (mean, standard deviation):")
    for k, (m, s) in prof.items():
        print(f"   {k:10} {m:12.1f} {s:10.1f}")
    print("\nMonitoring:")
    false_alarms = 0
    for i, d in enumerate(TEST):
        z = {k: (d[k] - m) / s for k, (m, s) in prof.items()}
        flags = [k for k, v in z.items() if abs(v) > 3]
        label = ""
        if "ports" in flags and "conns" in flags:
            label = "PORT SCAN"
        elif "bytes_out" in flags:
            label = "POSSIBLE EXFILTRATION"
        elif flags:
            label = "ANOMALY"
        print(f"   minute {i}: conns {d['conns']:4} bytes {d['bytes_out']:10.0f} ports {d['ports']:4}"
              f"  z=({z['conns']:6.1f},{z['bytes_out']:6.1f},{z['ports']:6.1f})  {label}")
    over = sum(1 for d in TRAINING if any(abs((d[k] - m) / s) > 3 for k, (m, s) in prof.items()))
    print(f"\nOn the training week {over}/{len(TRAINING)} minutes exceed 3 sigma"
          " (expected false-alarm rate of this threshold).")
