/* Course: CSC478 Distributed Networking
 * Unit 2 and 5: Client-server model with sockets - a concurrent file server and
 * its clients, using a framed (length-prefixed) request/reply protocol.
 * Requests: LIST, GET <name>, PUT <name> <text>. The server is stateless (each request
 * carries all it needs), uses one thread per connection, and replies OK/ERR + data.
 * Run: java dn_socket_file_server.java   (server plus 3 concurrent clients in one JVM)
 * Or separately: java dn_socket_file_server.java server 7000 / java dn_socket_file_server.java client localhost 7000
 */
import java.io.*;
import java.net.ServerSocket;
import java.net.Socket;
import java.nio.charset.StandardCharsets;
import java.util.Map;
import java.util.TreeMap;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.TimeUnit;

class dn_socket_file_server {
    static final Map<String, String> files = new ConcurrentHashMap<>();   // the server's "disk"

    // Framing: every message is a 4-byte length followed by UTF-8 bytes
    static void send(DataOutputStream out, String msg) throws IOException {
        byte[] b = msg.getBytes(StandardCharsets.UTF_8);
        out.writeInt(b.length);
        out.write(b);
        out.flush();
    }

    static String recv(DataInputStream in) throws IOException {
        byte[] b = new byte[in.readInt()];
        in.readFully(b);
        return new String(b, StandardCharsets.UTF_8);
    }

    static String handle(String request) {
        String[] p = request.split(" ", 3);
        switch (p[0]) {
            case "LIST":
                return "OK " + new TreeMap<>(files).keySet();
            case "GET":
                return p.length > 1 && files.containsKey(p[1]) ? "OK " + files.get(p[1]) : "ERR no such file";
            case "PUT":
                if (p.length < 3) return "ERR usage: PUT name text";
                files.put(p[1], p[2]);
                return "OK stored " + p[2].length() + " chars";
            default:
                return "ERR unknown command";
        }
    }

    static void runServer(ServerSocket server, ExecutorService pool) {
        while (!server.isClosed()) {
            try {
                Socket s = server.accept();
                pool.execute(() -> {
                    try (Socket c = s;
                         DataInputStream in = new DataInputStream(c.getInputStream());
                         DataOutputStream out = new DataOutputStream(c.getOutputStream())) {
                        while (true) {
                            String req = recv(in);
                            if (req.equals("QUIT")) break;
                            send(out, handle(req));
                        }
                    } catch (EOFException e) {
                        // client closed
                    } catch (IOException e) {
                        System.out.println("server: " + e.getMessage());
                    }
                });
            } catch (IOException e) {
                break;                                  // server socket closed
            }
        }
    }

    static void runClient(String name, String host, int port, String... requests) throws IOException {
        try (Socket s = new Socket(host, port);
             DataInputStream in = new DataInputStream(s.getInputStream());
             DataOutputStream out = new DataOutputStream(s.getOutputStream())) {
            for (String r : requests) {
                send(out, r);
                String reply = recv(in);
                synchronized (System.out) {
                    System.out.printf("%-8s %-32s -> %s%n", name, r, reply);
                }
            }
            send(out, "QUIT");
        }
    }

    public static void main(String[] args) throws Exception {
        if (args.length > 0 && args[0].equals("server")) {
            int port = args.length > 1 ? Integer.parseInt(args[1]) : 7000;
            System.out.println("File server on port " + port);
            runServer(new ServerSocket(port), Executors.newCachedThreadPool());
            return;
        }
        if (args.length > 0 && args[0].equals("client")) {
            runClient("client", args.length > 1 ? args[1] : "localhost", args.length > 2 ? Integer.parseInt(args[2]) : 7000,
                    "LIST", "PUT hello.txt Hello from a client", "GET hello.txt");
            return;
        }
        ServerSocket server = new ServerSocket(0);
        ExecutorService pool = Executors.newCachedThreadPool();
        Thread t = new Thread(() -> runServer(server, pool));
        t.start();
        int port = server.getLocalPort();
        files.put("readme.txt", "Distributed file server demo");

        // Three clients talk to the server at the same time
        Thread[] clients = {
            new Thread(() -> { try { runClient("alice", "localhost", port, "PUT a.txt alpha", "GET a.txt", "LIST"); } catch (IOException e) { e.printStackTrace(); } }),
            new Thread(() -> { try { runClient("bob", "localhost", port, "PUT b.txt beta", "GET readme.txt", "GET missing.txt"); } catch (IOException e) { e.printStackTrace(); } }),
            new Thread(() -> { try { runClient("carol", "localhost", port, "PUT c.txt gamma", "HELLO", "PUT"); } catch (IOException e) { e.printStackTrace(); } })};
        for (Thread c : clients) c.start();
        for (Thread c : clients) c.join();
        runClient("final", "localhost", port, "LIST");
        server.close();
        pool.shutdown();
        pool.awaitTermination(2, TimeUnit.SECONDS);
        t.join();
    }
}
