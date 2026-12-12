# Course: CSC327 Cryptography
# Unit 3: Asymmetric Ciphers - Man-in-the-middle attack on Diffie-Hellman
# Darth intercepts the public values and runs one exchange with Alice and
# another with Bob, so he can read and modify every message. Authentication
# (signed public values) defeats the attack.
# Run: python3 crypto_diffie_hellman_mitm.py

import random


def xor_crypt(text, key):
    k = key.to_bytes(2, "big")
    return bytes(b ^ k[i % 2] for i, b in enumerate(text))


def main():
    rng = random.Random(5)
    q, alpha = 353, 3
    xa, xb = rng.randrange(2, q - 1), rng.randrange(2, q - 1)
    xd1, xd2 = rng.randrange(2, q - 1), rng.randrange(2, q - 1)
    ya, yb = pow(alpha, xa, q), pow(alpha, xb, q)
    yd1, yd2 = pow(alpha, xd1, q), pow(alpha, xd2, q)

    print(f"Alice sends YA={ya} -> intercepted by Darth, who forwards YD1={yd1} to Bob")
    print(f"Bob   sends YB={yb} -> intercepted by Darth, who forwards YD2={yd2} to Alice")
    k_alice = pow(yd2, xa, q)          # Alice thinks this is shared with Bob
    k_bob = pow(yd1, xb, q)            # Bob thinks this is shared with Alice
    k_darth_a = pow(ya, xd2, q)
    k_darth_b = pow(yb, xd1, q)
    print(f"\nAlice's key {k_alice}  = Darth's key with Alice {k_darth_a}")
    print(f"Bob's key   {k_bob}  = Darth's key with Bob   {k_darth_b}")

    msg = b"Meet at 5 pm"
    c = xor_crypt(msg, k_alice)
    print("\nAlice encrypts:", msg, "->", c.hex())
    read = xor_crypt(c, k_darth_a)
    print("Darth decrypts:", read)
    forged = b"Meet at 9 pm"
    c2 = xor_crypt(forged, k_darth_b)
    print("Darth re-encrypts a modified message for Bob")
    print("Bob decrypts  :", xor_crypt(c2, k_bob))
    print("\nNeither party notices. Fix: authenticate YA and YB (signatures, certificates).")


if __name__ == "__main__":
    main()
