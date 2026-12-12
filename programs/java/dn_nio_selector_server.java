/* Course: CSC478 Distributed Networking
 * Unit 5: Sockets and system calls - event-driven server with select()
 * Java NIO's Selector wraps the select()/poll()/epoll system calls: ONE thread watches many
 * non-blocking sockets and handles whichever is ready (accept, read). Compare with a
 * thread-per-client server. Here the server echoes lines back in reverse.
 * Run: java dn_nio_selector_server.java   (server thread + 4 clients in one JVM)
 */
import java.io.*;
import java.net.InetSocketAddress;
import java.net.Socket;
import java.nio.ByteBuffer;
import java.nio.channels.SelectionKey;
import java.nio.channels.Selector;
import java.nio.channels.ServerSocketChannel;
import java.nio.channels.SocketChannel;
import java.nio.charset.StandardCharsets;
import java.util.Iterator;

class dn_nio_selector_server {
    static volatile boolean running = true;

    static void serve(ServerSocketChannel serverChannel, Selector selector) throws IOException {
        serverChannel.configureBlocking(false);
        serverChannel.register(selector, SelectionKey.OP_ACCEPT);
        int selects = 0;
        while (running) {
            if (selector.select(200) == 0) continue;              // blocks like the select() system call
            selects++;
            Iterator<SelectionKey> it = selector.selectedKeys().iterator();
            while (it.hasNext()) {
                SelectionKey key = it.next();
                it.remove();
                if (key.isAcceptable()) {                          // a new connection is waiting
                    SocketChannel client = serverChannel.accept();
                    client.configureBlocking(false);
                    client.register(selector, SelectionKey.OP_READ, ByteBuffer.allocate(256));
                    System.out.println("  [selector thread] accepted " + client.getRemoteAddress());
                } else if (key.isReadable()) {                     // data has arrived
                    SocketChannel client = (SocketChannel) key.channel();
                    ByteBuffer buf = (ByteBuffer) key.attachment();
                    int n = client.read(buf);
                    if (n == -1) {
                        key.cancel();
                        client.close();
                        continue;
                    }
                    // A read may return part of a line or several lines: answer only complete lines
                    buf.flip();
                    int lineStart = 0;
                    for (int i = 0; i < buf.limit(); i++) {
                        if (buf.get(i) == '\n') {
                            byte[] lineBytes = new byte[i - lineStart];
                            for (int j = 0; j < lineBytes.length; j++) lineBytes[j] = buf.get(lineStart + j);
                            String line = new String(lineBytes, StandardCharsets.UTF_8).replace("\r", "");
                            String reply = new StringBuilder(line).reverse() + "\n";
                            client.write(ByteBuffer.wrap(reply.getBytes(StandardCharsets.UTF_8)));
                            lineStart = i + 1;
                        }
                    }
                    buf.position(lineStart);
                    buf.compact();                                 // keep an unfinished line for the next read
                }
            }
        }
        System.out.println("  [selector thread] handled all clients with " + selects + " select() wake-ups in ONE thread");
    }

    public static void main(String[] args) throws Exception {
        Selector selector = Selector.open();
        ServerSocketChannel server = ServerSocketChannel.open();
        server.bind(new InetSocketAddress("localhost", 0));
        int port = ((InetSocketAddress) server.getLocalAddress()).getPort();
        Thread serverThread = new Thread(() -> {
            try {
                serve(server, selector);
            } catch (IOException e) {
                e.printStackTrace();
            }
        });
        serverThread.start();

        Thread[] clients = new Thread[4];
        for (int i = 0; i < clients.length; i++) {
            final int id = i + 1;
            clients[i] = new Thread(() -> {
                try (Socket s = new Socket("localhost", port);
                     PrintWriter out = new PrintWriter(new OutputStreamWriter(s.getOutputStream(), StandardCharsets.UTF_8), true);
                     BufferedReader in = new BufferedReader(new InputStreamReader(s.getInputStream(), StandardCharsets.UTF_8))) {
                    for (String w : new String[] {"client" + id, "select", "epoll"}) {
                        out.println(w);
                        String r = in.readLine();
                        synchronized (System.out) {
                            System.out.println("client " + id + ": sent " + w + ", got " + r);
                        }
                    }
                } catch (IOException e) {
                    e.printStackTrace();
                }
            });
            clients[i].start();
        }
        for (Thread c : clients) c.join();
        running = false;
        serverThread.join();
        server.close();
        selector.close();
    }
}
