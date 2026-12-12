#!/usr/bin/env bash
# Course: CSC486 Network and System Administration
# Unit 2.5: Server Administration Basics - File systems, permissions and ACLs
# Sets up a shared project directory with group ownership, setgid and sticky
# bits, a restrictive umask and POSIX ACLs (setfacl/getfacl), and finds risky
# files (world-writable, setuid). The find commands are read-only and run.
# SAFE BY DEFAULT: runs in dry-run mode and only prints the commands and
# config files; add --apply (as root, on a lab VM) to really execute them.
# Run: bash nsa_file_permissions_acl.sh [--apply] [directory] [group]   (default /srv/project developers)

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

DIR=${1:-/srv/project}
GROUP=${2:-developers}

section "Shared directory for a team"
run mkdir -p "$DIR"/{docs,src,public}
run chgrp -R "$GROUP" "$DIR"
run chmod 2770 "$DIR"            # 2 = setgid: new files inherit the group; 770 = rwx for owner+group
run chmod 1777 "$DIR/public"     # 1 = sticky bit: users can delete only their own files (like /tmp)
run chmod 750 "$DIR/docs"        # group may read, others nothing

section "Fine-grained access with POSIX ACLs"
run setfacl -m u:auditor:rx "$DIR/docs"          # one extra user gets read access
run setfacl -m g:interns:rx "$DIR/src"           # one extra group
run setfacl -d -m g:"$GROUP":rwx "$DIR/src"      # -d default ACL: inherited by new files
run getfacl "$DIR/src"
run setfacl -x u:auditor "$DIR/docs"             # remove one entry
echo "(ls -l shows a '+' after the mode when a file has an ACL)"

section "Default permissions for new files"
write_file /etc/profile.d/umask.sh <<'UMASK'
# new files 640, new directories 750
umask 027
UMASK

section "Immutable / append-only attributes (ext4)"
run chattr +i /etc/resolv.conf   # nobody, not even root, can modify until chattr -i
run lsattr /etc/resolv.conf
run chattr -i /etc/resolv.conf

section "Security audit (read-only, actually runs)"
echo "World-writable files under /etc (should be none):"
find /etc -xdev -type f -perm -0002 2>/dev/null | head -n 5 || true
echo "SetUID programs under /usr/bin (run with the owner's rights):"
find /usr/bin -xdev -perm -4000 -type f 2>/dev/null | head -n 8 || true
echo "Files without a valid owner under /home:"
find /home -xdev \( -nouser -o -nogroup \) 2>/dev/null | head -n 5 || true
