# Course: CSC383 Neural Networks
# Unit 5: Convolutional Networks - convolution, feature maps, pooling
# The forward pass of a convolutional layer on a small 8x8 image: 3x3
# kernels (shared weights, local receptive fields) produce feature maps,
# ReLU, then 2x2 max pooling (subsampling). Also counts parameters versus
# a fully connected layer.
# Run: python3 nn_convolutional_layer.py

IMAGE = [
    "........",
    "..####..",
    "..#..#..",
    "..#..#..",
    "..####..",
    ".....#..",
    ".....#..",
    "........",
]

KERNELS = {
    "vertical edge":   [[-1, 0, 1], [-1, 0, 1], [-1, 0, 1]],
    "horizontal edge": [[-1, -1, -1], [0, 0, 0], [1, 1, 1]],
    "blob (average)":  [[1 / 9] * 3] * 3,
}


def convolve(img, k, stride=1):
    """Valid cross-correlation (what CNN libraries call convolution)."""
    kh, kw = len(k), len(k[0])
    out = []
    for r in range(0, len(img) - kh + 1, stride):
        row = []
        for c in range(0, len(img[0]) - kw + 1, stride):
            row.append(sum(img[r + i][c + j] * k[i][j] for i in range(kh) for j in range(kw)))
        out.append(row)
    return out


def relu(m):
    return [[max(0.0, v) for v in row] for row in m]


def max_pool(m, size=2):
    return [[max(m[r + i][c + j] for i in range(size) for j in range(size))
             for c in range(0, len(m[0]) - size + 1, size)]
            for r in range(0, len(m) - size + 1, size)]


def show(m, title):
    print(title)
    for row in m:
        print("   " + " ".join(f"{v:5.2f}" for v in row))


def main():
    img = [[1.0 if ch == "#" else 0.0 for ch in row] for row in IMAGE]
    print("Input image (8x8, a '9'):")
    for row in IMAGE:
        print("   " + " ".join(row))
    for name, k in KERNELS.items():
        fmap = relu(convolve(img, k))
        print()
        show(fmap, f"Feature map after '{name}' kernel + ReLU (6x6):")
        show(max_pool(fmap), "After 2x2 max pooling (3x3):")

    conv_params = len(KERNELS) * (9 + 1)
    fc_params = len(KERNELS) * 36 * (64 + 1)
    print(f"\nParameters: conv layer with {len(KERNELS)} shared 3x3 kernels = {conv_params};")
    print(f"a fully connected layer producing the same 3x36 outputs = {fc_params}.")
    print("Weight sharing and local receptive fields make CNNs small and")
    print("translation-equivariant (a shifted input gives a shifted feature map).")


if __name__ == "__main__":
    main()
