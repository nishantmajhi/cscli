# Course: CSC385 Cognitive Science
# Unit 5: Cognitive system - a belief-desire-intention (BDI) agent
# A household robot holds beliefs (updated from percepts), desires (goals
# with priorities), adopts the most important achievable desire as its
# intention, executes the plan from its plan library step by step, and
# reconsiders when beliefs change (e.g. the battery runs low).
# Run: python3 cog_bdi_agent.py

PLAN_LIBRARY = {
    "recharge":    ["go to dock", "plug in", "charge"],
    "clean room":  ["get vacuum", "vacuum floor", "empty bin"],
    "serve tea":   ["go to kitchen", "boil water", "make tea", "bring tea"],
    "water plant": ["fill can", "water plant"],
}

EVENTS = {                                  # time step -> percept
    1: {"owner_wants_tea": True},
    4: {"battery": 15},
    9: {"plant_dry": True},
}


class BDIAgent:
    def __init__(self):
        self.beliefs = {"battery": 80, "owner_wants_tea": False, "plant_dry": False,
                        "room_dirty": True}
        self.intention, self.plan = None, []

    def desires(self):
        """Options generated from beliefs, with priorities."""
        b, d = self.beliefs, []
        if b["battery"] < 20:
            d.append((100, "recharge"))
        if b["owner_wants_tea"]:
            d.append((80, "serve tea"))
        if b["plant_dry"]:
            d.append((50, "water plant"))
        if b["room_dirty"]:
            d.append((30, "clean room"))
        return sorted(d, reverse=True)

    def deliberate(self):
        options = self.desires()
        if not options:
            return
        best = options[0][1]
        if best != self.intention:          # reconsider: drop/suspend current intention
            if self.intention:
                print(f"      reconsider: '{self.intention}' suspended for '{best}'")
            self.intention, self.plan = best, list(PLAN_LIBRARY[best])

    def achieve(self, goal):
        effects = {"recharge": {"battery": 100}, "serve tea": {"owner_wants_tea": False},
                   "water plant": {"plant_dry": False}, "clean room": {"room_dirty": False}}
        self.beliefs.update(effects[goal])
        print(f"      intention '{goal}' achieved")
        self.intention = None

    def cycle(self, t):
        percept = EVENTS.get(t, {})
        if percept:
            print(f"t={t:2d} percept {percept}")
            self.beliefs.update(percept)        # belief revision
        self.deliberate()
        if self.intention is None:
            print(f"t={t:2d} idle: all desires satisfied")
            return False
        action = self.plan.pop(0)
        self.beliefs["battery"] -= 3
        print(f"t={t:2d} [{self.intention:11}] {action:14} battery={self.beliefs['battery']}")
        if not self.plan:
            self.achieve(self.intention)
        return True


if __name__ == "__main__":
    agent = BDIAgent()
    for t in range(30):
        if not agent.cycle(t):
            break
    print("final beliefs:", agent.beliefs)
