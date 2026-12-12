# Course: CSC327 Cryptography
# Unit 4: Digital Signatures - direct vs arbitrated digital signatures
# Direct: X signs with its own private key; X can later deny by claiming the
# key was stolen. Arbitrated: a trusted arbiter A checks and timestamps
# every message (Stallings' conventional-encryption arbiter scheme).
# Run: python3 crypto_arbitrated_signature.py

import hashlib
import hmac
import json

# Toy RSA keys for X (p = 61, q = 53): small numbers keep it readable.
N, E, D = 3233, 17, 2753


def h(data):
    return int.from_bytes(hashlib.sha256(data).digest(), "big")


def direct_sign(msg):
    return pow(h(msg) % N, D, N)


def direct_verify(msg, sig):
    return pow(sig, E, N) == h(msg) % N


def mac(key, obj):
    return hmac.new(key, json.dumps(obj, sort_keys=True).encode(), hashlib.sha256).hexdigest()


class Arbiter:
    """Shares a secret key with every user (K_xa, K_ay)."""

    def __init__(self):
        self.keys = {"X": b"key-X-A", "Y": b"key-A-Y"}
        self.clock = 100

    def handle(self, sender, msg, proof):
        # X -> A : M || E(Kxa, [IDx || H(M)])   (here the 'E' is a MAC)
        claim = {"id": sender, "hash": hashlib.sha256(msg).hexdigest()}
        if not hmac.compare_digest(proof, mac(self.keys[sender], claim)):
            return None
        self.clock += 1
        # A -> Y : E(Kay, [IDx || M || E(Kxa, [IDx || H(M)]) || T])
        record = {"id": sender, "msg": msg.decode(), "proof": proof, "time": self.clock}
        return record, mac(self.keys["Y"], record)


def main():
    print("Direct digital signature")
    m = b"X owes Y Rs 10000"
    s = direct_sign(m)
    print("  X signs:", m, "signature =", s)
    print("  Y verifies with X's public key:", direct_verify(m, s))
    print("  Weakness: X can later claim 'my private key was stolen before this'")
    print("  and nobody can prove when the signature was made.\n")

    print("Arbitrated digital signature (arbiter A trusted by both)")
    arb = Arbiter()
    proof = mac(arb.keys["X"], {"id": "X", "hash": hashlib.sha256(m).hexdigest()})
    record, tag = arb.handle("X", m, proof)
    print("  X -> A : M || E(Kxa, IDx || H(M))")
    print("  A checks X's proof, adds timestamp T =", record["time"])
    print("  A -> Y :", json.dumps(record)[:60], "...")
    print("  Y checks A's tag:", hmac.compare_digest(tag, mac(arb.keys["Y"], record)))
    print("  Dispute: Y shows the record to A, who re-checks X's proof ->",
          hmac.compare_digest(record["proof"],
                              mac(arb.keys["X"], {"id": "X",
                                                  "hash": hashlib.sha256(m).hexdigest()})))

    print("\n  Forger Z (no Kxa) tries to send a message as X:")
    print("  arbiter result:", arb.handle("X", b"X owes Z Rs 99999", "0" * 64))
    print("\nTrade-off: arbitration needs a fully trusted third party that sees")
    print("every message (public-key versions hide M from the arbiter).")


if __name__ == "__main__":
    main()
