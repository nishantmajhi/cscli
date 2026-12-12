# Course: CSC416 Network Security
# Unit 7: Firewalls - an iptables-style packet filter for a screened subnet (DMZ)
# A three-legged firewall (internet, DMZ, LAN) with INPUT/FORWARD chains,
# default-deny policies, first-match rules with counters and connection
# tracking (ESTABLISHED replies allowed). Also detects rule anomalies:
# shadowed rules (never reached) and redundant rules.
# Run: python3 netsec_packet_filter_firewall.py

from ipaddress import ip_address, ip_network

NETS = {"lan": ip_network("192.168.1.0/24"), "dmz": ip_network("172.16.0.0/24")}
WEB, MAIL = "172.16.0.10", "172.16.0.25"

# chain: list of rules (dict); fields omitted = "any"
RULES = {
    "FORWARD": [
        {"state": "ESTABLISHED", "target": "ACCEPT", "note": "replies to allowed connections"},
        {"dst": WEB, "proto": "tcp", "dport": 443, "target": "ACCEPT", "note": "HTTPS to web server"},
        {"dst": MAIL, "proto": "tcp", "dport": 25, "target": "ACCEPT", "note": "SMTP to mail server"},
        {"src": "192.168.1.0/24", "target": "ACCEPT", "note": "LAN may go anywhere"},
        {"src": "192.168.1.0/24", "proto": "tcp", "dport": 23, "target": "DROP", "note": "no telnet (SHADOWED)"},
        {"src": "172.16.0.0/24", "dst": "192.168.1.0/24", "target": "DROP", "note": "DMZ must not reach LAN"},
        {"dst": WEB, "proto": "tcp", "dport": 443, "target": "ACCEPT", "note": "duplicate (REDUNDANT)"},
    ],
    "INPUT": [
        {"src": "192.168.1.0/24", "proto": "tcp", "dport": 22, "target": "ACCEPT", "note": "admin SSH from LAN"},
        {"proto": "icmp", "target": "ACCEPT", "note": "ping"},
    ],
}
POLICY = {"FORWARD": "DROP", "INPUT": "DROP"}
conntrack = set()
counters = {}


def covers(field, rule, pkt):
    v = rule.get(field)
    if v is None:
        return True
    if field in ("src", "dst"):
        return ip_address(pkt[field]) in ip_network(v)
    return v == pkt.get(field)


def filter_packet(chain, pkt):
    key = (pkt["src"], pkt["dst"], pkt["proto"], pkt.get("sport"), pkt.get("dport"))
    reply = (pkt["dst"], pkt["src"], pkt["proto"], pkt.get("dport"), pkt.get("sport"))
    state = "ESTABLISHED" if reply in conntrack else "NEW"
    for i, r in enumerate(RULES[chain]):
        if all(covers(f, r, pkt) for f in ("src", "dst", "proto", "dport")) and \
                r.get("state", state) == state:
            counters[(chain, i)] = counters.get((chain, i), 0) + 1
            if r["target"] == "ACCEPT" and state == "NEW":
                conntrack.add(key)
            return r["target"], f"rule {i} ({r['note']})"
    return POLICY[chain], "default policy"


def subsumes(a, b):
    """Rule a matches every packet that rule b matches."""
    for f in ("src", "dst"):
        if a.get(f) and (not b.get(f) or not ip_network(b[f]).subnet_of(ip_network(a[f]))):
            return False
    for f in ("proto", "dport", "state"):
        if a.get(f) is not None and a.get(f) != b.get(f):
            return False
    return True


def anomalies(chain):
    rules = RULES[chain]
    for j, b in enumerate(rules):
        for i, a in enumerate(rules[:j]):
            if subsumes(a, b):
                kind = "redundant" if a["target"] == b["target"] else "SHADOWED"
                print(f"   {chain} rule {j} is {kind} by rule {i}: '{b['note']}'")
                break


if __name__ == "__main__":
    traffic = [
        ("FORWARD", {"src": "8.8.8.8", "dst": WEB, "proto": "tcp", "sport": 5555, "dport": 443}),
        ("FORWARD", {"src": WEB, "dst": "8.8.8.8", "proto": "tcp", "sport": 443, "dport": 5555}),
        ("FORWARD", {"src": "8.8.8.8", "dst": WEB, "proto": "tcp", "sport": 5556, "dport": 22}),
        ("FORWARD", {"src": "192.168.1.7", "dst": "93.184.216.34", "proto": "tcp", "sport": 4000, "dport": 23}),
        ("FORWARD", {"src": WEB, "dst": "192.168.1.7", "proto": "tcp", "sport": 7000, "dport": 445}),
        ("FORWARD", {"src": "8.8.8.8", "dst": "192.168.1.7", "proto": "tcp", "sport": 443, "dport": 4001}),
        ("INPUT", {"src": "192.168.1.7", "dst": "192.168.1.1", "proto": "tcp", "sport": 5000, "dport": 22}),
        ("INPUT", {"src": "8.8.8.8", "dst": "192.168.1.1", "proto": "tcp", "sport": 5000, "dport": 22}),
    ]
    for chain, p in traffic:
        verdict, why = filter_packet(chain, p)
        print(f"{chain:7} {p['src']:>13}:{p['sport']:<5} -> {p['dst']:>14}:{p['dport']:<4}"
              f" {verdict:6} {why}")
    print("\nRule hit counters:", {f"{c}[{i}]": n for (c, i), n in sorted(counters.items())})
    print("\nRule anomalies:")
    for chain in RULES:
        anomalies(chain)
