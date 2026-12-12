/* Course: CSC478 Distributed Networking
 * Unit 2: Service discovery in the client-server model - a UDP directory (registry) service
 * Servers REGISTER name -> host:port with a lease (time to live); clients LOOKUP a name and
 * then contact the server directly; expired leases are removed, so a crashed server
 * disappears from the directory. Everything runs locally over UDP.
 * Run: java dn_service_discovery.java
 */
import java.io.IOException;
import java.net.*;
import java.nio.charset.StandardCharsets;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

class dn_service_discovery {
    static final class Entry {
        final String address;
        final long expires;

        Entry(String address, long expires) {
            this.address = address;
            this.expires = expires;
        }
    }

    // ----- the directory server -----
    static void directory(DatagramSocket socket) {
        Map<String, Entry> table = new ConcurrentHashMap<>();
        byte[] buf = new byte[512];
        while (!socket.isClosed()) {
            try {
                DatagramPacket p = new DatagramPacket(buf, buf.length);
                socket.receive(p);
                String[] req = new String(p.getData(), 0, p.getLength(), StandardCharsets.UTF_8).split(" ");
                long now = System.currentTimeMillis();
                table.values().removeIf(e -> e.expires < now);              // drop expired leases
                String reply;
                if (req[0].equals("REGISTER") && req.length == 4) {         // REGISTER name address leaseMs
                    table.put(req[1], new Entry(req[2], now + Long.parseLong(req[3])));
                    reply = "OK registered " + req[1];
                } else if (req[0].equals("LOOKUP") && req.length == 2) {
                    Entry e = table.get(req[1]);
                    reply = e == null ? "NOTFOUND " + req[1] : "FOUND " + e.address;
                } else if (req[0].equals("LIST")) {
                    reply = "SERVICES " + table.keySet();
                } else {
                    reply = "ERR bad request";
                }
                byte[] out = reply.getBytes(StandardCharsets.UTF_8);
                socket.send(new DatagramPacket(out, out.length, p.getSocketAddress()));
            } catch (IOException e) {
                break;
            }
        }
    }

    // ----- a helper used by servers and clients to talk to the directory -----
    static String ask(SocketAddress directory, String request) throws IOException {
        try (DatagramSocket s = new DatagramSocket()) {
            s.setSoTimeout(1000);
            byte[] data = request.getBytes(StandardCharsets.UTF_8);
            s.send(new DatagramPacket(data, data.length, directory));
            byte[] buf = new byte[512];
            DatagramPacket p = new DatagramPacket(buf, buf.length);
            s.receive(p);
            return new String(p.getData(), 0, p.getLength(), StandardCharsets.UTF_8);
        }
    }

    // ----- a real service: a UDP "time" server -----
    static DatagramSocket startTimeServer() throws SocketException {
        DatagramSocket s = new DatagramSocket(0, InetAddress.getLoopbackAddress());
        Thread t = new Thread(() -> {
            byte[] buf = new byte[64];
            while (!s.isClosed()) {
                try {
                    DatagramPacket p = new DatagramPacket(buf, buf.length);
                    s.receive(p);
                    byte[] out = ("time=" + java.time.LocalTime.now().withNano(0)).getBytes(StandardCharsets.UTF_8);
                    s.send(new DatagramPacket(out, out.length, p.getSocketAddress()));
                } catch (IOException e) {
                    break;
                }
            }
        });
        t.setDaemon(true);
        t.start();
        return s;
    }

    public static void main(String[] args) throws Exception {
        DatagramSocket dirSocket = new DatagramSocket(0, InetAddress.getLoopbackAddress());
        Thread dirThread = new Thread(() -> directory(dirSocket));
        dirThread.setDaemon(true);
        dirThread.start();
        SocketAddress dir = dirSocket.getLocalSocketAddress();
        System.out.println("Directory service at " + dir);

        DatagramSocket timeServer = startTimeServer();
        String timeAddr = "127.0.0.1:" + timeServer.getLocalPort();
        System.out.println("time server   -> " + ask(dir, "REGISTER time " + timeAddr + " 5000"));
        System.out.println("printer server-> " + ask(dir, "REGISTER printer 127.0.0.1:9100 300"));
        System.out.println("client LIST   -> " + ask(dir, "LIST"));

        // Client: discover, then use the service directly
        String found = ask(dir, "LOOKUP time");
        System.out.println("client LOOKUP time -> " + found);
        String[] hostPort = found.split(" ")[1].split(":");
        try (DatagramSocket c = new DatagramSocket()) {
            c.setSoTimeout(1000);
            InetSocketAddress server = new InetSocketAddress(hostPort[0], Integer.parseInt(hostPort[1]));
            c.send(new DatagramPacket(new byte[] {1}, 1, server));
            DatagramPacket p = new DatagramPacket(new byte[64], 64);
            c.receive(p);
            System.out.println("client used the service: " + new String(p.getData(), 0, p.getLength(), StandardCharsets.UTF_8));
        }

        Thread.sleep(400);                   // the printer's 300 ms lease runs out (it never renewed)
        System.out.println("after 400 ms, LOOKUP printer -> " + ask(dir, "LOOKUP printer"));
        System.out.println("LIST -> " + ask(dir, "LIST"));
        timeServer.close();
        dirSocket.close();
    }
}
