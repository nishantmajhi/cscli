# Course: CSC481 Introduction to Cloud Computing
# Unit 5/6: Cloud security and platforms - API gateway rate limiting
# Implements the token bucket and sliding window log algorithms that cloud
# API gateways use to protect services from abuse and to enforce per-tenant
# limits, and runs them on the same bursty request trace.
# Run: python3 cloud_api_rate_limiter.py

from collections import deque


class TokenBucket:
    """rate tokens/s refill, at most 'capacity' tokens (burst size)."""
    def __init__(self, rate, capacity):
        self.rate, self.capacity, self.tokens, self.last = rate, capacity, capacity, 0.0

    def allow(self, now):
        self.tokens = min(self.capacity, self.tokens + (now - self.last) * self.rate)
        self.last = now
        if self.tokens >= 1:
            self.tokens -= 1
            return True
        return False


class SlidingWindowLog:
    """At most 'limit' requests in any window of 'window' seconds."""
    def __init__(self, limit, window):
        self.limit, self.window, self.log = limit, window, deque()

    def allow(self, now):
        while self.log and self.log[0] <= now - self.window:
            self.log.popleft()
        if len(self.log) < self.limit:
            self.log.append(now)
            return True
        return False


def trace():
    t, out = 0.0, []
    for _ in range(20):                    # steady: 2 req/s for 10 s
        t += 0.5
        out.append(t)
    for _ in range(30):                    # burst: 30 requests in 1.5 s
        t += 0.05
        out.append(round(t, 3))
    for _ in range(10):                    # back to steady
        t += 0.5
        out.append(round(t, 3))
    return out


if __name__ == "__main__":
    reqs = trace()
    for name, limiter in (("token bucket 5/s, burst 10", TokenBucket(5, 10)),
                          ("sliding window 10 per 2 s", SlidingWindowLog(10, 2.0))):
        decisions = [(t, limiter.allow(t)) for t in reqs]
        ok = sum(d for _, d in decisions)
        print(f"{name}: {ok} allowed, {len(reqs) - ok} rejected (HTTP 429)")
        line = "".join("." if d else "x" for _, d in decisions)
        print(f"  steady | burst | steady:  {line[:20]} | {line[20:50]} | {line[50:]}\n")
    print("'.' = allowed, 'x' = 429 Too Many Requests. Steady traffic is never throttled;")
    print("the burst is cut after the allowance is used up.")
