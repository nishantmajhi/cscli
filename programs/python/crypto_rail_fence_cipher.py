# Course: CSC327 Cryptography
# Unit 1: Introduction and Classical Ciphers - Rail fence (transposition) cipher
# Writes the message in a zig-zag over n rails and reads row by row;
# decryption rebuilds the zig-zag pattern.
# Run: python3 crypto_rail_fence_cipher.py


def rail_pattern(length, rails):
    """Rail index of each position: 0,1,..,r-1,r-2,..,1,0,1,..."""
    pattern, rail, step = [], 0, 1
    for _ in range(length):
        pattern.append(rail)
        if rails > 1:
            if rail == 0:
                step = 1
            elif rail == rails - 1:
                step = -1
            rail += step
    return pattern


def encrypt(text, rails):
    pattern = rail_pattern(len(text), rails)
    return "".join(ch for r in range(rails) for ch, p in zip(text, pattern) if p == r)


def decrypt(cipher, rails):
    pattern = rail_pattern(len(cipher), rails)
    order = sorted(range(len(cipher)), key=lambda i: (pattern[i], i))
    plain = [""] * len(cipher)
    for ch, pos in zip(cipher, order):
        plain[pos] = ch
    return "".join(plain)


def show_fence(text, rails):
    pattern = rail_pattern(len(text), rails)
    for r in range(rails):
        print("   ", "".join(ch if p == r else "." for ch, p in zip(text, pattern)))


def main():
    msg = "MEETMEAFTERTHETOGAPARTY"
    for rails in (2, 3):
        print(f"Rails = {rails}")
        show_fence(msg, rails)
        c = encrypt(msg, rails)
        print("  cipher   :", c)
        print("  decrypted:", decrypt(c, rails), "\n")


if __name__ == "__main__":
    main()
