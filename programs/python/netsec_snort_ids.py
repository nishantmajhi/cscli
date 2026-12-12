# Course: CSC416 Network Security
# Unit 7: Intrusion detection - a signature-based network IDS (Snort-like)
# Parses Snort-style rules (action proto src sport -> dst dport (msg;
# content; nocase; flags; threshold)) and matches them against a captured
# packet list, raising alerts; includes a threshold rule for brute force.
# Run: python3 netsec_snort_ids.py

import re
from collections import defaultdict

RULES = r"""
alert tcp any any -> $HOME_NET 80 (msg:"SQL injection attempt"; content:"' or 1=1"; nocase; sid:1001;)
alert tcp any any -> $HOME_NET 80 (msg:"Directory traversal"; content:"../"; sid:1002;)
alert tcp any any -> $HOME_NET 80 (msg:"XSS script tag"; content:"<script"; nocase; sid:1003;)
alert tcp any any -> $HOME_NET 23 (msg:"Telnet connection attempt"; flags:S; sid:1004;)
alert tcp any any -> $HOME_NET 22 (msg:"SSH brute force"; flags:S; threshold:5,60; sid:1005;)
alert icmp any any -> $HOME_NET any (msg:"Large ICMP (possible ping of death)"; dsize:>1000; sid:1006;)
"""
HOME_NET = "10.0.0."

PACKETS = [  # time, proto, src, sport, dst, dport, flags, payload
    (1, "tcp", "203.0.113.5", 40000, "10.0.0.10", 80, "PA", "GET /index.php?id=5 HTTP/1.1"),
    (2, "tcp", "203.0.113.5", 40001, "10.0.0.10", 80, "PA", "GET /login.php?user=admin' OR 1=1-- HTTP/1.1"),
    (3, "tcp", "198.51.100.9", 5100, "10.0.0.10", 80, "PA", "GET /../../etc/passwd HTTP/1.1"),
    (4, "tcp", "198.51.100.9", 5101, "10.0.0.10", 80, "PA", "POST /comment body=<SCRIPT>alert(1)</SCRIPT>"),
    (5, "tcp", "192.0.2.77", 6000, "10.0.0.5", 23, "S", ""),
    (6, "icmp", "192.0.2.80", 0, "10.0.0.5", 0, "", "X" * 1400),
] + [(10 + i, "tcp", "192.0.2.66", 7000 + i, "10.0.0.5", 22, "S", "") for i in range(7)]


def parse(text):
    rules = []
    for line in text.strip().splitlines():
        m = re.match(r"(\w+) (\w+) (\S+) (\S+) -> (\S+) (\S+) \((.*)\)", line)
        action, proto, src, sport, dst, dport, opts = m.groups()
        r = {"proto": proto, "dport": dport, "dst": dst, "opts": {}}
        for opt in filter(None, (o.strip() for o in opts.split(";"))):
            k, _, v = opt.partition(":")
            r["opts"][k] = v.strip('"') if v else True
        rules.append(r)
    return rules


def matches(r, p):
    t, proto, src, sport, dst, dport, flags, payload = p
    o = r["opts"]
    if r["proto"] != proto or (r["dst"] == "$HOME_NET" and not dst.startswith(HOME_NET)):
        return False
    if r["dport"] != "any" and int(r["dport"]) != dport:
        return False
    if "flags" in o and o["flags"] != flags:
        return False
    if "content" in o:
        hay, needle = (payload.lower(), o["content"].lower()) if "nocase" in o else (payload, o["content"])
        if needle not in hay:
            return False
    if "dsize" in o and not len(payload) > int(o["dsize"].lstrip(">")):
        return False
    return True


if __name__ == "__main__":
    rules = parse(RULES)
    print(f"Loaded {len(rules)} rules; inspecting {len(PACKETS)} packets\n")
    seen = defaultdict(list)
    for p in PACKETS:
        for r in rules:
            if not matches(r, p):
                continue
            o = r["opts"]
            if "threshold" in o:                      # count, seconds per source
                count, secs = map(int, o["threshold"].split(","))
                times = [t for t in seen[(o["sid"], p[2])] if p[0] - t < secs] + [p[0]]
                seen[(o["sid"], p[2])] = times
                if len(times) != count:
                    continue
            print(f"[**] [sid {o['sid']}] {o['msg']} [**]  t={p[0]} {p[1].upper()}"
                  f" {p[2]}:{p[3]} -> {p[4]}:{p[5]}")
