# Course: CSC327 Cryptography
# Unit 7: Malicious Logic - Worm propagation (epidemic model simulation)
# Simulates a random-scanning worm on a network of hosts (susceptible,
# infected, patched) and compares with the logistic SI model; prints an
# ASCII chart of infected hosts over time. Purely a numerical model.
# Run: python3 crypto_worm_propagation.py

import random


def simulate(n_hosts, vulnerable_frac, scan_rate, patch_rate, steps, rng):
    vulnerable = set(rng.sample(range(n_hosts), int(n_hosts * vulnerable_frac)))
    infected = {next(iter(vulnerable))}
    patched = set()
    history = []
    for t in range(steps):
        new = set()
        for _ in range(len(infected) * scan_rate):        # each infected host scans random IPs
            target = rng.randrange(n_hosts)
            if target in vulnerable and target not in infected and target not in patched:
                new.add(target)
        infected |= new
        # administrators patch some infected/vulnerable hosts
        for h in list(infected):
            if rng.random() < patch_rate:
                infected.discard(h)
                patched.add(h)
        history.append((t, len(infected), len(patched)))
    return history, len(vulnerable)


def main():
    rng = random.Random(2001)
    hist, nv = simulate(10000, 0.3, 4, 0.0, 30, rng)
    print("Random-scanning worm, 10000 hosts, 3000 vulnerable, 4 scans/step, no patching")
    for t, inf, _ in hist[::2]:
        print(f"  t={t:2d} {inf:5d} " + "#" * (inf * 60 // nv))

    # logistic SI model: dI/dt = beta * I * (1 - I/N)
    beta, N, I = 4 * 0.3, 3000, 1.0
    print("\nLogistic model dI/dt = beta I (1 - I/N), beta = 1.2:")
    for t in range(0, 30, 2):
        print(f"  t={t:2d} {I:7.1f}")
        for _ in range(2 * 100):
            I += 0.01 * beta * I * (1 - I / N)

    hist, nv = simulate(10000, 0.3, 4, 0.15, 30, random.Random(2001))
    print("\nSame worm with 15% of infected hosts cleaned/patched per step:")
    for t, inf, pat in hist[::3]:
        print(f"  t={t:2d} infected {inf:5d} patched {pat:5d} " + "#" * (inf * 60 // nv))


if __name__ == "__main__":
    main()
