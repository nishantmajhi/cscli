# Course: CSC330 Multimedia Computing
# Unit 9: Multimedia applications - video-on-demand (VoD) server design
# Simulates viewers requesting movies with Zipf popularity, compares a
# unicast server (one stream per viewer) with batching and with staggered
# broadcasting (a new channel start every few minutes), and reports the
# number of streams, server bandwidth and the average start-up wait.
# Run: python3 mm_video_on_demand.py

import random

MOVIES, MOVIE_MIN, RATE_MBPS = 20, 90, 4.0
HOUR_MIN = 120                                # simulate two hours


def zipf_weights(n, s=1.0):
    w = [1 / (k ** s) for k in range(1, n + 1)]
    total = sum(w)
    return [x / total for x in w]


def requests(per_min=3.0, seed=8):
    rng = random.Random(seed)
    weights = zipf_weights(MOVIES)
    t, out = 0.0, []
    while True:
        t += rng.expovariate(per_min)
        if t >= HOUR_MIN:
            return out
        out.append((t, rng.choices(range(MOVIES), weights)[0]))


def peak_streams(starts):
    events = sorted([(s, 1) for s in starts] + [(s + MOVIE_MIN, -1) for s in starts])
    cur = peak = 0
    for _, d in events:
        cur += d
        peak = max(peak, cur)
    return peak


if __name__ == "__main__":
    reqs = requests()
    print(f"{len(reqs)} requests in {HOUR_MIN} min for {MOVIES} movies (Zipf popularity)")
    top = sorted({m: sum(1 for _, x in reqs if x == m) for m in range(MOVIES)}.items(),
                 key=lambda kv: -kv[1])[:5]
    print("most requested movies:", ", ".join(f"#{m}: {c}" for m, c in top), "\n")

    print(f"{'policy':30} {'streams':>8} {'peak Mbit/s':>12} {'avg wait min':>13}")
    # 1. unicast: start immediately
    starts = [t for t, _ in reqs]
    print(f"{'unicast (true VoD)':30} {len(starts):8d} "
          f"{peak_streams(starts) * RATE_MBPS:12.0f} {0:13.2f}")
    # 2. batching: requests for the same movie within a window share one stream
    for window in (2, 5):
        start_of = {}
        streams, waits = [], []
        for t, m in reqs:
            slot = (m, int(t // window))
            if slot not in start_of:
                start_of[slot] = (int(t // window) + 1) * window
                streams.append(start_of[slot])
            waits.append(start_of[slot] - t)
        print(f"{f'batching, {window}-min window':30} {len(streams):8d} "
              f"{peak_streams(streams) * RATE_MBPS:12.0f} {sum(waits) / len(waits):13.2f}")
    # 3. staggered broadcast of the 5 most popular titles every 10 min, unicast for the rest
    popular = {m for m, _ in top}
    bcast = [s for m in popular for s in range(0, HOUR_MIN, 10)]
    uni = [t for t, m in reqs if m not in popular]
    waits = [(-t) % 10 if m in popular else 0 for t, m in reqs]
    print(f"{'staggered broadcast top-5':30} {len(bcast) + len(uni):8d} "
          f"{peak_streams(bcast + uni) * RATE_MBPS:12.0f} {sum(waits) / len(waits):13.2f}")
    print("\nSharing streams trades a short start-up delay for far less server bandwidth.")
