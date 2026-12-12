# Course: CSC330 Multimedia Computing
# Unit 5: Data Compression - entropy coding - Huffman coding
# Builds the Huffman tree with a priority queue, prints the code table,
# encodes and decodes a message, and compares the average code length with
# the entropy H = -sum p log2 p and with fixed-length coding.
# Run: python3 mm_huffman_coding.py

import heapq
import math
from collections import Counter


def huffman_codes(freq):
    # Heap items: (weight, tie_breaker, tree); a tree is a symbol or (left, right).
    heap = [(w, i, s) for i, (s, w) in enumerate(sorted(freq.items()))]
    heapq.heapify(heap)
    count = len(heap)
    if count == 1:
        return {heap[0][2]: "0"}
    while len(heap) > 1:
        w1, _, a = heapq.heappop(heap)     # two least probable nodes
        w2, _, b = heapq.heappop(heap)
        heapq.heappush(heap, (w1 + w2, count, (a, b)))
        count += 1
    codes = {}

    def walk(node, prefix):
        if isinstance(node, tuple):
            walk(node[0], prefix + "0")
            walk(node[1], prefix + "1")
        else:
            codes[node] = prefix
    walk(heap[0][2], "")
    return codes


def decode(bits, codes):
    rev, out, cur = {v: k for k, v in codes.items()}, [], ""
    for b in bits:                         # prefix property: no code is a prefix of another
        cur += b
        if cur in rev:
            out.append(rev[cur])
            cur = ""
    return "".join(out)


if __name__ == "__main__":
    message = "this is an example of a huffman tree for multimedia compression"
    freq = Counter(message)
    codes = huffman_codes(freq)
    n = len(message)
    print(f"{'sym':>4} {'count':>5} {'p':>7}  code")
    for s, c in sorted(freq.items(), key=lambda kv: (-kv[1], kv[0])):
        print(f"{s!r:>4} {c:5d} {c / n:7.4f}  {codes[s]}")
    bits = "".join(codes[ch] for ch in message)
    assert decode(bits, codes) == message
    entropy = -sum(c / n * math.log2(c / n) for c in freq.values())
    avg = len(bits) / n
    fixed = math.ceil(math.log2(len(freq)))
    print(f"\nmessage length         : {n} symbols")
    print(f"entropy H              : {entropy:.4f} bits/symbol")
    print(f"Huffman average length : {avg:.4f} bits/symbol (H <= L < H+1)")
    print(f"fixed-length code      : {fixed} bits/symbol, 8-bit ASCII: 8 bits/symbol")
    print(f"coding efficiency H/L  : {entropy / avg * 100:.2f}%")
    print(f"compressed size {len(bits)} bits vs ASCII {8 * n} bits "
          f"(ratio {8 * n / len(bits):.2f}:1)")
    print("first 64 encoded bits  :", bits[:64])
    print("decoded OK             :", decode(bits, codes) == message)
