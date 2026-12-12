# Course: CSC382 Automation and Robotics
# Unit 1: Introduction - Asimov's laws of robotics
# A rule-based decision filter: each candidate action is checked against
# the three laws in priority order, so a lower law never overrides a
# higher one. Shows how a robot controller can encode safety priorities.
# Run: python3 robot_asimov_laws.py

LAWS = [
    "1: A robot may not injure a human or, through inaction, allow harm.",
    "2: A robot must obey human orders unless they conflict with Law 1.",
    "3: A robot must protect itself unless that conflicts with Laws 1-2.",
]

# Each action: (description, harms_human, prevents_harm, ordered, self_risk)
SCENARIOS = [
    ("Situation: operator orders robot to carry a box", [
        ("carry the box", False, False, True, False),
        ("stay idle", False, False, False, False)]),
    ("Situation: operator orders robot to push a co-worker", [
        ("push the co-worker", True, False, True, False),
        ("refuse the order", False, False, False, False)]),
    ("Situation: a person is about to be hit by a falling beam", [
        ("block the beam (robot may be damaged)", False, True, False, True),
        ("move away to stay safe", False, False, False, False)]),
    ("Situation: order to walk into a furnace (no one at risk)", [
        ("walk into furnace", False, False, True, True),
        ("refuse the order", False, False, False, False)]),
]


def score(action):
    """Lexicographic score: higher tuple = better choice under the laws."""
    _, harms, prevents, ordered, risk = action
    law1 = 0 if harms else (2 if prevents else 1)
    law2 = 1 if ordered else 0
    law3 = 0 if risk else 1
    return (law1, law2, law3)


if __name__ == "__main__":
    print("Asimov's laws (checked in priority order):")
    for law in LAWS:
        print("  Law", law)
    for title, actions in SCENARIOS:
        print("\n" + title)
        for a in actions:
            print(f"  option {a[0]:42} score(L1,L2,L3) = {score(a)}")
        best = max(actions, key=score)
        print("  -> robot chooses:", best[0])
