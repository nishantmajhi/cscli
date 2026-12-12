# Course: CSC330 Multimedia Computing
# Unit 9: Media integration and communication - video conferencing streams
# Simulates audio packets (20 ms each) crossing a network with random delay
# (jitter) and loss; a playout (jitter) buffer delays playback by a fixed
# amount and the program counts late/lost packets for several buffer sizes.
# It then checks lip synchronization: audio/video skew against the
# +-80 ms tolerance found in perception studies.
# Run: python3 mm_av_sync_jitter_buffer.py

import random

PACKET_MS, N = 20, 500


def network(seed=4, base=60, jitter=25, loss=0.02):
    rng = random.Random(seed)
    arrivals = []
    for i in range(N):
        send = i * PACKET_MS
        if rng.random() < loss:
            arrivals.append(None)                          # lost
        else:
            arrivals.append(send + base + rng.expovariate(1 / jitter))
    return arrivals


def playout(arrivals, buffer_ms, base=60):
    late = lost = 0
    for i, arr in enumerate(arrivals):
        deadline = i * PACKET_MS + base + buffer_ms        # scheduled play time
        if arr is None:
            lost += 1
        elif arr > deadline:
            late += 1                                      # too late: treated as lost
    return late, lost


if __name__ == "__main__":
    arr = network()
    delays = [a - i * PACKET_MS for i, a in enumerate(arr) if a is not None]
    mean = sum(delays) / len(delays)
    print(f"{N} packets, mean one-way delay {mean:.1f} ms, "
          f"min {min(delays):.1f} ms, max {max(delays):.1f} ms")
    # RFC 3550 interarrival jitter estimate J += (|D| - J)/16
    j, prev = 0.0, None
    for d in delays:
        if prev is not None:
            j += (abs(d - prev) - j) / 16
        prev = d
    print(f"RTP jitter estimate: {j:.1f} ms\n")
    print(f"{'buffer ms':>9} {'late':>5} {'lost':>5} {'usable %':>9} {'mouth-to-ear ms':>16}")
    for buf in (0, 20, 40, 60, 100, 150):
        late, lost = playout(arr, buf)
        print(f"{buf:9d} {late:5d} {lost:5d} {100 * (N - late - lost) / N:8.1f}% "
              f"{60 + buf:16d}")
    print("Bigger buffers hide jitter but add delay (ITU G.114: keep under ~150 ms).\n")

    print("Lip sync: audio and video playout skew (positive = audio ahead)")
    for audio_buf, video_buf in ((60, 60), (60, 120), (40, 160), (150, 40)):
        skew = video_buf - audio_buf
        verdict = "in sync" if -80 <= skew <= 80 else "noticeable"
        print(f"  audio buffer {audio_buf:3d} ms, video buffer {video_buf:3d} ms -> "
              f"skew {skew:+4d} ms: {verdict}")
