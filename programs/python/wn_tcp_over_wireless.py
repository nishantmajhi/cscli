# Course: CSC331 Wireless Networking
# Unit 6: Classical TCP improvements - Mobile TCP, time-out freezing,
# selective retransmission
# Simulates a TCP Reno-like sender over a wireless link with random bit-
# error losses and a 1.5 s handoff blackout. Standard TCP treats every loss
# as congestion; time-out freezing (M-TCP/Freeze-TCP) keeps the window
# across the disconnection; selective retransmission (SACK) resends only
# the lost segments. Reports throughput and retransmissions.
# Run: python3 wn_tcp_over_wireless.py

import random

RTT, SEGMENTS, LOSS = 0.1, 3000, 0.01
BLACKOUT = (2.0, 3.5)                          # handoff: no connectivity


def simulate(freeze=False, sack=False, wireless_aware=False, seed=3):
    rng = random.Random(seed)
    cwnd, ssthresh, t, sent_ok, retx, rto_events = 1.0, 64.0, 0.0, 0, 0, 0
    rto = 1.0
    while sent_ok < SEGMENTS and t < 120:
        if BLACKOUT[0] <= t < BLACKOUT[1]:
            if freeze:                         # receiver advertised zero window: freeze
                t = BLACKOUT[1]
                continue
            # timer expires during blackout: back off, collapse window
            t += rto
            rto = min(rto * 2, 8.0)
            ssthresh, cwnd = max(cwnd / 2, 2), 1.0
            rto_events += 1
            continue
        rto = 1.0
        window = int(cwnd)
        losses = sum(rng.random() < LOSS for _ in range(window))
        delivered = window - losses
        if losses == 0:
            sent_ok += window
            cwnd = cwnd * 2 if cwnd < ssthresh else cwnd + 1
            cwnd = min(cwnd, 64)
        else:
            if sack:                           # resend only the lost segments
                sent_ok += delivered
                retx += losses
            else:                              # go-back-N style: resend the rest of window
                first_loss = rng.randrange(window)
                sent_ok += first_loss
                retx += window - first_loss
            if not wireless_aware:             # loss interpreted as congestion
                ssthresh = max(cwnd / 2, 2)
                cwnd = ssthresh
        t += RTT
    return SEGMENTS * 1460 * 8 / t / 1e6, retx, rto_events, t


if __name__ == "__main__":
    print(f"{SEGMENTS} segments of 1460 B, RTT {RTT * 1000:.0f} ms, random loss {LOSS:.0%}, "
          f"handoff blackout {BLACKOUT[0]}-{BLACKOUT[1]} s\n")
    print(f"{'variant':38} {'Mbit/s':>7} {'retx':>5} {'RTOs':>5} {'time s':>7}")
    for name, kw in (("standard TCP (Reno-like, go-back-N)", {}),
                     ("+ selective retransmission (SACK)", {"sack": True}),
                     ("+ time-out freezing during handoff", {"sack": True, "freeze": True}),
                     ("+ loss not treated as congestion", {"sack": True, "freeze": True,
                                                           "wireless_aware": True})):
        mbps, retx, rtos, t = simulate(**kw)
        print(f"{name:38} {mbps:7.2f} {retx:5d} {rtos:5d} {t:7.1f}")
    print("\nWireless losses are not congestion: hiding them (snooping, I-TCP split, SACK)")
    print("and freezing timers during handoff keep TCP's window - and throughput - high.")
