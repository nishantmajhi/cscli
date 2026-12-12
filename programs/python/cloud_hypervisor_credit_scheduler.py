# Course: CSC481 Introduction to Cloud Computing
# Unit 3: Types of hypervisor - CPU scheduling of virtual machines
# Simulates a Xen-style credit scheduler on one physical CPU: each VM has
# a weight (proportional share) and an optional cap; credits are handed out
# every accounting period and burned while running. Shows the CPU share
# each VM receives, including work-conserving use of idle time.
# Run: python3 cloud_hypervisor_credit_scheduler.py

TICK, PERIOD, TOTAL = 10, 100, 10000    # ms: time slice, accounting period, simulated time


def simulate(vms):
    """vms: name -> dict(weight, cap (% of CPU or None), demand (% of CPU it wants))."""
    credit = {n: 0.0 for n in vms}
    used = {n: 0 for n in vms}
    want = {n: 0.0 for n in vms}
    period_used = {n: 0 for n in vms}
    total_w = sum(v["weight"] for v in vms.values())
    for t in range(0, TOTAL, TICK):
        if t % PERIOD == 0:                               # accounting: hand out credits
            for n, v in vms.items():
                credit[n] = min(credit[n] + PERIOD * v["weight"] / total_w, PERIOD)
                period_used[n] = 0
        for n, v in vms.items():
            want[n] += v["demand"] / 100 * TICK           # work arriving for this VM

        def runnable(n):
            cap = vms[n]["cap"]
            capped = cap is not None and period_used[n] >= cap / 100 * PERIOD
            return want[n] >= TICK and not capped
        ready = [n for n in vms if runnable(n)]
        if not ready:
            continue
        under = [n for n in ready if credit[n] > 0]       # UNDER priority first
        pick = max(under or ready, key=lambda n: credit[n])
        credit[pick] -= TICK
        used[pick] += TICK
        period_used[pick] += TICK
        want[pick] -= TICK
    return {n: 100 * used[n] / TOTAL for n in vms}


def show(title, vms):
    print(title)
    share = simulate(vms)
    for n, v in vms.items():
        cap = f"{v['cap']}%" if v["cap"] else "none"
        print(f"  {n:8} weight {v['weight']:3d} cap {cap:>5} demand {v['demand']:3d}% -> "
              f"got {share[n]:5.1f}% CPU")
    print(f"  CPU idle: {100 - sum(share.values()):.1f}%\n")


if __name__ == "__main__":
    show("1. Three CPU-hungry VMs, weights 256:256:512",
         {"web": dict(weight=256, cap=None, demand=100),
          "db": dict(weight=256, cap=None, demand=100),
          "batch": dict(weight=512, cap=None, demand=100)})
    show("2. Same weights but web only needs 10%: spare time is redistributed",
         {"web": dict(weight=256, cap=None, demand=10),
          "db": dict(weight=256, cap=None, demand=100),
          "batch": dict(weight=512, cap=None, demand=100)})
    show("3. batch capped at 30% (non-work-conserving for that VM)",
         {"web": dict(weight=256, cap=None, demand=10),
          "db": dict(weight=256, cap=None, demand=40),
          "batch": dict(weight=512, cap=30, demand=100)})
