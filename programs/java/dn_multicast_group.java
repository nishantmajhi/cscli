/* Course: CSC478 Distributed Networking
 * Unit 3: Group communication - IP multicast with MulticastSocket
 * Three group members join the multicast group 239.1.2.3:4446; one datagram sent to the
 * group address is delivered to every member (one-to-many, unreliable, unordered).
 * Run: java dn_multicast_group.java   (needs a network interface that allows multicast;
 * on a machine without one, the members time out and say so)
 */
import java.io.IOException;
import java.net.*;
import java.nio.charset.StandardCharsets;
import java.util.concurrent.CountDownLatch;

class dn_multicast_group {
    static final String GROUP = "239.1.2.3";          // administratively scoped multicast address
    static final int PORT = 4446;

    public static void main(String[] args) throws Exception {
        InetAddress groupAddr = InetAddress.getByName(GROUP);
        InetSocketAddress group = new InetSocketAddress(groupAddr, PORT);
        NetworkInterface nif = NetworkInterface.getByInetAddress(InetAddress.getLoopbackAddress());
        CountDownLatch joined = new CountDownLatch(3);

        Thread[] members = new Thread[3];
        for (int i = 0; i < members.length; i++) {
            final String name = "member-" + (i + 1);
            members[i] = new Thread(() -> {
                try (MulticastSocket socket = new MulticastSocket(PORT)) {
                    socket.joinGroup(group, nif);                    // IGMP join on that interface
                    socket.setSoTimeout(3000);
                    joined.countDown();
                    byte[] buf = new byte[256];
                    for (int k = 0; k < 2; k++) {
                        DatagramPacket p = new DatagramPacket(buf, buf.length);
                        socket.receive(p);
                        System.out.println(name + " received \"" + new String(p.getData(), 0, p.getLength(),
                                StandardCharsets.UTF_8) + "\" from " + p.getAddress().getHostAddress());
                    }
                    socket.leaveGroup(group, nif);
                } catch (SocketTimeoutException e) {
                    System.out.println(name + ": no multicast datagram within 3 s (multicast blocked here?)");
                } catch (IOException e) {
                    System.out.println(name + ": " + e);
                    joined.countDown();
                }
            });
            members[i].start();
        }
        joined.await();

        try (MulticastSocket sender = new MulticastSocket()) {
            sender.setTimeToLive(1);                                  // stay on the local network
            if (nif != null) sender.setNetworkInterface(nif);
            for (String msg : new String[] {"election at 10:00", "heartbeat #1"}) {
                byte[] data = msg.getBytes(StandardCharsets.UTF_8);
                sender.send(new DatagramPacket(data, data.length, groupAddr, PORT));   // one send...
                System.out.println("sender: multicast \"" + msg + "\" to " + GROUP + ":" + PORT);
                Thread.sleep(100);
            }
        }
        for (Thread m : members) m.join();                            // ...many receivers
    }
}
