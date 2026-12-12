# Course: CSC330 Multimedia Computing
# Unit 3: Images and graphics - digital image representation and formats
# Generates an RGB test image (colour gradient + circle), writes it by hand
# as ASCII PPM (P3), binary PPM (P6) and grayscale PGM (P5) into the temp
# directory, reads the binary files back with a small header parser and
# compares the file sizes.
# Run: python3 mm_ppm_pgm_image_format.py [output_dir]   (default: system temp dir)

import os
import sys
import tempfile

W, H = 64, 48


def make_image():
    img = []
    for y in range(H):
        row = []
        for x in range(W):
            if (x - 32) ** 2 + (y - 24) ** 2 < 15 ** 2:
                row.append((255, 255, 0))                            # yellow disc
            else:
                row.append((x * 255 // (W - 1), y * 255 // (H - 1), 128))
        img.append(row)
    return img


def write_p3(path, img):
    with open(path, "w", newline="\n") as f:
        f.write(f"P3\n# created by mm_ppm_pgm_image_format.py\n{W} {H}\n255\n")
        for row in img:
            f.write(" ".join(f"{r} {g} {b}" for r, g, b in row) + "\n")


def write_p6(path, img):
    with open(path, "wb") as f:
        f.write(f"P6\n{W} {H}\n255\n".encode())
        f.write(bytes(c for row in img for px in row for c in px))


def write_p5(path, gray):
    with open(path, "wb") as f:
        f.write(f"P5\n{W} {H}\n255\n".encode())
        f.write(bytes(v for row in gray for v in row))


def read_netpbm(path):
    """Parse a binary P5/P6 file: magic, width, height, maxval, pixel bytes."""
    with open(path, "rb") as f:
        data = f.read()
    tokens, i = [], 0
    while len(tokens) < 4:
        while data[i:i + 1].isspace():
            i += 1
        if data[i:i + 1] == b"#":                      # skip comment line
            i = data.index(b"\n", i)
            continue
        j = i
        while not data[j:j + 1].isspace():
            j += 1
        tokens.append(data[i:j].decode())
        i = j
    magic, w, h, maxval = tokens[0], int(tokens[1]), int(tokens[2]), int(tokens[3])
    return magic, w, h, maxval, data[i + 1:]


if __name__ == "__main__":
    out = sys.argv[1] if len(sys.argv) > 1 else tempfile.gettempdir()
    img = make_image()
    gray = [[round(0.299 * r + 0.587 * g + 0.114 * b) for r, g, b in row] for row in img]
    paths = {k: os.path.join(out, f"mm_test.{k}") for k in ("p3.ppm", "p6.ppm", "pgm")}
    write_p3(paths["p3.ppm"], img)
    write_p6(paths["p6.ppm"], img)
    write_p5(paths["pgm"], gray)
    for k, p in paths.items():
        print(f"wrote {p:45} {os.path.getsize(p):6d} bytes")
    print(f"raw RGB data = {W}x{H}x3 = {W * H * 3} bytes; gray = {W * H} bytes\n")

    magic, w, h, maxval, pix = read_netpbm(paths["p6.ppm"])
    print(f"P6 header: magic={magic} width={w} height={h} maxval={maxval}, "
          f"{len(pix)} pixel bytes")
    back = [[tuple(pix[3 * (y * w + x):3 * (y * w + x) + 3]) for x in range(w)] for y in range(h)]
    print("P6 pixels identical to original:", back == img)
    magic, w, h, maxval, pix = read_netpbm(paths["pgm"])
    print(f"P5 header: magic={magic} {w}x{h} maxval={maxval}; pixel(32,24)={pix[24 * w + 32]}")
    print("\nGrayscale preview (every 4th pixel):")
    ramp = " .:-=+*#%@"
    for y in range(0, H, 4):
        print("  " + "".join(ramp[gray[y][x] * 9 // 255] for x in range(0, W, 2)))
