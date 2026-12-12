# Course: CSC416 Network Security
# Unit 7: Distributed denial of service - SYN flooding and SYN cookies
# Simulates a server's half-open connection backlog under normal clients
# and a spoofed SYN flood; shows backlog exhaustion, detection by the
# ratio of SYNs to completed handshakes, and how SYN cookies (state
# encoded in the initial sequence number) keep serving legitimate clients.
# Run: python3 netsec_syn_flood_detection.py

import hashlib
import random

rng = random.Random(3)
BACKLOG, TIMEOUT = 128, 30          # half-open slots, seconds a slot is held
SECRET = b"server secret"


def syn_cookie(src, sport, t):
    """ISN = 5-bit time counter | 24-bit MAC of the 4-tuple and time (MSS bits omitted)."""
    mac = hashlib.sha256(SECRET + f"{src}:{sport}:{t // 64}".encode()).digest()
    return ((t // 64) % 32) << 24 | int.from_bytes(mac[:3], "big")


def check_cookie(src, sport, ack, now):
    for t in (now, now - 64):                    # accept the current and previous window
        if (ack - 1) == syn_cookie(src, sport, t):
            return True
    return False


def simulate(seconds=60, attack_from=20, attack_rate=500, cookies=False):
    half_open, served, refused, syns, acks = [], 0, 0, 0, 0
    log = []
    for now in range(seconds):
        half_open = [e for e in half_open if now - e < TIMEOUT]
        arrivals = [("client", 1)] * 20                         # 20 legit clients/s
        if now >= attack_from:
            arrivals += [("spoofed", 0)] * attack_rate
        rng.shuffle(arrivals)
        for kind, completes in arrivals:
            syns += 1
            if cookies and len(half_open) >= BACKLOG:
                # no state kept: reply SYN-ACK with a cookie, verify the ACK if it comes
                src, sport = f"10.0.{syns // 256 % 256}.{syns % 256}", 1024 + syns % 60000
                isn = syn_cookie(src, sport, now)       # sent in the SYN-ACK
                # a real client answers ACK = ISN + 1; a spoofed source never answers
                if completes and check_cookie(src, sport, isn + 1, now):
                    served += 1
                    acks += 1
                continue
            if len(half_open) >= BACKLOG:
                refused += kind == "client"
                continue
            if completes:
                served += 1
                acks += 1                               # handshake done: slot freed at once
            else:
                half_open.append(now)                   # spoofed source never ACKs
        ratio = syns / max(acks, 1)
        log.append((now, len(half_open), ratio))
        syns = acks = 0
    return served, refused, log


if __name__ == "__main__":
    for cookies in (False, True):
        served, refused, log = simulate(cookies=cookies)
        print(f"SYN cookies {'ON ' if cookies else 'OFF'}: legitimate served {served},"
              f" refused {refused}")
        for now, backlog, ratio in log[15:30:3]:
            alarm = "  <- ALERT: SYN/ACK ratio > 3" if ratio > 3 else ""
            print(f"   t={now:2}s backlog {backlog:3}/{BACKLOG}  SYN:ACK = {ratio:6.1f}{alarm}")
    print("\nWithout cookies the spoofed SYNs fill the backlog and real clients are refused.")
