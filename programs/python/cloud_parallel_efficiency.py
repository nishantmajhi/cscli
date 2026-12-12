# Course: CSC481 Introduction to Cloud Computing
# Unit 4: Parallel efficiency of Map-Reduce; thread vs task vs Map-Reduce
# Models a Map-Reduce job on n nodes: time = startup + map work/n + shuffle
# + reduce work/r, and computes speedup, efficiency and the Amdahl and
# Gustafson limits. Then measures a real CPU-bound job (counting primes) on
# 1..4 worker processes to compare model and measurement.
# Run: python3 cloud_parallel_efficiency.py

import time
from concurrent.futures import ProcessPoolExecutor


def model_time(n, data_gb=100, map_rate=0.05, startup=10, shuffle_per_gb=0.5, reduce_frac=0.1):
    """Seconds for the job on n nodes (map_rate = GB/s per node)."""
    map_t = data_gb / (map_rate * n)
    shuffle = shuffle_per_gb * data_gb * reduce_frac * (1 - 1 / n)    # network transfer
    reduce_t = data_gb * reduce_frac / (map_rate * max(1, n // 4))
    return startup + map_t + shuffle + reduce_t


def count_primes(rng):
    lo, hi = rng
    count = 0
    for n in range(max(lo, 2), hi):
        if all(n % d for d in range(2, int(n ** 0.5) + 1)):
            count += 1
    return count


if __name__ == "__main__":
    t1 = model_time(1)
    print("Modelled Map-Reduce job (100 GB):")
    print(f"{'nodes':>5} {'time s':>8} {'speedup':>8} {'efficiency':>10}")
    for n in (1, 2, 4, 8, 16, 32, 64, 128):
        t = model_time(n)
        print(f"{n:5d} {t:8.1f} {t1 / t:8.2f} {t1 / t / n:9.0%}")

    print("\nAmdahl's law (serial fraction s): speedup = 1 / (s + (1-s)/n)")
    for s in (0.01, 0.05, 0.1):
        row = "  ".join(f"n={n}:{1 / (s + (1 - s) / n):6.2f}" for n in (4, 16, 64, 1024))
        print(f"  s={s:4.2f}  {row}   limit {1 / s:.0f}")
    print("Gustafson (problem grows with n): scaled speedup = n - s(n-1)")
    print("  s=0.05: " + "  ".join(f"n={n}:{n - 0.05 * (n - 1):.1f}" for n in (4, 16, 64)))

    print("\nMeasured: counting primes below 320000 split into 8 tasks")
    chunks = [(i * 40000, (i + 1) * 40000) for i in range(8)]
    base = None
    for workers in (1, 2, 4):
        start = time.perf_counter()
        with ProcessPoolExecutor(workers) as ex:
            total = sum(ex.map(count_primes, chunks))
        el = time.perf_counter() - start
        base = base or el
        print(f"  {workers} worker(s): {total} primes, {el:.2f} s, speedup {base / el:.2f} "
              f"(timing varies by machine)")
