# Course: CSC330 Multimedia Computing
# Unit 5: Data Compression - JPEG entropy coding step (hybrid coding)
# Takes quantized 8x8 blocks, codes the DC terms differentially (DPCM) and
# the zigzag AC terms as (run, size)(amplitude) symbols with ZRL and EOB,
# then emits bits with the standard JPEG luminance DC/AC Huffman tables
# (only the entries needed here) and counts the final size.
# Run: python3 mm_jpeg_entropy_coding.py

# Standard luminance DC table (ITU T.81 Table K.3): category -> code
DC_CODES = {0: "00", 1: "010", 2: "011", 3: "100", 4: "101", 5: "110",
            6: "1110", 7: "11110", 8: "111110", 9: "1111110", 10: "11111110"}
# Part of the luminance AC table (Table K.5): (run, size) -> code
AC_CODES = {(0, 0): "1010", (0, 1): "00", (0, 2): "01", (0, 3): "100",
            (0, 4): "1011", (0, 5): "11010", (1, 1): "1100", (1, 2): "11011",
            (2, 1): "11100", (3, 1): "111010", (4, 1): "111011",
            (5, 1): "1111010", (6, 1): "1111011", (15, 0): "11111111001"}

# Zigzag sequences of three quantized blocks (block 1 is the classic example).
BLOCKS = [
    [-26, -3, 0, -3, -2, -6, 2, -4, 1, -3, 1, 1, 5, 1, 2, -1, 1, -1, 2, 0, 0, 0,
     0, 0, -1, -1] + [0] * 38,
    [-24, 1, 0, 0, 0, -1] + [0] * 58,
    [-25] + [0] * 20 + [1] + [0] * 42,
]


def category(v):
    """Number of bits needed for |v| (the JPEG 'size')."""
    return abs(v).bit_length()


def amplitude_bits(v):
    """Positive: binary of v; negative: one's complement of |v|."""
    n = category(v)
    if n == 0:
        return ""
    return format(v if v > 0 else v + (1 << n) - 1, f"0{n}b")


def ac_symbols(ac):
    syms, run = [], 0
    last = max((i for i, v in enumerate(ac) if v), default=-1)
    for v in ac[:last + 1]:
        if v == 0:
            run += 1
            continue
        while run > 15:                     # ZRL = 16 zeros
            syms.append(((15, 0), 0))
            run -= 16
        syms.append(((run, category(v)), v))
        run = 0
    if last < len(ac) - 1:
        syms.append(((0, 0), 0))            # EOB
    return syms


if __name__ == "__main__":
    prev_dc, total = 0, 0
    for n, zz in enumerate(BLOCKS, 1):
        diff = zz[0] - prev_dc              # DC: predictive (DPCM) coding
        prev_dc = zz[0]
        bits = DC_CODES[category(diff)] + amplitude_bits(diff)
        print(f"block {n}: DC={zz[0]} diff={diff} -> size {category(diff)}, "
              f"bits {DC_CODES[category(diff)]} {amplitude_bits(diff)}")
        for (rs, v) in ac_symbols(zz[1:]):
            code = AC_CODES[rs] + amplitude_bits(v)
            bits += code
            label = "EOB" if rs == (0, 0) else "ZRL" if rs == (15, 0) else f"{v:+d}"
            print(f"   (run={rs[0]:2d}, size={rs[1]}) {label:>4} -> "
                  f"{AC_CODES[rs]} {amplitude_bits(v)}")
        total += len(bits)
        print(f"   block bits: {len(bits)} (raw 64 x 8 = 512) -> {bits}\n")
    print(f"total {total} bits for {len(BLOCKS)} blocks = "
          f"{total / (64 * len(BLOCKS)):.3f} bits/pixel")
