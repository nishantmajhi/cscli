# Course: CSC331 Wireless Networking
# Unit 7: 5G vision and wireless network virtualization (network slicing)
# One physical base station with 100 resource blocks per TTI is shared by
# three virtual networks (slices): eMBB (broadband), URLLC (low latency)
# and mMTC (IoT). Compares static partitioning with dynamic sharing that
# guarantees each slice's minimum and lends idle blocks to others, and
# reports throughput, URLLC latency and utilization.
# Run: python3 wn_network_slicing.py

import random

RBS, TTI_MS, TTIS = 100, 1.0, 2000
SLICES = {  # minimum share, bits per RB, demand generator
    "eMBB":  {"min": 50, "bits": 600},
    "URLLC": {"min": 20, "bits": 300},
    "mMTC":  {"min": 30, "bits": 100},
}


def demand(rng, t):
    """RBs each slice wants in this TTI."""
    embb = 90 if (t // 300) % 2 == 0 else 30                      # busy and quiet periods
    urllc = 25 if rng.random() < 0.15 else 2                       # bursty alarms
    mmtc = rng.randint(5, 15)
    return {"eMBB": embb, "URLLC": urllc, "mMTC": mmtc}


def simulate(policy, seed=5):
    rng = random.Random(seed)
    served = {s: 0 for s in SLICES}
    backlog_urllc, waits, used = 0, [], 0
    for t in range(TTIS):
        want = demand(rng, t)
        want["URLLC"] += backlog_urllc
        if policy == "static":
            alloc = {s: min(want[s], SLICES[s]["min"]) for s in SLICES}
        else:
            # 1) guarantee: each slice gets up to its minimum, URLLC first
            alloc = {s: min(want[s], SLICES[s]["min"]) for s in ("URLLC", "eMBB", "mMTC")}
            spare = RBS - sum(alloc.values())
            for s in ("URLLC", "eMBB", "mMTC"):                # 2) lend idle RBs by priority
                extra = min(spare, want[s] - alloc[s])
                alloc[s] += extra
                spare -= extra
        backlog_urllc = want["URLLC"] - alloc["URLLC"]
        if want["URLLC"]:
            waits.append(TTI_MS * (1 + backlog_urllc / max(1, alloc["URLLC"])))
        for s in SLICES:
            served[s] += alloc[s] * SLICES[s]["bits"]
        used += sum(alloc.values())
    secs = TTIS * TTI_MS / 1000
    thr = {s: served[s] / secs / 1e6 for s in SLICES}
    return thr, sum(waits) / len(waits), max(waits), used / (RBS * TTIS)


if __name__ == "__main__":
    print(f"{RBS} resource blocks per {TTI_MS} ms TTI shared by three slices\n")
    print(f"{'policy':16} {'eMBB Mbit/s':>11} {'URLLC Mbit/s':>12} {'mMTC Mbit/s':>11} "
          f"{'URLLC mean/max ms':>18} {'RB utilization':>15}")
    for p in ("static", "dynamic sharing"):
        thr, mean_w, max_w, util = simulate(p)
        print(f"{p:16} {thr['eMBB']:11.1f} {thr['URLLC']:12.2f} {thr['mMTC']:11.2f} "
              f"{mean_w:8.2f}/{max_w:<8.2f} {util:14.0%}")
    print("\nStatic slices waste blocks that another slice could use; dynamic sharing keeps")
    print("the isolation guarantees (minimum RBs) while raising utilization and throughput.")
