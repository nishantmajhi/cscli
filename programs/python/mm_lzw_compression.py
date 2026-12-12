# Course: CSC330 Multimedia Computing
# Unit 5: Data Compression - dictionary coding - LZW (as used in GIF and TIFF)
# Compresses a string by emitting dictionary indices while adding each new
# phrase to the dictionary; the decoder rebuilds the same dictionary
# (including the tricky cScSc case) without it being transmitted.
# Run: python3 mm_lzw_compression.py


def lzw_compress(text):
    dictionary = {chr(i): i for i in range(256)}
    w, out, trace = "", [], []
    for c in text:
        wc = w + c
        if wc in dictionary:
            w = wc
        else:
            out.append(dictionary[w])
            trace.append((w, dictionary[w], wc, len(dictionary)))
            dictionary[wc] = len(dictionary)
            w = c
    if w:
        out.append(dictionary[w])
        trace.append((w, dictionary[w], "", None))
    return out, trace


def lzw_decompress(codes):
    dictionary = {i: chr(i) for i in range(256)}
    w = dictionary[codes[0]]
    out = [w]
    for k in codes[1:]:
        if k in dictionary:
            entry = dictionary[k]
        elif k == len(dictionary):         # code not yet known: w + w[0]
            entry = w + w[0]
        else:
            raise ValueError(f"bad code {k}")
        out.append(entry)
        dictionary[len(dictionary)] = w + entry[0]
        w = entry
    return "".join(out)


if __name__ == "__main__":
    text = "TOBEORNOTTOBEORTOBEORNOT"
    codes, trace = lzw_compress(text)
    print(f"input: {text} ({len(text)} chars)\n")
    print(f"{'w':>6} {'output':>6}   new entry")
    for w, code, new, idx in trace:
        entry = f"{idx} = {new!r}" if idx is not None else "-"
        print(f"{w!r:>6} {code:6d}   {entry}")
    print("\noutput codes:", codes)
    bits_in, bits_out = 8 * len(text), 9 * len(codes)
    print(f"size: {bits_in} bits in, {len(codes)} codes x 9 bits = {bits_out} bits "
          f"(ratio {bits_in / bits_out:.2f}:1)")
    assert lzw_decompress(codes) == text
    print("decoded:", lzw_decompress(codes))

    tricky = "ABABABA"                     # exercises the cScSc case
    c2, _ = lzw_compress(tricky)
    print(f"\n{tricky!r} -> {c2} -> {lzw_decompress(c2)!r}")
    long_text = "multimedia " * 40
    c3, _ = lzw_compress(long_text)
    print(f"repetitive text of {len(long_text)} chars -> {len(c3)} codes")
