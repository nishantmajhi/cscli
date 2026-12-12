# Course: CSC327 Cryptography
# Unit 6: Email Security - Pretty Good Privacy (PGP) message flow
# Sender: sign (hash + RSA private key), compress (zlib), encrypt with a
# random session key, encrypt the session key with the receiver's RSA
# public key, radix-64 encode. Receiver reverses every step.
# Run: python3 crypto_pgp_simulation.py

import base64
import hashlib
import hmac
import json
import random
import secrets
import zlib


def is_prime(n):
    if n % 2 == 0:
        return n == 2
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


def rsa_keys(rng, bits=768):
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


def stream_xor(key, data):
    """Symmetric cipher stand-in (PGP uses IDEA/3DES/AES): SHA-256 counter keystream."""
    ks = b"".join(hashlib.sha256(key + i.to_bytes(4, "big")).digest()
                  for i in range(len(data) // 32 + 1))
    return bytes(a ^ b for a, b in zip(data, ks))


def pgp_send(message, sender_priv, receiver_pub):
    h = int.from_bytes(hashlib.sha256(message).digest(), "big")
    signature = pow(h, *sender_priv)                       # 1. authentication
    signed = json.dumps({"msg": message.decode(), "sig": signature}).encode()
    compressed = zlib.compress(signed)                     # 2. compression
    session_key = secrets.token_bytes(16)
    body = stream_xor(session_key, compressed)             # 3. confidentiality
    tag = hmac.new(session_key, body, hashlib.sha256).digest()
    ek = pow(int.from_bytes(session_key, "big"), *receiver_pub)
    packet = json.dumps({"ek": ek, "body": body.hex(), "tag": tag.hex()}).encode()
    return base64.b64encode(packet).decode()               # 4. radix-64 (e-mail compatible)


def pgp_receive(armored, receiver_priv, sender_pub):
    packet = json.loads(base64.b64decode(armored))
    k = pow(packet["ek"], *receiver_priv)
    if k.bit_length() > 128:                               # wrong private key
        raise ValueError("cannot recover the session key")
    session_key = k.to_bytes(16, "big")
    body = bytes.fromhex(packet["body"])
    if not hmac.compare_digest(bytes.fromhex(packet["tag"]),
                               hmac.new(session_key, body, hashlib.sha256).digest()):
        raise ValueError("message corrupted")
    signed = json.loads(zlib.decompress(stream_xor(session_key, body)))
    msg = signed["msg"].encode()
    h = int.from_bytes(hashlib.sha256(msg).digest(), "big")
    return msg, pow(signed["sig"], *sender_pub) == h


def main():
    rng = random.Random(8)
    alice_pub, alice_priv = rsa_keys(rng)
    bob_pub, bob_priv = rsa_keys(rng)
    message = (b"Hi Bob, the exam results will be published on Friday. "
               b"Please keep this confidential. -- Alice ") * 3
    armored = pgp_send(message, alice_priv, bob_pub)
    print("Original length:", len(message), "bytes")
    print("ASCII-armored PGP message:")
    print("-----BEGIN PGP MESSAGE-----")
    for i in range(0, 256, 64):
        print(armored[i:i + 64])
    print(f"... ({len(armored)} characters)")
    print("-----END PGP MESSAGE-----")
    msg, valid = pgp_receive(armored, bob_priv, alice_pub)
    print("\nBob recovers:", msg[:56], "...")
    print("Signature valid (really from Alice):", valid)
    try:
        eve_pub, eve_priv = rsa_keys(rng)
        pgp_receive(armored, eve_priv, alice_pub)
    except (ValueError, zlib.error) as e:
        print("Eve, without Bob's private key:", e)


if __name__ == "__main__":
    main()
