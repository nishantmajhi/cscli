# Course: CSC331 Wireless Networking
# Unit 7: 4G technologies - multicarrier (OFDMA) resource scheduling
# Users with different, time-varying channel quality share the resource
# blocks of an LTE-like cell. Compares round robin, max carrier-to-
# interference (max rate) and proportional fair scheduling: total cell
# throughput, per-user throughput and Jain's fairness index.
# Run: python3 wn_ofdma_scheduler.py

import math
import random

USERS = {"near": 20.0, "mid1": 10.0, "mid2": 8.0, "edge1": 2.0, "edge2": 0.0}   # mean SNR dB
RB_PER_TTI, TTIS, RB_BW = 25, 3000, 180e3


def rate(snr_db):
    """Shannon rate of one 180 kHz resource block, capped at 64-QAM-like efficiency."""
    return RB_BW * min(5.5, math.log2(1 + 10 ** (snr_db / 10))) * 0.75   # bit/s


def simulate(policy, seed=3):
    rng = random.Random(seed)
    names = list(USERS)
    avg = {u: 1e3 for u in names}                       # PF moving-average throughput
    total = {u: 0.0 for u in names}
    rr = 0
    for _ in range(TTIS):
        for _ in range(RB_PER_TTI):
            # Rayleigh-like fading per RB: exponential power around the mean SNR
            inst = {u: rate(USERS[u] + 10 * math.log10(rng.expovariate(1.0))) for u in names}
            if policy == "round robin":
                u = names[rr % len(names)]
                rr += 1
            elif policy == "max C/I":
                u = max(names, key=lambda x: inst[x])
            else:                                       # proportional fair
                u = max(names, key=lambda x: inst[x] / avg[x])
            total[u] += inst[u] * 1e-3                  # bits in a 1 ms TTI
            for x in names:                             # update PF averages (tc = 100 RBs)
                avg[x] = 0.99 * avg[x] + 0.01 * (inst[x] if x == u else 0.0)
    secs = TTIS * 1e-3
    return {u: total[u] / secs / 1e6 for u in names}


def jain(xs):
    return sum(xs) ** 2 / (len(xs) * sum(x * x for x in xs))


if __name__ == "__main__":
    print(f"{RB_PER_TTI} RBs per 1 ms TTI, users' mean SNR: {USERS}\n")
    print(f"{'scheduler':18} {'cell Mbit/s':>11} " + " ".join(f"{u:>7}" for u in USERS) + f" {'Jain':>6}")
    for p in ("round robin", "max C/I", "proportional fair"):
        thr = simulate(p)
        print(f"{p:18} {sum(thr.values()):11.2f} " + " ".join(f"{thr[u]:7.2f}" for u in USERS)
              + f" {jain(list(thr.values())):6.3f}")
    print("\nmax C/I maximizes cell throughput but starves cell-edge users; round robin is")
    print("fair in time but ignores fading; proportional fair exploits each user's good")
    print("moments (multi-user diversity) while keeping everyone served.")
