# Course: CSC416 Network Security
# Unit 5: Sender Policy Framework (SPF)
# Evaluates SPF records (RFC 7208 subset: ip4, ip6, a, mx, include,
# redirect, all with + - ~ ? qualifiers) against a simulated DNS for the
# envelope sender domain and the connecting IP; counts DNS lookups (max 10).
# Run: python3 netsec_spf_check.py [domain ip]   (default: built-in test cases)

import ipaddress
import sys

DNS_TXT = {
    "tu.example.np": "v=spf1 ip4:202.70.64.0/24 mx include:_spf.mailhost.example -all",
    "_spf.mailhost.example": "v=spf1 ip4:198.51.100.0/24 ip6:2001:db8::/32 ~all",
    "shop.example.np": "v=spf1 a ~all",
    "news.example.np": "v=spf1 redirect=tu.example.np",
    "open.example.np": "v=spf1 +all",
}
DNS_A = {"shop.example.np": ["203.0.113.7"], "mx1.tu.example.np": ["202.70.65.5"]}
DNS_MX = {"tu.example.np": ["mx1.tu.example.np"]}
QUAL = {"+": "pass", "-": "fail", "~": "softfail", "?": "neutral"}


def check(domain, ip, lookups=None):
    lookups = lookups if lookups is not None else [0]
    record = DNS_TXT.get(domain)
    if not record:
        return "none", "no SPF record"
    ip = ipaddress.ip_address(ip)
    terms = record.split()[1:]
    for term in terms:
        q = term[0] if term[0] in QUAL else "+"
        mech = term.lstrip("+-~?")
        name, _, arg = mech.partition(":")
        hit = False
        if name in ("ip4", "ip6"):
            net = ipaddress.ip_network(arg, strict=False)
            hit = ip.version == net.version and ip in net
        elif name in ("a", "mx", "include"):
            lookups[0] += 1
            if lookups[0] > 10:
                return "permerror", "more than 10 DNS lookups"
            if name == "a":
                hit = str(ip) in DNS_A.get(arg or domain, [])
            elif name == "mx":
                hit = any(str(ip) in DNS_A.get(h, []) for h in DNS_MX.get(arg or domain, []))
            else:
                res, _ = check(arg, str(ip), lookups)
                hit = res == "pass"
        elif name == "all":
            hit = True
        elif name.startswith("redirect="):
            continue
        if hit:
            return QUAL[q], f"matched '{term}' in {domain}"
    for term in terms:
        if term.startswith("redirect="):
            lookups[0] += 1
            return check(term.split("=", 1)[1], str(ip), lookups)
    return "neutral", "no mechanism matched"


if __name__ == "__main__":
    cases = [tuple(sys.argv[1:3])] if len(sys.argv) > 2 else [
        ("tu.example.np", "202.70.64.25"), ("tu.example.np", "202.70.65.5"),
        ("tu.example.np", "198.51.100.9"), ("tu.example.np", "2001:db8::25"),
        ("tu.example.np", "185.220.101.1"), ("shop.example.np", "203.0.113.7"),
        ("shop.example.np", "203.0.113.99"), ("news.example.np", "202.70.64.1"),
        ("open.example.np", "185.220.101.1"), ("nospf.example.np", "1.2.3.4")]
    for domain, ip in cases:
        result, why = check(domain, ip)
        print(f"MAIL FROM @{domain:17} from {ip:15} -> {result:9} ({why})")
    print("\n'+all' lets anyone send as the domain: a misconfiguration.")
