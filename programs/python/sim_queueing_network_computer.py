# Course: CSC328 Simulation and Modeling
# Unit 3/8: Networks of queues - a computer system (CPU and two disks)
# Jobs arrive at the CPU; after each CPU burst a job goes to disk 1
# (p = 0.5), disk 2 (p = 0.3) or leaves (p = 0.2) - an open Jackson network.
# Solves the traffic equations analytically and checks them by simulation.
# Run: python3 sim_queueing_network_computer.py

import heapq
import random
from math import log

LAMBDA = 0.1                                    # jobs per ms arriving from outside
MU = {"CPU": 1.0, "Disk1": 0.6, "Disk2": 0.4}  # service rates per ms
ROUTE_FROM_CPU = [("Disk1", 0.5), ("Disk2", 0.3), ("exit", 0.2)]


def jackson():
    """Traffic equations: l_cpu = LAMBDA + l_d1 + l_d2, l_d1 = .5 l_cpu, l_d2 = .3 l_cpu."""
    l_cpu = LAMBDA / 0.2                         # every job visits the CPU 1/0.2 = 5 times
    rates = {"CPU": l_cpu, "Disk1": 0.5 * l_cpu, "Disk2": 0.3 * l_cpu}
    out = {}
    for node, lam in rates.items():
        rho = lam / MU[node]
        out[node] = (lam, rho, rho / (1 - rho))  # each node behaves like an M/M/1
    total_l = sum(v[2] for v in out.values())
    return out, total_l / LAMBDA                 # Little's law for the whole network


def simulate(jobs_done, seed=1):
    rng = random.Random(seed)
    expo = lambda r: -log(1 - rng.random()) / r
    queues = {n: [] for n in MU}                 # job ids waiting or in service (head)
    area = {n: 0.0 for n in MU}
    busy = {n: 0.0 for n in MU}
    fel = [(expo(LAMBDA), "external", "CPU", 0)]
    born, response, clock, last = {}, [], 0.0, 0.0

    def start(node, t):
        heapq.heappush(fel, (t + expo(MU[node]), "done", node, queues[node][0]))

    while len(response) < jobs_done:
        clock, kind, node, job = heapq.heappop(fel)
        for n in MU:
            area[n] += len(queues[n]) * (clock - last)
            busy[n] += (len(queues[n]) > 0) * (clock - last)
        last = clock
        if kind == "external":                   # a new job enters the system
            born[job] = clock
            heapq.heappush(fel, (clock + expo(LAMBDA), "external", "CPU", job + 1))
            kind = "arrive"
        if kind == "arrive":
            queues[node].append(job)
            if len(queues[node]) == 1:
                start(node, clock)
        else:
            queues[node].pop(0)
            if queues[node]:
                start(node, clock)
            dest = "CPU"
            if node == "CPU":
                r, acc = rng.random(), 0.0
                for d, p in ROUTE_FROM_CPU:
                    acc += p
                    if r <= acc:
                        dest = d
                        break
            if dest == "exit":
                response.append(clock - born.pop(job))
            else:
                heapq.heappush(fel, (clock, "arrive", dest, job))
    return {n: (busy[n] / clock, area[n] / clock) for n in MU}, sum(response) / len(response)


def main():
    theory, resp = jackson()
    sim, sim_resp = simulate(30000)
    print(f"External arrivals {LAMBDA}/ms; routing after CPU: {ROUTE_FROM_CPU}")
    print(f"{'node':6} {'arrival rate':>12} {'util theory':>12} {'util sim':>9} "
          f"{'L theory':>9} {'L sim':>7}")
    for node in MU:
        lam, rho, L = theory[node]
        print(f"{node:6} {lam:12.3f} {rho:12.3f} {sim[node][0]:9.3f} {L:9.3f} {sim[node][1]:7.3f}")
    bottleneck = max(theory, key=lambda n: theory[n][1])
    print(f"\nMean response time: theory {resp:.2f} ms, simulation {sim_resp:.2f} ms")
    print(f"Bottleneck device: {bottleneck} (highest utilisation); the system saturates")
    print(f"when its utilisation reaches 1, i.e. at lambda = "
          f"{LAMBDA / theory[bottleneck][1]:.3f} jobs/ms.")


if __name__ == "__main__":
    main()
