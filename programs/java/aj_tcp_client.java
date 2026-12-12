/* Course: CSC409 Advanced Java Programming
 * Unit 5: Socket programming using TCP - the client (pair: aj_tcp_server.java or
 * aj_tcp_multithreaded_server.java). Connects with new Socket(host, port), sends lines
 * typed on stdin and prints each reply. Type BYE to finish.
 * Run: java aj_tcp_client.java [host] [port]   (default localhost 5000)
 * Non-interactive test: printf 'hello\nTIME\nBYE\n' | java aj_tcp_client.java
 */
import java.io.*;
import java.net.Socket;
import java.nio.charset.StandardCharsets;

class aj_tcp_client {
    public static void main(String[] args) throws IOException {
        String host = args.length > 0 ? args[0] : "localhost";
        int port = args.length > 1 ? Integer.parseInt(args[1]) : 5000;
        try (Socket socket = new Socket(host, port);
             BufferedReader in = new BufferedReader(new InputStreamReader(socket.getInputStream(), StandardCharsets.UTF_8));
             PrintWriter out = new PrintWriter(new OutputStreamWriter(socket.getOutputStream(), StandardCharsets.UTF_8), true);
             BufferedReader keyboard = new BufferedReader(new InputStreamReader(System.in))) {
            System.out.println("Connected to " + socket.getRemoteSocketAddress() + " from local port " + socket.getLocalPort());
            System.out.println("Server: " + in.readLine());           // welcome line
            String line;
            System.out.print("You: ");
            while ((line = keyboard.readLine()) != null) {
                out.println(line);                                 // send
                String reply = in.readLine();                      // wait for the answer
                if (reply == null) {
                    break;                                         // server closed the connection
                }
                System.out.println("Server: " + reply);
                if (line.equalsIgnoreCase("BYE")) {
                    break;
                }
                System.out.print("You: ");
            }
        } catch (java.net.ConnectException e) {
            System.out.println("Cannot connect to " + host + ":" + port + " - is the server running?");
        }
    }
}
