# Course: CSC328 Simulation and Modeling
# Unit 5: Random Numbers - Mid-square method (von Neumann) and its flaws
# Square a 4-digit seed, pad the square to 8 digits and take the middle
# 4 digits as the next number. Shows how sequences degenerate to zero or
# fall into short cycles, and the related mid-product method.
# Run: python3 sim_mid_square_method.py


def mid_square(seed, n, digits=4):
    out, x = [], seed
    for _ in range(n):
        sq = str(x * x).zfill(2 * digits)            # pad to 2*digits digits
        start = (len(sq) - digits) // 2
        x = int(sq[start:start + digits])
        out.append(x)
    return out


def mid_product(seed0, seed1, n, digits=4):
    out = []
    for _ in range(n):
        prod = str(seed0 * seed1).zfill(2 * digits)
        start = (len(prod) - digits) // 2
        seed0, seed1 = seed1, int(prod[start:start + digits])
        out.append(seed1)
    return out


def cycle_info(seed, digits=4):
    seen, x, i = {}, seed, 0
    while x not in seen:
        seen[x] = i
        sq = str(x * x).zfill(2 * digits)
        x = int(sq[(len(sq) - digits) // 2:][:digits])
        i += 1
    return seen[x], i - seen[x], x


def main():
    seed = 5735
    print(f"Mid-square, seed X0 = {seed}")
    x = seed
    for i, nxt in enumerate(mid_square(seed, 10), 1):
        print(f"  X{i - 1}^2 = {str(x * x).zfill(8)}  ->  X{i} = {nxt:04d}  R{i} = {nxt / 10000:.4f}")
        x = nxt

    print("\nProblems with mid-square:")
    for s in (5735, 1077, 2100, 3792, 6100):
        tail, length, value = cycle_info(s)
        print(f"  seed {s}: enters a cycle of length {length:3} after {tail:3} steps (value {value:04d})")
    print("  seed 1077 collapses to 0000 and stays there for ever")
    print("  seed 3792 repeats itself immediately (3792^2 = 14379264)")

    print("\nMid-product method, seeds 5015 and 5734:")
    print("  ", [f"{v:04d}" for v in mid_product(5015, 5734, 8)])


if __name__ == "__main__":
    main()
