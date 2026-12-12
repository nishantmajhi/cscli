# Course: CSC330 Multimedia Computing
# Unit 4/5: Video signal representation, computer video formats, storage space
# Computes uncompressed storage for text, image, audio and video media,
# the compression ratio each codec needs to fit a channel, the scanning
# parameters of NTSC/PAL (lines, fields, line time) and converts frame
# counts to SMPTE timecode (including 29.97 fps drop-frame).
# Run: python3 mm_storage_video_formats.py


def fmt_bytes(n):
    for unit in ("B", "kB", "MB", "GB", "TB"):
        if n < 1000:
            return f"{n:7.2f} {unit}"
        n /= 1000
    return f"{n:7.2f} PB"


def timecode(frame, fps):
    s, f = divmod(frame, fps)
    m, s = divmod(s, 60)
    h, m = divmod(m, 60)
    return f"{h:02d}:{m:02d}:{s:02d}:{f:02d}"


def drop_frame_timecode(frame):
    """29.97 fps: skip frame numbers 0 and 1 each minute except every 10th."""
    d, m = divmod(frame, 17982)              # frames per 10 minutes
    frame += 18 * d + (2 * ((m - 2) // 1798) if m > 1 else 0)
    s, f = divmod(frame, 30)
    mi, s = divmod(s, 60)
    h, mi = divmod(mi, 60)
    return f"{h:02d}:{mi:02d}:{s:02d};{f:02d}"


if __name__ == "__main__":
    print("Uncompressed storage requirements:")
    media = [("1 page of text (3000 chars, 8 bit)", 3000),
             ("640x480 image, 8-bit palette", 640 * 480),
             ("1024x768 true-colour image", 1024 * 768 * 3),
             ("1 s telephone speech (8 kHz, 8 bit)", 8000),
             ("1 s CD stereo audio", 44100 * 2 * 2),
             ("1 s PAL video 720x576 4:2:2", 720 * 576 * 2 * 25),
             ("1 s HD video 1920x1080 4:2:0 30 fps", 1920 * 1080 * 1.5 * 30),
             ("90 min HD movie", 1920 * 1080 * 1.5 * 30 * 5400)]
    for name, n in media:
        print(f"  {name:38} {fmt_bytes(n)}")

    print("\nCompression needed to fit a channel:")
    hd = 1920 * 1080 * 1.5 * 8 * 30
    for codec, rate in (("DVD MPEG-2 (SD)", 6e6), ("Blu-ray H.264", 25e6),
                        ("streaming H.264 HD", 5e6), ("streaming HEVC HD", 3e6)):
        src = hd if "HD" in codec or "Blu" in codec else 720 * 576 * 2 * 8 * 25
        print(f"  {codec:20} {rate / 1e6:5.1f} Mbit/s  ratio {src / rate:6.1f}:1")

    print("\nAnalogue TV scanning:")
    for name, lines, fps in (("NTSC", 525, 29.97), ("PAL", 625, 25)):
        line_time = 1 / (lines * fps) * 1e6
        print(f"  {name}: {lines} lines, {fps} frames/s = {2 * fps:.2f} interlaced fields/s, "
              f"line time {line_time:.1f} us, horizontal rate {lines * fps / 1000:.3f} kHz")

    print("\nSMPTE timecode:")
    for frame in (0, 25, 1499, 90_000):
        print(f"  frame {frame:6d} at 25 fps        -> {timecode(frame, 25)}")
    for frame in (1799, 1800, 17982, 107_892):
        print(f"  frame {frame:6d} at 29.97 fps (DF) -> {drop_frame_timecode(frame)}")
