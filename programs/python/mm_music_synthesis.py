# Course: CSC330 Multimedia Computing
# Unit 2: Sound/audio system - music: notes, equal temperament and synthesis
# Computes note frequencies f = 440 * 2^((n-69)/12) for MIDI note numbers,
# synthesizes a short melody with harmonics and an ADSR envelope (additive
# synthesis), and writes it as a WAV file in the temp directory.
# Run: python3 mm_music_synthesis.py [output.wav]   (default: <tempdir>/mm_melody.wav)

import math
import os
import struct
import sys
import tempfile
import wave

RATE = 22050
NAMES = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]


def note_freq(midi):
    return 440.0 * 2 ** ((midi - 69) / 12)


def note_name(midi):
    return f"{NAMES[midi % 12]}{midi // 12 - 1}"


def adsr(i, n, a=0.02, d=0.05, s=0.7, r=0.08):
    """Attack-decay-sustain-release envelope at sample i of n."""
    t, dur = i / RATE, n / RATE
    if t < a:
        return t / a
    if t < a + d:
        return 1 - (1 - s) * (t - a) / d
    if t < dur - r:
        return s
    return s * max(0.0, (dur - t) / r)


def synth(midi, beats, bpm=120, harmonics=(1.0, 0.5, 0.25, 0.125)):
    n = int(RATE * beats * 60 / bpm)
    f = note_freq(midi)
    norm = sum(harmonics)
    return [adsr(i, n) * sum(a * math.sin(2 * math.pi * f * (k + 1) * i / RATE)
                             for k, a in enumerate(harmonics) if f * (k + 1) < RATE / 2) / norm
            for i in range(n)]


if __name__ == "__main__":
    print("Equal-tempered scale (A4 = 440 Hz):")
    for midi in range(60, 73):
        print(f"  MIDI {midi:3d}  {note_name(midi):4}  {note_freq(midi):8.2f} Hz")
    print(f"semitone ratio 2^(1/12) = {2 ** (1 / 12):.6f}; octave doubles the frequency")

    # "Twinkle twinkle little star" opening: (MIDI note, beats)
    melody = [(60, 1), (60, 1), (67, 1), (67, 1), (69, 1), (69, 1), (67, 2),
              (65, 1), (65, 1), (64, 1), (64, 1), (62, 1), (62, 1), (60, 2)]
    audio = []
    for midi, beats in melody:
        audio += synth(midi, beats)
    path = sys.argv[1] if len(sys.argv) > 1 else os.path.join(tempfile.gettempdir(), "mm_melody.wav")
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(struct.pack(f"<{len(audio)}h", *(round(30000 * x) for x in audio)))
    print("\nmelody:", " ".join(note_name(m) for m, _ in melody))
    print(f"wrote {path}: {len(audio)} samples, {len(audio) / RATE:.2f} s at {RATE} Hz")
    print(f"peak amplitude {max(abs(x) for x in audio):.3f} (full scale = 1)")
