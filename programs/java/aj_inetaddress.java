/* Course: CSC409 Advanced Java Programming
 * Unit 5: Network Programming - IP addresses, ports and the InetAddress class
 * Local host, loopback, DNS lookup of a name (all addresses), reverse lookup, address
 * type checks (IPv4/IPv6, loopback, site-local, multicast) and well-known ports.
 * Run: java aj_inetaddress.java [hostname]   (default hostname: example.com; lookups need DNS)
 */
import java.net.Inet4Address;
import java.net.Inet6Address;
import java.net.InetAddress;
import java.net.UnknownHostException;

class aj_inetaddress {
    static void describe(InetAddress a) {
        String kind = a instanceof Inet4Address ? "IPv4" : a instanceof Inet6Address ? "IPv6" : "?";
        System.out.printf("  %-40s %s loopback=%b siteLocal=%b multicast=%b%n", a.getHostAddress(), kind,
                a.isLoopbackAddress(), a.isSiteLocalAddress(), a.isMulticastAddress());
    }

    public static void main(String[] args) throws UnknownHostException {
        String host = args.length > 0 ? args[0] : "example.com";

        InetAddress local = InetAddress.getLocalHost();
        System.out.println("Local host: " + local.getHostName() + " / " + local.getHostAddress());
        System.out.println("Loopback  : " + InetAddress.getLoopbackAddress());

        // Creating addresses from literal IPs does not need DNS
        System.out.println("Address checks:");
        for (String ip : new String[] {"127.0.0.1", "192.168.1.10", "8.8.8.8", "224.0.0.251", "::1", "fe80::1"}) {
            describe(InetAddress.getByName(ip));
        }
        byte[] raw = {10, 0, 0, 1};
        System.out.println("From bytes {10,0,0,1}: " + InetAddress.getByAddress(raw).getHostAddress());

        // DNS lookups
        try {
            System.out.println("All addresses of " + host + ":");
            for (InetAddress a : InetAddress.getAllByName(host)) {
                describe(a);
            }
            InetAddress first = InetAddress.getByName(host);
            System.out.println("Reverse lookup of " + first.getHostAddress() + ": " + first.getCanonicalHostName());
        } catch (UnknownHostException e) {
            System.out.println("Cannot resolve " + host + " (no network or DNS?): " + e.getMessage());
        }

        System.out.println("Well-known ports: FTP 21, SSH 22, SMTP 25, DNS 53, HTTP 80, POP3 110, IMAP 143, HTTPS 443");
        System.out.println("TCP = connection-oriented, reliable byte stream; UDP = connectionless datagrams");
    }
}
