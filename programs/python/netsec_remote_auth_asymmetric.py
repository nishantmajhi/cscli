# Course: CSC416 Network Security
# Unit 2: Remote user authentication using asymmetric encryption
# Mutual authentication with public keys: each side signs the other's
# fresh nonce (RSA signature over SHA-256, textbook RSA with a toy key
# built from two well-known Mersenne primes - never do this for real).
# A man in the middle without the private key cannot produce a signature.
# Run: python3 netsec_remote_auth_asymmetric.py

import hashlib
import secrets

E = 65537


def keypair(p, q):
    phi = (p - 1) * (q - 1)
    return (p * q, E), (p * q, pow(E, -1, phi))


def sign(priv, msg):
    n, d = priv
    h = int.from_bytes(hashlib.sha256(msg).digest(), "big")
    return pow(h, d, n)


def verify(pub, msg, sig):
    n, e = pub
    return pow(sig, e, n) == int.from_bytes(hashlib.sha256(msg).digest(), "big")


# Toy keys from Mersenne primes 2^521-1, 2^607-1, 2^1279-1 (public knowledge!)
ALICE_PUB, ALICE_PRIV = keypair(2 ** 521 - 1, 2 ** 607 - 1)
SERVER_PUB, SERVER_PRIV = keypair(2 ** 607 - 1, 2 ** 1279 - 1)
DIRECTORY = {"alice": ALICE_PUB, "server": SERVER_PUB}      # certified public keys


def run(client_priv, label):
    print(f"--- {label}")
    na = secrets.token_bytes(16)
    print(f"   A -> S : 'alice', Na = {na.hex()[:16]}...")
    ns = secrets.token_bytes(16)
    s_sig = sign(SERVER_PRIV, b"server-auth" + na + ns + b"alice")
    print(f"   S -> A : Ns, Sig_S(Na, Ns, alice)")
    print(f"   A verifies server signature with S's public key: "
          f"{verify(DIRECTORY['server'], b'server-auth' + na + ns + b'alice', s_sig)}")
    a_sig = sign(client_priv, b"client-auth" + ns + na + b"server")
    ok = verify(DIRECTORY["alice"], b"client-auth" + ns + na + b"server", a_sig)
    print(f"   A -> S : Sig_A(Ns, Na, server); server verifies with Alice's key: {ok}")
    print(f"   result: {'mutually authenticated' if ok else 'REJECTED'}")


if __name__ == "__main__":
    print(f"Alice's modulus has {ALICE_PUB[0].bit_length()} bits (toy key)")
    run(ALICE_PRIV, "Honest Alice")
    mallory_pub, mallory_priv = keypair(2 ** 521 - 1, 2 ** 1279 - 1)
    run(mallory_priv, "Mallory pretends to be Alice (has only her own key)")
    print("\nWhy nonces: an old Sig_A from a past session signs an old Ns, so"
          " replaying it fails against a fresh Ns.")
