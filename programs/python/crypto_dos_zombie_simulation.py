# Course: CSC327 Cryptography
# Unit 7: Malicious Logic - zombies (botnet) and Denial of Service attacks
# A server with a fixed capacity serves legitimate clients; at t = 10 a
# botnet of zombies floods it (DDoS). Compares no defence, per-source rate
# limiting with blacklisting, and a "low and slow" botnet that evades it.
# Run: python3 crypto_dos_zombie_simulation.py

import random
from collections import Counter

CAPACITY = 100          # requests the server can handle per second
LEGIT_CLIENTS = 40      # each sends one request per second (90% of the time)
RATE_LIMIT = 3          # defence: more than this per second -> blacklisted


def simulate(title, zombies, per_zombie, defend, seed=3):
    rng = random.Random(seed)
    blacklist = set()
    print(title)
    print(f"{'t':>4} {'arriving':>8} {'legit served':>13}  {'blacklisted':>11}")
    for t in range(0, 20, 2):
        requests = ["client%d" % c for c in range(LEGIT_CLIENTS) if rng.random() < 0.9]
        if t >= 10:                                      # attacker gives the command
            for z in range(zombies):
                requests += ["zombie%d" % z] * rng.randint(*per_zombie)
        rng.shuffle(requests)
        if defend:
            counts = Counter(requests)
            blacklist |= {src for src, n in counts.items() if n > RATE_LIMIT}
            requests = [r for r in requests if r not in blacklist]
        sent = sum(r.startswith("client") for r in requests)
        served = requests[:CAPACITY]                     # the rest is dropped
        ok = sum(r.startswith("client") for r in served)
        bar = "#" * (ok * 30 // max(sent, 1))
        print(f"{t:4} {len(requests):8} {ok:6}/{sent:<6} {len(blacklist):11}  {bar}")
    print()


def main():
    print("Botnet: malware turns many machines into zombies which later flood")
    print("a victim on command. The attack starts at t = 10.\n")
    simulate("1. 300 zombies x 3-7 req/s, no defence", 300, (3, 7), False)
    simulate("2. same attack, rate limiting + blacklist", 300, (3, 7), True)
    simulate("3. 2000 zombies x 1 req/s (low and slow), rate limiting", 2000, (1, 1), True)
    print("Per-source limits stop heavy sources, but a large botnet whose zombies")
    print("each look like normal users still exhausts capacity: real defences")
    print("filter upstream (ISP, scrubbing centres) or add capacity (CDN).")


if __name__ == "__main__":
    main()
