# Course: CSC327 Cryptography
# Unit 4: Message Authentication - authentication functions and MACs
# Compares the three ways to authenticate a message: (1) message encryption
# with redundancy, (2) a MAC built from a block cipher (CBC-MAC / DAA) and
# (3) a keyed hash (HMAC). Also shows the CBC-MAC variable-length forgery.
# Run: python3 crypto_message_authentication.py

import hashlib
import hmac
import random

BLOCK = 8          # 64-bit blocks, like DES in the Data Authentication Algorithm


def block_encrypt(key, block):
    """Stand-in 64-bit block cipher: a 4-round Feistel network whose round
    function is SHA-256 (a real system would use DES or AES here)."""
    left, right = block[:4], block[4:]
    for r in range(4):
        f = hashlib.sha256(key + bytes([r]) + right).digest()[:4]
        left, right = right, bytes(a ^ b for a, b in zip(left, f))
    return right + left


def xor(a, b):
    return bytes(x ^ y for x, y in zip(a, b))


def pad(msg):
    return msg + b"\x00" * (-len(msg) % BLOCK)


def cbc_mac(key, msg):
    """CBC-MAC (the DAA of FIPS 113): CBC-encrypt with IV = 0, keep last block."""
    state = bytes(BLOCK)
    for i in range(0, len(msg), BLOCK):
        state = block_encrypt(key, xor(state, msg[i:i + BLOCK]))
    return state


def checksum(msg):
    return (sum(msg) % 65536).to_bytes(2, "big")


def stream_encrypt(key, data):
    ks = hashlib.sha256(key).digest() * (len(data) // 32 + 1)
    return xor(data, ks)


def main():
    key = b"shared-secret-K"
    msg = pad(b"Pay Rs 5000 to account 1234")

    print("1. Message encryption as authentication (with internal error control)")
    sent = stream_encrypt(key, msg + checksum(msg))
    got = stream_encrypt(key, sent)
    print("   receiver: checksum ok =", checksum(got[:-2]) == got[-2:])
    rng = random.Random(1)
    garbage = bytes(rng.randrange(256) for _ in range(len(sent)))   # forged ciphertext
    g = stream_encrypt(key, garbage)
    print("   forged random ciphertext; checksum ok =", checksum(g[:-2]) == g[-2:],
          "-> receiver rejects it")

    print("\n2. MAC from a block cipher (CBC-MAC / Data Authentication Algorithm)")
    tag = cbc_mac(key, msg)
    print("   message:", msg)
    print("   MAC    :", tag.hex())
    tampered = msg.replace(b"5000", b"9000")
    print("   tampered message MAC matches?", cbc_mac(key, tampered) == tag)

    print("\n   Weakness of plain CBC-MAC for variable-length messages:")
    m1 = pad(b"AMOUNT=1")
    t1 = cbc_mac(key, m1)
    forged = m1 + xor(m1, t1)                            # one-block m1, then m1 xor t1
    print("   attacker knows (m1, t1) and builds m1 || (m1 xor t1) without the key")
    print("   forged message:", forged.hex())
    print("   its MAC equals t1:", cbc_mac(key, forged) == t1,
          "-> fix: prefix the length or use CMAC/HMAC")

    print("\n3. Keyed hash: HMAC-SHA256")
    h = hmac.new(key, msg, hashlib.sha256).hexdigest()
    print("   HMAC   :", h)
    print("   tampered HMAC matches?",
          hmac.compare_digest(hmac.new(key, tampered, hashlib.sha256).hexdigest(), h))

    print("\nA plain hash (no key) gives no authentication: anyone can recompute it.")
    print("   SHA-256 of tampered message:", hashlib.sha256(tampered).hexdigest()[:32], "...")


if __name__ == "__main__":
    main()
