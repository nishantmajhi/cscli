#!/usr/bin/env bash
# Course: CSC486 Network and System Administration
# Unit 2.6: Server Administration Basics - Job scheduling with cron, crontab, anacron and at
# Explains the crontab format, shows the current crontab and system cron
# directories (read-only), and installs example user and system cron jobs,
# an anacron job and an at job (printed unless --apply).
# SAFE BY DEFAULT: runs in dry-run mode and only prints the commands and
# config files; add --apply (as root, on a lab VM) to really execute them.
# Run: bash nsa_cron_job_scheduling.sh [--apply]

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

section "crontab format"
cat <<'TXT'
  # .---------------- minute (0-59)
  # |  .------------- hour (0-23)
  # |  |  .---------- day of month (1-31)
  # |  |  |  .------- month (1-12)
  # |  |  |  |  .---- day of week (0-6, Sunday = 0)
  # |  |  |  |  |
  # *  *  *  *  *  command
  30 2 * * *      daily at 02:30
  */15 * * * *    every 15 minutes
  0 9 * * 1-5     09:00 Monday to Friday
  @reboot         once at startup
TXT

section "Current jobs (read-only)"
crontab -l 2>/dev/null || echo "(no crontab for $(whoami))"
ls /etc/cron.d /etc/cron.daily 2>/dev/null | head -n 10 || true

section "User crontab"
CRON_LINES='30 2 * * * /usr/local/bin/backup.sh >> /var/log/backup.log 2>&1
*/10 * * * * /usr/local/bin/check_disk.sh'
if [ "$APPLY" -eq 1 ]; then
    { crontab -l 2>/dev/null; printf '%s\n' "$CRON_LINES"; } | crontab -
    echo "+ crontab updated"
else
    echo "[dry-run] append to crontab of $(whoami):"
    printf '%s\n' "$CRON_LINES" | sed 's/^/    | /'
fi

section "System-wide cron file (has a user field)"
write_file /etc/cron.d/lab-cleanup <<'CRON'
SHELL=/bin/bash
PATH=/usr/sbin:/usr/bin:/sbin:/bin
# m  h  dom mon dow user  command
0    3  *   *   0   root  find /tmp -type f -atime +7 -delete
CRON

section "anacron: jobs for machines that are not always on"
write_file /etc/anacrontab.lab-example <<'ANA'
# period(days)  delay(min)  job-id        command
7               10          weekly.report /usr/local/bin/weekly_report.sh
ANA

section "at: run once at a given time"
if [ "$APPLY" -eq 1 ]; then
    echo "/usr/local/bin/backup.sh" | at 23:00
else
    echo "[dry-run] echo /usr/local/bin/backup.sh | at 23:00"
fi
run atq
echo "Access control: /etc/cron.allow, /etc/cron.deny, /etc/at.allow"
