# Course: CSC481 Introduction to Cloud Computing
# Unit 3: Server virtualization - live migration of a virtual machine
# Simulates iterative pre-copy migration: all memory pages are copied while
# the VM keeps running, then pages dirtied meanwhile are re-sent in rounds
# until the remainder is small enough for a short stop-and-copy. Compares
# total migration time, downtime and data sent with plain stop-and-copy for
# several page dirtying rates.
# Run: python3 cloud_vm_live_migration.py

MEM_MB, BW_MBPS = 4096, 1000 / 8        # 4 GB VM, 1 Gbit/s link = 125 MB/s
STOP_THRESHOLD_MB, MAX_ROUNDS = 50, 30


def precopy(dirty_rate_mbps, wws_mb=1024, verbose=False):
    """dirty_rate: MB/s written by the guest, limited to a writable working set."""
    to_send, total_time, sent, rounds = MEM_MB, 0.0, 0.0, 0
    while True:
        rounds += 1
        t = to_send / BW_MBPS
        total_time += t
        sent += to_send
        dirtied = min(wws_mb, dirty_rate_mbps * t)       # pages written during this round
        if verbose:
            print(f"    round {rounds:2d}: sent {to_send:7.1f} MB in {t:6.2f} s, "
                  f"{dirtied:6.1f} MB dirtied")
        no_progress = dirtied >= to_send              # dirtying as fast as we copy
        to_send = dirtied
        if to_send <= STOP_THRESHOLD_MB or rounds >= MAX_ROUNDS or no_progress:
            break
    downtime = to_send / BW_MBPS                         # final stop-and-copy
    return total_time + downtime, downtime, sent + to_send, rounds


if __name__ == "__main__":
    print(f"VM memory {MEM_MB} MB over a {BW_MBPS:.0f} MB/s link")
    stop_copy = MEM_MB / BW_MBPS
    print(f"stop-and-copy: downtime = total time = {stop_copy:.1f} s\n")
    print("pre-copy rounds for a guest dirtying 20 MB/s:")
    precopy(20, verbose=True)
    print(f"\n{'dirty MB/s':>10} {'total s':>8} {'downtime ms':>12} {'data MB':>8} {'rounds':>6}")
    for rate in (0, 5, 20, 60, 100, 200):
        total, down, data, rounds = precopy(rate)
        print(f"{rate:10d} {total:8.2f} {down * 1000:12.0f} {data:8.0f} {rounds:6d}")
    print("\nPre-copy keeps downtime to milliseconds for normal workloads; when the")
    print("dirty rate approaches the link bandwidth it no longer converges.")
