/* Course: CSC478 Distributed Networking
 * Unit 8: Cluster and grid computing - the master-worker (task farm) model
 * The master splits a job (counting primes below 3,000,000) into tasks, hands them to a
 * pool of workers (threads standing in for cluster nodes), re-submits tasks whose worker
 * "fails", and combines the results. Prints speedup and efficiency for 1, 2, 4, 8 workers.
 * Run: java dn_master_worker_cluster.java
 */
import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.*;
import java.util.concurrent.atomic.AtomicInteger;

class dn_master_worker_cluster {
    static final int LIMIT = 3_000_000;
    static final int TASKS = 60;

    static boolean isPrime(int n) {
        if (n < 2) return false;
        if (n % 2 == 0) return n == 2;
        for (int d = 3; (long) d * d <= n; d += 2) if (n % d == 0) return false;
        return true;
    }

    static int countPrimes(int from, int to) {
        int c = 0;
        for (int i = from; i < to; i++) if (isPrime(i)) c++;
        return c;
    }

    // Run the whole job with 'workers' nodes; 'failEvery' > 0 makes some task attempts fail
    static long[] runJob(int workers, int failEvery) throws InterruptedException {
        ExecutorService cluster = Executors.newFixedThreadPool(workers);
        CompletionService<int[]> done = new ExecutorCompletionService<>(cluster);
        AtomicInteger attempts = new AtomicInteger();
        int chunk = LIMIT / TASKS;
        long t0 = System.nanoTime();
        for (int t = 0; t < TASKS; t++) submit(done, t, chunk, failEvery, attempts);
        long total = 0;
        int finished = 0, resubmitted = 0;
        while (finished < TASKS) {
            Future<int[]> f = done.take();
            try {
                int[] r = f.get();                            // {task id, primes}
                total += r[1];
                finished++;
            } catch (ExecutionException e) {                  // a worker failed: re-run its task
                int task = Integer.parseInt(e.getCause().getMessage());
                resubmitted++;
                submit(done, task, chunk, 0, attempts);
            }
        }
        long ms = (System.nanoTime() - t0) / 1_000_000;
        cluster.shutdown();
        return new long[] {total, ms, resubmitted};
    }

    static void submit(CompletionService<int[]> done, int task, int chunk, int failEvery, AtomicInteger attempts) {
        done.submit(() -> {
            int a = attempts.incrementAndGet();
            if (failEvery > 0 && a % failEvery == 0) {
                throw new RuntimeException(String.valueOf(task));   // simulated node crash
            }
            int from = task * chunk;
            int to = task == TASKS - 1 ? LIMIT : from + chunk;
            return new int[] {task, countPrimes(from, to)};
        });
    }

    public static void main(String[] args) throws InterruptedException {
        int cores = Runtime.getRuntime().availableProcessors();
        System.out.println("Counting primes below " + LIMIT + " in " + TASKS + " tasks (machine has " + cores + " cores)");
        runJob(cores, 0);                                     // warm-up for the JIT compiler
        List<long[]> results = new ArrayList<>();
        int[] sizes = {1, 2, 4, 8};
        for (int w : sizes) results.add(runJob(w, 0));
        long t1 = results.get(0)[1];
        System.out.printf("%8s %10s %10s %9s %11s%n", "workers", "primes", "time(ms)", "speedup", "efficiency");
        for (int i = 0; i < sizes.length; i++) {
            long[] r = results.get(i);
            double speedup = (double) t1 / Math.max(1, r[1]);
            System.out.printf("%8d %10d %10d %9.2f %10.0f%%%n", sizes[i], r[0], r[1], speedup, 100 * speedup / sizes[i]);
        }
        long[] faulty = runJob(4, 7);
        System.out.println("With every 7th task attempt failing: primes = " + faulty[0] + " (same answer), "
                + faulty[2] + " tasks re-submitted by the master");
        System.out.println("Expected number of primes below 3,000,000: 216816");
    }
}
