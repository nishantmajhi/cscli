#!/usr/bin/env bash
# Course: CSC486 Network and System Administration
# Unit 7.2 / Lab 10: CUPS print server configuration basics
# Installs CUPS, allows administration and printing from the LAN, adds a
# network (IPP) printer and a PDF test printer with lpadmin, sets the
# default, shares it and manages jobs with lp/lpstat/cancel.
# SAFE BY DEFAULT: runs in dry-run mode and only prints the commands and
# config files; add --apply (as root, on a lab VM) to really execute them.
# Run: bash nsa_cups_printer.sh [--apply] [printer-uri]   (default ipp://192.168.1.60/ipp/print)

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

URI=${1:-ipp://192.168.1.60/ipp/print}

section "Install"
run apt-get install -y cups cups-pdf
run usermod -aG lpadmin ram          # lpadmin group may manage printers

section "Allow access from the LAN (cupsd.conf)"
run cupsctl --remote-admin --remote-any --share-printers
echo "Equivalent cupsd.conf lines:  Listen 0.0.0.0:631  /  <Location /> Allow @LOCAL </Location>"

section "Add printers"
run lpadmin -p OfficeLaser -E -v "$URI" -m everywhere -L "Room 101" -D "Office laser printer"
run lpadmin -p PDF -E -v cups-pdf:/ -m lsb/usr/cups-pdf/CUPS-PDF_opt.ppd
run lpadmin -d OfficeLaser           # default printer
run lpadmin -p OfficeLaser -o printer-is-shared=true
run systemctl restart cups

section "Jobs"
run lpstat -p -d                     # printers and default
run lp -d PDF /etc/hosts             # print a file
run lpstat -o                        # queue
run cancel -a PDF                    # cancel all jobs on PDF
run cupsdisable OfficeLaser
run cupsenable OfficeLaser
echo "Web interface: http://server:631/   Logs: /var/log/cups/error_log (LogLevel debug to troubleshoot)"
