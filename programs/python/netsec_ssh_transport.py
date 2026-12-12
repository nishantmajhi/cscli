# Course: CSC416 Network Security
# Unit 3: Secure Shell (SSH) - transport layer key exchange
# Simulates the SSH-2 transport handshake (RFC 4253): version strings,
# Diffie-Hellman group 14 exchange, the exchange hash H, the host-key
# signature (toy RSA key from public Mersenne primes, never do this),
# derivation of the six session keys HASH(K || H || "A".."F" || session_id)
# and a known_hosts check that catches a man in the middle.
# Run: python3 netsec_ssh_transport.py

import hashlib
import random

# RFC 3526 group 14 (2048-bit MODP) prime, generator 2
P = int("FFFFFFFFFFFFFFFFC90FDAA22168C234C4C6628B80DC1CD129024E088A67CC74020BBEA63B139B22"
        "514A08798E3404DDEF9519B3CD3A431B302B0A6DF25F14374FE1356D6D51C245E485B576625E7EC6"
        "F44C42E9A637ED6B0BFF5CB6F406B7EDEE386BFB5A899FA5AE9F24117C4B1FE649286651ECE45B3D"
        "C2007CB8A163BF0598DA48361C55D39A69163FA8FD24CF5F83655D23DCA3AD961C62F356208552BB"
        "9ED529077096966D670C354E4ABC9804F1746C08CA18217C32905E462E36CE3BE39E772C180E8603"
        "9B2783A2EC07A28FB5C55DF06F4C52C9DE2BCBF6955817183995497CEA956AE515D2261898FA0510"
        "15728E5A8AACAA68FFFFFFFFFFFFFFFF", 16)
G = 2
rng = random.Random(2024)                        # seeded only so the demo is repeatable


def rsa_keys(p, q):
    return (p * q, 65537), (p * q, pow(65537, -1, (p - 1) * (q - 1)))


def mpint(x):
    b = x.to_bytes((x.bit_length() + 8) // 8, "big")
    return len(b).to_bytes(4, "big") + b


def string(b):
    return len(b).to_bytes(4, "big") + b


HOST_PUB, HOST_PRIV = rsa_keys(2 ** 521 - 1, 2 ** 607 - 1)
EVIL_PUB, EVIL_PRIV = rsa_keys(2 ** 521 - 1, 2 ** 1279 - 1)


def blob(pub):
    return string(b"ssh-rsa") + mpint(pub[1]) + mpint(pub[0])


def fingerprint(pub):
    return "SHA256:" + hashlib.sha256(blob(pub)).hexdigest()[:43]


def handshake(server_pub, server_priv, known_hosts):
    v_c, v_s = b"SSH-2.0-OpenSSH_9.6 client", b"SSH-2.0-OpenSSH_9.6 server"
    i_c, i_s = b"KEXINIT client: diffie-hellman-group14-sha256", b"KEXINIT server: same"
    x = rng.randrange(2, P - 2)                   # client secret
    e = pow(G, x, P)
    y = rng.randrange(2, P - 2)                   # server secret
    f = pow(G, y, P)
    K_s = pow(e, y, P)
    H = hashlib.sha256(string(v_c) + string(v_s) + string(i_c) + string(i_s)
                       + string(blob(server_pub)) + mpint(e) + mpint(f) + mpint(K_s)).digest()
    sig = pow(int.from_bytes(hashlib.sha256(H).digest(), "big"), server_priv[1], server_priv[0])
    # --- client side ---
    K = pow(f, x, P)
    sig_ok = pow(sig, server_pub[1], server_pub[0]) == int.from_bytes(hashlib.sha256(H).digest(), "big")
    print(f"   shared secret equal on both sides: {K == K_s}")
    print(f"   host key {fingerprint(server_pub)}")
    print(f"   signature on exchange hash valid : {sig_ok}")
    known = known_hosts.get("server.campus.example")
    if known is None:
        print("   host unknown: ask user to confirm fingerprint, then remember it (TOFU)")
        known_hosts["server.campus.example"] = fingerprint(server_pub)
    elif known != fingerprint(server_pub):
        print("   @@@ WARNING: REMOTE HOST IDENTIFICATION HAS CHANGED! possible MITM - abort")
        return None
    session_id = H
    keys = {c: hashlib.sha256(mpint(K) + H + c.encode() + session_id).hexdigest()[:32]
            for c in "ABCDEF"}
    names = {"A": "IV c->s", "B": "IV s->c", "C": "enc key c->s", "D": "enc key s->c",
             "E": "MAC key c->s", "F": "MAC key s->c"}
    for c, k in keys.items():
        print(f"   {names[c]:13} = HASH(K||H||'{c}'||session_id) = {k}...")
    return keys


if __name__ == "__main__":
    known_hosts = {}
    print("First connection:")
    handshake(HOST_PUB, HOST_PRIV, known_hosts)
    print("\nSecond connection (same server):")
    handshake(HOST_PUB, HOST_PRIV, known_hosts)
    print("\nAttacker in the middle presents its own host key:")
    handshake(EVIL_PUB, EVIL_PRIV, known_hosts)
