# Course: CSC416 Network Security
# Unit 5: Domain-based Message Authentication, Reporting and Conformance (DMARC)
# DMARC passes when SPF or DKIM passes AND is aligned with the From:
# domain (relaxed = same organisational domain, strict = exact). Applies
# the domain's policy (none / quarantine / reject, pct) and prints an
# aggregate report like the rua= XML summary.
# Run: python3 netsec_dmarc_policy.py

from collections import Counter

DMARC = {"tu.example.np": {"p": "reject", "adkim": "r", "aspf": "r", "pct": 100,
                           "rua": "mailto:dmarc@tu.example.np"},
         "shop.example.np": {"p": "quarantine", "adkim": "s", "aspf": "s", "pct": 100,
                             "rua": "mailto:d@shop.example.np"}}

MESSAGES = [  # From domain, SPF result + envelope domain, DKIM result + d= domain, source IP
    ("tu.example.np", ("pass", "tu.example.np"), ("pass", "tu.example.np"), "202.70.64.25"),
    ("tu.example.np", ("pass", "bounce.tu.example.np"), ("none", None), "202.70.64.26"),
    ("tu.example.np", ("pass", "mailer.example.com"), ("pass", "mailer.example.com"), "198.51.100.4"),
    ("tu.example.np", ("fail", "tu.example.np"), ("none", None), "185.220.101.1"),
    ("tu.example.np", ("softfail", "tu.example.np"), ("pass", "lists.tu.example.np"), "203.0.113.50"),
    ("shop.example.np", ("pass", "mail.shop.example.np"), ("pass", "mail.shop.example.np"), "203.0.113.7"),
    ("shop.example.np", ("pass", "shop.example.np"), ("none", None), "203.0.113.7"),
]


def org_domain(d):
    return ".".join(d.split(".")[-3:])          # good enough for *.example.np


def aligned(auth_domain, from_domain, mode):
    if auth_domain is None:
        return False
    return auth_domain == from_domain if mode == "s" else org_domain(auth_domain) == org_domain(from_domain)


def evaluate(msg):
    frm, (spf, spf_d), (dkim, dkim_d), ip = msg
    pol = DMARC[frm]
    spf_ok = spf == "pass" and aligned(spf_d, frm, pol["aspf"])
    dkim_ok = dkim == "pass" and aligned(dkim_d, frm, pol["adkim"])
    result = "pass" if spf_ok or dkim_ok else "fail"
    action = "deliver" if result == "pass" else pol["p"]
    return spf_ok, dkim_ok, result, action


if __name__ == "__main__":
    report = Counter()
    print(f"{'From':16}{'source IP':15}{'SPF aligned':>12}{'DKIM aligned':>13}{'DMARC':>7}  action")
    for m in MESSAGES:
        spf_ok, dkim_ok, result, action = evaluate(m)
        report[(m[0], m[3], result, action)] += 1
        print(f"{m[0]:16}{m[3]:15}{str(spf_ok):>12}{str(dkim_ok):>13}{result:>7}  {action}")
    print("\nAggregate report (what receivers send to the rua= address):")
    for (dom, ip, res, act), n in sorted(report.items()):
        print(f"   to {DMARC[dom]['rua']:28} source {ip:14} count {n} dmarc={res} disposition={act}")
    print("Message 3 passes SPF/DKIM for mailer.example.com but is NOT aligned with"
          " tu.example.np, so DMARC stops this spoofing.")
