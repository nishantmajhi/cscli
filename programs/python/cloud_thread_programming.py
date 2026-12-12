# Course: CSC481 Introduction to Cloud Computing
# Unit 4: Thread programming
# Shows the thread programming model used inside cloud services: worker
# threads sharing memory, a race condition on an unprotected counter vs a
# Lock, a producer-consumer request queue served by a thread pool, and a
# barrier-style parallel matrix multiplication split by rows.
# Run: python3 cloud_thread_programming.py

import queue
import threading
import time


def race_demo(use_lock):
    counter = {"n": 0}
    lock = threading.Lock()

    def work():
        for _ in range(1000):
            if use_lock:
                with lock:
                    counter["n"] += 1
            else:
                v = counter["n"]           # read-modify-write is not atomic:
                time.sleep(0)              # another thread may run here
                counter["n"] = v + 1
    threads = [threading.Thread(target=work) for _ in range(4)]
    for t in threads:
        t.start()
    for t in threads:
        t.join()
    return counter["n"]


def request_server(n_workers=3, n_requests=9):
    q, results, lock = queue.Queue(), [], threading.Lock()

    def worker(wid):
        while True:
            req = q.get()
            if req is None:                  # poison pill: shut down
                q.task_done()
                return
            time.sleep(0.01)                 # simulated I/O (DB call)
            with lock:
                results.append((req, f"worker-{wid}"))
            q.task_done()
    pool = [threading.Thread(target=worker, args=(i,)) for i in range(n_workers)]
    for t in pool:
        t.start()
    start = time.perf_counter()
    for r in range(n_requests):
        q.put(f"GET /item/{r}")
    for _ in pool:
        q.put(None)
    q.join()
    return sorted(results), time.perf_counter() - start


def parallel_matmul(A, B, n_threads=3):
    C = [[0] * len(B[0]) for _ in A]

    def rows(lo, hi):
        for i in range(lo, hi):
            C[i] = [sum(A[i][k] * B[k][j] for k in range(len(B))) for j in range(len(B[0]))]
    step = (len(A) + n_threads - 1) // n_threads
    ts = [threading.Thread(target=rows, args=(i, min(len(A), i + step)))
          for i in range(0, len(A), step)]
    for t in ts:
        t.start()
    for t in ts:
        t.join()                             # wait for all: barrier
    return C


if __name__ == "__main__":
    print("4 threads x 1000 increments, expected 4000")
    print(f"  with Lock    : {race_demo(True)}")
    unsafe = race_demo(False)
    print(f"  without Lock : {'lost updates (count below 4000)' if unsafe < 4000 else 'no race seen this run'}")

    res, el = request_server()
    print(f"\nthread pool of 3 served {len(res)} requests (10 ms of I/O each) "
          f"in {'under' if el < 0.09 else 'about'} 0.09 s, the serial time")
    print("  requests:", ", ".join(req for req, _ in res))
    print("  (which worker handles which request varies from run to run)")

    A = [[i + j for j in range(4)] for i in range(6)]
    B = [[(i * j) % 5 for j in range(3)] for i in range(4)]
    C = parallel_matmul(A, B)
    serial = [[sum(A[i][k] * B[k][j] for k in range(4)) for j in range(3)] for i in range(6)]
    print("\nparallel matrix product (rows split over 3 threads):")
    for row in C:
        print("  ", row)
    print("matches serial result:", C == serial)
