# Course: CSC327 Cryptography
# Unit 1: Introduction and Classical Ciphers - Hill cipher
# Encrypts row vectors of m letters with C = P.K mod 26 and decrypts with the
# inverse key matrix K^-1 mod 26 (computed via determinant and adjugate).
# Run: python3 crypto_hill_cipher.py


def det(m):
    """Determinant by cofactor expansion (fine for small matrices)."""
    n = len(m)
    if n == 1:
        return m[0][0]
    if n == 2:
        return m[0][0] * m[1][1] - m[0][1] * m[1][0]
    total = 0
    for c in range(n):
        minor = [row[:c] + row[c + 1:] for row in m[1:]]
        total += (-1) ** c * m[0][c] * det(minor)
    return total


def mod_inverse(a, m):
    a %= m
    for x in range(1, m):
        if a * x % m == 1:
            return x
    raise ValueError("matrix not invertible mod 26")


def matrix_inverse_mod(k, mod=26):
    n = len(k)
    d = det(k) % mod
    d_inv = mod_inverse(d, mod)
    # adjugate = transpose of cofactor matrix
    adj = [[0] * n for _ in range(n)]
    for r in range(n):
        for c in range(n):
            if n == 1:
                cof = 1
            else:
                minor = [row[:c] + row[c + 1:] for i, row in enumerate(k) if i != r]
                cof = (-1) ** (r + c) * det(minor)
            adj[c][r] = cof
    return [[(d_inv * adj[r][c]) % mod for c in range(n)] for r in range(n)]


def apply(k, text):
    n = len(k)
    nums = [ord(ch) - 65 for ch in text.upper() if ch.isalpha()]
    while len(nums) % n:
        nums.append(ord('X') - 65)    # pad with X
    out = []
    for i in range(0, len(nums), n):
        block = nums[i:i + n]
        for c in range(n):          # row vector times matrix (Stallings' convention)
            out.append(sum(block[r] * k[r][c] for r in range(n)) % 26)
    return "".join(chr(x + 65) for x in out)


def show(name, m):
    print(name)
    for row in m:
        print("   ", " ".join(f"{x:3d}" for x in row))


def main():
    # 3x3 example from Stallings
    key = [[17, 17, 5], [21, 18, 21], [2, 2, 19]]
    show("Key matrix K:", key)
    inv = matrix_inverse_mod(key)
    show("Inverse K^-1 mod 26:", inv)
    msg = "paymoremoney"
    c = apply(key, msg)
    print("Plaintext :", msg)
    print("Ciphertext:", c, "(expected RRLMWBKASPDH)")
    print("Decrypted :", apply(inv, c))

    key2 = [[3, 3], [2, 5]]
    show("\n2x2 key:", key2)
    c2 = apply(key2, "HELP")
    print("HELP ->", c2, "->", apply(matrix_inverse_mod(key2), c2))


if __name__ == "__main__":
    main()
