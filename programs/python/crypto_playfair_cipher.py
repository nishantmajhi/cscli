# Course: CSC327 Cryptography
# Unit 1: Introduction and Classical Ciphers - Playfair cipher
# Builds the 5x5 key square (I and J share a cell), splits the message into
# digraphs and applies the same-row / same-column / rectangle rules.
# Run: python3 crypto_playfair_cipher.py


def build_square(keyword):
    seen = []
    for ch in keyword.upper().replace("J", "I") + "ABCDEFGHIKLMNOPQRSTUVWXYZ":
        if ch.isalpha() and ch not in seen:
            seen.append(ch)
    return [seen[i:i + 5] for i in range(0, 25, 5)]


def find(square, ch):
    for r in range(5):
        for c in range(5):
            if square[r][c] == ch:
                return r, c
    raise ValueError(ch)


def make_digraphs(text):
    letters = [ch for ch in text.upper().replace("J", "I") if ch.isalpha()]
    pairs = []
    i = 0
    while i < len(letters):
        a = letters[i]
        b = letters[i + 1] if i + 1 < len(letters) else "X"
        if a == b:                 # repeated letter in a pair: insert filler X
            pairs.append((a, "X"))
            i += 1
        else:
            pairs.append((a, b))
            i += 2
    return pairs


def process(square, pairs, direction):
    out = []
    for a, b in pairs:
        r1, c1 = find(square, a)
        r2, c2 = find(square, b)
        if r1 == r2:               # same row: take letter to the right/left
            out.append(square[r1][(c1 + direction) % 5])
            out.append(square[r2][(c2 + direction) % 5])
        elif c1 == c2:             # same column: take letter below/above
            out.append(square[(r1 + direction) % 5][c1])
            out.append(square[(r2 + direction) % 5][c2])
        else:                      # rectangle: swap columns
            out.append(square[r1][c2])
            out.append(square[r2][c1])
    return "".join(out)


def main():
    square = build_square("MONARCHY")
    print("Key square (keyword MONARCHY):")
    for row in square:
        print("   ", " ".join(row))
    msg = "instruments"
    pairs = make_digraphs(msg)
    print("\nPlaintext:", msg)
    print("Digraphs :", " ".join(a + b for a, b in pairs))
    c = process(square, pairs, +1)
    print("Cipher   :", c)
    cpairs = [(c[i], c[i + 1]) for i in range(0, len(c), 2)]
    print("Decrypted:", process(square, cpairs, -1))
    print("Expected cipher (Stallings example): GATLMZCLRQXA")


if __name__ == "__main__":
    main()
