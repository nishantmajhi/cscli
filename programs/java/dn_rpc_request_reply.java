/* Course: CSC478 Distributed Networking
 * Unit 3: Communication Paradigm - Remote Procedure Call (RPC) built by hand
 * The client stub marshals the procedure name and arguments into a request message,
 * sends it over TCP and unmarshals the reply; the server skeleton unmarshals, dispatches
 * to the real procedure and marshals the result (or an error). Request ids match replies.
 * Run: java dn_rpc_request_reply.java   (server and client run in one JVM on a free port)
 */
import java.io.*;
import java.net.ServerSocket;
import java.net.Socket;
import java.util.HashMap;
import java.util.Map;
import java.util.function.Function;

class dn_rpc_request_reply {
    // ----- Server side: the remote procedures and the skeleton -----
    static final Map<String, Function<long[], Long>> PROCEDURES = new HashMap<>();
    static {
        PROCEDURES.put("add", a -> a[0] + a[1]);
        PROCEDURES.put("multiply", a -> a[0] * a[1]);
        PROCEDURES.put("factorial", a -> {
            long f = 1;
            for (long i = 2; i <= a[0]; i++) f *= i;
            return f;
        });
        PROCEDURES.put("gcd", a -> {
            long x = a[0], y = a[1];
            while (y != 0) { long t = x % y; x = y; y = t; }
            return x;
        });
    }

    static void serve(ServerSocket server) {
        try (Socket s = server.accept();
             DataInputStream in = new DataInputStream(new BufferedInputStream(s.getInputStream()));
             DataOutputStream out = new DataOutputStream(new BufferedOutputStream(s.getOutputStream()))) {
            while (true) {
                int requestId;
                try {
                    requestId = in.readInt();                 // request message: id, name, argc, args
                } catch (EOFException e) {
                    break;                                    // client closed the connection
                }
                String name = in.readUTF();
                long[] args = new long[in.readInt()];
                for (int i = 0; i < args.length; i++) args[i] = in.readLong();
                System.out.printf("  [skeleton] request %d: %s%s%n", requestId, name, java.util.Arrays.toString(args));

                Function<long[], Long> proc = PROCEDURES.get(name);
                out.writeInt(requestId);                      // reply message: id, status, result/error
                if (proc == null) {
                    out.writeBoolean(false);
                    out.writeUTF("no such procedure: " + name);
                } else {
                    out.writeBoolean(true);
                    out.writeLong(proc.apply(args));
                }
                out.flush();
            }
        } catch (IOException e) {
            System.out.println("server error: " + e);
        }
    }

    // ----- Client side: the stub hides the messages behind ordinary method calls -----
    static class CalculatorStub implements Closeable {
        private final Socket socket;
        private final DataInputStream in;
        private final DataOutputStream out;
        private int nextId = 1;

        CalculatorStub(String host, int port) throws IOException {
            socket = new Socket(host, port);
            in = new DataInputStream(new BufferedInputStream(socket.getInputStream()));
            out = new DataOutputStream(new BufferedOutputStream(socket.getOutputStream()));
        }

        private long call(String name, long... args) throws IOException {
            int id = nextId++;
            out.writeInt(id);                                 // marshal
            out.writeUTF(name);
            out.writeInt(args.length);
            for (long a : args) out.writeLong(a);
            out.flush();                                      // send, then block for the reply
            int replyId = in.readInt();
            if (replyId != id) throw new IOException("reply " + replyId + " does not match request " + id);
            if (!in.readBoolean()) throw new IOException("remote error: " + in.readUTF());
            return in.readLong();                             // unmarshal
        }

        long add(long a, long b) throws IOException { return call("add", a, b); }
        long multiply(long a, long b) throws IOException { return call("multiply", a, b); }
        long factorial(long n) throws IOException { return call("factorial", n); }
        long gcd(long a, long b) throws IOException { return call("gcd", a, b); }
        long unknown() throws IOException { return call("sqrt", 2); }

        @Override public void close() throws IOException { socket.close(); }
    }

    public static void main(String[] args) throws Exception {
        ServerSocket server = new ServerSocket(0);           // any free port
        Thread serverThread = new Thread(() -> serve(server), "rpc-server");
        serverThread.start();

        try (CalculatorStub calc = new CalculatorStub("localhost", server.getLocalPort())) {
            System.out.println("add(17, 25)      = " + calc.add(17, 25));
            System.out.println("multiply(12, 12) = " + calc.multiply(12, 12));
            System.out.println("factorial(15)    = " + calc.factorial(15));
            System.out.println("gcd(462, 1071)   = " + calc.gcd(462, 1071));
            try {
                calc.unknown();
            } catch (IOException e) {
                System.out.println("sqrt(2)          -> " + e.getMessage());
            }
        }
        serverThread.join();
        server.close();
        System.out.println("RPC semantics here: at-most-once over one reliable TCP connection (no retries).");
    }
}
