# Course: CSC327 Cryptography
# Unit 6: Public Key Infrastructure - Digital certificates and chains of trust
# A root CA signs an intermediate CA, which signs a server certificate (all
# with small RSA keys). The verifier walks the chain to the trusted root,
# checking signatures, validity dates and a revocation list (CRL).
# Run: python3 crypto_x509_pki_simulation.py

import hashlib
import json
import random


def is_prime(n):
    if n < 2 or n % 2 == 0:
        return n == 2
    d, s = n - 1, 0
    while d % 2 == 0:
        d, s = d // 2, s + 1
    for a in (2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37):
        if a >= n:
            break
        x = pow(a, d, n)
        if x in (1, n - 1):
            continue
        for _ in range(s - 1):
            x = x * x % n
            if x == n - 1:
                break
        else:
            return False
    return True


def rsa_keypair(rng, bits=512):
    def prime():
        while True:
            p = rng.getrandbits(bits // 2) | (3 << (bits // 2 - 2)) | 1
            if is_prime(p):
                return p
    while True:
        p, q = prime(), prime()
        phi = (p - 1) * (q - 1)
        if p != q and phi % 65537:
            return {"e": 65537, "n": p * q}, {"d": pow(65537, -1, phi), "n": p * q}


def digest(body):
    return int.from_bytes(hashlib.sha256(json.dumps(body, sort_keys=True).encode()).digest(), "big")


def issue(subject, subject_pub, issuer, issuer_priv, serial, valid, is_ca):
    body = {"version": 3, "serial": serial, "subject": subject, "issuer": issuer,
            "not_before": valid[0], "not_after": valid[1],
            "public_key": subject_pub, "basic_constraints_ca": is_ca}
    sig = pow(digest(body) % issuer_priv["n"], issuer_priv["d"], issuer_priv["n"])
    return {"tbs": body, "signature": sig}


def verify_chain(chain, trusted_roots, crl, today):
    for i, cert in enumerate(chain):
        body = cert["tbs"]
        issuer_cert = chain[i + 1] if i + 1 < len(chain) else trusted_roots.get(body["issuer"])
        if issuer_cert is None:
            return f"untrusted issuer {body['issuer']}"
        pub = issuer_cert["tbs"]["public_key"]
        if pow(cert["signature"], pub["e"], pub["n"]) != digest(body) % pub["n"]:
            return f"bad signature on {body['subject']}"
        if not body["not_before"] <= today <= body["not_after"]:
            return f"{body['subject']} expired or not yet valid"
        if body["serial"] in crl:
            return f"{body['subject']} is revoked"
        if i > 0 and not body["basic_constraints_ca"]:
            return f"{body['subject']} is not allowed to act as a CA"
    return "OK: chain is valid"


def main():
    rng = random.Random(99)
    root_pub, root_priv = rsa_keypair(rng)
    int_pub, int_priv = rsa_keypair(rng)
    srv_pub, srv_priv = rsa_keypair(rng)

    root = issue("Root CA", root_pub, "Root CA", root_priv, 1, (20200101, 20401231), True)
    inter = issue("Intermediate CA", int_pub, "Root CA", root_priv, 2, (20220101, 20301231), True)
    server = issue("www.example.edu.np", srv_pub, "Intermediate CA", int_priv, 1001,
                   (20260101, 20271231), False)

    print("Server certificate fields:")
    for k, v in server["tbs"].items():
        if k != "public_key":
            print(f"   {k:22}: {v}")
    print("   signature            :", hex(server["signature"])[:40] + "...")

    trusted = {"Root CA": root}
    chain = [server, inter]
    print("\nChecks (today = 20261205):")
    print("  normal chain        ->", verify_chain(chain, trusted, set(), 20261205))
    print("  after expiry date   ->", verify_chain(chain, trusted, set(), 20280301))
    print("  server revoked      ->", verify_chain(chain, trusted, {1001}, 20261205))
    tampered = json.loads(json.dumps(server))
    tampered["tbs"]["subject"] = "www.evil.com"
    print("  subject tampered    ->", verify_chain([tampered, inter], trusted, set(), 20261205))
    rogue_pub, rogue_priv = rsa_keypair(rng)
    rogue = issue("www.example.edu.np", srv_pub, "Root CA", rogue_priv, 7, (20260101, 20271231), False)
    print("  signed by rogue key ->", verify_chain([rogue], trusted, set(), 20261205))


if __name__ == "__main__":
    main()
