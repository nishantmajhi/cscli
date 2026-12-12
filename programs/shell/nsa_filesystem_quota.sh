#!/usr/bin/env bash
# Course: CSC486 Network and System Administration
# Unit 2.5: Server Administration Basics - File systems and quota management
# Enables user/group disk quotas on a mounted file system and sets soft/hard
# limits and a grace period, then reports usage. Also shows a read-only disk
# usage report (df/du) that runs on any machine.
# SAFE BY DEFAULT: runs in dry-run mode and only prints the commands and
# config files; add --apply (as root, on a lab VM) to really execute them.
# Run: bash nsa_filesystem_quota.sh [--apply] [mountpoint] [user]   (default /home ram)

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

MNT=${1:-/home}
USERNAME=${2:-ram}

section "Disk usage report (read-only)"
df -h "$MNT" 2>/dev/null || df -h /
echo "Largest directories under $MNT:"
du -xsh "$MNT"/* 2>/dev/null | sort -rh | head -n 5 || true

section "1. Enable quota options in /etc/fstab"
echo "Add usrquota,grpquota to the options of $MNT, e.g.:"
echo "    UUID=xxxx  $MNT  ext4  defaults,usrquota,grpquota  0  2"
run mount -o remount "$MNT"

section "2. Create quota files and switch quotas on"
run quotacheck -cugm "$MNT"      # c=create u=user g=group m=don't remount read-only
run quotaon -v "$MNT"

section "3. Limits: soft 500 MB / hard 600 MB, 5000/6000 inodes"
# setquota -u user block-soft block-hard inode-soft inode-hard filesystem (blocks = 1 KB)
run setquota -u "$USERNAME" 512000 614400 5000 6000 "$MNT"
run setquota -g students 5120000 6144000 0 0 "$MNT"
run setquota -t 604800 604800 "$MNT"   # grace period 7 days (seconds) for blocks and inodes
echo "(interactive alternative: edquota -u $USERNAME)"

section "4. Reports"
run quota -vs "$USERNAME"
run repquota -as
