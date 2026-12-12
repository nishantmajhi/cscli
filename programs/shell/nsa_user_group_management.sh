#!/usr/bin/env bash
# Course: CSC486 Network and System Administration
# Unit 2.4: Server Administration Basics - Managing accounts: users, groups, privileges
# Creates a group and lab users, sets passwords to expire, adds users to the
# group and to sudo, shows account information, then locks and deletes them.
# SAFE BY DEFAULT: runs in dry-run mode and only prints the commands and
# config files; add --apply (as root, on a lab VM) to really execute them.
# Run: bash nsa_user_group_management.sh [--apply] [group] [user ...]   (default: students ram sita)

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

GROUP=${1:-students}
shift || true
USERS=("$@")
[ ${#USERS[@]} -eq 0 ] && USERS=(ram sita)

section "Inspect existing accounts (read-only)"
echo "Accounts with a login shell (from /etc/passwd: name:x:UID:GID:comment:home:shell):"
awk -F: '$7 ~ /(bash|sh|zsh)$/ {printf "  %-12s UID=%-6s home=%s\n", $1, $3, $6}' /etc/passwd
echo "Groups with members (from /etc/group):"
awk -F: '$4 != "" {printf "  %-12s GID=%-6s members=%s\n", $1, $3, $4}' /etc/group | head -n 10

section "Create the group"
run groupadd "$GROUP"

section "Create users"
for u in "${USERS[@]}"; do
    # -m create home, -s login shell, -c comment (GECOS), -G supplementary group
    run useradd -m -s /bin/bash -c "Lab user $u" -G "$GROUP" "$u"
    # set an initial password non-interactively (change it at first login)
    if [ "$APPLY" -eq 1 ]; then
        echo "$u:Change.Me.123" | chpasswd
        echo "+ password set for $u"
    else
        echo "[dry-run] echo '$u:Change.Me.123' | chpasswd"
    fi
    run chage -d 0 "$u"                 # force password change at next login
    run chage -M 90 -W 7 "$u"           # password valid 90 days, warn 7 days before
done

section "Privileges"
run usermod -aG sudo "${USERS[0]}"     # -a append (without -a other groups are removed!)
write_file "/etc/sudoers.d/$GROUP" <<SUDO
# members of $GROUP may restart the web server without a password
%$GROUP ALL=(root) NOPASSWD: /usr/bin/systemctl restart apache2
SUDO
run visudo -cf "/etc/sudoers.d/$GROUP"  # always syntax-check sudoers files
run chmod 440 "/etc/sudoers.d/$GROUP"

section "Verify"
for u in "${USERS[@]}"; do
    run id "$u"
    run chage -l "$u"
done
run getent group "$GROUP"

section "Lock, unlock and remove (end of semester)"
run usermod -L "${USERS[0]}"           # lock password (adds ! in /etc/shadow)
run usermod -U "${USERS[0]}"           # unlock
run gpasswd -d "${USERS[0]}" "$GROUP"  # remove from group
for u in "${USERS[@]}"; do
    run userdel -r "$u"                 # -r also removes the home directory
done
run groupdel "$GROUP"
run rm -f "/etc/sudoers.d/$GROUP"
