# Course: CSC330 Multimedia Computing
# Unit 5: Data Compression - MPEG: I, P and B frames and the group of pictures
# For a GOP pattern (e.g. IBBPBBPBB) prints the display order, the
# transmission (decode) order where every B frame follows its future anchor,
# the reference frames of each picture, and estimates the average bit rate
# from typical relative frame sizes.
# Run: python3 mm_mpeg_gop_structure.py


def gop_frames(pattern, gops=2):
    return [(i, t) for i, t in enumerate(pattern * gops)] + [(len(pattern) * gops, "I")]


def references(frames):
    refs, anchors = {}, [i for i, t in frames if t in "IP"]
    for i, t in frames:
        prev = max((a for a in anchors if a < i), default=None)
        nxt = min((a for a in anchors if a > i), default=None)
        if t == "I":
            refs[i] = []
        elif t == "P":
            refs[i] = [prev]
        else:
            refs[i] = [prev, nxt]
    return refs


def decode_order(frames):
    out, pending_b = [], []
    for i, t in frames:
        if t == "B":
            pending_b.append((i, t))          # wait for the next anchor
        else:
            out.append((i, t))
            out += pending_b
            pending_b = []
    return out + pending_b


if __name__ == "__main__":
    pattern = "IBBPBBPBB"
    frames = gop_frames(pattern)
    refs = references(frames)
    print("display order :", " ".join(f"{t}{i}" for i, t in frames))
    print("decode order  :", " ".join(f"{t}{i}" for i, t in decode_order(frames)))
    print("\nreferences:")
    for i, t in frames[:10]:
        r = ", ".join(f"{frames[j][1]}{j}" for j in refs[i]) or "none (intra coded)"
        print(f"  {t}{i:<2} <- {r}")

    sizes = {"I": 50_000, "P": 20_000, "B": 8_000}     # typical bytes per frame (SD)
    fps = 25
    for pat in ("I", "IPPPPPPPP", "IBBPBBPBB", "IBBPBBPBBPBBPBB"):
        avg = sum(sizes[t] for t in pat) / len(pat)
        print(f"GOP {pat:16} avg {avg / 1000:5.1f} kB/frame -> "
              f"{avg * 8 * fps / 1e6:5.2f} Mbit/s at {fps} fps, random access every "
              f"{len(pat) / fps:.2f} s")
    print("\nB frames give the best compression but need a reordering buffer and add delay.")
