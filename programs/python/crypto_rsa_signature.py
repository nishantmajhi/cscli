# Course: CSC327 Cryptography
# Unit 4: Digital Signatures - Digital Signature Standard: the RSA approach
# Signs the SHA-256 hash of a message with the private key (s = H(m)^d mod n)
# and verifies with the public key; a tampered message fails verification.
# Run: python3 crypto_rsa_signature.py

import hashlib

# Small fixed demonstration key (two 128-bit primes found by next_prime) so the
# run is repeatable. Real keys use primes of 1024 bits or more.
P = 0xF7E75FDC469067FFDC4E847C51F452DF
Q = 0xE85CED54AF57E53E092113E62F436F4F


def next_prime(n):
    def is_prime(k):
        if k % 2 == 0:
            return False
        d, s = k - 1, 0
        while d % 2 == 0:
            d, s = d // 2, s + 1
        for a in (2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37):
            x = pow(a, d, k)
            if x in (1, k - 1):
                continue
            for _ in range(s - 1):
                x = x * x % k
                if x == k - 1:
                    break
            else:
                return False
        return True
    n |= 1
    while not is_prime(n):
        n += 2
    return n


def make_key():
    p, q = next_prime(P), next_prime(Q)
    n, phi, e = p * q, (p - 1) * (q - 1), 65537
    return e, pow(e, -1, phi), n


def h(message):
    return int.from_bytes(hashlib.sha256(message).digest(), "big")


def sign(message, d, n):
    return pow(h(message) % n, d, n)


def verify(message, signature, e, n):
    return pow(signature, e, n) == h(message) % n


def main():
    e, d, n = make_key()
    print("Public key (e, n): e =", e, ", n =", hex(n)[:40] + "...")
    msg = b"Pay Ram Rs. 5000"
    s = sign(msg, d, n)
    print("Message  :", msg)
    print("H(m)     :", hex(h(msg) % n)[:40] + "...")
    print("Signature:", hex(s)[:40] + "...")
    print("Verify original :", verify(msg, s, e, n))
    print("Verify tampered :", verify(b"Pay Ram Rs. 9000", s, e, n))
    print("\nOnly the holder of d can sign; anyone with (e, n) can verify.")


if __name__ == "__main__":
    main()
