#!/usr/bin/env bash
# Course: CSC486 Network and System Administration
# Unit 2.2: Server Administration Basics - Disk partitioning and Logical Volume Manager
# Partitions a spare disk, builds an LVM stack (PV -> VG -> LV), creates an ext4
# file system, mounts it permanently via /etc/fstab, and grows it online.
# lsblk/df views run for real; everything else is printed unless --apply.
# SAFE BY DEFAULT: runs in dry-run mode and only prints the commands and
# config files; add --apply (as root, on a lab VM) to really execute them.
# Run: bash nsa_disk_partition_lvm.sh [--apply] [disk]   (default /dev/sdb - must be an EMPTY disk)

set -euo pipefail

# ---------------------------------------------------------------------------
# Safety helpers. By default nothing on the system is changed: every command
# is printed with a "[dry-run]" prefix and every config file is shown on the
# screen. Only with --apply (as root) are commands run and files written
# (an existing file is first backed up as FILE.bak.<timestamp>).
# ---------------------------------------------------------------------------
APPLY=0
ARGS=()
for arg in "$@"; do
    case $arg in
        --apply) APPLY=1 ;;
        -h|--help) sed -n '2,/^$/p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *) ARGS+=("$arg") ;;
    esac
done
set -- "${ARGS[@]+"${ARGS[@]}"}"

if [ "$APPLY" -eq 1 ] && [ "$(id -u)" -ne 0 ]; then
    echo "error: --apply must be run as root (sudo)" >&2
    exit 1
fi

# run CMD...: execute a system-changing command (or just print it)
run() {
    if [ "$APPLY" -eq 1 ]; then
        printf '+ %s\n' "$*"
        "$@"
    else
        printf '[dry-run] %s\n' "$*"
    fi
}

# write_file PATH: write stdin to PATH (or print it in dry-run mode)
write_file() {
    local path=$1 content
    content=$(cat)
    if [ "$APPLY" -eq 1 ]; then
        [ -e "$path" ] && cp -p "$path" "$path.bak.$(date +%Y%m%d%H%M%S)"
        mkdir -p "$(dirname "$path")"
        printf '%s\n' "$content" > "$path"
        echo "+ wrote $path"
    else
        printf '[dry-run] would write %s:\n' "$path"
        printf '%s\n' "$content" | sed 's/^/    | /'
    fi
}

# section TITLE: print a heading
section() { printf '\n==== %s ====\n' "$*"; }

# have CMD: true if CMD is installed
have() { command -v "$1" >/dev/null 2>&1; }

if [ "$APPLY" -eq 1 ]; then echo "MODE: APPLY (changes will be made)"; else echo "MODE: dry-run (no changes; use --apply as root to execute)"; fi

DISK=${1:-/dev/sdb}
VG=vg_data
LV=lv_home

section "Current disks and mounts (read-only)"
if have lsblk; then lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINT | head -n 15; fi
df -hT -x tmpfs -x devtmpfs 2>/dev/null | head -n 10 || true

if [ "$APPLY" -eq 1 ] && [ ! -b "$DISK" ]; then
    echo "error: $DISK is not a block device" >&2; exit 1
fi

section "1. Partition the disk (GPT, one partition of type LVM)"
run parted -s "$DISK" mklabel gpt
run parted -s "$DISK" mkpart primary 1MiB 100%
run parted -s "$DISK" set 1 lvm on
run partprobe "$DISK"

section "2. LVM: physical volume -> volume group -> logical volume"
run pvcreate "${DISK}1"
run vgcreate "$VG" "${DISK}1"
run lvcreate -n "$LV" -L 2G "$VG"     # leave free space in the VG for later growth
run pvs
run vgs
run lvs

section "3. File system and mount"
run mkfs.ext4 -L data_home "/dev/$VG/$LV"
run mkdir -p /data/home
run mount "/dev/$VG/$LV" /data/home
FSTAB_LINE="/dev/$VG/$LV  /data/home  ext4  defaults,usrquota,grpquota  0  2"
echo "fstab fields: device  mountpoint  type  options  dump  fsck-order"
run sh -c "echo '$FSTAB_LINE' >> /etc/fstab"
echo "(after editing /etc/fstab always test with: mount -a)"

section "4. Grow the volume online (no unmount needed for ext4)"
run lvextend -L +1G "/dev/$VG/$LV"
run resize2fs "/dev/$VG/$LV"
echo "  or in one step: lvextend -r -L +1G /dev/$VG/$LV"

section "5. Snapshot before risky changes"
run lvcreate -s -n "${LV}_snap" -L 500M "/dev/$VG/$LV"
run lvremove -y "/dev/$VG/${LV}_snap"
