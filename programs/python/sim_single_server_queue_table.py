# Course: CSC328 Simulation and Modeling
# Unit 3: Single-server queueing system - simulation table (hand simulation)
# Banks' grocery store checkout: interarrival times 1-8 minutes (equally
# likely), service times 1-6 minutes with given probabilities. Builds the
# classic simulation table from random digits and computes the usual
# performance measures (average wait, P(wait), idle fraction, ...).
# Run: python3 sim_single_server_queue_table.py

import random

SERVICE = [1, 2, 3, 4, 5, 6]
SERVICE_P = [0.10, 0.20, 0.30, 0.25, 0.10, 0.05]


def service_from_digits(rd):
    """Random digits 1-100 mapped onto cumulative probability ranges."""
    cum = 0
    for s, p in zip(SERVICE, SERVICE_P):
        cum += round(p * 100)
        if rd <= cum:
            return s
    return SERVICE[-1]


def main(customers=100, show=15):
    rng = random.Random(21)
    print("Service time distribution:")
    cum = 0
    for s, p in zip(SERVICE, SERVICE_P):
        print(f"   {s} min  p={p:.2f}  random digits {cum + 1:3}-{cum + round(p * 100):3}")
        cum += round(p * 100)

    print(f"\n{'cust':>4} {'IAT':>4} {'arrive':>6} {'RD':>4} {'serv':>4} {'begin':>6} "
          f"{'wait':>5} {'end':>5} {'in sys':>6} {'idle':>5}")
    arrive = end_prev = 0
    tot_wait = n_wait = tot_serv = tot_sys = tot_idle = tot_iat = 0
    for c in range(1, customers + 1):
        iat = 0 if c == 1 else rng.randint(1, 8)
        arrive += iat
        rd = rng.randint(1, 100)
        serv = service_from_digits(rd)
        begin = max(arrive, end_prev)
        wait, idle = begin - arrive, begin - end_prev
        end_prev = begin + serv
        tot_wait += wait
        n_wait += wait > 0
        tot_serv += serv
        tot_sys += wait + serv
        tot_idle += idle
        tot_iat += iat
        if c <= show:
            print(f"{c:4} {iat:4} {arrive:6} {rd:4} {serv:4} {begin:6} {wait:5} "
                  f"{end_prev:5} {wait + serv:6} {idle:5}")
    print(f"... ({customers} customers simulated)\n")
    print(f"Average waiting time           = {tot_wait / customers:.2f} min")
    print(f"Probability a customer waits   = {n_wait / customers:.2f}")
    print(f"Fraction of idle server time   = {tot_idle / end_prev:.2f}")
    print(f"Average service time           = {tot_serv / customers:.2f} min "
          f"(expected {sum(s * p for s, p in zip(SERVICE, SERVICE_P)):.2f})")
    print(f"Average time between arrivals  = {tot_iat / (customers - 1):.2f} min (expected 4.50)")
    print(f"Average wait of those who wait = {tot_wait / max(n_wait, 1):.2f} min")
    print(f"Average time in system         = {tot_sys / customers:.2f} min")


if __name__ == "__main__":
    main()
