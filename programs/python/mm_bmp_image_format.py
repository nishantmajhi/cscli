# Course: CSC330 Multimedia Computing
# Unit 3: Images and graphics - image formats: the Windows BMP file
# Writes a 24-bit uncompressed BMP by hand with struct (14-byte file header,
# 40-byte BITMAPINFOHEADER, bottom-up rows padded to 4 bytes, BGR order)
# into the temp directory, then parses the headers back and checks pixels.
# Run: python3 mm_bmp_image_format.py [output.bmp]   (default: <tempdir>/mm_flag.bmp)

import os
import struct
import sys
import tempfile

W, H = 30, 20          # width 30 -> 90 bytes per row -> 2 bytes padding


def make_image():
    """A simple three-band flag with a white square in the middle."""
    img = []
    for y in range(H):
        band = (220, 20, 60) if y < H // 3 else (255, 255, 255) if y < 2 * H // 3 else (0, 56, 147)
        img.append([(255, 255, 255) if 12 <= x < 18 and 7 <= y < 13 else band for x in range(W)])
    return img


def write_bmp(path, img):
    row_size = (3 * W + 3) // 4 * 4
    pad = row_size - 3 * W
    pixel_bytes = row_size * H
    file_header = struct.pack("<2sIHHI", b"BM", 14 + 40 + pixel_bytes, 0, 0, 54)
    info = struct.pack("<IiiHHIIiiII", 40, W, H, 1, 24, 0, pixel_bytes, 2835, 2835, 0, 0)
    with open(path, "wb") as f:
        f.write(file_header + info)
        for row in reversed(img):                       # bottom-up
            f.write(bytes(c for r, g, b in row for c in (b, g, r)) + b"\0" * pad)
    return pad


def read_bmp(path):
    with open(path, "rb") as f:
        data = f.read()
    sig, size, _, _, offset = struct.unpack("<2sIHHI", data[:14])
    hsize, w, h, planes, bpp, comp, isize, xppm, yppm, _, _ = struct.unpack("<IiiHHIIiiII", data[14:54])
    print(f"signature={sig} file size={size} pixel offset={offset}")
    print(f"info header={hsize} bytes, {w}x{h}, planes={planes}, {bpp} bits/pixel, "
          f"compression={comp}, image size={isize}, {xppm} px/m (= {xppm * 0.0254:.0f} dpi)")
    row_size = (3 * w + 3) // 4 * 4
    img = []
    for y in range(h):
        start = offset + (h - 1 - y) * row_size
        img.append([(data[start + 3 * x + 2], data[start + 3 * x + 1], data[start + 3 * x])
                    for x in range(w)])
    return img


if __name__ == "__main__":
    path = sys.argv[1] if len(sys.argv) > 1 else os.path.join(tempfile.gettempdir(), "mm_flag.bmp")
    img = make_image()
    pad = write_bmp(path, img)
    print(f"wrote {path}: {os.path.getsize(path)} bytes "
          f"(54 header + {H} rows x {3 * W + pad} bytes, {pad} padding bytes/row)")
    back = read_bmp(path)
    print("pixels identical after read-back:", back == img)
    print("top-left pixel:", back[0][0], " centre pixel:", back[10][15],
          " bottom-left pixel:", back[-1][0])
