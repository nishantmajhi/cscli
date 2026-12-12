/* Course: CSC409 Advanced Java Programming
 * Unit 5: Socket programming using UDP - the client (pair: aj_udp_server.java)
 * Sends each message as one DatagramPacket and waits up to 2 s for the reply
 * (setSoTimeout), because UDP may lose packets. "STOP" stops the server.
 * Run: java aj_udp_client.java [host] [port] [messages...]   (default localhost 6000 hello world STOP)
 */
import java.io.IOException;
import java.net.DatagramPacket;
import java.net.DatagramSocket;
import java.net.InetAddress;
import java.net.SocketTimeoutException;
import java.nio.charset.StandardCharsets;
import java.util.Arrays;
import java.util.List;

class aj_udp_client {
    public static void main(String[] args) throws IOException {
        String host = args.length > 0 ? args[0] : "localhost";
        int port = args.length > 1 ? Integer.parseInt(args[1]) : 6000;
        List<String> messages = args.length > 2 ? Arrays.asList(args).subList(2, args.length)
                                                : Arrays.asList("hello", "datagram world", "STOP");
        InetAddress server = InetAddress.getByName(host);
        try (DatagramSocket socket = new DatagramSocket()) {         // any free local port
            socket.setSoTimeout(2000);
            for (String m : messages) {
                byte[] data = m.getBytes(StandardCharsets.UTF_8);
                socket.send(new DatagramPacket(data, data.length, server, port));
                byte[] buf = new byte[1024];
                DatagramPacket reply = new DatagramPacket(buf, buf.length);
                try {
                    socket.receive(reply);
                    System.out.println("sent \"" + m + "\" -> reply \""
                            + new String(reply.getData(), 0, reply.getLength(), StandardCharsets.UTF_8) + "\"");
                } catch (SocketTimeoutException e) {
                    System.out.println("sent \"" + m + "\" -> no reply within 2 s (lost, or server not running)");
                }
            }
        }
    }
}
