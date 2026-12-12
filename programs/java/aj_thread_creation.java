/* Course: CSC409 Advanced Java Programming
 * Unit 1: Concurrency - writing multithreaded programs, thread states, properties and priorities.
 * Creates threads by extending Thread, implementing Runnable and with a lambda; shows
 * getState(), join(), sleep(), names, daemon flag, priorities and interrupt().
 * Run: java aj_thread_creation.java
 */
class aj_thread_creation {
    // Way 1: extend Thread and override run()
    static class Counter extends Thread {
        Counter(String name) { super(name); }
        @Override public void run() {
            for (int i = 1; i <= 3; i++) {
                System.out.println("  " + getName() + " count " + i);
                try { Thread.sleep(20); } catch (InterruptedException e) { return; }
            }
        }
    }

    // Way 2: implement Runnable (preferred: the class can still extend something else)
    static class Printer implements Runnable {
        public void run() {
            System.out.println("  Runnable running in " + Thread.currentThread().getName());
        }
    }

    public static void main(String[] args) throws InterruptedException {
        Thread t1 = new Counter("Counter-A");
        Thread t2 = new Thread(new Printer(), "Printer-B");
        Thread t3 = new Thread(() -> System.out.println("  lambda thread says hi"), "Lambda-C"); // Way 3

        System.out.println("t1 state before start: " + t1.getState());   // NEW
        t1.setPriority(Thread.MAX_PRIORITY);                              // 10 (a hint to the scheduler)
        t2.setPriority(Thread.MIN_PRIORITY);                              // 1
        t1.start(); t2.start(); t3.start();
        Thread.sleep(5);
        System.out.println("t1 state while sleeping: " + t1.getState()); // TIMED_WAITING (or RUNNABLE)
        t1.join(); t2.join(); t3.join();                                  // wait for them to finish
        System.out.println("t1 state after join: " + t1.getState());     // TERMINATED
        System.out.println("Priorities: t1=" + t1.getPriority() + " t2=" + t2.getPriority()
                + " main=" + Thread.currentThread().getPriority());

        // Blocked state: a thread waiting for a lock held by another thread
        Object lock = new Object();
        Thread waiter = new Thread(() -> { synchronized (lock) { System.out.println("  waiter got the lock"); } });
        synchronized (lock) {
            waiter.start();
            Thread.sleep(50);
            System.out.println("waiter state while main holds lock: " + waiter.getState()); // BLOCKED
        }
        waiter.join();

        // interrupt(): politely ask a sleeping thread to stop
        Thread sleeper = new Thread(() -> {
            try {
                Thread.sleep(10_000);
            } catch (InterruptedException e) {
                System.out.println("  sleeper was interrupted, exiting early");
            }
        });
        sleeper.setDaemon(true);   // daemon threads do not keep the JVM alive
        sleeper.start();
        sleeper.interrupt();
        sleeper.join();
        System.out.println("isDaemon = " + sleeper.isDaemon() + ", isAlive = " + sleeper.isAlive());
    }
}
