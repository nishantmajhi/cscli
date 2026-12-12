#!/usr/bin/env bash
# Course: CSC486 Network and System Administration
# Unit 2.6: Server Administration Basics - Backups with rsync, tar and cron
# Makes incremental, dated snapshots of a source directory with rsync
# --link-dest (unchanged files are hard links), keeps the newest N snapshots,
# and prints the cron line to schedule it. A --demo option backs up a sample
# directory inside /tmp so the logic can be tried safely without --apply.
# SAFE BY DEFAULT: runs in dry-run mode and only prints the commands and
# config files; add --apply (as root, on a lab VM) to really execute them.
# Run: bash nsa_backup_rsync.sh [--apply|--demo] [source] [backup-root] [keep]   (default /home /backup 7)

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

DEMO=0
if [ "${1:-}" = "--demo" ]; then DEMO=1; shift; fi
SRC=${1:-/home}
DEST=${2:-/backup}
KEEP=${3:-7}

if [ "$DEMO" -eq 1 ]; then
    # self-contained demonstration in a temporary directory (really executes)
    APPLY=1
    TMP=$(mktemp -d)
    trap 'rm -rf "$TMP"' EXIT
    mkdir -p "$TMP/src/docs"
    echo "report v1" > "$TMP/src/docs/report.txt"
    seq 1 1000 > "$TMP/src/data.csv"
    SRC=$TMP/src
    DEST=$TMP/backup
    KEEP=2
    echo "DEMO: backing up $SRC to $DEST"
fi

backup_once() {
    local stamp latest target
    stamp=$(date +%Y-%m-%d_%H%M%S)
    target="$DEST/$stamp"
    latest="$DEST/latest"
    run mkdir -p "$DEST"
    if have rsync; then
        # -a archive (perms, times, links), -H hard links, --delete mirror deletions,
        # --link-dest: files unchanged since the last snapshot become hard links
        if [ -d "$latest" ]; then
            run rsync -aH --delete --link-dest="$latest" "$SRC/" "$target/"
        else
            run rsync -aH --delete "$SRC/" "$target/"
        fi
    else
        # fallback: hard-link copy of the last snapshot, then replace only the
        # files that changed (-u newer only, --remove-destination unlinks first so
        # the old snapshot keeps its version). Deleted files are not mirrored.
        echo "(rsync not installed: falling back to cp -al + cp -au)"
        if [ -d "$latest" ]; then
            run cp -al "$latest/." "$target/"
        else
            run mkdir -p "$target"
        fi
        run cp -a -u --remove-destination "$SRC/." "$target/"
    fi
    run ln -sfn "$target" "$latest"   # "latest" always points to the newest snapshot
}

prune() {
    # keep only the newest $KEEP snapshots (names sort by date)
    local old
    [ -d "$DEST" ] || return 0
    old=$(find "$DEST" -mindepth 1 -maxdepth 1 -type d -name '20*' | sort | head -n -"$KEEP")
    for d in $old; do run rm -rf "$d"; done
}

section "Snapshot backup of $SRC"
backup_once
if [ "$DEMO" -eq 1 ]; then
    sleep 1; echo "report v2" > "$SRC/docs/report.txt"; backup_once
    sleep 1; backup_once
fi
prune

if [ "$DEMO" -eq 1 ]; then
    section "Result"
    ls -l "$DEST"
    echo "Inode numbers of data.csv in each snapshot (same inode = hard link, no extra space):"
    find "$DEST" -name data.csv -exec ls -i {} \;
    echo "report.txt in newest snapshot: $(cat "$DEST/latest/docs/report.txt")"
fi

[ "$DEMO" -eq 1 ] && APPLY=0   # the rest of the script is only printed in demo mode

section "Archive copy for off-site storage"
run tar -czf "/tmp/home-$(date +%F).tar.gz" -C "$(dirname "$SRC")" "$(basename "$SRC")"
echo "Remote copy over SSH: rsync -az -e ssh $DEST/latest/ backup@nas.lab.local:/srv/backups/$(hostname)/"

section "Schedule nightly at 01:30 (crontab -e)"
echo "30 1 * * * /usr/local/bin/nsa_backup_rsync.sh --apply $SRC $DEST $KEEP >> /var/log/backup.log 2>&1"
