# Course: CSC331 Wireless Networking
# Unit 1/3: WLAN medium access - hidden and exposed terminals, RTS/CTS
# Stations A and C both send to B but cannot hear each other (hidden
# terminals), so carrier sensing never stops them. A slotted simulation
# compares basic access with the RTS/CTS handshake, where B's CTS sets the
# network allocation vector (NAV) at the hidden station. Reports delivered
# frames, collisions and goodput for several loads.
# Run: python3 wn_hidden_terminal_rts_cts.py

import random

DATA, RTS, CTS = 20, 1, 1                    # frame lengths in slots


def simulate(p, rts_cts, slots=100000, seed=2):
    rng = random.Random(seed)
    free_at = {"A": 0, "C": 0}               # station may start a new attempt from this slot
    nav = {"A": 0, "C": 0}                   # silenced by a CTS until this slot
    on_air = []                              # (sender, start, end, kind) heard at B
    ok = coll = 0
    for t in range(slots):
        starters = [s for s in ("A", "C")
                    if free_at[s] <= t and nav[s] <= t and rng.random() < p]
        for s in starters:
            other = "C" if s == "A" else "A"
            first = RTS if rts_cts else DATA                 # first frame sent
            end_first = t + first
            # collision at B if the hidden station's frame overlaps ours
            clash = [f for f in on_air if f[0] == other and f[1] < end_first and f[2] > t]
            if clash:
                coll += 1
                for f in clash:
                    if f[3] == "DATA":           # the other station's data is lost too
                        ok -= 1
                        coll += 1
                        on_air[on_air.index(f)] = f[:3] + ("LOST",)
                    elif f[3] == "RTS":          # its RTS is lost: B sends no CTS
                        ok -= 1
                        coll += 1
                        nav[s] = t
                        on_air = [g for g in on_air if not (g[0] == other and g[3] == "DATA")]
                        free_at[other] = f[2] + rng.randrange(1, 32)
                on_air.append((s, t, end_first, "LOST"))
                free_at[s] = end_first + rng.randrange(1, 32)   # back off and retry
                continue
            if rts_cts:
                end = end_first + CTS + DATA
                nav[other] = end                 # B's CTS silences the hidden station
                on_air.append((s, t, end_first, "RTS"))
                on_air.append((s, end_first + CTS, end, "DATA"))
            else:
                end = end_first
                on_air.append((s, t, end, "DATA"))
            ok += 1
            free_at[s] = end + rng.randrange(1, 16)
        on_air = [f for f in on_air if f[2] > t - DATA]          # forget old frames
    return ok, coll, ok * DATA / slots


if __name__ == "__main__":
    print("A -> B <- C, A and C hidden from each other; 20-slot data, 1-slot RTS/CTS\n")
    print(f"{'attempt p':>9} | {'basic ok':>8} {'coll':>5} {'goodput':>8} | "
          f"{'RTS/CTS ok':>10} {'coll':>5} {'goodput':>8}")
    for p in (0.002, 0.01, 0.03, 0.1):
        b = simulate(p, False)
        r = simulate(p, True)
        print(f"{p:9.3f} | {b[0]:8d} {b[1]:5d} {b[2]:8.2f} | {r[0]:10d} {r[1]:5d} {r[2]:8.2f}")
    print("\nWithout RTS/CTS overlapping 20-slot data frames at B destroy each other;")
    print("with it only short RTS frames can collide and the CTS reserves the channel.")
    print("Exposed terminal: a station that hears an RTS but not the matching CTS may")
    print("still send, because it cannot disturb that far-away receiver.")
