# Course: CSC385 Cognitive Science
# Unit 2: Precursors of cognitive science - behaviorism and conditioning
# The Rescorla-Wagner model dV = alpha*beta*(lambda - sum V) applied to
# classical conditioning experiments: acquisition and extinction, blocking
# (Kamin), overshadowing and conditioned inhibition. It is also the delta
# rule of a single-layer neural network.
# Run: python3 cog_rescorla_wagner_conditioning.py

ALPHA = {"tone": 0.3, "light": 0.3, "noise": 0.5}
BETA = 0.5


def trial(V, cues, us, lam=1.0):
    total = sum(V[c] for c in cues)
    target = lam if us else 0.0
    for c in cues:
        V[c] += ALPHA[c] * BETA * (target - total)     # shared prediction error


def run(phases, show=()):
    V = {c: 0.0 for c in ALPHA}
    for name, cues, us, n in phases:
        for k in range(1, n + 1):
            trial(V, cues, us)
            if name in show and k in (1, 2, 5, 10, n):
                print(f"   {name:12} trial {k:2d}: " +
                      "  ".join(f"V({c})={V[c]:.3f}" for c in cues))
    return V


if __name__ == "__main__":
    print("1. Acquisition (tone -> food) then extinction (tone alone):")
    run([("acquisition", ["tone"], True, 20), ("extinction", ["tone"], False, 20)],
        show=("acquisition", "extinction"))

    print("\n2. Blocking (Kamin 1969):")
    v_block = run([("pretrain", ["tone"], True, 30), ("compound", ["tone", "light"], True, 30)])
    v_ctrl = run([("compound", ["tone", "light"], True, 30)])
    print(f"   light after tone pre-training: V={v_block['light']:.3f}  (blocked)")
    print(f"   light in control group       : V={v_ctrl['light']:.3f}")

    print("\n3. Overshadowing (salient noise vs weak tone, compound only):")
    ALPHA["tone"] = 0.1
    v = run([("compound", ["tone", "noise"], True, 40)])
    print(f"   V(noise)={v['noise']:.3f}  V(tone)={v['tone']:.3f}  (salient cue takes more)")
    ALPHA["tone"] = 0.3

    print("\n4. Conditioned inhibition (tone+ trials mixed with tone+light- trials):")
    V = {c: 0.0 for c in ALPHA}
    for _ in range(100):
        trial(V, ["tone"], True)
        trial(V, ["tone", "light"], False)
    print(f"   V(tone)={V['tone']:.3f}  V(light)={V['light']:.3f}  (negative = inhibitor)")
