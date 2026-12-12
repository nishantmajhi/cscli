/* Course: CSC409 Advanced Java Programming
 * Unit 5: Socket programming using UDP - the server (pair: aj_udp_client.java)
 * DatagramSocket bound to a port receives DatagramPackets; for each one it replies to the
 * sender's address and port with the reversed text. No connection, no delivery guarantee.
 * Run: java aj_udp_server.java [port]   (default 6000; start before the client)
 */
import java.io.IOException;
import java.net.DatagramPacket;
import java.net.DatagramSocket;
import java.nio.charset.StandardCharsets;

class aj_udp_server {
    public static void main(String[] args) throws IOException {
        int port = args.length > 0 ? Integer.parseInt(args[0]) : 6000;
        try (DatagramSocket socket = new DatagramSocket(port)) {
            System.out.println("UDP server waiting on port " + port);
            byte[] buffer = new byte[1024];
            while (true) {
                DatagramPacket request = new DatagramPacket(buffer, buffer.length);
                socket.receive(request);                               // blocks until a datagram arrives
                String text = new String(request.getData(), 0, request.getLength(), StandardCharsets.UTF_8);
                System.out.println("From " + request.getAddress().getHostAddress() + ":" + request.getPort() + " -> " + text);

                String answer = text.equals("STOP") ? "server stopping" : new StringBuilder(text).reverse().toString();
                byte[] data = answer.getBytes(StandardCharsets.UTF_8);
                // Reply to whoever sent the request
                socket.send(new DatagramPacket(data, data.length, request.getAddress(), request.getPort()));
                if (text.equals("STOP")) {
                    break;
                }
            }
        }
    }
}
