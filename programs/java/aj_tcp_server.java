/* Course: CSC409 Advanced Java Programming
 * Unit 5: Socket programming using TCP - the server (pair: aj_tcp_client.java)
 * ServerSocket.accept() waits for a client; the server reads lines and answers each one
 * (UPPER-casing it, or replying to TIME and BYE). Iterative: one client at a time.
 * Run: java aj_tcp_server.java [port]     (default port 5000; start before the client)
 */
import java.io.*;
import java.net.ServerSocket;
import java.net.Socket;
import java.nio.charset.StandardCharsets;
import java.time.LocalTime;

class aj_tcp_server {
    public static void main(String[] args) throws IOException {
        int port = args.length > 0 ? Integer.parseInt(args[0]) : 5000;
        try (ServerSocket server = new ServerSocket(port)) {
            System.out.println("Server listening on port " + port);
            while (true) {
                try (Socket client = server.accept();       // blocks until a client connects
                     BufferedReader in = new BufferedReader(new InputStreamReader(client.getInputStream(), StandardCharsets.UTF_8));
                     PrintWriter out = new PrintWriter(new OutputStreamWriter(client.getOutputStream(), StandardCharsets.UTF_8), true)) {
                    System.out.println("Client connected: " + client.getInetAddress().getHostAddress() + ":" + client.getPort());
                    out.println("Welcome! Send text, TIME, or BYE.");
                    String line;
                    while ((line = in.readLine()) != null) {
                        System.out.println("  received: " + line);
                        if (line.equalsIgnoreCase("BYE")) {
                            out.println("Goodbye");
                            break;
                        } else if (line.equalsIgnoreCase("TIME")) {
                            out.println("Server time is " + LocalTime.now().withNano(0));
                        } else {
                            out.println(line.toUpperCase());
                        }
                    }
                    System.out.println("Client disconnected");
                } catch (IOException e) {
                    System.out.println("Client error: " + e.getMessage());
                }
            }
        }
    }
}
