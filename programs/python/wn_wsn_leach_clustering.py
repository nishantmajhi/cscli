# Course: CSC331 Wireless Networking
# Unit 7: Wireless sensor networks (lab 7: IoT/WSN)
# Compares direct transmission to the base station with the LEACH
# clustering protocol (rotating cluster heads, threshold T(n)) under the
# first-order radio energy model (E_elec, eps_amp d^2). Prints rounds until
# the first and half of the nodes die, and the energy left over time.
# Run: python3 wn_wsn_leach_clustering.py

import math
import random

N, AREA, BS = 100, 100.0, (50.0, 175.0)        # nodes in 100x100 m, base station outside
E0, E_ELEC, E_AMP, E_DA = 0.5, 50e-9, 100e-12, 5e-9    # J, J/bit, J/bit/m^2, J/bit aggregation
BITS, P_CH = 2000, 0.05


def tx(bits, d):
    return bits * (E_ELEC + E_AMP * d * d)


def rx(bits):
    return bits * E_ELEC


def run(protocol, seed=7, max_rounds=3000):
    rng = random.Random(seed)
    nodes = [(rng.uniform(0, AREA), rng.uniform(0, AREA)) for _ in range(N)]
    energy = [E0] * N
    last_ch = [-10 ** 9] * N
    first_dead = half_dead = None
    trace = {}
    for r in range(max_rounds):
        alive = [i for i in range(N) if energy[i] > 0]
        if len(alive) <= N // 2 and half_dead is None:
            half_dead = r
            break
        if len(alive) < N and first_dead is None:
            first_dead = r
        if protocol == "direct":
            for i in alive:
                energy[i] -= tx(BITS, math.dist(nodes[i], BS))
        else:
            epoch = round(1 / P_CH)
            th = P_CH / (1 - P_CH * (r % epoch))           # LEACH threshold T(n)
            heads = [i for i in alive if r - last_ch[i] >= epoch and rng.random() < th]
            if not heads:
                heads = [min(alive, key=lambda i: math.dist(nodes[i], BS))]
            for h in heads:
                last_ch[h] = r
            members = {h: [] for h in heads}
            for i in alive:
                if i not in members:
                    h = min(heads, key=lambda h: math.dist(nodes[i], nodes[h]))
                    members[h].append(i)
                    energy[i] -= tx(BITS, math.dist(nodes[i], nodes[h]))
            for h, ms in members.items():
                energy[h] -= rx(BITS) * len(ms) + E_DA * BITS * (len(ms) + 1)
                energy[h] -= tx(BITS, math.dist(nodes[h], BS))  # one aggregated packet
        energy = [max(0.0, e) for e in energy]
        if r % 50 == 0:
            trace[r] = sum(energy)
    return first_dead, half_dead, trace


if __name__ == "__main__":
    print(f"{N} sensors, {E0} J each, {BITS}-bit packets, base station at {BS}\n")
    results = {p: run(p) for p in ("direct", "LEACH")}
    for p, (fd, hd, _) in results.items():
        print(f"{p:7}: first node dies in round {fd}, half the nodes dead by round {hd}")
    print("\nresidual network energy (J):")
    rounds = sorted(set(results["direct"][2]) | set(results["LEACH"][2]))
    for r in rounds:
        d = results["direct"][2].get(r)
        lch = results["LEACH"][2].get(r)
        fmt = lambda v: f"{v:6.1f}" if v is not None else "   ---"
        print(f"  round {r:5d}: direct {fmt(d)}  LEACH {fmt(lch)}")
    print("\nLEACH spreads the expensive long-range transmission over rotating cluster")
    print("heads and aggregates data, so the network lives several times longer.")
