#!/usr/bin/env bash
# Course: CSC486 Network and System Administration
# Unit 2.7: Server Administration Basics - Process controlling and management
# Read-only process inspection that runs anywhere (top CPU/memory consumers,
# process tree, open files, load average), followed by control commands
# (kill, renice, limits) that are only printed unless --apply is given.
# SAFE BY DEFAULT: runs in dry-run mode and only prints the commands and
# config files; add --apply (as root, on a lab VM) to really execute them.
# Run: bash nsa_process_management.sh [--apply] [pid]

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

TARGET_PID=${1:-}

section "Load and uptime"
uptime
cat /proc/loadavg

section "Top 5 processes by CPU and by memory"
ps -eo pid,user,%cpu,%mem,etime,comm --sort=-%cpu | head -n 6
echo
ps -eo pid,user,%cpu,%mem,rss,comm --sort=-%mem | head -n 6

section "Process states summary (R running, S sleeping, D disk wait, Z zombie, T stopped)"
ps -eo stat= | cut -c1 | sort | uniq -c

section "Zombies (should be none)"
ps -eo pid,ppid,stat,comm | awk 'NR==1 || $3 ~ /^Z/'

if [ -n "$TARGET_PID" ]; then
    section "Details of PID $TARGET_PID"
    ps -o pid,ppid,user,ni,pri,stat,lstart,cmd -p "$TARGET_PID" || true
    ls -l "/proc/$TARGET_PID/fd" 2>/dev/null | head -n 10 || true
    have lsof && lsof -p "$TARGET_PID" 2>/dev/null | head -n 10
fi

section "Control commands"
PID_EXAMPLE=${TARGET_PID:-1234}
run kill -TERM "$PID_EXAMPLE"       # ask politely (can be caught)
run kill -KILL "$PID_EXAMPLE"       # force (cannot be caught)
run pkill -u baduser                # all processes of a user
run killall -HUP rsyslogd           # many daemons re-read config on SIGHUP
run renice -n 10 -p "$PID_EXAMPLE"  # lower priority
run ionice -c3 -p "$PID_EXAMPLE"    # idle I/O class
echo "Run a long job immune to logout:  nohup ./backup.sh > backup.log 2>&1 &"

section "Per-user resource limits"
ulimit -a | head -n 8
write_file /etc/security/limits.d/students.conf <<'LIM'
# domain    type  item    value
# max processes (fork bomb protection) and open files
@students   hard  nproc   200
@students   soft  nofile  4096
LIM
