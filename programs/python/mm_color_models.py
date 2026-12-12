# Course: CSC330 Multimedia Computing
# Unit 3/4: Digital image and video signal representation - colour models
# Converts RGB colours to and from CMY/CMYK, HSV, HSL (via colorsys),
# YUV/YIQ and the JPEG/BT.601 YCbCr, checking each round trip, and shows
# the luminance-only (grayscale) value used by black-and-white TV.
# Run: python3 mm_color_models.py

import colorsys


def rgb_to_cmyk(r, g, b):
    c, m, y = 1 - r / 255, 1 - g / 255, 1 - b / 255      # subtractive CMY
    k = min(c, m, y)                                       # black generation
    if k == 1:
        return 0.0, 0.0, 0.0, 1.0
    return (c - k) / (1 - k), (m - k) / (1 - k), (y - k) / (1 - k), k


def cmyk_to_rgb(c, m, y, k):
    return tuple(round(255 * (1 - v) * (1 - k)) for v in (c, m, y))


def rgb_to_ycbcr(r, g, b):
    """JPEG (full-range BT.601) YCbCr."""
    y = 0.299 * r + 0.587 * g + 0.114 * b
    cb = 128 - 0.168736 * r - 0.331264 * g + 0.5 * b
    cr = 128 + 0.5 * r - 0.418688 * g - 0.081312 * b
    return y, cb, cr


def ycbcr_to_rgb(y, cb, cr):
    r = y + 1.402 * (cr - 128)
    g = y - 0.344136 * (cb - 128) - 0.714136 * (cr - 128)
    b = y + 1.772 * (cb - 128)
    return tuple(max(0, min(255, round(v))) for v in (r, g, b))


def rgb_to_yuv(r, g, b):
    """Analogue PAL YUV on 0..1 values."""
    r, g, b = r / 255, g / 255, b / 255
    y = 0.299 * r + 0.587 * g + 0.114 * b
    return y, 0.492 * (b - y), 0.877 * (r - y)


if __name__ == "__main__":
    colours = {"red": (255, 0, 0), "green": (0, 255, 0), "blue": (0, 0, 255),
               "white": (255, 255, 255), "black": (0, 0, 0),
               "orange": (255, 165, 0), "teal": (0, 128, 128),
               "skin": (224, 172, 105)}
    print(f"{'colour':8} {'RGB':>15} {'CMYK':>23} {'HSV (deg,%,%)':>17} "
          f"{'YCbCr':>17} {'gray':>5}")
    for name, (r, g, b) in colours.items():
        c, m, y, k = rgb_to_cmyk(r, g, b)
        h, s, v = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
        Y, Cb, Cr = rgb_to_ycbcr(r, g, b)
        assert cmyk_to_rgb(c, m, y, k) == (r, g, b)
        assert ycbcr_to_rgb(Y, Cb, Cr) == (r, g, b)
        back = colorsys.hsv_to_rgb(h, s, v)
        assert tuple(round(x * 255) for x in back) == (r, g, b)
        print(f"{name:8} {str((r, g, b)):>15} "
              f"{'%.2f %.2f %.2f %.2f' % (c, m, y, k):>23} "
              f"{'%3.0f %3.0f %3.0f' % (h * 360, s * 100, v * 100):>17} "
              f"{'%5.1f %5.1f %5.1f' % (Y, Cb, Cr):>17} {round(Y):5d}")
    print("\nAll CMYK, HSV and YCbCr round trips reproduce the RGB values.")

    r, g, b = colours["orange"]
    h, l, s = colorsys.rgb_to_hls(r / 255, g / 255, b / 255)
    yy, i, q = colorsys.rgb_to_yiq(r / 255, g / 255, b / 255)
    Y, U, V = rgb_to_yuv(r, g, b)
    print(f"orange HSL = ({h * 360:.1f} deg, {s * 100:.1f}%, {l * 100:.1f}%)")
    print(f"orange YIQ (NTSC) = ({yy:.3f}, {i:.3f}, {q:.3f})")
    print(f"orange YUV (PAL)  = ({Y:.3f}, {U:.3f}, {V:.3f})")
    print("Y carries brightness; U/V (I/Q, Cb/Cr) carry colour and can be "
          "sampled at lower resolution because the eye is less sensitive to them.")
