# Course: CSC327 Cryptography
# Unit 3: Asymmetric Ciphers - RSA algorithm
# Key generation (p, q, n, phi, e, d), encryption c = m^e mod n and
# decryption m = c^d mod n: first the textbook example, then a 1024-bit key
# generated with Miller-Rabin, encrypting a text message.
# Run: python3 crypto_rsa.py

import random


def is_probable_prime(n, rng, rounds=40):
    if n < 4:
        return n in (2, 3)
    if n % 2 == 0:
        return False
    k, q = 0, n - 1
    while q % 2 == 0:
        k, q = k + 1, q // 2
    for _ in range(rounds):
        x = pow(rng.randrange(2, n - 1), q, n)
        if x in (1, n - 1):
            continue
        for _ in range(k - 1):
            x = x * x % n
            if x == n - 1:
                break
        else:
            return False
    return True


def random_prime(bits, rng):
    while True:
        n = rng.getrandbits(bits) | (3 << (bits - 2)) | 1   # top 2 bits set: n has full size
        if is_probable_prime(n, rng):
            return n


def egcd_inverse(e, m):
    r0, r1, s0, s1 = m, e, 0, 1
    while r1:
        q = r0 // r1
        r0, r1 = r1, r0 - q * r1
        s0, s1 = s1, s0 - q * s1
    if r0 != 1:
        raise ValueError("e not coprime to phi")
    return s0 % m


def generate_keys(bits, rng, e=65537):
    while True:
        p, q = random_prime(bits // 2, rng), random_prime(bits // 2, rng)
        phi = (p - 1) * (q - 1)
        if p != q and phi % e:
            d = egcd_inverse(e, phi)
            return (e, p * q), (d, p * q), (p, q)


def main():
    print("Textbook example (Stallings):")
    p, q, e = 17, 11, 7
    n, phi = p * q, (p - 1) * (q - 1)
    d = egcd_inverse(e, phi)
    print(f"  p={p} q={q} n={n} phi={phi} e={e} d={d}")
    m = 88
    c = pow(m, e, n)
    print(f"  encrypt M={m}: C = {m}^{e} mod {n} = {c}")
    print(f"  decrypt     : M = {c}^{d} mod {n} = {pow(c, d, n)}")

    rng = random.Random(42)
    public, private, (p, q) = generate_keys(1024, rng)
    print("\n1024-bit RSA key")
    print("  n =", hex(public[1])[:50] + "...")
    print("  e =", public[0])
    print("  d =", hex(private[0])[:50] + "...")
    msg = "RSA works!"
    m = int.from_bytes(msg.encode(), "big")
    c = pow(m, public[0], public[1])
    back = pow(c, private[0], private[1])
    print("  message   :", msg, "->", m)
    print("  ciphertext:", hex(c)[:50] + "...")
    print("  decrypted :", back.to_bytes((back.bit_length() + 7) // 8, "big").decode())
    print("Note: real RSA adds random padding (OAEP); textbook RSA is deterministic.")


if __name__ == "__main__":
    main()
