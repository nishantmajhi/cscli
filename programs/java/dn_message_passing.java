/* Course: CSC478 Distributed Networking
 * Unit 3 and 5: Message passing - send/receive primitives between processes
 * Each process (a thread) has a mailbox. Asynchronous send returns at once (buffered);
 * synchronous send blocks until the receiver acknowledges; receive blocks (or times out).
 * A pipeline of processes computes squares and a sum using only messages, no shared data.
 * Run: java dn_message_passing.java
 */
import java.util.Map;
import java.util.concurrent.*;

class dn_message_passing {
    static final class Message {
        final String from;
        final String type;
        final int value;
        final CountDownLatch ack;            // non-null for a synchronous send

        Message(String from, String type, int value, CountDownLatch ack) {
            this.from = from;
            this.type = type;
            this.value = value;
            this.ack = ack;
        }
    }

    // The "network": one mailbox (queue) per process name
    static final Map<String, BlockingQueue<Message>> mailboxes = new ConcurrentHashMap<>();

    static void asyncSend(String from, String to, String type, int value) {
        mailboxes.get(to).add(new Message(from, type, value, null));      // returns immediately
    }

    static void syncSend(String from, String to, String type, int value) throws InterruptedException {
        CountDownLatch ack = new CountDownLatch(1);
        mailboxes.get(to).add(new Message(from, type, value, ack));
        ack.await();                                                       // blocked until received
    }

    static Message receive(String me) throws InterruptedException {
        Message m = mailboxes.get(me).take();                              // blocking receive
        if (m.ack != null) m.ack.countDown();
        return m;
    }

    static Message receive(String me, long timeoutMs) throws InterruptedException {
        Message m = mailboxes.get(me).poll(timeoutMs, TimeUnit.MILLISECONDS);
        if (m != null && m.ack != null) m.ack.countDown();
        return m;
    }

    public static void main(String[] args) throws Exception {
        for (String p : new String[] {"producer", "squarer", "summer", "main"}) {
            mailboxes.put(p, new LinkedBlockingQueue<>());
        }

        // squarer: receive numbers, send their squares on
        Thread squarer = new Thread(() -> {
            try {
                while (true) {
                    Message m = receive("squarer");
                    if (m.type.equals("END")) { asyncSend("squarer", "summer", "END", 0); break; }
                    asyncSend("squarer", "summer", "NUM", m.value * m.value);
                }
            } catch (InterruptedException ignored) { }
        });
        // summer: add everything, then report to main with a synchronous send
        Thread summer = new Thread(() -> {
            try {
                int sum = 0, count = 0;
                while (true) {
                    Message m = receive("summer");
                    if (m.type.equals("END")) break;
                    sum += m.value;
                    count++;
                }
                System.out.println("summer: received " + count + " squares, sending result synchronously");
                syncSend("summer", "main", "RESULT", sum);
                System.out.println("summer: main has received the result (send unblocked)");
            } catch (InterruptedException ignored) { }
        });
        squarer.start();
        summer.start();

        // producer (the main thread here): asynchronous sends do not wait
        long t0 = System.nanoTime();
        for (int i = 1; i <= 10; i++) asyncSend("producer", "squarer", "NUM", i);
        asyncSend("producer", "squarer", "END", 0);
        System.out.printf("producer: 11 asynchronous sends returned after %.3f ms%n", (System.nanoTime() - t0) / 1e6);

        Thread.sleep(200);                     // show that the synchronous sender waits for us
        Message result = receive("main");
        System.out.println("main: received " + result.type + " = " + result.value + " from " + result.from
                + " (expected 1^2+...+10^2 = 385)");

        Message none = receive("main", 300);   // receive with timeout
        System.out.println("main: receive with 300 ms timeout returned " + (none == null ? "nothing (timeout)" : none.type));
        squarer.join();
        summer.join();
    }
}
