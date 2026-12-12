# Course: CSC330 Multimedia Computing
# Unit 9: Media preparation and composition / digital video editing
# Works on tiny grayscale "frames": cross-fade (dissolve), horizontal wipe,
# alpha compositing with the Porter-Duff "over" operator and chroma keying
# (blue screen) of a foreground onto a background, printing each result
# as ASCII art.
# Run: python3 mm_video_transitions_compositing.py

W, H = 24, 8
RAMP = " .:-=+*#%@"


def show(title, frame):
    print(title)
    for row in frame:
        print("  |" + "".join(RAMP[min(9, int(v * 9.999))] for v in row) + "|")


def clip_a():
    return [[0.15] * W for _ in range(H)]                        # dark shot


def clip_b():
    return [[(x + y) % 8 / 8 for x in range(W)] for y in range(H)]   # textured shot


def dissolve(a, b, t):
    return [[(1 - t) * p + t * q for p, q in zip(ra, rb)] for ra, rb in zip(a, b)]


def wipe(a, b, t):
    edge = int(t * W)
    return [[rb[x] if x < edge else ra[x] for x in range(W)] for ra, rb in zip(a, b)]


def over(fg, alpha, bg):
    """Porter-Duff over: C = alpha*F + (1-alpha)*B (premultiplied form)."""
    return [[al * f + (1 - al) * b for f, al, b in zip(rf, ra, rb)]
            for rf, ra, rb in zip(fg, alpha, bg)]


def chroma_key(fg_rgb, bg_gray, tol=0.25):
    out = []
    for y, row in enumerate(fg_rgb):
        line = []
        for x, (r, g, b) in enumerate(row):
            is_key = b > 0.6 and r < tol and g < tol          # pure blue -> transparent
            line.append(bg_gray[y][x] if is_key else 0.299 * r + 0.587 * g + 0.114 * b)
        out.append(line)
    return out


if __name__ == "__main__":
    a, b = clip_a(), clip_b()
    for t in (0.0, 0.5, 1.0):
        show(f"dissolve t={t}", dissolve(a, b, t)[:3])
    for t in (0.25, 0.75):
        show(f"wipe t={t}", wipe(a, b, t)[:3])
    # a white disc with a soft (anti-aliased) edge composited over clip B
    alpha = [[max(0.0, min(1.0, 4 - ((x - 12) ** 2 / 4 + (y - 4) ** 2) ** 0.5)) for x in range(W)]
             for y in range(H)]
    show("alpha matte of a soft white disc", alpha)
    show("disc OVER clip B", over([[1.0] * W for _ in range(H)], alpha, b))
    # blue-screen shot: a skin-coloured person shape on pure blue
    fg = [[(0.9, 0.7, 0.5) if 9 <= x <= 14 and y >= 2 else (0.05, 0.1, 0.9) for x in range(W)]
          for y in range(H)]
    show("chroma key: person keyed onto clip B", chroma_key(fg, b))
