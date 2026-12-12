# Course: CSC416 Network Security
# Unit 6: IP security policy - Security Policy Database (SPD) and Security
# Association Database (SAD). Outbound packets are matched against ordered
# SPD selectors (addresses, protocol, ports) -> PROTECT / BYPASS / DISCARD;
# PROTECT finds the SA (SPI, protocol, mode, algorithms, lifetime) in the
# SAD. Inbound ESP packets are looked up by SPI and checked against the policy.
# Run: python3 netsec_ipsec_policy_sa.py

from ipaddress import ip_address, ip_network

SPD = [  # (name, src net, dst net, protocol, dst port, action, SA name)
    ("vpn-branch", "10.1.0.0/16", "10.2.0.0/16", "any", "any", "PROTECT", "sa-branch"),
    ("ike", "0.0.0.0/0", "0.0.0.0/0", "udp", 500, "BYPASS", None),
    ("db-direct", "10.1.5.0/24", "192.168.9.10/32", "tcp", 5432, "PROTECT", "sa-db"),
    ("block-telnet", "0.0.0.0/0", "0.0.0.0/0", "tcp", 23, "DISCARD", None),
    ("default", "0.0.0.0/0", "0.0.0.0/0", "any", "any", "BYPASS", None),
]
SAD = {
    "sa-branch": {"spi": 0x1001, "proto": "ESP", "mode": "tunnel", "peer": "203.0.113.2",
                  "enc": "AES-256-GCM", "auth": "(integrated)", "lifetime_s": 3600, "seq": 0},
    "sa-db": {"spi": 0x2002, "proto": "AH", "mode": "transport", "peer": "192.168.9.10",
              "enc": "none", "auth": "HMAC-SHA-256-128", "lifetime_s": 28800, "seq": 0},
}


def match(rule, pkt):
    _, src, dst, proto, port, _, _ = rule
    return (ip_address(pkt["src"]) in ip_network(src) and ip_address(pkt["dst"]) in ip_network(dst)
            and proto in ("any", pkt["proto"]) and port in ("any", pkt.get("dport")))


def outbound(pkt):
    for rule in SPD:                                  # first matching selector wins
        if match(rule, pkt):
            name, *_, action, sa_name = rule
            if action != "PROTECT":
                return f"{action:8} (policy '{name}')"
            sa = SAD[sa_name]
            sa["seq"] += 1
            outer = f" outer IP {pkt['src']} -> {sa['peer']}" if sa["mode"] == "tunnel" else ""
            return (f"PROTECT  (policy '{name}') {sa['proto']} {sa['mode']} SPI 0x{sa['spi']:x}"
                    f" seq {sa['seq']} {sa['enc']}/{sa['auth']}{outer}")
    return "DISCARD  (no policy)"


def inbound(spi, inner):
    sa = next((n for n, s in SAD.items() if s["spi"] == spi), None)
    if sa is None:
        return "drop: unknown SPI (no security association)"
    # The SPD is written for outbound traffic: mirror the inbound packet
    # (swap source and destination) before looking up its policy.
    mirrored = dict(inner, src=inner["dst"], dst=inner["src"])
    rule = next(r for r in SPD if match(r, mirrored))
    if rule[6] != sa:
        return f"drop: SA {sa} does not match policy '{rule[0]}' for the inner packet"
    return f"accept via {sa}"


if __name__ == "__main__":
    packets = [
        {"src": "10.1.3.4", "dst": "10.2.8.8", "proto": "tcp", "dport": 443},
        {"src": "10.1.5.20", "dst": "192.168.9.10", "proto": "tcp", "dport": 5432},
        {"src": "10.1.5.20", "dst": "192.168.9.10", "proto": "tcp", "dport": 22},
        {"src": "10.1.3.4", "dst": "198.51.100.7", "proto": "udp", "dport": 500},
        {"src": "10.1.3.4", "dst": "198.51.100.7", "proto": "tcp", "dport": 23},
        {"src": "10.1.3.4", "dst": "10.2.0.1", "proto": "tcp", "dport": 23},
    ]
    print("Outbound processing:")
    for p in packets:
        print(f"   {p['src']:>10} -> {p['dst']:<13} {p['proto']}/{p['dport']:<5} : {outbound(p)}")
    print("\nInbound processing:")
    print("   SPI 0x1001, inner 10.2.8.8 -> 10.1.3.4 (https) :",
          inbound(0x1001, {"src": "10.2.8.8", "dst": "10.1.3.4", "proto": "tcp", "dport": 443}))
    print("   SPI 0x9999                                     :", inbound(0x9999, {}))
    print("   SPI 0x2002 carrying branch traffic             :",
          inbound(0x2002, {"src": "10.1.0.9", "dst": "10.2.3.4", "proto": "tcp", "dport": 80}))
    print("Note: the telnet packet to 10.2.0.1 is PROTECTED, because the VPN rule comes"
          " first - SPD order matters.")
