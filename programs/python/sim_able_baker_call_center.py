# Course: CSC328 Simulation and Modeling
# Unit 3: Multiple-server queueing system - Banks' Able-Baker call center
# Two technicians: Able (faster) and Baker. A caller goes to Able if both
# are free, otherwise to whoever is free, otherwise waits for the first to
# finish. Builds the simulation table and compares the servers.
# Run: python3 sim_able_baker_call_center.py

import random

IAT = ([1, 2, 3, 4], [0.25, 0.40, 0.20, 0.15])
ABLE = ([2, 3, 4, 5], [0.30, 0.28, 0.25, 0.17])
BAKER = ([3, 4, 5, 6], [0.35, 0.25, 0.20, 0.20])


def draw(rng, dist):
    return rng.choices(dist[0], dist[1])[0]


def simulate(rng, callers, show=0):
    clock = 0
    able_free = baker_free = 0                  # time each server becomes free
    stats = {"wait": 0, "waited": 0, "able_busy": 0, "baker_busy": 0, "able_n": 0}
    if show:
        print(f"{'caller':>6} {'IAT':>4} {'arrive':>6} {'server':>6} {'begin':>6} "
              f"{'serv':>5} {'end':>5} {'wait':>5}")
    for c in range(1, callers + 1):
        iat = 0 if c == 1 else draw(rng, IAT)
        clock += iat
        if able_free <= clock:                  # Able idle (preferred)
            who = "Able"
        elif baker_free <= clock:
            who = "Baker"
        else:                                   # both busy: whoever finishes first
            who = "Able" if able_free <= baker_free else "Baker"
        if who == "Able":
            begin = max(clock, able_free)
            serv = draw(rng, ABLE)
            able_free = begin + serv
            stats["able_busy"] += serv
            stats["able_n"] += 1
        else:
            begin = max(clock, baker_free)
            serv = draw(rng, BAKER)
            baker_free = begin + serv
            stats["baker_busy"] += serv
        wait = begin - clock
        stats["wait"] += wait
        stats["waited"] += wait > 0
        if c <= show:
            print(f"{c:6} {iat:4} {clock:6} {who:>6} {begin:6} {serv:5} {begin + serv:5} {wait:5}")
    stats["end"] = max(able_free, baker_free)
    return stats


def main():
    rng = random.Random(5)
    s = simulate(rng, 100, show=12)
    n = 100
    print("... 100 callers\n")
    print(f"Able  utilisation : {s['able_busy'] / s['end']:.2f}  ({s['able_n']} callers)")
    print(f"Baker utilisation : {s['baker_busy'] / s['end']:.2f}  ({n - s['able_n']} callers)")
    print(f"Callers who waited: {s['waited']} of {n}")
    print(f"Average wait      : {s['wait'] / n:.2f} min "
          f"(of those who waited: {s['wait'] / max(s['waited'], 1):.2f} min)")

    waits = [simulate(random.Random(seed), 100)["wait"] / 100 for seed in range(400)]
    print(f"\nOver 400 replications of 100 callers: mean average wait = "
          f"{sum(waits) / len(waits):.2f} min, worst run = {max(waits):.2f} min")


if __name__ == "__main__":
    main()
