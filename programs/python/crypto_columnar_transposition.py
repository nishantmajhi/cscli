# Course: CSC327 Cryptography
# Unit 1: Introduction and Classical Ciphers - Row/columnar transposition
# Writes the message row-wise under a numeric key and reads the columns in
# key order; double transposition is applied for extra strength.
# Run: python3 crypto_columnar_transposition.py


def encrypt(text, key):
    cols = len(key)
    text = text.replace(" ", "").upper()
    pad = 0
    while len(text) % cols:
        text += "XYZ"[pad % 3]       # filler letters, as in the textbook
        pad += 1
    rows = [text[i:i + cols] for i in range(0, len(text), cols)]
    out = ""
    for k in range(1, cols + 1):
        c = key.index(k)
        out += "".join(row[c] for row in rows)
    return out


def decrypt(cipher, key):
    cols = len(key)
    nrows = len(cipher) // cols
    columns = [None] * cols
    pos = 0
    for k in range(1, cols + 1):
        c = key.index(k)
        columns[c] = cipher[pos:pos + nrows]
        pos += nrows
    return "".join(columns[c][r] for r in range(nrows) for c in range(cols))


def main():
    key = [4, 3, 1, 2, 5, 6, 7]
    msg = "attack postponed until two am"
    print("Key      :", key)
    text = msg.replace(" ", "").upper()
    text += "XYZ"[:-len(text) % len(key)]
    print("Grid:")
    for i in range(0, len(text), len(key)):
        print("   ", " ".join(text[i:i + len(key)]))
    c1 = encrypt(msg, key)
    print("Single transposition:", c1, "(expected TTNAAPTMTSUOAODWCOIXKNLYPETZ)")
    c2 = encrypt(c1, key)
    print("Double transposition:", c2)
    print("Decrypt double      :", decrypt(decrypt(c2, key), key))


if __name__ == "__main__":
    main()
