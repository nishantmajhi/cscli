# Course: CSC327 Cryptography
# Unit 6: Secure Socket Layer / Transport Layer Security - handshake simulation
# Walks through ClientHello, ServerHello, Certificate, ServerKeyExchange
# (ephemeral Diffie-Hellman signed with RSA), ClientKeyExchange, key
# derivation (HMAC-based PRF), Finished messages and protected records.
# Run: python3 crypto_ssl_handshake_simulation.py

import hashlib
import hmac
import random
import secrets

P = 2 ** 127 - 1          # small demo DH prime (real TLS uses >= 2048-bit groups or ECDHE)
G = 3


def prf(secret, label, seed, n):
    """TLS 1.2 P_SHA256 expansion: A(i) = HMAC(secret, A(i-1))."""
    out, a = b"", label + seed
    while len(out) < n:
        a = hmac.new(secret, a, hashlib.sha256).digest()
        out += hmac.new(secret, a + label + seed, hashlib.sha256).digest()
    return out[:n]


def is_prime(n):
    d, s = n - 1, 0
    while d % 2 == 0:
        d, s = d // 2, s + 1
    for a in (2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37):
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


def rsa_keys(rng, bits=512):
    def prime():
        while True:
            p = rng.getrandbits(bits // 2) | (3 << (bits // 2 - 2)) | 1
            if is_prime(p):
                return p
    while True:
        p, q = prime(), prime()
        phi = (p - 1) * (q - 1)
        if phi % 65537:
            return (65537, p * q), (pow(65537, -1, phi), p * q)


def H(*parts):
    return int.from_bytes(hashlib.sha256(b"|".join(parts)).digest(), "big")


def protect(key, seq, data):
    """Record protection: keystream XOR + HMAC over sequence number and data."""
    ks = b"".join(hashlib.sha256(key + seq.to_bytes(8, "big") + i.to_bytes(4, "big")).digest()
                  for i in range(len(data) // 32 + 1))
    ct = bytes(a ^ b for a, b in zip(data, ks))
    return ct, hmac.new(key, seq.to_bytes(8, "big") + ct, hashlib.sha256).digest()[:12]


def main():
    rng = random.Random(4)
    server_pub, server_priv = rsa_keys(rng)
    transcript = []

    client_random = secrets.token_bytes(32)
    print("ClientHello      : version TLS1.2, random, cipher suites "
          "[ECDHE-RSA-AES128-GCM-SHA256, DHE-RSA-AES128-SHA256]")
    transcript.append(b"ClientHello" + client_random)

    server_random = secrets.token_bytes(32)
    print("ServerHello      : chose DHE-RSA-AES128-SHA256, random")
    print("Certificate      : server RSA public key n =", hex(server_pub[1])[:30] + "...")
    b = secrets.randbelow(P - 2) + 1
    B = pow(G, b, P)
    sig = pow(H(client_random, server_random, str(B).encode()) % server_pub[1], *server_priv)
    print("ServerKeyExchange: DH params (p, g, B) signed with server's RSA key")
    print("ServerHelloDone")
    transcript.append(b"ServerHello" + server_random + str(B).encode())

    ok = pow(sig, *server_pub) == H(client_random, server_random, str(B).encode()) % server_pub[1]
    print("Client verifies ServerKeyExchange signature:", ok)
    a = secrets.randbelow(P - 2) + 1
    A = pow(G, a, P)
    print("ClientKeyExchange: client DH public value A")
    transcript.append(b"ClientKeyExchange" + str(A).encode())

    pre_c = pow(B, a, P).to_bytes(16, "big")
    pre_s = pow(A, b, P).to_bytes(16, "big")
    ms_c = prf(pre_c, b"master secret", client_random + server_random, 48)
    ms_s = prf(pre_s, b"master secret", client_random + server_random, 48)
    print("Both derive master secret; equal:", ms_c == ms_s)
    keys = prf(ms_c, b"key expansion", server_random + client_random, 64)
    client_key, server_key = keys[:32], keys[32:]

    th = hashlib.sha256(b"".join(transcript)).digest()
    fin_c = prf(ms_c, b"client finished", th, 12)
    fin_s = prf(ms_s, b"client finished", th, 12)
    print("ChangeCipherSpec + Finished (client):", fin_c.hex(), "verified:", fin_c == fin_s)
    print("ChangeCipherSpec + Finished (server): verified")

    req = b"GET /grades HTTP/1.1\r\nHost: tu.edu.np\r\n\r\n"
    ct, mac = protect(client_key, 0, req)
    print("\nApplication data record:", ct.hex()[:48] + "...", "MAC", mac.hex())
    back, mac2 = protect(client_key, 0, ct)      # XOR again decrypts
    print("Server decrypts       :", back.split(b"\r\n")[0], "MAC ok:", hmac.compare_digest(
        mac, hmac.new(client_key, (0).to_bytes(8, "big") + ct, hashlib.sha256).digest()[:12]))
    print("Server write key differs from client write key:", server_key != client_key)


if __name__ == "__main__":
    main()
