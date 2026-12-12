# Course: CSC416 Network Security
# Unit 5: DomainKeys Identified Mail (DKIM)
# The sending domain signs selected headers and a hash of the body:
# relaxed canonicalisation, bh = base64(SHA-256(body)), a DKIM-Signature
# header with b= (RSA over SHA-256; toy key from public Mersenne primes),
# public key published at selector._domainkey.domain. The receiver
# verifies; a modified body or header fails, while re-wrapped whitespace passes.
# Run: python3 netsec_dkim_signature.py

import base64
import hashlib
import re

E = 65537
P, Q = 2 ** 521 - 1, 2 ** 607 - 1
PUB, PRIV = (P * Q, E), (P * Q, pow(E, -1, (P - 1) * (Q - 1)))
DNS = {"mail2024._domainkey.tu.example.np": PUB}          # published public key
SIGNED_HEADERS = ["from", "to", "subject", "date"]


def canon_header(name, value):
    """Relaxed: lowercase name, unfold, collapse whitespace, trim."""
    value = re.sub(r"\s+", " ", value.replace("\r\n", "").replace("\n", "")).strip()
    return f"{name.lower()}:{value}\r\n"


def canon_body(body):
    lines = [re.sub(r"[ \t]+", " ", l).rstrip() for l in body.replace("\r\n", "\n").split("\n")]
    while lines and lines[-1] == "":
        lines.pop()
    return "\r\n".join(lines) + "\r\n"


def to_int(b):
    return int.from_bytes(hashlib.sha256(b).digest(), "big")


def sign(headers, body, domain="tu.example.np", selector="mail2024"):
    bh = base64.b64encode(hashlib.sha256(canon_body(body).encode()).digest()).decode()
    dkim = (f"v=1; a=rsa-sha256; c=relaxed/relaxed; d={domain}; s={selector};"
            f" h={':'.join(SIGNED_HEADERS)}; bh={bh}; b=")
    data = "".join(canon_header(h, headers[h]) for h in SIGNED_HEADERS)
    data += canon_header("dkim-signature", dkim).rstrip("\r\n")
    sig = pow(to_int(data.encode()), PRIV[1], PRIV[0])
    return dkim + base64.b64encode(sig.to_bytes((sig.bit_length() + 7) // 8, "big")).decode()


def verify(headers, body, dkim):
    tags = dict(t.strip().split("=", 1) for t in dkim.split(";") if "=" in t)
    key = DNS.get(f"{tags['s']}._domainkey.{tags['d']}")
    bh = base64.b64encode(hashlib.sha256(canon_body(body).encode()).digest()).decode()
    if bh != tags["bh"]:
        return "fail (body hash mismatch)"
    unsigned = dkim[:dkim.index("b=", dkim.index("bh=") + 3) + 2]
    data = "".join(canon_header(h, headers[h]) for h in tags["h"].split(":"))
    data += canon_header("dkim-signature", unsigned).rstrip("\r\n")
    sig = int.from_bytes(base64.b64decode(tags["b"]), "big")
    return "pass" if pow(sig, key[1], key[0]) == to_int(data.encode()) else "fail (bad signature)"


if __name__ == "__main__":
    headers = {"from": "Exam Section <exam@tu.example.np>", "to": "student@campus.example.np",
               "subject": "Results published", "date": "Sat, 1 Jun 2024 10:00:00 +0545"}
    body = "Dear student,\n\nResults are on the notice board.\n"
    dkim = sign(headers, body)
    print("DKIM-Signature:", dkim[:110] + "...")
    print("\nReceiver verification:")
    print("   unchanged message          :", verify(headers, body, dkim))
    print("   whitespace re-wrapped      :", verify(
        dict(headers, subject="Results   published"), body.replace("\n\n", "\n  \n") + "\n\n", dkim))
    print("   body changed in transit    :", verify(headers, body.replace("notice board", "fake site"), dkim))
    print("   subject changed in transit :", verify(dict(headers, subject="Results cancelled"), body, dkim))
