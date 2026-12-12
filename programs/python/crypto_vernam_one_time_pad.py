# Course: CSC327 Cryptography
# Unit 1: Introduction and Classical Ciphers - Vernam cipher and one-time pad
# Bitwise XOR with a truly random key as long as the message (Vernam), the
# letter-based one-time pad, and why reusing a pad is fatal.
# Run: python3 crypto_vernam_one_time_pad.py

import secrets


def xor_bytes(a, b):
    return bytes(x ^ y for x, y in zip(a, b))


# Stallings' letter example uses a 27-symbol alphabet: A-Z plus space.
ALPHA = "ABCDEFGHIJKLMNOPQRSTUVWXYZ "


def otp_letters(text, pad, sign=1):
    """Add (sign=1) or subtract (sign=-1) the pad, symbol by symbol, mod 27."""
    return "".join(ALPHA[(ALPHA.index(t) + sign * ALPHA.index(p)) % 27]
                   for t, p in zip(text, pad))


def main():
    msg = b"ATTACK AT DAWN"
    key = secrets.token_bytes(len(msg))       # random, used once
    c = xor_bytes(msg, key)
    print("Vernam (XOR) cipher")
    print("  plaintext :", msg)
    print("  key (hex) :", key.hex())
    print("  cipher    :", c.hex())
    print("  decrypted :", xor_bytes(c, key))

    print("\nLetter one-time pad (Stallings example)")
    cipher = "ANKYODKYUREPFJBYOJDSPLREYIUNOFDOIUERFPLUYTS"
    pad1 = "PXLMVMSYDOFUYRVZWC TNLEBNECVGDUPAHFZZLMNYIH"
    pad2 = "PFTGPMIYDGAXGOUFHKLLLMHSQDQOGTEWBQFGYOVUHWT"
    print("  ciphertext:", cipher)
    print("  with pad 1:", repr(otp_letters(cipher, pad1, -1)))
    print("  with pad 2:", repr(otp_letters(cipher, pad2, -1)))
    print("  -> any plaintext of the same length is possible: perfect secrecy.")

    print("\nWhy a pad must never be reused:")
    m1, m2 = b"SEND MONEY NOW", b"MEET AT CAFE 9"
    pad = secrets.token_bytes(len(m1))
    c1, c2 = xor_bytes(m1, pad), xor_bytes(m2, pad)
    leak = xor_bytes(c1, c2)
    print("  C1 xor C2 == M1 xor M2 ?", leak == xor_bytes(m1, m2))
    print("  knowing M1 reveals M2  :", xor_bytes(leak, m1))


if __name__ == "__main__":
    main()
