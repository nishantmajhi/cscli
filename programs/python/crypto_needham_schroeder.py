# Course: CSC327 Cryptography
# Unit 5: Authentication - Needham-Schroeder symmetric key protocol
# A key distribution centre (KDC) issues a session key to A and B. Messages
# are sealed with a toy authenticated cipher (SHA-256 keystream + HMAC).
# Also shows the Denning-Sacco replay weakness and the timestamp fix.
# Run: python3 crypto_needham_schroeder.py

import hashlib
import hmac
import json
import secrets


def seal(key, obj):
    """Toy authenticated encryption: XOR with SHA-256 keystream, then HMAC."""
    data = json.dumps(obj).encode()
    nonce = secrets.token_bytes(8)
    stream = b"".join(hashlib.sha256(key + nonce + i.to_bytes(4, "big")).digest()
                      for i in range(len(data) // 32 + 1))
    ct = bytes(a ^ b for a, b in zip(data, stream))
    tag = hmac.new(key, nonce + ct, hashlib.sha256).digest()
    return nonce + ct + tag


def unseal(key, blob):
    nonce, ct, tag = blob[:8], blob[8:-32], blob[-32:]
    if not hmac.compare_digest(tag, hmac.new(key, nonce + ct, hashlib.sha256).digest()):
        raise ValueError("authentication failed (wrong key or tampered)")
    stream = b"".join(hashlib.sha256(key + nonce + i.to_bytes(4, "big")).digest()
                      for i in range(len(ct) // 32 + 1))
    return json.loads(bytes(a ^ b for a, b in zip(ct, stream)))


def main():
    ka, kb = secrets.token_bytes(16), secrets.token_bytes(16)   # long-term keys shared with KDC
    kdc_keys = {"A": ka, "B": kb}

    # 1. A -> KDC: A, B, N1
    n1 = secrets.randbelow(10 ** 6)
    print(f"1. A -> KDC : A, B, N1={n1}")
    # 2. KDC -> A: E(Ka, [Ks, B, N1, E(Kb, [Ks, A])])
    ks = secrets.token_bytes(16)
    ticket = seal(kdc_keys["B"], {"Ks": ks.hex(), "A": "A"})
    msg2 = seal(kdc_keys["A"], {"Ks": ks.hex(), "B": "B", "N1": n1, "ticket": ticket.hex()})
    print(f"2. KDC -> A : E(Ka, [Ks, B, N1, E(Kb,[Ks, A])])  ({len(msg2)} bytes)")
    reply = unseal(ka, msg2)
    assert reply["N1"] == n1, "stale reply"
    ks_a = bytes.fromhex(reply["Ks"])
    print("   A checks N1 matches and learns Ks =", ks_a.hex())
    # 3. A -> B: E(Kb, [Ks, A])
    print("3. A -> B   : ticket E(Kb, [Ks, A])")
    t = unseal(kb, bytes.fromhex(reply["ticket"]))
    ks_b = bytes.fromhex(t["Ks"])
    print("   B opens ticket: session with", t["A"], "key", ks_b.hex())
    # 4. B -> A: E(Ks, N2)   5. A -> B: E(Ks, f(N2))
    n2 = secrets.randbelow(10 ** 6)
    print(f"4. B -> A   : E(Ks, N2={n2})")
    got = unseal(ks_a, seal(ks_b, {"N2": n2}))["N2"]
    print(f"5. A -> B   : E(Ks, N2-1={got - 1})")
    ok = unseal(ks_b, seal(ks_a, {"f": got - 1}))["f"] == n2 - 1
    print("   B is convinced A holds Ks:", ok)

    print("\nAttack (Denning-Sacco): if an old Ks is ever compromised, an attacker who")
    print("recorded message 3 can replay it and B accepts the old key, because the")
    print("ticket carries no freshness. Fix: add a timestamp T to the ticket and have")
    print("B reject tickets older than a small window (as Kerberos does).")
    try:
        unseal(kb, seal(secrets.token_bytes(16), {"Ks": "forged", "A": "A"}))
    except ValueError as e:
        print("\nForged ticket without Kb:", e)


if __name__ == "__main__":
    main()
