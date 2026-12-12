# Course: CSC330 Multimedia Computing
# Unit 4: Video signal representation - chroma subsampling (4:4:4, 4:2:2, 4:2:0)
# Converts a small RGB image to YCbCr, subsamples the colour planes by
# averaging, upsamples them again and reports the data saved and the error,
# then computes raw bit rates of common digital video formats.
# Run: python3 mm_chroma_subsampling.py


def ycbcr(r, g, b):
    return (0.299 * r + 0.587 * g + 0.114 * b,
            128 - 0.168736 * r - 0.331264 * g + 0.5 * b,
            128 + 0.5 * r - 0.418688 * g - 0.081312 * b)


def to_rgb(y, cb, cr):
    return tuple(max(0, min(255, round(v))) for v in (
        y + 1.402 * (cr - 128), y - 0.344136 * (cb - 128) - 0.714136 * (cr - 128),
        y + 1.772 * (cb - 128)))


def subsample(plane, fx, fy):
    """Average fx x fy blocks (fx horizontal, fy vertical factor)."""
    h, w = len(plane), len(plane[0])
    return [[sum(plane[y + j][x + i] for j in range(fy) for i in range(fx)) / (fx * fy)
             for x in range(0, w, fx)] for y in range(0, h, fy)]


def upsample(plane, fx, fy):
    return [[plane[y // fy][x // fx] for x in range(len(plane[0]) * fx)]
            for y in range(len(plane) * fy)]


if __name__ == "__main__":
    W = H = 8
    # 8x8 test image: a horizontal colour gradient with a white square
    img = [[(255, 255, 255) if 2 <= x <= 4 and 2 <= y <= 4 else
            (32 * x, 255 - 32 * x, 16 * y) for x in range(W)] for y in range(H)]
    Y = [[ycbcr(*p)[0] for p in row] for row in img]
    Cb = [[ycbcr(*p)[1] for p in row] for row in img]
    Cr = [[ycbcr(*p)[2] for p in row] for row in img]
    print(f"{'scheme':7} {'samples':>8} {'bytes/px':>9} {'saving':>7} {'max err':>8} {'mean err':>9}")
    for name, fx, fy in (("4:4:4", 1, 1), ("4:2:2", 2, 1), ("4:2:0", 2, 2), ("4:1:1", 4, 1)):
        cb2, cr2 = upsample(subsample(Cb, fx, fy), fx, fy), upsample(subsample(Cr, fx, fy), fx, fy)
        samples = W * H + 2 * (W // fx) * (H // fy)
        errs = []
        for y in range(H):
            for x in range(W):
                rgb = to_rgb(Y[y][x], cb2[y][x], cr2[y][x])
                errs += [abs(a - b) for a, b in zip(rgb, img[y][x])]
        print(f"{name:7} {samples:8d} {samples / (W * H):9.2f} "
              f"{100 * (1 - samples / (3 * W * H)):6.1f}% {max(errs):8d} "
              f"{sum(errs) / len(errs):9.2f}")
    print("\nThe largest errors occur at sharp colour edges (the white square);\n"
          "brightness (Y) is never subsampled, so fine detail survives.\n")

    print("Uncompressed bit rates (8 bits per sample):")
    formats = [("CIF 352x288 4:2:0 @30", 352, 288, 1.5, 30),
               ("SD PAL 720x576 4:2:2 @25", 720, 576, 2.0, 25),
               ("SD NTSC 720x480 4:2:2 @29.97", 720, 480, 2.0, 29.97),
               ("HD 1920x1080 4:2:0 @30", 1920, 1080, 1.5, 30),
               ("UHD 3840x2160 4:2:0 @60", 3840, 2160, 1.5, 60)]
    for name, w, h, spp, fps in formats:
        mbps = w * h * spp * 8 * fps / 1e6
        print(f"  {name:30} {mbps:9.1f} Mbit/s  {mbps * 60 / 8 / 1000:7.2f} GB per minute")
