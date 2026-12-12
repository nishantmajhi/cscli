# Course: CSC328 Simulation and Modeling
# Unit 2/3: Discrete event simulation of a single-server M/M/1 queue
# Event-scheduling approach: a future event list (heap) of arrival and
# departure events, a simulation clock, system state (server status, queue)
# and statistical counters (time-weighted queue length, busy time, delays).
# Results are compared with the M/M/1 formulas.
# Run: python3 sim_mm1_queue_event_scheduling.py

import heapq
import random
from math import log


class MM1:
    def __init__(self, lam, mu, seed):
        self.lam, self.mu = lam, mu
        self.rng = random.Random(seed)
        self.clock = 0.0
        self.fel = []                      # future event list: (time, type)
        self.busy = False
        self.queue = []                    # arrival times of waiting customers
        self.last_event = 0.0
        self.area_q = self.area_busy = 0.0
        self.delays = []
        self.trace = []

    def expo(self, rate):
        return -log(1 - self.rng.random()) / rate

    def schedule(self, delay, kind):
        heapq.heappush(self.fel, (self.clock + delay, kind))

    def update_stats(self):
        dt = self.clock - self.last_event
        self.area_q += len(self.queue) * dt          # integral of Q(t)
        self.area_busy += self.busy * dt            # integral of B(t)
        self.last_event = self.clock

    def arrival(self):
        self.schedule(self.expo(self.lam), "ARR")   # next arrival (bootstrapping)
        if self.busy:
            self.queue.append(self.clock)
        else:
            self.busy = True
            self.delays.append(0.0)
            self.schedule(self.expo(self.mu), "DEP")

    def departure(self):
        if self.queue:
            arrived = self.queue.pop(0)
            self.delays.append(self.clock - arrived)
            self.schedule(self.expo(self.mu), "DEP")
        else:
            self.busy = False

    def run(self, customers, trace_events=0):
        self.schedule(self.expo(self.lam), "ARR")
        while len(self.delays) < customers:
            self.clock, kind = heapq.heappop(self.fel)   # advance clock to next event
            self.update_stats()
            (self.arrival if kind == "ARR" else self.departure)()
            if len(self.trace) < trace_events:
                fel = ", ".join(f"{k}@{t:.2f}" for t, k in sorted(self.fel))
                self.trace.append(f"  t={self.clock:6.2f} {kind}  busy={int(self.busy)} "
                                  f"Q={len(self.queue)}  FEL=[{fel}]")
        return {
            "Wq": sum(self.delays) / len(self.delays),
            "Lq": self.area_q / self.clock,
            "rho": self.area_busy / self.clock,
        }


def main():
    lam, mu = 0.8, 1.0                      # arrivals and services per minute
    sim = MM1(lam, mu, seed=10)
    res = sim.run(50000, trace_events=10)
    print(f"M/M/1 with lambda = {lam}, mu = {mu}: first events")
    print("\n".join(sim.trace))
    rho = lam / mu
    theory = {"rho": rho, "Lq": rho ** 2 / (1 - rho), "Wq": rho / (mu - lam)}
    print(f"\nAfter {len(sim.delays)} customers (clock = {sim.clock:.0f} min):")
    print(f"{'measure':38} {'simulated':>10} {'theory':>8}")
    for key, name in (("rho", "server utilisation rho"),
                      ("Lq", "average number in queue Lq"),
                      ("Wq", "average delay in queue Wq (min)")):
        print(f"{name:38} {res[key]:10.3f} {theory[key]:8.3f}")
    print(f"{'average time in system W = Wq + 1/mu':38} {res['Wq'] + 1 / mu:10.3f}"
          f" {1 / (mu - lam):8.3f}")


if __name__ == "__main__":
    main()
