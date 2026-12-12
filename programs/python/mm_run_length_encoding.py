# Course: CSC330 Multimedia Computing
# Unit 5: Data Compression - entropy coding - run-length encoding (RLE)
# Encodes text and a 1-bit image row by (count, symbol) pairs, the
# "zero-suppression" byte-stuffing variant (M!n escape form), decodes them
# again and reports the compression ratio (good on runs, bad on noise).
# Run: python3 mm_run_length_encoding.py


def rle_encode(data):
    """Return a list of (symbol, run_length) pairs."""
    out = []
    for sym in data:
        if out and out[-1][0] == sym:
            out[-1][1] += 1
        else:
            out.append([sym, 1])
    return [(s, n) for s, n in out]


def rle_decode(pairs):
    return "".join(s * n for s, n in pairs)


def rle_escape_encode(text, flag="!", min_run=4):
    """Steinmetz-style RLE: runs of >= min_run become <char><flag><count>,
    so short runs are left alone and never expand."""
    out, i = [], 0
    while i < len(text):
        j = i
        while j < len(text) and text[j] == text[i] and j - i < 99:
            j += 1
        run = j - i
        out.append(f"{text[i]}{flag}{run:02d}" if run >= min_run else text[i] * run)
        i = j
    return "".join(out)


def rle_escape_decode(code, flag="!"):
    out, i = [], 0
    while i < len(code):
        if i + 1 < len(code) and code[i + 1] == flag:
            out.append(code[i] * int(code[i + 2:i + 4]))
            i += 4
        else:
            out.append(code[i])
            i += 1
    return "".join(out)


if __name__ == "__main__":
    samples = ["WWWWWWWWWWWWBWWWWWWWWWWWWBBBWWWWWWWWWWWWWWWWWWWWWWWWBWWWWWWWWWWWWWW",
               "ABCDEFGH", "AAAABBBCCDAA"]
    for s in samples:
        pairs = rle_encode(s)
        code = "".join(f"{n}{c}" for c, n in pairs)
        assert rle_decode(pairs) == s
        print(f"input   ({len(s):2d} chars): {s}")
        print(f"count+symbol ({len(code):2d}): {code}   ratio {len(s) / len(code):.2f}")
        esc = rle_escape_encode(s)
        assert rle_escape_decode(esc) == s
        print(f"escaped RLE  ({len(esc):2d}): {esc}   ratio {len(s) / len(esc):.2f}\n")

    # Binary image (fax-like): store only run lengths, starting with white.
    image = ["0000000000", "0001111000", "0011111100", "0001111000", "0000000000"]
    print("Bitmap rows -> run lengths (white run first):")
    total_bits = 0
    for row in image:
        runs = [n for _, n in rle_encode(row)]
        if row[0] == "1":
            runs = [0] + runs
        total_bits += 4 * len(runs)            # 4-bit counters
        print(f"  {row}  ->  {runs}")
    print(f"raw size {10 * len(image)} bits, RLE size {total_bits} bits (4-bit counts)")
