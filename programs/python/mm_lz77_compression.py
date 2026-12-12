# Course: CSC330 Multimedia Computing
# Unit 5: Data Compression - dictionary (sliding window) coding - LZ77
# Emits (offset, length, next char) triples by searching a sliding window
# for the longest match - the basis of ZIP/PNG deflate. Output is checked by
# decoding and compared with zlib from the standard library.
# Run: python3 mm_lz77_compression.py

import zlib


def lz77_encode(data, window=63, lookahead=15):
    i, out = 0, []
    while i < len(data):
        best_len, best_off = 0, 0
        for j in range(max(0, i - window), i):
            k = 0
            # matches may overlap the current position (run encoding for free)
            while k < lookahead and i + k < len(data) - 1 and data[j + k] == data[i + k]:
                k += 1
            if k > best_len:
                best_len, best_off = k, i - j
        out.append((best_off, best_len, data[i + best_len]))
        i += best_len + 1
    return out


def lz77_decode(triples):
    out = []
    for off, length, ch in triples:
        start = len(out) - off
        for k in range(length):
            out.append(out[start + k])
        out.append(ch)
    return "".join(out)


if __name__ == "__main__":
    text = "aacaacabcabaaac"
    triples = lz77_encode(text)
    print(f"input: {text}")
    for t in triples:
        print("  (offset=%d, length=%d, next=%r)" % t)
    assert lz77_decode(triples) == text

    text = "the rain in spain falls mainly on the plain; the rain in spain stays"
    triples = lz77_encode(text)
    assert lz77_decode(triples) == text
    # 6 bits offset + 4 bits length + 8 bits char per triple
    bits = len(triples) * (6 + 4 + 8)
    print(f"\ninput {len(text)} chars = {8 * len(text)} bits")
    print(f"LZ77 : {len(triples)} triples x 18 bits = {bits} bits "
          f"(ratio {8 * len(text) / bits:.2f}:1)")
    z = zlib.compress(text.encode(), 9)
    print(f"zlib (LZ77 + Huffman, with header): {len(z) * 8} bits")
    print("decoded OK:", lz77_decode(triples) == text)
