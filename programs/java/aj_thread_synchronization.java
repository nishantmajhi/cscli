/* Course: CSC409 Advanced Java Programming
 * Unit 1: Concurrency - thread synchronization
 * (1) A race condition on a shared counter, fixed with a synchronized method;
 * (2) producer-consumer with wait()/notifyAll() on a bounded buffer.
 * Run: java aj_thread_synchronization.java
 */
import java.util.LinkedList;
import java.util.Queue;

class aj_thread_synchronization {
    static class Counter {
        private int unsafeCount = 0, safeCount = 0;
        void unsafeIncrement() { unsafeCount++; }                 // read-modify-write: not atomic
        synchronized void safeIncrement() { safeCount++; }        // one thread at a time
    }

    static class BoundedBuffer {
        private final Queue<Integer> items = new LinkedList<>();
        private final int capacity;
        BoundedBuffer(int capacity) { this.capacity = capacity; }

        synchronized void put(int x) throws InterruptedException {
            while (items.size() == capacity) wait();              // buffer full: wait for consumer
            items.add(x);
            System.out.println("  produced " + x + "  buffer=" + items);
            notifyAll();
        }

        synchronized int take() throws InterruptedException {
            while (items.isEmpty()) wait();                       // buffer empty: wait for producer
            int x = items.remove();
            System.out.println("  consumed " + x + "  buffer=" + items);
            notifyAll();
            return x;
        }
    }

    public static void main(String[] args) throws InterruptedException {
        Counter c = new Counter();
        Runnable work = () -> {
            for (int i = 0; i < 100_000; i++) { c.unsafeIncrement(); c.safeIncrement(); }
        };
        Thread[] ts = new Thread[4];
        for (int i = 0; i < ts.length; i++) (ts[i] = new Thread(work)).start();
        for (Thread t : ts) t.join();
        System.out.println("Expected 400000");
        System.out.println("Unsynchronized counter = " + c.unsafeCount + "  (usually less: lost updates)");
        System.out.println("Synchronized counter   = " + c.safeCount);

        System.out.println("\nProducer-consumer with a buffer of size 2:");
        BoundedBuffer buf = new BoundedBuffer(2);
        Thread producer = new Thread(() -> {
            try { for (int i = 1; i <= 6; i++) buf.put(i); } catch (InterruptedException ignored) { }
        });
        Thread consumer = new Thread(() -> {
            try {
                int sum = 0;
                for (int i = 1; i <= 6; i++) { sum += buf.take(); Thread.sleep(10); }
                System.out.println("  consumer total = " + sum);
            } catch (InterruptedException ignored) { }
        });
        producer.start(); consumer.start();
        producer.join(); consumer.join();
    }
}
