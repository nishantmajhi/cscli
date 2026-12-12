# Course: CSC330 Multimedia Computing
# Unit 2/3: Sound system and media formats - writing and reading WAV files
# Generates a 16-bit mono PCM WAV (A4 sine tone with fade in/out) using the
# wave module, writes it to the system temp directory (or the path given),
# reads it back, prints the RIFF header fields parsed by hand with struct,
# and checks the samples and the peak level.
# Run: python3 mm_wav_file_io.py [output.wav]     (default: <tempdir>/mm_tone.wav)

import math
import os
import struct
import sys
import tempfile
import wave

RATE, FREQ, SECONDS, AMP = 8000, 440.0, 1.0, 0.8


def make_tone():
    n = int(RATE * SECONDS)
    fade = RATE // 20                       # 50 ms ramps avoid clicks
    out = []
    for i in range(n):
        env = min(1.0, i / fade, (n - 1 - i) / fade)
        out.append(round(32767 * AMP * env * math.sin(2 * math.pi * FREQ * i / RATE)))
    return out


if __name__ == "__main__":
    path = sys.argv[1] if len(sys.argv) > 1 else os.path.join(tempfile.gettempdir(), "mm_tone.wav")
    samples = make_tone()
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)                   # 16-bit
        w.setframerate(RATE)
        w.writeframes(struct.pack(f"<{len(samples)}h", *samples))
    print(f"wrote {path} ({os.path.getsize(path)} bytes)")

    with open(path, "rb") as f:             # parse the canonical 44-byte header
        hdr = f.read(44)
    riff, size, wave_id, fmt, fmt_len, tag, ch, rate, byte_rate, align, bits, data, dlen = \
        struct.unpack("<4sI4s4sIHHIIHH4sI", hdr)
    print("RIFF header fields:")
    for k, v in (("chunk id", riff), ("chunk size", size), ("format", wave_id),
                 ("subchunk1", fmt), ("subchunk1 size", fmt_len),
                 ("audio format (1=PCM)", tag), ("channels", ch), ("sample rate", rate),
                 ("byte rate", byte_rate), ("block align", align),
                 ("bits per sample", bits), ("subchunk2", data), ("data bytes", dlen)):
        print(f"  {k:22}: {v}")

    with wave.open(path, "rb") as r:
        frames = r.readframes(r.getnframes())
        back = list(struct.unpack(f"<{r.getnframes()}h", frames))
        print(f"read back: {r.getnchannels()} ch, {r.getframerate()} Hz, "
              f"{8 * r.getsampwidth()} bit, {r.getnframes()} frames, "
              f"{r.getnframes() / r.getframerate():.2f} s")
    peak = max(abs(s) for s in back)
    crossings = sum(1 for a, b in zip(back, back[1:]) if a < 0 <= b)
    print(f"samples identical: {back == samples}")
    print(f"peak = {peak} ({20 * math.log10(peak / 32767):.2f} dBFS)")
    print(f"upward zero crossings = {crossings} -> estimated f = {crossings / SECONDS:.0f} Hz")
    print("first 10 samples:", back[:10])
