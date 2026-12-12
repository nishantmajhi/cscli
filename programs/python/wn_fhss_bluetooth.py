# Course: CSC331 Wireless Networking
# Unit 1: WLAN technologies - spread spectrum: frequency hopping (Bluetooth)
# Generates pseudo-random hop sequences over 79 channels (1600 hops/s) from
# each piconet's master address, measures how often independent piconets
# collide (vs the 1/79 theory), and shows adaptive frequency hopping (AFH)
# avoiding channels occupied by a Wi-Fi network.
# Run: python3 wn_fhss_bluetooth.py

import random

CHANNELS, HOPS_PER_S = 79, 1600
WIFI_CH6 = set(range(25, 47))              # Bluetooth channels overlapping Wi-Fi channel 6


def hop_sequence(master_addr, n, allowed=None):
    """Pseudo-random sequence seeded by the master's address (simplified)."""
    rng = random.Random(master_addr)
    allowed = sorted(allowed) if allowed else list(range(CHANNELS))
    return [allowed[rng.randrange(len(allowed))] for _ in range(n)]


if __name__ == "__main__":
    n = HOPS_PER_S * 10
    seqs = {addr: hop_sequence(addr, n) for addr in (0x1A2B3C, 0x4D5E6F, 0x778899, 0xABCDEF)}
    first = next(iter(seqs.values()))
    print("first 16 hops of piconet 0x1A2B3C (channel = 2402 + k MHz):", first[:16])
    print(f"dwell time per hop: {1e6 / HOPS_PER_S:.0f} us\n")

    addrs = list(seqs)
    for k in range(2, len(addrs) + 1):
        hits = sum(1 for t in range(n) if any(seqs[a][t] == seqs[addrs[0]][t] for a in addrs[1:k]))
        theory = 1 - (1 - 1 / CHANNELS) ** (k - 1)
        print(f"{k} piconets: piconet 1 collides in {hits / n:.3%} of slots (theory {theory:.3%})")

    wifi_hits = sum(1 for c in first if c in WIFI_CH6) / n
    afh = hop_sequence(0x1A2B3C, n, allowed=set(range(CHANNELS)) - WIFI_CH6)
    afh_hits = sum(1 for c in afh if c in WIFI_CH6) / n
    print(f"\nWi-Fi channel 6 occupies {len(WIFI_CH6)} Bluetooth channels:")
    print(f"  plain FHSS hops into Wi-Fi in {wifi_hits:.1%} of slots (theory {len(WIFI_CH6) / CHANNELS:.1%})")
    print(f"  AFH with {CHANNELS - len(WIFI_CH6)} good channels: {afh_hits:.1%} of slots")
    jam = sum(1 for c in first[:1600] if c == 40)
    print(f"\na narrowband jammer on channel 40 hits only {jam} of 1600 hops in one second -")
    print("frequency hopping spreads the signal so interference touches few packets.")
