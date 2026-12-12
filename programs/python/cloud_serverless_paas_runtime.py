# Course: CSC481 Introduction to Cloud Computing
# Unit 2/6: Platform as a service (App Engine style) and serverless functions
# A toy PaaS/FaaS runtime: developers register handler functions; the
# platform routes events to them, keeps warm instances for a while,
# charges cold-start latency when a new instance is needed, scales out with
# concurrency and bills per invocation and per GB-second.
# Run: python3 cloud_serverless_paas_runtime.py

import random

COLD_START, KEEP_WARM = 0.8, 300.0          # seconds
PRICE_REQ, PRICE_GBS = 0.20 / 1e6, 0.0000166667


class Platform:
    def __init__(self):
        self.functions, self.instances, self.log = {}, {}, []

    def deploy(self, name, handler, memory_mb, duration_s):
        self.functions[name] = (handler, memory_mb, duration_s)
        self.instances[name] = []           # list of "busy until" times

    def invoke(self, name, event, now):
        handler, mem, dur = self.functions[name]
        pool = self.instances[name]
        pool[:] = [t for t in pool if now - t < KEEP_WARM]        # idle ones expire
        free = [i for i, t in enumerate(pool) if t <= now]
        if free:
            i, latency, cold = free[0], dur, False
        else:
            pool.append(now)                                       # new instance
            i, latency, cold = len(pool) - 1, COLD_START + dur, True
        pool[i] = now + latency
        result = handler(event)
        self.log.append((name, now, latency, cold, mem, dur))
        return result


def thumbnail(event):
    return f"thumb_{event['image']}"


def greet(event):
    return f"Namaste, {event['name']}!"


if __name__ == "__main__":
    rng = random.Random(4)
    p = Platform()
    p.deploy("thumbnail", thumbnail, 512, 1.2)
    p.deploy("greet", greet, 128, 0.05)
    print("first calls:", p.invoke("greet", {"name": "Sita"}, 0.0),
          p.invoke("thumbnail", {"image": "a.jpg"}, 0.0))
    t = 0.0
    for _ in range(400):                       # bursty traffic over ~20 minutes
        t += rng.expovariate(1 / (0.5 if 300 < t < 420 else 4.0))
        p.invoke("thumbnail" if rng.random() < 0.6 else "greet",
                 {"image": "x.jpg", "name": "user"}, t)
    for name in p.functions:
        calls = [e for e in p.log if e[0] == name]
        cold = sum(e[3] for e in calls)
        mean_lat = sum(e[2] for e in calls) / len(calls)
        gbs = sum(e[4] / 1024 * e[5] for e in calls)
        cost = len(calls) * PRICE_REQ + gbs * PRICE_GBS
        print(f"{name:10} calls {len(calls):3d}  cold starts {cold:3d}  max instances "
              f"{len(p.instances[name]):2d}  mean latency {mean_lat:.2f} s  "
              f"{gbs:7.1f} GB-s  cost ${cost:.6f}")
    print("\nNo servers to manage, pay only per use; the price is cold-start latency")
    print("after idle periods and limits on run time and state.")
