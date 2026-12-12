# Course: CSC385 Cognitive Science
# Unit 8: Neurally inspired models - interactive activation (McClelland &
# Rumelhart 1981), reduced: letter units excite consistent word units, word
# units inhibit each other and feed activation back down to their letters.
# With an ambiguous letter (WOR? where ? could be K or R) top-down support
# from the word WORK resolves it - the word superiority effect.
# Run: python3 cog_interactive_activation_words.py

WORDS = ["WORK", "WORD", "WEAK", "FORK", "CORK", "WEAR", "FOLK"]
ALPHABET = sorted(set("".join(WORDS)) | {"R", "K", "D"})
REST, DECAY, MAX, MIN = 0.0, 0.07, 1.0, -0.2
EXC_LW, INH_LW, INH_WW, EXC_WL = 0.07, 0.04, 0.21, 0.30


def clamp_update(a, net):
    # IA activation rule: push toward MAX for positive net input, MIN for negative
    delta = net * (MAX - a) if net > 0 else net * (a - MIN)
    return max(MIN, min(MAX, a + delta - DECAY * (a - REST)))


def run(evidence, cycles=30, report=(1, 5, 10, 20, 30)):
    """evidence[pos] = {letter: bottom-up feature support}."""
    L = [{ch: 0.0 for ch in ALPHABET} for _ in range(4)]
    W = {w: 0.0 for w in WORDS}
    for cyc in range(1, cycles + 1):
        # word input: consistent letters excite a word, inconsistent letters
        # inhibit it, and the other words compete (only positive activations count)
        w_net = {}
        for w in WORDS:
            exc = sum(max(L[p][w[p]], 0) for p in range(4)) * EXC_LW
            bad = sum(max(L[p][c], 0) for p in range(4) for c in ALPHABET if c != w[p]) * INH_LW
            inh = sum(max(W[o], 0) for o in WORDS if o != w) * INH_WW
            w_net[w] = exc - bad - inh
        # letter input: bottom-up evidence + top-down support from active words
        l_net = []
        for p in range(4):
            nets = {}
            for ch in ALPHABET:
                bottom = evidence[p].get(ch, 0.0)
                top = sum(max(W[w], 0) for w in WORDS if w[p] == ch) * EXC_WL
                others = sum(max(L[p][o], 0) for o in ALPHABET if o != ch) * 0.1
                nets[ch] = bottom + top - others
            l_net.append(nets)
        W = {w: clamp_update(W[w], w_net[w]) for w in WORDS}
        L = [{ch: clamp_update(L[p][ch], l_net[p][ch]) for ch in ALPHABET} for p in range(4)]
        if cyc in report:
            top_words = sorted(W.items(), key=lambda kv: -kv[1])[:3]
            last = sorted(L[3].items(), key=lambda kv: -kv[1])[:3]
            print(f"  cycle {cyc:2d}  words: " + ", ".join(f"{w} {a:+.2f}" for w, a in top_words)
                  + "   4th letter: " + ", ".join(f"{c} {a:+.2f}" for c, a in last))
    return W, L


if __name__ == "__main__":
    clear = {"W": 0.3}, {"O": 0.3}, {"R": 0.3}
    print("Input W O R ? with the last letter equally like K and R (smudged):")
    run(list(clear) + [{"K": 0.15, "R": 0.15}])
    print("\nWeak K (0.10) inside the word context W O R _:")
    _, in_word = run(list(clear) + [{"K": 0.10}], report=(30,))
    print("Weak K (0.10) in the nonword context R W O _ (same letters, no word):")
    _, nonword = run([{"R": 0.3}, {"W": 0.3}, {"O": 0.3}, {"K": 0.10}], report=(30,))
    print(f"  activation of K after 30 cycles: in word {in_word[3]['K']:.2f}, "
          f"in nonword {nonword[3]['K']:.2f}")
    print("\nThe word level feeds back to the letter level, so a letter is perceived")
    print("better inside a word than inside a nonword (word superiority effect).")
