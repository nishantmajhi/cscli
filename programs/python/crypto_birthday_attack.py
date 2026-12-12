# Course: CSC327 Cryptography
# Unit 4: Hash Functions - Birthday paradox and birthday attack
# Probability of a shared birthday, then finds real collisions of a hash
# truncated to n bits after about 2^(n/2) tries, and builds two meaningful
# message variants with the same truncated hash (Yuval's attack).
# Run: python3 crypto_birthday_attack.py

import hashlib
import itertools
import math


def p_collision(k, n):
    """Probability that k random values out of n are not all distinct."""
    p_distinct = 1.0
    for i in range(k):
        p_distinct *= (n - i) / n
    return 1 - p_distinct


def h(data, bits):
    return int.from_bytes(hashlib.sha256(data).digest(), "big") >> (256 - bits)


def find_collision(bits):
    seen = {}
    for i in itertools.count():
        m = f"message number {i}".encode()
        d = h(m, bits)
        if d in seen:
            return seen[d], m, i + 1
        seen[d] = m


def variants(template):
    """Each [a|b] choice doubles the number of equivalent messages."""
    parts = template.split("|")
    return ["".join(p) for p in itertools.product(*[x.split("/") for x in parts])]


def main():
    print("Birthday paradox (365 days):")
    for k in (10, 23, 30, 50, 70):
        print(f"   {k} people: P(shared birthday) = {p_collision(k, 365):.3f}")
    print(f"   approx. people for 50%: 1.18*sqrt(365) = {1.1774 * math.sqrt(365):.1f}")

    print("\nCollisions of SHA-256 truncated to n bits:")
    for bits in (16, 24, 32):
        a, b, tries = find_collision(bits)
        print(f"   n={bits}: {a!r} and {b!r} collide after {tries} hashes "
              f"(2^(n/2) = {2 ** (bits // 2)})")

    good = variants("I |agree/consent| to |pay/give| Ram |Rs 100/one hundred rupees|"
                    " |today/now|.|/ Thanks.| |/Regards.")
    bad = variants("I |agree/consent| to |pay/give| Ram |Rs 10000/ten thousand rupees|"
                   " |today/now|.|/ Thanks.| |/Regards.")
    bits = 12
    table = {h(m.encode(), bits): m for m in good}
    print(f"\nYuval's attack with a {bits}-bit hash ({len(good)} variants each):")
    for m in bad:
        if h(m.encode(), bits) in table:
            print("   innocent:", table[h(m.encode(), bits)])
            print("   forged  :", m)
            print("   same hash:", hex(h(m.encode(), bits)))
            break
    else:
        print("   no match this time; add more variants")


if __name__ == "__main__":
    main()
