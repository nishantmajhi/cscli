# Course: CSC330 Multimedia Computing
# Unit 2: Sound/audio system - music representation with MIDI
# Builds a Standard MIDI File (format 0) by hand: header chunk, track chunk,
# variable-length delta times, tempo meta event, program change and note
# on/off messages; writes it to the temp directory, parses it back and
# prints every event with its time in beats.
# Run: python3 mm_midi_file_writer.py [output.mid]   (default: <tempdir>/mm_scale.mid)

import os
import struct
import sys
import tempfile

PPQ = 480                                   # ticks per quarter note


def vlq(n):
    """MIDI variable-length quantity: 7 bits per byte, MSB=1 means 'more'."""
    out = [n & 0x7F]
    n >>= 7
    while n:
        out.append(0x80 | (n & 0x7F))
        n >>= 7
    return bytes(reversed(out))


def read_vlq(data, i):
    n = 0
    while True:
        b = data[i]
        i += 1
        n = (n << 7) | (b & 0x7F)
        if not b & 0x80:
            return n, i


def build(notes, bpm=100, program=0):
    ev = bytearray()
    ev += vlq(0) + b"\xFF\x51\x03" + (60_000_000 // bpm).to_bytes(3, "big")   # tempo
    ev += vlq(0) + bytes([0xC0, program])                                      # program change
    for note, beats in notes:
        ev += vlq(0) + bytes([0x90, note, 100])                    # note on, velocity 100
        ev += vlq(int(beats * PPQ)) + bytes([0x80, note, 0])       # note off after duration
    ev += vlq(0) + b"\xFF\x2F\x00"                                 # end of track
    header = b"MThd" + struct.pack(">IHHH", 6, 0, 1, PPQ)
    return header + b"MTrk" + struct.pack(">I", len(ev)) + bytes(ev)


def parse(data):
    fmt, ntrk, ppq = struct.unpack(">HHH", data[8:14])
    print(f"header: format {fmt}, {ntrk} track(s), {ppq} ticks/quarter")
    tlen = struct.unpack(">I", data[18:22])[0]
    i, end, tick = 22, 22 + tlen, 0
    while i < end:
        delta, i = read_vlq(data, i)
        tick += delta
        status = data[i]
        if status == 0xFF:
            kind, ln = data[i + 1], data[i + 2]
            body = data[i + 3:i + 3 + ln]
            i += 3 + ln
            desc = {0x51: f"tempo {int.from_bytes(body, 'big')} us/beat",
                    0x2F: "end of track"}.get(kind, f"meta {kind:#x}")
        elif status & 0xF0 == 0xC0:
            desc, i = f"program change -> {data[i + 1]}", i + 2
        else:
            kind = "note on " if status & 0xF0 == 0x90 else "note off"
            desc, i = f"{kind} key {data[i + 1]} vel {data[i + 2]}", i + 3
        print(f"  tick {tick:5d} (beat {tick / ppq:5.2f})  {desc}")


if __name__ == "__main__":
    print("VLQ examples:", {n: vlq(n).hex() for n in (0, 0x40, 0x7F, 0x80, 0x2000, 0x3FFF, 0x0FFFFFFF)})
    scale = [(60, 1), (62, 1), (64, 1), (65, 1), (67, 1), (69, 1), (71, 1), (72, 2)]
    data = build(scale)
    path = sys.argv[1] if len(sys.argv) > 1 else os.path.join(tempfile.gettempdir(), "mm_scale.mid")
    with open(path, "wb") as f:
        f.write(data)
    print(f"wrote {path} ({len(data)} bytes) - a C major scale, playable by any MIDI player")
    print("first 32 bytes:", data[:32].hex(" "))
    with open(path, "rb") as f:
        parse(f.read())
    print(f"A {len(data)}-byte MIDI file vs {9 * 0.6 * 44100 * 2 * 2 / 1000:.0f} kB of "
          "CD audio for the same 5.4 s: MIDI stores events, not waveforms.")
