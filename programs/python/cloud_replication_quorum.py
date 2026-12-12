# Course: CSC481 Introduction to Cloud Computing
# Unit 1/6: Cloud storage and open challenges - replication and consistency
# A Dynamo-style key-value store with N replicas, write quorum W and read
# quorum R, using versions (timestamps) to pick the newest value. Shows
# that R + W > N gives read-your-writes, while R + W <= N can return stale
# data (eventual consistency), and how read repair fixes stale replicas.
# Run: python3 cloud_replication_quorum.py

import random

N = 3


class Replica:
    def __init__(self, name):
        self.name, self.data, self.up = name, {}, True


def write(replicas, key, value, version, W, rng):
    acks = 0
    for r in rng.sample(replicas, len(replicas)):        # contact replicas in random order
        if r.up:
            r.data[key] = (version, value)
            acks += 1
            if acks == W:                                # return after W acks; the rest
                break                                    # are updated later (lazily)
    return acks >= W


def read(replicas, key, R, rng, repair=False):
    answers = [r for r in rng.sample(replicas, len(replicas)) if r.up][:R]
    if len(answers) < R:
        return None
    best = max((r.data.get(key, (0, None)) for r in answers), key=lambda x: x[0])
    if repair:
        for r in answers:
            if r.data.get(key, (0, None))[0] < best[0]:
                r.data[key] = best                       # read repair
    return best[1]


if __name__ == "__main__":
    print(f"N = {N} replicas")
    for R, W in ((1, 1), (1, 2), (2, 2), (1, 3), (3, 1)):
        rng = random.Random(10)
        stale = 0
        for trial in range(1000):
            reps = [Replica(f"r{i}") for i in range(N)]
            write(reps, "x", "old", 1, N, rng)               # fully replicated old value
            write(reps, "x", "new", 2, W, rng)               # new value on W replicas only
            if read(reps, "x", R, rng) != "new":
                stale += 1
        kind = "strong (R+W>N)" if R + W > N else "eventual"
        print(f"  R={R} W={W}: stale reads {stale / 10:5.1f}%   {kind}")

    rng = random.Random(3)
    reps = [Replica(f"r{i}") for i in range(N)]
    write(reps, "cart", ["book"], 1, 3, rng)
    reps[2].up = False                                   # a replica is down
    ok = write(reps, "cart", ["book", "pen"], 2, 2, rng)
    print(f"\nwrite with one replica down, W=2: {'accepted' if ok else 'rejected'}")
    reps[2].up = True                                    # it comes back with old data
    print("replica contents:", {r.name: r.data["cart"] for r in reps})
    for _ in range(5):
        read(reps, "cart", 3, rng, repair=True)
    print("after reads with read repair:", {r.name: r.data["cart"] for r in reps})
