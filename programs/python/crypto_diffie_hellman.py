# Course: CSC327 Cryptography
# Unit 3: Asymmetric Ciphers - Diffie-Hellman key exchange
# Alice and Bob agree on prime q and primitive root alpha, exchange
# Y = alpha^X mod q, and compute the same shared secret. Shown with the
# textbook numbers and with the 2048-bit RFC 3526 group.
# Run: python3 crypto_diffie_hellman.py

import hashlib
import secrets

# RFC 3526 group 14 (2048-bit MODP prime), generator 2
P2048 = int(
    "FFFFFFFFFFFFFFFFC90FDAA22168C234C4C6628B80DC1CD129024E088A67CC74020BBEA63B139B22514A08798E3404DD"
    "EF9519B3CD3A431B302B0A6DF25F14374FE1356D6D51C245E485B576625E7EC6F44C42E9A637ED6B0BFF5CB6F406B7ED"
    "EE386BFB5A899FA5AE9F24117C4B1FE649286651ECE45B3DC2007CB8A163BF0598DA48361C55D39A69163FA8FD24CF5F"
    "83655D23DCA3AD961C62F356208552BB9ED529077096966D670C354E4ABC9804F1746C08CA18217C32905E462E36CE3B"
    "E39E772C180E86039B2783A2EC07A28FB5C55DF06F4C52C9DE2BCBF6955817183995497CEA956AE515D2261898FA0510"
    "15728E5A8AACAA68FFFFFFFFFFFFFFFF", 16)


def main():
    q, alpha = 353, 3
    xa, xb = 97, 233
    ya, yb = pow(alpha, xa, q), pow(alpha, xb, q)
    print(f"Public: q = {q}, alpha = {alpha}")
    print(f"Alice: private XA = {xa}, public YA = {alpha}^{xa} mod {q} = {ya}")
    print(f"Bob  : private XB = {xb}, public YB = {alpha}^{xb} mod {q} = {yb}")
    ka, kb = pow(yb, xa, q), pow(ya, xb, q)
    print(f"Alice computes YB^XA mod q = {ka}")
    print(f"Bob   computes YA^XB mod q = {kb}")
    print("Shared secret matches:", ka == kb, "(textbook value 160)")

    print("\n2048-bit group (RFC 3526):")
    a = secrets.randbelow(P2048 - 3) + 2
    b = secrets.randbelow(P2048 - 3) + 2
    A, B = pow(2, a, P2048), pow(2, b, P2048)
    s1, s2 = pow(B, a, P2048), pow(A, b, P2048)
    key = hashlib.sha256(s1.to_bytes(256, "big")).hexdigest()
    print("  shared secrets equal:", s1 == s2)
    print("  derived AES key (SHA-256 of secret):", key)


if __name__ == "__main__":
    main()
