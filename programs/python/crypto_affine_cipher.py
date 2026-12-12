# Course: CSC327 Cryptography
# Unit 1: Classical Cryptosystems - Affine cipher (a monoalphabetic substitution)
# E(x) = (a*x + b) mod 26, D(y) = a^-1 * (y - b) mod 26. Shows why gcd(a, 26)
# must be 1, and breaks the cipher from two known plaintext letters.
# Run: python3 crypto_affine_cipher.py

from math import gcd


def encrypt(text, a, b):
    return "".join(chr((a * (ord(c) - 65) + b) % 26 + 65)
                   for c in text.upper() if c.isalpha())


def decrypt(text, a, b):
    a_inv = pow(a, -1, 26)                      # exists only if gcd(a, 26) = 1
    return "".join(chr(a_inv * (ord(c) - 65 - b) % 26 + 65) for c in text)


def known_plaintext_attack(p1, c1, p2, c2):
    """Solve a*p1 + b = c1 and a*p2 + b = c2 (mod 26) for (a, b)."""
    p1, c1, p2, c2 = (ord(x) - 65 for x in (p1, c1, p2, c2))
    for a in range(26):
        if gcd(a, 26) == 1 and (a * (p1 - p2) - (c1 - c2)) % 26 == 0:
            return a, (c1 - a * p1) % 26
    return None


def main():
    a, b = 7, 3
    plain = "affine cipher example"
    cipher = encrypt(plain, a, b)
    print(f"Key (a, b) = ({a}, {b})")
    print("Plaintext :", plain)
    print("Ciphertext:", cipher)
    print("Decrypted :", decrypt(cipher, a, b))

    valid = [x for x in range(26) if gcd(x, 26) == 1]
    print("\nValid values of a (gcd(a,26)=1):", valid)
    print("Key space:", len(valid), "x 26 =", len(valid) * 26, "keys -> easy to brute force")
    print("With a = 2 (not coprime): 'A' and 'N' both map to",
          encrypt("A", 2, 0), "and", encrypt("N", 2, 0), "-> not decryptable")

    print("\nKnown-plaintext attack: attacker knows 'A'->", cipher[0],
          " and 'F'->", cipher[1], sep="")
    print("Recovered key (a, b):", known_plaintext_attack("A", cipher[0], "F", cipher[1]))


if __name__ == "__main__":
    main()
