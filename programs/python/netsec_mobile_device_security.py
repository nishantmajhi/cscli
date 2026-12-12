# Course: CSC416 Network Security
# Unit 4: Mobile device security - a mobile device management (MDM) policy check
# Evaluates devices that want to join the campus Wi-Fi/e-mail against a
# security policy (OS patch level, screen lock, encryption, jailbreak/
# root, app sources, VPN for untrusted networks) and decides: allow,
# quarantine (fix first) or block.
# Run: python3 netsec_mobile_device_security.py

from datetime import date

TODAY = date(2024, 6, 1)
POLICY = {"min_android": 12, "min_ios": 16, "max_patch_age_days": 90, "min_pin_len": 6}

DEVICES = [
    {"owner": "sita", "os": "android", "version": 14, "patch": date(2024, 5, 5), "pin_len": 6,
     "encrypted": True, "rooted": False, "unknown_sources": False, "vpn": True, "network": "cafe"},
    {"owner": "ram", "os": "android", "version": 11, "patch": date(2023, 8, 1), "pin_len": 4,
     "encrypted": True, "rooted": False, "unknown_sources": True, "vpn": False, "network": "campus"},
    {"owner": "gita", "os": "ios", "version": 17, "patch": date(2024, 4, 20), "pin_len": 6,
     "encrypted": True, "rooted": True, "unknown_sources": False, "vpn": False, "network": "home"},
    {"owner": "hari", "os": "ios", "version": 16, "patch": date(2024, 3, 25), "pin_len": 0,
     "encrypted": False, "rooted": False, "unknown_sources": False, "vpn": False, "network": "cafe"},
]


def evaluate(d):
    block, fix = [], []
    if d["rooted"]:
        block.append("jailbroken/rooted: OS security model bypassed")
    minimum = POLICY["min_android"] if d["os"] == "android" else POLICY["min_ios"]
    if d["version"] < minimum:
        block.append(f"{d['os']} {d['version']} below supported {minimum}")
    age = (TODAY - d["patch"]).days
    if age > POLICY["max_patch_age_days"]:
        fix.append(f"security patch {age} days old")
    if d["pin_len"] < POLICY["min_pin_len"]:
        fix.append("no screen lock" if d["pin_len"] == 0 else f"PIN only {d['pin_len']} digits")
    if not d["encrypted"]:
        fix.append("storage not encrypted (lost phone = data breach)")
    if d["unknown_sources"]:
        fix.append("apps allowed from unknown sources (malware risk)")
    if d["network"] not in ("campus", "home") and not d["vpn"]:
        fix.append("untrusted network without VPN")
    return ("BLOCK" if block else "QUARANTINE" if fix else "ALLOW"), block + fix


if __name__ == "__main__":
    for d in DEVICES:
        decision, reasons = evaluate(d)
        print(f"{d['owner']:5} {d['os']:7} v{d['version']:<3} -> {decision}")
        for r in reasons:
            print(f"      - {r}")
