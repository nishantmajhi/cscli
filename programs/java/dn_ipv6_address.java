/* Course: CSC478 Distributed Networking
 * Unit 4: Internetworking - IPv6 addressing (and the IPv4 header checksum of TCP/IP)
 * Expands and compresses IPv6 addresses (RFC 5952 rules), classifies them (loopback,
 * link-local, unique local, multicast, global, IPv4-mapped), applies a /64 prefix, builds
 * an EUI-64 interface id from a MAC address, and computes an IPv4 header checksum.
 * Run: java dn_ipv6_address.java
 */
import java.net.Inet6Address;
import java.net.InetAddress;
import java.net.UnknownHostException;

class dn_ipv6_address {
    static int[] groups(byte[] b) {
        int[] g = new int[8];
        for (int i = 0; i < 8; i++) g[i] = ((b[2 * i] & 0xff) << 8) | (b[2 * i + 1] & 0xff);
        return g;
    }

    static String expand(byte[] b) {
        StringBuilder sb = new StringBuilder();
        for (int g : groups(b)) sb.append(sb.length() > 0 ? ":" : "").append(String.format("%04x", g));
        return sb.toString();
    }

    // RFC 5952: drop leading zeros, replace the longest run (>= 2) of zero groups with ::
    static String compress(byte[] b) {
        int[] g = groups(b);
        int bestStart = -1, bestLen = 0;
        for (int i = 0; i < 8; ) {
            if (g[i] == 0) {
                int j = i;
                while (j < 8 && g[j] == 0) j++;
                if (j - i > bestLen) { bestStart = i; bestLen = j - i; }
                i = j;
            } else {
                i++;
            }
        }
        if (bestLen < 2) bestStart = -1;
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < 8; i++) {
            if (i == bestStart) {
                sb.append("::");
                i += bestLen - 1;
                continue;
            }
            if (sb.length() > 0 && !sb.toString().endsWith(":")) sb.append(':');
            sb.append(Integer.toHexString(g[i]));
        }
        return sb.toString();
    }

    static String classify(InetAddress a) {
        byte[] b = a.getAddress();
        if (b.length == 4) return "IPv4 (Java maps ::ffff:a.b.c.d to IPv4)";
        if (a.isLoopbackAddress()) return "loopback ::1";
        if (a.isLinkLocalAddress()) return "link-local fe80::/10";
        if (a.isMulticastAddress()) return "multicast ff00::/8";
        if ((b[0] & 0xfe) == 0xfc) return "unique local fc00::/7";
        if ((b[0] & 0xe0) == 0x20) return "global unicast 2000::/3";
        if (a.isAnyLocalAddress()) return "unspecified ::";
        return "other";
    }

    static int ipv4Checksum(int[] header16) {
        long sum = 0;
        for (int w : header16) sum += w;
        while ((sum >> 16) != 0) sum = (sum & 0xffff) + (sum >> 16);   // add the carries back in
        return (int) (~sum & 0xffff);
    }

    public static void main(String[] args) throws UnknownHostException {
        String[] samples = {"2001:0db8:0000:0000:0000:ff00:0042:8329", "fe80::1ff:fe23:4567:890a", "::1",
                            "ff02::1", "fd12:3456:789a:1::1", "2001:db8:0:1:0:0:0:1", "::"};
        System.out.printf("%-40s %-28s %s%n", "expanded", "compressed", "type");
        for (String s : samples) {
            InetAddress a = InetAddress.getByName(s);                   // literal: no DNS lookup
            byte[] b = a.getAddress();
            System.out.printf("%-40s %-28s %s%n", expand(b), compress(b), classify(a));
        }

        // Network prefix: keep the first 64 bits
        Inet6Address a = (Inet6Address) InetAddress.getByName("2001:db8:abcd:12:1a2b:3c4d:5e6f:7788");
        byte[] net = a.getAddress().clone();
        for (int i = 8; i < 16; i++) net[i] = 0;
        System.out.println("\nAddress " + compress(a.getAddress()) + "/64 -> network " + compress(net) + "/64");

        // EUI-64: split the 48-bit MAC, insert ff:fe, flip the universal/local bit
        int[] mac = {0x00, 0x1a, 0x2b, 0x3c, 0x4d, 0x5e};
        byte[] linkLocal = new byte[16];
        linkLocal[0] = (byte) 0xfe;
        linkLocal[1] = (byte) 0x80;
        int[] eui = {mac[0] ^ 0x02, mac[1], mac[2], 0xff, 0xfe, mac[3], mac[4], mac[5]};
        for (int i = 0; i < 8; i++) linkLocal[8 + i] = (byte) eui[i];
        System.out.println("MAC 00:1a:2b:3c:4d:5e -> EUI-64 link-local address " + compress(linkLocal));

        // IPv4 header checksum (the checksum field itself counted as 0); IPv6 dropped this field
        int[] header = {0x4500, 0x0073, 0x0000, 0x4000, 0x4011, 0x0000, 0xc0a8, 0x0001, 0xc0a8, 0x00c7};
        System.out.printf("IPv4 header checksum = 0x%04x (expected 0xb861)%n", ipv4Checksum(header));
        System.out.println("IPv6 header: 40 bytes fixed, no checksum, no fragmentation by routers, 128-bit addresses.");
    }
}
