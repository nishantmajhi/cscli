# Course: CSC330 Multimedia Computing
# Unit 5: Data Compression - source/entropy coding - Shannon-Fano coding
# Splits the probability-sorted symbol list recursively into two halves of
# nearly equal probability (0 = top half, 1 = bottom half), and compares the
# result with Huffman coding on the classic textbook example.
# Run: python3 mm_shannon_fano_coding.py

import heapq
import math


def shannon_fano(symbols, prefix="", codes=None):
    """symbols: list of (symbol, probability) sorted by decreasing probability."""
    codes = {} if codes is None else codes
    if len(symbols) == 1:
        codes[symbols[0][0]] = prefix or "0"
        return codes
    total, acc, best, split = sum(p for _, p in symbols), 0.0, None, 1
    for i in range(1, len(symbols)):       # find split with the smallest difference
        acc += symbols[i - 1][1]
        diff = abs(total - 2 * acc)
        if best is None or diff < best:
            best, split = diff, i
    shannon_fano(symbols[:split], prefix + "0", codes)
    shannon_fano(symbols[split:], prefix + "1", codes)
    return codes


def huffman_lengths(probs):
    heap = [(p, i, [s]) for i, (s, p) in enumerate(probs)]
    heapq.heapify(heap)
    length = {s: 0 for s, _ in probs}
    k = len(heap)
    while len(heap) > 1:
        p1, _, a = heapq.heappop(heap)
        p2, _, b = heapq.heappop(heap)
        for s in a + b:
            length[s] += 1
        heapq.heappush(heap, (p1 + p2, k, a + b))
        k += 1
    return length


if __name__ == "__main__":
    # Counts from the usual example: A15 B7 C6 D6 E5 (39 symbols)
    counts = [("A", 15), ("B", 7), ("C", 6), ("D", 6), ("E", 5)]
    total = sum(c for _, c in counts)
    probs = [(s, c / total) for s, c in counts]
    sf = shannon_fano(probs)
    hl = huffman_lengths(probs)
    print(f"{'sym':>3} {'count':>5} {'p':>7} {'Shannon-Fano':>13} {'Huffman len':>12}")
    for (s, c), (_, p) in zip(counts, probs):
        print(f"{s:>3} {c:5d} {p:7.4f} {sf[s]:>13} {hl[s]:12d}")
    H = -sum(p * math.log2(p) for _, p in probs)
    sf_bits = sum(c * len(sf[s]) for s, c in counts)
    hf_bits = sum(c * hl[s] for s, c in counts)
    print(f"\nentropy              : {H:.4f} bits/symbol ({H * total:.2f} bits total)")
    print(f"Shannon-Fano total   : {sf_bits} bits  ({sf_bits / total:.4f} bits/symbol)")
    print(f"Huffman total        : {hf_bits} bits  ({hf_bits / total:.4f} bits/symbol)")
    print("Huffman is optimal among prefix codes; Shannon-Fano is not always.")
