# Course: CSC481 Introduction to Cloud Computing
# Unit 3: Cloud virtualization technology - load balancing
# Simulates a load balancer in front of heterogeneous servers and compares
# round robin, weighted round robin, random, least connections, least
# response time and source-IP hashing on the same request trace: requests
# per server, mean/99th percentile response time and maximum utilization.
# Run: python3 cloud_load_balancing_algorithms.py

import heapq
import random
import zlib

SERVERS = [("vm-a", 4), ("vm-b", 2), ("vm-c", 1), ("vm-d", 1)]   # (name, cores/speed)
REQUESTS, ARRIVAL_RATE, MEAN_WORK = 4000, 6.0, 1.0               # per second, core-seconds


def trace(seed=7):
    rng = random.Random(seed)
    t, out = 0.0, []
    for _ in range(REQUESTS):
        t += rng.expovariate(ARRIVAL_RATE)
        out.append((t, rng.expovariate(1 / MEAN_WORK), f"10.0.{rng.randint(0, 9)}.{rng.randint(1, 250)}"))
    return out


class Balancer:
    def __init__(self, policy, seed=1):
        self.policy, self.rng, self.rr = policy, random.Random(seed), 0
        self.wrr = [i for i, (_, w) in enumerate(SERVERS) for _ in range(w)]
        self.active = [[] for _ in SERVERS]         # heaps of finish times
        self.avg_rt = [0.5] * len(SERVERS)

    def pick(self, now, client):
        for h in self.active:
            while h and h[0] <= now:
                heapq.heappop(h)                     # finished connections
        n = len(SERVERS)
        if self.policy == "round robin":
            self.rr = (self.rr + 1) % n
            return self.rr
        if self.policy == "weighted round robin":
            self.rr = (self.rr + 1) % len(self.wrr)
            return self.wrr[self.rr]
        if self.policy == "random":
            return self.rng.randrange(n)
        if self.policy == "least connections":
            return min(range(n), key=lambda i: (len(self.active[i]) / SERVERS[i][1], i))
        if self.policy == "least response time":
            return min(range(n), key=lambda i: (self.avg_rt[i] * (len(self.active[i]) + 1), i))
        return zlib.crc32(client.encode()) % n       # source IP hash (session affinity)


def simulate(policy):
    lb = Balancer(policy)
    free_at = [[0.0] * cores for _, cores in SERVERS]     # each core is a FIFO worker
    counts, rts, busy = [0] * len(SERVERS), [], [0.0] * len(SERVERS)
    for t, work, client in trace():
        i = lb.pick(t, client)
        cores = free_at[i]
        k = min(range(len(cores)), key=cores.__getitem__)
        start = max(t, cores[k])
        cores[k] = start + work
        rt = cores[k] - t
        heapq.heappush(lb.active[i], cores[k])
        lb.avg_rt[i] = 0.9 * lb.avg_rt[i] + 0.1 * rt         # EWMA of response time
        counts[i] += 1
        busy[i] += work
        rts.append(rt)
    end = trace()[-1][0]
    rts.sort()
    util = [b / (end * c) for b, (_, c) in zip(busy, SERVERS)]
    return counts, sum(rts) / len(rts), rts[int(0.99 * len(rts))], max(util)


if __name__ == "__main__":
    print("servers:", ", ".join(f"{n} ({c} cores)" for n, c in SERVERS),
          f"| load {ARRIVAL_RATE * MEAN_WORK:.0f} of 8 cores")
    print(f"{'policy':22} {'requests per server':>24} {'mean RT':>8} {'p99 RT':>8} {'max load':>9}")
    for p in ("round robin", "weighted round robin", "random", "least connections",
              "least response time", "source IP hash"):
        counts, mean, p99, umax = simulate(p)
        print(f"{p:22} {str(counts):>24} {mean:8.2f} {p99:8.2f} {umax:8.0%}")
    print("\nPolicies that ignore capacity overload the 1-core VMs; weighted and")
    print("load-aware policies keep response times low (load = work sent / capacity).")
