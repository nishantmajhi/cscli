# Course: CSC416 Network Security
# Unit 7: DDoS detection by rate thresholds and source entropy, with mitigation
# Simulated request traffic: normal users, then an HTTP flood from a
# botnet. Detects it by (1) total rate vs a learned baseline, (2) per-source
# rate over a sliding window, (3) the normalised entropy of source
# addresses (few sources sending a lot = low entropy); then
# mitigates with a per-source token bucket.
# Run: python3 netsec_ddos_rate_detection.py

import math
import random
from collections import Counter, defaultdict, deque

rng = random.Random(11)
USERS = [f"103.10.{i // 256}.{i % 256}" for i in range(300)]
BOTS = [f"45.{rng.randrange(256)}.{rng.randrange(256)}.{rng.randrange(256)}" for _ in range(40)]


def traffic(second):
    reqs = [rng.choice(USERS) for _ in range(rng.randint(80, 120))]
    if 30 <= second < 50:
        reqs += [b for b in BOTS for _ in range(25)]          # 1000 req/s from 40 bots
    rng.shuffle(reqs)
    return reqs


def entropy(srcs):
    c, n = Counter(srcs), len(srcs)
    return -sum(k / n * math.log2(k / n) for k in c.values())


class TokenBucket:
    def __init__(self, rate=5, burst=10):
        self.rate, self.burst = rate, burst
        self.tokens = defaultdict(lambda: burst)

    def refill(self):
        for k in self.tokens:
            self.tokens[k] = min(self.burst, self.tokens[k] + self.rate)

    def allow(self, src):
        if self.tokens[src] >= 1:
            self.tokens[src] -= 1
            return True
        return False


if __name__ == "__main__":
    baseline = [len(traffic(s)) for s in range(10)]         # learning period
    mean = sum(baseline) / len(baseline)
    sd = math.sqrt(sum((x - mean) ** 2 for x in baseline) / len(baseline))
    print(f"Baseline: {mean:.0f} +/- {sd:.0f} requests/s")
    window = deque(maxlen=5)                                # last 5 seconds per source
    bucket = TokenBucket()
    print(f"{'t':>3}{'req/s':>7}{'H/Hmax':>8}{'top src rate':>14}{'passed':>8}  alerts")
    for t in range(20, 60):                                 # one step per second
        reqs = traffic(t)
        window.append(Counter(reqs))
        per_src = sum(window, Counter())
        top, top_n = per_src.most_common(1)[0]
        h = entropy(reqs) / math.log2(len(reqs))            # 1.0 = every request a new source
        alerts = []
        if len(reqs) > mean + 5 * sd:
            alerts.append("RATE")
        if top_n / len(window) > 10:
            alerts.append(f"SOURCE {top}")
        if h < 0.8:
            alerts.append("LOW ENTROPY")
        bucket.refill()
        passed = sum(bucket.allow(s) for s in reqs)
        if t % 3 == 2:                                      # print every third second
            print(f"{t:3}{len(reqs):7}{h:8.2f}{top_n / len(window):14.1f}{passed:8}  "
                  + ", ".join(alerts))
    print("\nToken bucket (5 req/s, burst 10 per source) cuts the botnet to"
          " 40 x 5 = 200 req/s while normal users pass untouched.")
