# Course: CSC382 Automation and Robotics
# Unit 3: Robot motion control - Position sensing with encoders
# Decodes a quadrature encoder (channels A and B 90 deg apart) with a state
# table: direction comes from which channel leads. Converts counts to shaft
# angle, and shows absolute Gray-code encoder reading.
# Run: python3 robot_encoder_position_sensing.py

CPR = 100            # lines per revolution; x4 decoding gives 400 counts/rev

# (previous AB, new AB) -> count change; transitions follow 00->01->11->10
QUAD = {(0b00, 0b01): +1, (0b01, 0b11): +1, (0b11, 0b10): +1, (0b10, 0b00): +1,
        (0b00, 0b10): -1, (0b10, 0b11): -1, (0b11, 0b01): -1, (0b01, 0b00): -1}


def quadrature_signal(steps):
    """Generate AB states for a list of +1/-1 steps."""
    seq = [0b00, 0b01, 0b11, 0b10]
    idx, out = 0, [0b00]
    for s in steps:
        idx = (idx + s) % 4
        out.append(seq[idx])
    return out


def decode(states):
    count = 0
    for prev, new in zip(states, states[1:]):
        if prev != new:
            count += QUAD.get((prev, new), 0)   # 00<->11 would be an error
    return count


def gray(n):
    return n ^ (n >> 1)


def gray_to_binary(g):
    b = 0
    while g:
        b ^= g
        g >>= 1
    return b


if __name__ == "__main__":
    steps = [+1] * 150 + [-1] * 40 + [+1] * 10
    states = quadrature_signal(steps)
    print("First 10 AB states:", " ".join(f"{s:02b}" for s in states[:10]))
    c = decode(states)
    print(f"Net count = {c} (expected {sum(steps)})")
    print(f"Shaft angle = {c * 360 / (4 * CPR):.1f} deg")
    print(f"With a 0.05 m wheel radius, distance = {c / (4*CPR) * 2*3.14159265*0.05:.4f} m")
    print("\n3-bit absolute encoder (Gray code: one bit changes per sector):")
    print("  sector  binary  gray   decoded")
    for n in range(8):
        g = gray(n)
        print(f"  {n:6}   {n:03b}    {g:03b}   {gray_to_binary(g)}")
