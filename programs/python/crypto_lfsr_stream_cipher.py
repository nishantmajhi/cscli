# Course: CSC327 Cryptography
# Unit 1: Modern Ciphers - Block vs stream ciphers: an LFSR keystream
# A linear feedback shift register generates a keystream; with a primitive
# feedback polynomial the period is 2^n - 1. The keystream is XORed with
# the message (synchronous stream cipher).
# Run: python3 crypto_lfsr_stream_cipher.py


def lfsr(state, taps, nbits, count):
    """Fibonacci LFSR. taps are bit positions (1 = least significant)."""
    out = []
    for _ in range(count):
        out.append(state & 1)
        fb = 0
        for t in taps:
            fb ^= (state >> (t - 1)) & 1
        state = (state >> 1) | (fb << (nbits - 1))
    return out


def period(seed, taps, nbits):
    state, steps = seed, 0
    while True:
        fb = 0
        for t in taps:
            fb ^= (state >> (t - 1)) & 1
        state = (state >> 1) | (fb << (nbits - 1))
        steps += 1
        if state == seed:
            return steps


def bits_to_bytes(bits):
    return bytes(int("".join(map(str, bits[i:i + 8])), 2) for i in range(0, len(bits), 8))


def main():
    # x^4 + x + 1 is primitive: period 15
    print("4-bit LFSR (x^4 + x + 1), seed 1001:")
    print("  output bits:", "".join(map(str, lfsr(0b1001, [1, 2], 4, 30))))
    print("  period     :", period(0b1001, [1, 2], 4), "(max 2^4 - 1 = 15)")
    print("Non-primitive taps [1,3] period:", period(0b1001, [1, 3], 4))

    # 16-bit LFSR x^16 + x^14 + x^13 + x^11 + 1 (maximal length 65535)
    seed, taps = 0xACE1, [1, 3, 4, 6]
    print("\n16-bit LFSR period:", period(seed, taps, 16))
    msg = b"STREAM CIPHERS XOR!"
    ks = bits_to_bytes(lfsr(seed, taps, 16, 8 * len(msg)))
    ct = bytes(m ^ k for m, k in zip(msg, ks))
    print("Message   :", msg)
    print("Keystream :", ks.hex())
    print("Cipher    :", ct.hex())
    print("Decrypted :", bytes(c ^ k for c, k in zip(ct, ks)))
    print("Note: a plain LFSR is linear, so 2n known bits reveal it "
          "(Berlekamp-Massey); real ciphers combine LFSRs non-linearly.")


if __name__ == "__main__":
    main()
