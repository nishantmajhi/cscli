# Course: CSC481 Introduction to Cloud Computing
# Unit 1/5: Cloud service requirements, SLAs and security monitoring
# Converts availability "nines" to allowed downtime, computes availability
# of serial and redundant (parallel) components from MTBF/MTTR, checks a
# month of simulated uptime probes against a 99.9% SLA and works out the
# service credit owed to the customer.
# Run: python3 cloud_sla_availability.py

import random


def availability(mtbf_h, mttr_h):
    return mtbf_h / (mtbf_h + mttr_h)


def serial(*a):
    p = 1.0
    for x in a:
        p *= x                  # all parts must work
    return p


def parallel(*a):
    q = 1.0
    for x in a:
        q *= 1 - x              # fails only if every replica fails
    return 1 - q


if __name__ == "__main__":
    print("Allowed downtime per availability level:")
    for nines in (0.99, 0.999, 0.9995, 0.9999, 0.99999):
        down = 1 - nines
        print(f"  {nines * 100:8.3f}%: {down * 365 * 24:7.2f} h/year, "
              f"{down * 30 * 24 * 60:7.1f} min/month, {down * 7 * 24 * 60:6.1f} min/week")

    lb = availability(5000, 1)
    vm = availability(1000, 2)
    db = availability(3000, 4)
    print(f"\ncomponents: load balancer {lb:.5f}, VM {vm:.5f}, database {db:.5f}")
    single = serial(lb, vm, db)
    redundant = serial(lb, parallel(vm, vm, vm), parallel(db, db))
    print(f"single chain LB-VM-DB          : {single:.5f} ({(1 - single) * 8760:.1f} h down/year)")
    print(f"LB + 3 VMs + 2 DB replicas     : {redundant:.6f} ({(1 - redundant) * 8760 * 60:.1f} min down/year)")
    print(f"two independent regions        : {parallel(redundant, redundant):.9f}")

    rng = random.Random(30)
    minutes = 30 * 24 * 60
    down = [False] * minutes
    for _ in range(3):                                   # three incidents this month
        start, length = rng.randrange(minutes), rng.randint(5, 40)
        for m in range(start, min(minutes, start + length)):
            down[m] = True
    failed = sum(down)
    measured = 1 - failed / minutes
    print(f"\nmonthly probes: {failed} of {minutes} one-minute checks failed -> "
          f"availability {measured * 100:.3f}%")
    sla = 0.999
    credits = [(0.99, 25), (0.999, 10)]                  # (below this, % credit)
    credit = 0
    for limit, pct in sorted(credits):
        if measured < limit:
            credit = max(credit, pct)
    if measured < sla and credit == 0:
        credit = 10
    print(f"SLA {sla * 100:.1f}% {'met' if measured >= sla else 'MISSED'}; "
          f"service credit {credit}% of the monthly bill")
