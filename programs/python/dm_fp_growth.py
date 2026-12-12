# Course: CSC410 Data Warehousing and Data Mining
# Unit 5: Finding frequent itemsets without candidate generation - FP-growth
# Builds the FP-tree (items in descending frequency, shared prefixes,
# header table with node links), prints it, then mines it recursively via
# conditional pattern bases and conditional FP-trees. Same data as Apriori.
# Run: python3 dm_fp_growth.py [min_support_count]   (default: 2)

import sys
from collections import defaultdict

TRANSACTIONS = [["I1", "I2", "I5"], ["I2", "I4"], ["I2", "I3"], ["I1", "I2", "I4"],
                ["I1", "I3"], ["I2", "I3"], ["I1", "I3"], ["I1", "I2", "I3", "I5"],
                ["I1", "I2", "I3"]]


class Node:
    def __init__(self, item, parent):
        self.item, self.parent, self.count, self.children = item, parent, 0, {}


def build_tree(transactions, min_sup):
    """transactions: list of (items, count). Returns root and header table."""
    freq = defaultdict(int)
    for items, c in transactions:
        for i in items:
            freq[i] += c
    freq = {i: c for i, c in freq.items() if c >= min_sup}
    order = lambda i: (-freq[i], i)
    root, header = Node(None, None), defaultdict(list)
    for items, c in transactions:
        node = root
        for i in sorted((i for i in items if i in freq), key=order):
            if i not in node.children:
                node.children[i] = Node(i, node)
                header[i].append(node.children[i])     # node-link
            node = node.children[i]
            node.count += c
    return root, header, freq


def show(node, depth=0):
    for child in node.children.values():
        print("   " + "  " * depth + f"{child.item}:{child.count}")
        show(child, depth + 1)


def fp_growth(transactions, min_sup, suffix=(), out=None, verbose=True):
    out = {} if out is None else out
    _, header, freq = build_tree(transactions, min_sup)
    for item in sorted(freq, key=lambda i: (freq[i], i)):      # least frequent first
        pattern = (item,) + suffix
        out[frozenset(pattern)] = freq[item]
        base = []                                              # conditional pattern base
        for node in header[item]:
            path, p = [], node.parent
            while p.item is not None:
                path.append(p.item)
                p = p.parent
            if path:
                base.append((path[::-1], node.count))
        if verbose and not suffix:
            print(f"   {item}: pattern base " + ", ".join(f"{{{','.join(p)}}}:{c}" for p, c in base))
        if base:
            fp_growth(base, min_sup, pattern, out, verbose)
    return out


if __name__ == "__main__":
    min_sup = int(sys.argv[1]) if len(sys.argv) > 1 else 2
    data = [(t, 1) for t in TRANSACTIONS]
    root, header, freq = build_tree(data, min_sup)
    print("Item frequencies (sorted):", sorted(freq.items(), key=lambda x: (-x[1], x[0])))
    print("FP-tree:")
    show(root)
    print("Header table node-links:", {i: len(n) for i, n in header.items()})
    print("\nConditional pattern bases:")
    patterns = fp_growth(data, min_sup)
    print(f"\nFrequent itemsets (min support {min_sup}):")
    for s, c in sorted(patterns.items(), key=lambda x: (len(x[0]), sorted(x[0]))):
        print(f"   {{{','.join(sorted(s))}}}: {c}")
