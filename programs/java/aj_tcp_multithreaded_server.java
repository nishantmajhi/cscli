/* Course: CSC409 Advanced Java Programming
 * Unit 5: TCP socket programming - a multithreaded (concurrent) server
 * The main thread only accepts connections; each client is served by a worker thread from
 * a thread pool, so many clients are handled at once (compare aj_tcp_server.java, which
 * serves one at a time). Same protocol: replies in UPPER case, TIME, BYE.
 * Run: java aj_tcp_multithreaded_server.java [port]   (default 5000)
 * Clients: run aj_tcp_client.java in several terminals at the same time.
 */
import java.io.*;
import java.net.ServerSocket;
import java.net.Socket;
import java.nio.charset.StandardCharsets;
import java.time.LocalTime;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.atomic.AtomicInteger;

class aj_tcp_multithreaded_server {
    private static final AtomicInteger online = new AtomicInteger();   // shared, thread-safe counter

    static class ClientHandler implements Runnable {
        private final Socket socket;
        private final int id;

        ClientHandler(Socket socket, int id) {
            this.socket = socket;
            this.id = id;
        }

        @Override
        public void run() {
            String thread = Thread.currentThread().getName();
            online.incrementAndGet();
            try (Socket s = socket;
                 BufferedReader in = new BufferedReader(new InputStreamReader(s.getInputStream(), StandardCharsets.UTF_8));
                 PrintWriter out = new PrintWriter(new OutputStreamWriter(s.getOutputStream(), StandardCharsets.UTF_8), true)) {
                out.println("Welcome client " + id + ", served by " + thread + " (" + online.get() + " online)");
                String line;
                while ((line = in.readLine()) != null) {
                    System.out.println(thread + " client " + id + ": " + line);
                    if (line.equalsIgnoreCase("BYE")) {
                        out.println("Goodbye client " + id);
                        break;
                    } else if (line.equalsIgnoreCase("TIME")) {
                        out.println("Server time is " + LocalTime.now().withNano(0));
                    } else {
                        out.println(line.toUpperCase());
                    }
                }
            } catch (IOException e) {
                System.out.println("client " + id + " error: " + e.getMessage());
            } finally {
                online.decrementAndGet();
                System.out.println("client " + id + " finished");
            }
        }
    }

    public static void main(String[] args) throws IOException {
        int port = args.length > 0 ? Integer.parseInt(args[0]) : 5000;
        ExecutorService pool = Executors.newFixedThreadPool(10);     // up to 10 clients at once
        try (ServerSocket server = new ServerSocket(port)) {
            System.out.println("Multithreaded server on port " + port);
            int nextId = 1;
            while (true) {
                Socket s = server.accept();
                System.out.println("Accepted " + s.getRemoteSocketAddress());
                pool.execute(new ClientHandler(s, nextId++));         // hand over and accept the next one
            }
        } finally {
            pool.shutdown();
        }
    }
}
