# Course: CSC331 Wireless Networking
# Unit 1/3: WLAN technologies and multiple access - IEEE 802.11 DCF (lab 2)
# Slot-level simulation of CSMA/CA with binary exponential backoff for n
# saturated Wi-Fi stations: collision probability, throughput and access
# delay versus the number of stations, compared with Bianchi's analytical
# model (fixed-point solution for tau and p).
# Run: python3 wn_csma_ca_dcf.py

import random

SLOT, SIFS, DIFS = 9e-6, 16e-6, 34e-6          # 802.11a/g/n timing (s)
RATE, PAYLOAD, HDR = 54e6, 1500 * 8, 400       # bit/s, bits, MAC+PHY header bits
ACK = 14 * 8 / 6e6 + 20e-6
CW_MIN, M = 16, 6                               # CWmin, max backoff stage (CWmax = 1024)
T_SUCC = (HDR + PAYLOAD) / RATE + SIFS + ACK + DIFS
T_COLL = (HDR + PAYLOAD) / RATE + DIFS


def simulate(n, slots=200000, seed=1):
    rng = random.Random(seed)
    stage = [0] * n
    counter = [rng.randrange(CW_MIN) for _ in range(n)]
    time = succ = coll = 0
    tx_attempts = 0
    s = 0
    while s < slots:
        ready = [i for i in range(n) if counter[i] == 0]
        if not ready:                           # idle slot: everyone counts down
            counter = [c - 1 for c in counter]
            time += SLOT
        elif len(ready) == 1:
            succ += 1
            time += T_SUCC
            i = ready[0]
            stage[i] = 0
            counter[i] = rng.randrange(CW_MIN)
        else:
            coll += 1
            time += T_COLL
            for i in ready:                     # double the contention window
                stage[i] = min(stage[i] + 1, M)
                counter[i] = rng.randrange(CW_MIN * 2 ** stage[i])
        tx_attempts += len(ready)
        s += 1
    p_coll = 1 - succ / max(1, tx_attempts)     # fraction of transmitted frames that collide
    return succ * PAYLOAD / time / 1e6, p_coll, time / max(succ, 1) * n * 1000


def bianchi(n):
    """Solve tau = 2(1-2p) / ((1-2p)(W+1) + pW(1-(2p)^m)), p = 1-(1-tau)^(n-1)."""
    W, p = CW_MIN, 0.1
    for _ in range(2000):
        tau = 2 * (1 - 2 * p) / ((1 - 2 * p) * (W + 1) + p * W * (1 - (2 * p) ** M))
        p = 0.5 * p + 0.5 * (1 - (1 - tau) ** (n - 1))
    ptr = 1 - (1 - tau) ** n
    ps = n * tau * (1 - tau) ** (n - 1) / ptr
    s = ps * ptr * PAYLOAD / ((1 - ptr) * SLOT + ptr * ps * T_SUCC + ptr * (1 - ps) * T_COLL)
    return s / 1e6, p


if __name__ == "__main__":
    print(f"802.11 DCF, {RATE / 1e6:.0f} Mbit/s PHY, 1500-byte frames, CWmin {CW_MIN}, CWmax {CW_MIN * 2 ** M}")
    print(f"{'stations':>8} {'sim Mbit/s':>11} {'Bianchi':>8} {'sim p_coll':>11} {'Bianchi p':>10} "
          f"{'access delay ms':>16}")
    for n in (1, 2, 5, 10, 20, 50):
        thr, p, delay = simulate(n)
        bt, bp = bianchi(n)
        print(f"{n:8d} {thr:11.2f} {bt:8.2f} {p:11.3f} {bp:10.3f} {delay:16.2f}")
    print("\nEven one station gets far below 54 Mbit/s (DIFS, backoff, ACK overhead);")
    print("with more stations collisions grow and per-station delay rises sharply.")
