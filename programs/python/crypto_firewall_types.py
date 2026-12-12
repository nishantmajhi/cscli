# Course: CSC327 Cryptography
# Unit 6: Firewalls and their types
# Simulates (1) a stateless packet filter with an ordered rule table,
# (2) a stateful inspection firewall that remembers outgoing connections and
# (3) an application-level gateway (HTTP proxy) that inspects content.
# Run: python3 crypto_firewall_types.py

from ipaddress import ip_address, ip_network

# Rules are checked top to bottom; the first match decides (default: deny).
RULES = [
    ("allow", "in", "tcp", "any", "192.168.1.10/32", 80),      # public web server
    ("allow", "in", "tcp", "any", "192.168.1.10/32", 443),
    ("deny", "in", "tcp", "203.0.113.0/24", "any", "any"),      # known bad network
    ("allow", "in", "tcp", "10.10.0.0/16", "192.168.1.20/32", 22),  # admin SSH
    ("allow", "out", "any", "192.168.1.0/24", "any", "any"),     # inside may go out
]


def matches(rule, pkt):
    action, direction, proto, src, dst, port = rule
    return (direction == pkt["dir"]
            and proto in ("any", pkt["proto"])
            and (src == "any" or ip_address(pkt["src"]) in ip_network(src))
            and (dst == "any" or ip_address(pkt["dst"]) in ip_network(dst))
            and port in ("any", pkt["dport"]))


def packet_filter(pkt):
    for i, rule in enumerate(RULES, 1):
        if matches(rule, pkt):
            return rule[0], f"rule {i}"
    return "deny", "default policy"


class StatefulFirewall:
    def __init__(self):
        self.table = set()      # (inside ip, inside port, outside ip, outside port)

    def handle(self, pkt):
        if pkt["dir"] == "out":
            action, why = packet_filter(pkt)
            if action == "allow":
                self.table.add((pkt["src"], pkt["sport"], pkt["dst"], pkt["dport"]))
            return action, why
        key = (pkt["dst"], pkt["dport"], pkt["src"], pkt["sport"])
        if key in self.table:
            return "allow", "reply to tracked connection"
        return packet_filter(pkt)


def http_proxy(request):
    """Application-level gateway: understands HTTP, so it can filter content."""
    method, url = request.split()[:2]
    if method not in ("GET", "POST"):
        return "block", f"method {method} not permitted"
    if "../" in url or "<script>" in url.lower():
        return "block", "suspicious URL content"
    if url.endswith(".exe"):
        return "block", "executable downloads blocked"
    return "forward", "ok"


def pkt(direction, src, sport, dst, dport, proto="tcp"):
    return {"dir": direction, "src": src, "sport": sport, "dst": dst, "dport": dport, "proto": proto}


def main():
    traffic = [
        pkt("in", "198.51.100.7", 50000, "192.168.1.10", 80),
        pkt("in", "203.0.113.9", 50001, "192.168.1.10", 22),
        pkt("in", "10.10.4.4", 50002, "192.168.1.20", 22),
        pkt("in", "198.51.100.7", 50003, "192.168.1.20", 22),
        pkt("out", "192.168.1.55", 40000, "93.184.216.34", 443),
        pkt("in", "93.184.216.34", 443, "192.168.1.55", 40000),
        pkt("in", "93.184.216.34", 443, "192.168.1.56", 40000),
    ]
    print("Packet filter (stateless) vs stateful inspection:")
    fw = StatefulFirewall()
    for p in traffic:
        a1, w1 = packet_filter(p)
        a2, w2 = fw.handle(p)
        desc = f"{p['dir']:3} {p['src']}:{p['sport']} -> {p['dst']}:{p['dport']}"
        print(f"  {desc:48} filter: {a1:5} ({w1:14}) stateful: {a2:5} ({w2})")
    print("The reply to 192.168.1.55 is only allowed by the stateful firewall;")
    print("the unsolicited packet to .56 is still dropped.\n")

    print("Application-level gateway (HTTP proxy):")
    for req in ["GET /index.html HTTP/1.1", "GET /../../etc/passwd HTTP/1.1",
                "PUT /upload HTTP/1.1", "GET /tools/setup.exe HTTP/1.1",
                "GET /search?q=<script>alert(1)</script> HTTP/1.1"]:
        print(f"  {req:50} -> {'%s (%s)' % http_proxy(req)}")


if __name__ == "__main__":
    main()
