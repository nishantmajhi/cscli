# Course: CSC327 Cryptography
# Unit 1: Introduction and Classical Ciphers - Monoalphabetic substitution
# Each plaintext letter is replaced by a fixed letter of a permuted alphabet
# (26! keys). Builds a key from a keyword and encrypts/decrypts with it.
# Run: python3 crypto_monoalphabetic_cipher.py

import random
import string

ALPHABET = string.ascii_uppercase


def key_from_keyword(keyword):
    """Keyword letters first (no repeats), then the rest of the alphabet."""
    seen = []
    for ch in keyword.upper() + ALPHABET:
        if ch.isalpha() and ch not in seen:
            seen.append(ch)
    return "".join(seen)


def encrypt(text, key):
    table = str.maketrans(ALPHABET, key)
    return text.upper().translate(table)


def decrypt(text, key):
    table = str.maketrans(key, ALPHABET)
    return text.upper().translate(table)


def main():
    key = key_from_keyword("ZEBRAS")
    print("Plain  alphabet:", ALPHABET)
    print("Cipher alphabet:", key)
    msg = "FLEE AT ONCE WE ARE DISCOVERED"
    c = encrypt(msg, key)
    print("\nPlaintext :", msg)
    print("Ciphertext:", c)
    print("Decrypted :", decrypt(c, key))

    # A random permutation key: 26! ~ 4 x 10^26 possibilities.
    rng = random.Random(7)
    letters = list(ALPHABET)
    rng.shuffle(letters)
    rkey = "".join(letters)
    print("\nRandom key     :", rkey)
    c2 = encrypt(msg, rkey)
    print("Ciphertext     :", c2)
    print("Decrypted      :", decrypt(c2, rkey))
    fact = 1
    for i in range(2, 27):
        fact *= i
    print("Key space (26!):", fact)
    print("Note: letter frequencies are preserved, so frequency analysis breaks it.")


if __name__ == "__main__":
    main()
