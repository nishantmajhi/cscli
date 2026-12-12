# Course: CSC330 Multimedia Computing
# Unit 5: Data Compression - lossy sequential DCT-based mode (JPEG baseline)
# Level-shifts an 8x8 luminance block, applies the 2-D forward DCT,
# quantizes with the standard JPEG luminance table (scaled by a quality
# factor), reorders in zigzag order, then dequantizes, applies the inverse
# DCT and reports the reconstruction error and the number of non-zeros.
# Run: python3 mm_dct_jpeg_quantization.py

import math

# Example block from the JPEG literature (Wallace 1991 / Wikipedia).
BLOCK = [
    [52, 55, 61, 66, 70, 61, 64, 73],
    [63, 59, 55, 90, 109, 85, 69, 72],
    [62, 59, 68, 113, 144, 104, 66, 73],
    [63, 58, 71, 122, 154, 106, 70, 69],
    [67, 61, 68, 104, 126, 88, 68, 70],
    [79, 65, 60, 70, 77, 68, 58, 75],
    [85, 71, 64, 59, 55, 61, 65, 83],
    [87, 79, 69, 68, 65, 76, 78, 94],
]
Q50 = [
    [16, 11, 10, 16, 24, 40, 51, 61],
    [12, 12, 14, 19, 26, 58, 60, 55],
    [14, 13, 16, 24, 40, 57, 69, 56],
    [14, 17, 22, 29, 51, 87, 80, 62],
    [18, 22, 37, 56, 68, 109, 103, 77],
    [24, 35, 55, 64, 81, 104, 113, 92],
    [49, 64, 78, 87, 103, 121, 120, 101],
    [72, 92, 95, 98, 112, 100, 103, 99],
]


def c(k):
    return 1 / math.sqrt(2) if k == 0 else 1.0


def dct2(b):
    return [[0.25 * c(u) * c(v) * sum(
        b[x][y] * math.cos((2 * x + 1) * u * math.pi / 16) *
        math.cos((2 * y + 1) * v * math.pi / 16) for x in range(8) for y in range(8))
        for v in range(8)] for u in range(8)]


def idct2(F):
    return [[0.25 * sum(
        c(u) * c(v) * F[u][v] * math.cos((2 * x + 1) * u * math.pi / 16) *
        math.cos((2 * y + 1) * v * math.pi / 16) for u in range(8) for v in range(8))
        for y in range(8)] for x in range(8)]


def scaled_table(quality):
    """IJG quality scaling of the quantization table (quality 1..100)."""
    s = 5000 / quality if quality < 50 else 200 - 2 * quality
    return [[max(1, min(255, (q * s + 50) // 100)) for q in row] for row in Q50]


def zigzag(m):
    order = sorted(((i, j) for i in range(8) for j in range(8)),
                   key=lambda p: (p[0] + p[1], p[0] if (p[0] + p[1]) % 2 else p[1]))
    return [m[i][j] for i, j in order]


def show(title, m, fmt="{:5d}"):
    print(title)
    for row in m:
        print(" ".join(fmt.format(v) for v in row))
    print()


if __name__ == "__main__":
    shifted = [[p - 128 for p in row] for row in BLOCK]       # level shift
    F = dct2(shifted)
    show("Original 8x8 block:", BLOCK)
    show("DCT coefficients (rounded):", [[round(v) for v in r] for r in F], "{:5d}")
    for quality in (50, 10, 90):
        Q = scaled_table(quality)
        Fq = [[round(F[u][v] / Q[u][v]) for v in range(8)] for u in range(8)]
        zz = zigzag(Fq)
        last = max((i for i, v in enumerate(zz) if v), default=0)
        recon = idct2([[Fq[u][v] * Q[u][v] for v in range(8)] for u in range(8)])
        out = [[max(0, min(255, round(v + 128))) for v in r] for r in recon]
        err = [abs(out[i][j] - BLOCK[i][j]) for i in range(8) for j in range(8)]
        mse = sum(e * e for e in err) / 64
        psnr = 10 * math.log10(255 ** 2 / mse) if mse else float("inf")
        print(f"===== quality {quality} =====")
        if quality == 50:
            show("Quantized coefficients:", Fq, "{:4d}")
            show("Reconstructed block:", out)
        print("zigzag (up to EOB):", zz[:last + 1], "EOB")
        print(f"non-zero coefficients: {sum(1 for v in zz if v)} of 64, "
              f"max error {max(err)}, PSNR {psnr:.2f} dB\n")
