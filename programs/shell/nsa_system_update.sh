#!/usr/bin/env bash
# Course: CSC486 Network and System Administration
# Unit 2.8 / 2.1: Online server upgrade/update and package installation
# Detects the package manager (apt, dnf/yum, zypper), shows what is
# installed and upgradable (read-only), then prints the refresh, upgrade,
# install, remove and automatic security update commands.
# SAFE BY DEFAULT: runs in dry-run mode and only prints the commands and
# config files; add --apply (as root, on a lab VM) to really execute them.
# Run: bash nsa_system_update.sh [--apply] [package ...]   (default package: htop)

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

PKGS=("$@")
[ ${#PKGS[@]} -eq 0 ] && PKGS=(htop)

if have apt-get; then PM=apt
elif have dnf; then PM=dnf
elif have yum; then PM=yum
elif have zypper; then PM=zypper
else PM=none; fi
section "Package manager: $PM"
[ -r /etc/os-release ] && grep -E '^(NAME|VERSION)=' /etc/os-release
uname -r

case $PM in
apt)
    section "Installed / upgradable (read-only)"
    dpkg -l 2>/dev/null | grep -c '^ii' | sed 's/^/installed packages: /'
    apt list --upgradable 2>/dev/null | head -n 10 || true
    section "Update"
    run apt-get update                     # refresh package lists
    run apt-get -y upgrade                 # upgrade without removing packages
    run apt-get -y dist-upgrade            # may add/remove packages (kernel upgrades)
    run apt-get -y install "${PKGS[@]}"
    run apt-get -y remove telnetd
    run apt-get -y autoremove
    run apt-get -y install unattended-upgrades
    run dpkg-reconfigure -plow unattended-upgrades
    ;;
dnf|yum)
    section "Installed / upgradable (read-only)"
    rpm -qa 2>/dev/null | wc -l | sed 's/^/installed packages: /'
    $PM check-update 2>/dev/null | head -n 10 || true
    section "Update"
    run "$PM" -y makecache
    run "$PM" -y upgrade
    run "$PM" -y upgrade --security
    run "$PM" -y install "${PKGS[@]}"
    run "$PM" -y install dnf-automatic
    run systemctl enable --now dnf-automatic.timer
    ;;
zypper)
    run zypper refresh
    run zypper -n update
    run zypper -n install "${PKGS[@]}"
    ;;
*)
    echo "no known package manager found"
    ;;
esac

section "After the update"
echo "Reboot needed?  [ -f /var/run/reboot-required ] && cat /var/run/reboot-required"
run systemctl restart sshd
echo "Good practice: snapshot the VM / take a backup first, update a test server before production."
