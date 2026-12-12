# Course: CSC330 Multimedia Computing
# Unit 8: Abstractions for programming - object-oriented approach to media
# Models media as a class hierarchy (Medium -> Audio, Video, Image, Text,
# with time-dependent vs time-independent media), composes them on a
# multimedia timeline (sequential and parallel composition, like SMIL
# <seq>/<par>) and "plays" the presentation by printing what is active
# at each second. Also prints the equivalent SMIL document.
# Run: python3 mm_media_object_model.py


class Medium:
    time_dependent = False

    def __init__(self, name, duration):
        self.name, self.duration = name, duration

    def describe(self):
        kind = "continuous" if self.time_dependent else "discrete"
        return f"{type(self).__name__}({self.name}, {self.duration}s, {kind})"

    def smil(self, indent):
        tag = {"Image": "img"}.get(type(self).__name__, type(self).__name__.lower())
        return f'{indent}<{tag} src="{self.name}" dur="{self.duration}s"/>'


class Text(Medium):
    pass


class Image(Medium):
    def __init__(self, name, duration, width, height):
        super().__init__(name, duration)
        self.width, self.height = width, height


class Audio(Medium):
    time_dependent = True

    def __init__(self, name, duration, rate=44100):
        super().__init__(name, duration)
        self.rate = rate


class Video(Medium):
    time_dependent = True

    def __init__(self, name, duration, fps=25):
        super().__init__(name, duration)
        self.fps = fps


class Seq:
    """Children play one after the other."""
    def __init__(self, *children):
        self.children = children
        self.duration = sum(c.duration for c in children)

    def schedule(self, start=0):
        t = start
        for c in self.children:
            yield from c.schedule(t) if isinstance(c, (Seq, Par)) else [(t, t + c.duration, c)]
            t += c.duration

    def smil(self, indent):
        inner = "\n".join(c.smil(indent + "  ") for c in self.children)
        return f"{indent}<seq>\n{inner}\n{indent}</seq>"


class Par(Seq):
    """Children start together; ends when the longest ends."""
    def __init__(self, *children):
        super().__init__(*children)
        self.duration = max(c.duration for c in children)

    def schedule(self, start=0):
        for c in self.children:
            yield from c.schedule(start) if isinstance(c, (Seq, Par)) else [(start, start + c.duration, c)]

    def smil(self, indent):
        inner = "\n".join(c.smil(indent + "  ") for c in self.children)
        return f"{indent}<par>\n{inner}\n{indent}</par>"


if __name__ == "__main__":
    lesson = Seq(
        Par(Image("title.png", 3, 1280, 720), Audio("intro.wav", 4)),
        Par(Video("lecture.mp4", 6), Text("captions.txt", 6)),
        Image("summary.png", 3, 1280, 720))
    events = sorted(lesson.schedule(), key=lambda e: (e[0], e[2].name))
    print(f"presentation length: {lesson.duration} s\n")
    print("schedule:")
    for s, e, m in events:
        print(f"  {s:2d}-{e:2d} s  {m.describe()}")
    print("\nplayback:")
    for t in range(lesson.duration):
        active = [m.name for s, e, m in events if s <= t < e]
        print(f"  t={t:2d}s  " + ", ".join(active))
    print("\nequivalent SMIL body:")
    print(lesson.smil("  "))
