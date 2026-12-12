# Course: CSC416 Network Security
# Unit 5: DNSSEC - validating the chain of trust
# A resolver validates www.tu.edu.np: RRSIG over the A record with the zone
# key, the zone DNSKEY matched by the DS digest in the parent (edu.np),
# and so on up to the trusted root key. Toy RSA zone keys from public
# Mersenne primes stand in for real keys. A spoofed answer fails.
# Run: python3 netsec_dnssec_validation.py

import hashlib

E = 65537
PRIMES = [2 ** 521 - 1, 2 ** 607 - 1, 2 ** 1279 - 1, 2 ** 2203 - 1]


def keypair(i, j):
    p, q = PRIMES[i], PRIMES[j]
    return (p * q, E), (p * q, pow(E, -1, (p - 1) * (q - 1)))


def h(data):
    return int.from_bytes(hashlib.sha256(data).digest(), "big")


def sign(priv, data):
    return pow(h(data), priv[1], priv[0])


def verify(pub, data, sig):
    return pow(sig, pub[1], pub[0]) == h(data)


def key_bytes(pub):
    return pub[0].to_bytes((pub[0].bit_length() + 7) // 8, "big")


ZONES = {".": keypair(0, 1), "np.": keypair(0, 2), "edu.np.": keypair(1, 2), "tu.edu.np.": keypair(1, 3)}
PARENT = {"tu.edu.np.": "edu.np.", "edu.np.": "np.", "np.": "."}
TRUST_ANCHOR = hashlib.sha256(key_bytes(ZONES["."][0])).hexdigest()   # root KSK digest


def publish():
    """Each zone signs its DNSKEY; each parent publishes and signs a DS for its child."""
    db = {}
    for zone, (pub, priv) in ZONES.items():
        db[(zone, "DNSKEY")] = (pub, sign(priv, b"DNSKEY" + key_bytes(pub)))
        if zone in PARENT:
            ds = hashlib.sha256(key_bytes(pub)).hexdigest()
            parent_priv = ZONES[PARENT[zone]][1]
            db[(zone, "DS")] = (ds, sign(parent_priv, b"DS" + ds.encode()))
    rr = b"www.tu.edu.np. 3600 IN A 202.70.64.10"
    db[("www.tu.edu.np.", "A")] = (rr, sign(ZONES["tu.edu.np."][1], rr))
    return db


def validate(db, answer, zone="tu.edu.np."):
    rr, rrsig = answer
    key, _ = db[(zone, "DNSKEY")]
    ok = verify(key, rr, rrsig)
    print(f"   RRSIG(A) by {zone} key          : {ok}")
    while ok and zone in PARENT:
        key, ksig = db[(zone, "DNSKEY")]
        ds, dssig = db[(zone, "DS")]
        parent = PARENT[zone]
        pkey = db[(parent, "DNSKEY")][0]
        step = (verify(key, b"DNSKEY" + key_bytes(key), ksig)
                and hashlib.sha256(key_bytes(key)).hexdigest() == ds
                and verify(pkey, b"DS" + ds.encode(), dssig))
        print(f"   {zone:12} DNSKEY matches DS signed by {parent:8}: {step}")
        ok, zone = step, parent
    root_ok = hashlib.sha256(key_bytes(db[(".", "DNSKEY")][0])).hexdigest() == TRUST_ANCHOR
    print(f"   root key matches trust anchor          : {root_ok}")
    return ok and root_ok


if __name__ == "__main__":
    db = publish()
    print("Validating the genuine answer:")
    print("   =>", "SECURE" if validate(db, db[("www.tu.edu.np.", "A")]) else "BOGUS")
    spoof = (b"www.tu.edu.np. 3600 IN A 6.6.6.6", db[("www.tu.edu.np.", "A")][1])
    print("Validating a cache-poisoning answer (attacker's IP, old signature):")
    print("   =>", "SECURE" if validate(db, spoof) else "BOGUS (rejected, SERVFAIL)")
