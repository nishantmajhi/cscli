#!/usr/bin/env bash
# Course: CSC486 Network and System Administration
# Unit 3.1-3.2 / Lab 5: Network interface configuration and network startup issues
# Shows the interfaces (read-only), then configures a static IPv4/IPv6
# address, a VLAN sub-interface and the host name, with netplan, nmcli and
# the ip command, and restarts networking.
# SAFE BY DEFAULT: runs in dry-run mode and only prints the commands and
# config files; add --apply (as root, on a lab VM) to really execute them.
# Run: bash nsa_network_interface_config.sh [--apply] [iface] [ipv4/prefix] [gateway]   (default eth0 192.168.10.10/24 192.168.10.1)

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

IFACE=${1:-eth0}
ADDR=${2:-192.168.10.10/24}
GW=${3:-192.168.10.1}

section "Current state (read-only)"
if have ip; then ip -br addr; ip route; else
    echo "(ip not installed; interfaces from /sys/class/net:)"; ls /sys/class/net
fi
cat /etc/resolv.conf 2>/dev/null | grep -v '^#' | head -n 3

section "Runtime configuration with ip (lost at reboot)"
run ip link set "$IFACE" up
run ip addr add "$ADDR" dev "$IFACE"
run ip -6 addr add 2001:db8:10::10/64 dev "$IFACE"
run ip route add default via "$GW"
run ip link add link "$IFACE" name "$IFACE.20" type vlan id 20   # 802.1Q VLAN 20
run ip addr add 192.168.20.10/24 dev "$IFACE.20"
run ip link set "$IFACE.20" up

section "Persistent configuration (Ubuntu netplan)"
write_file /etc/netplan/60-lab.yaml <<YAML
network:
  version: 2
  renderer: networkd
  ethernets:
    $IFACE:
      dhcp4: false
      addresses: [$ADDR, "2001:db8:10::10/64"]
      routes:
        - to: default
          via: $GW
      nameservers:
        search: [lab.local]
        addresses: [192.168.10.2, 8.8.8.8]
  vlans:
    $IFACE.20:
      id: 20
      link: $IFACE
      addresses: [192.168.20.10/24]
YAML
run netplan try          # rolls back automatically if you lose the connection
run netplan apply

section "Persistent configuration (RHEL/CentOS with NetworkManager)"
run nmcli con add type ethernet ifname "$IFACE" con-name lab-static ipv4.method manual ipv4.addresses "$ADDR" ipv4.gateway "$GW" ipv4.dns 192.168.10.2
run nmcli con up lab-static

section "Host name"
run hostnamectl set-hostname srv1.lab.local
write_file /etc/hosts.lab-example <<HOSTS
127.0.0.1     localhost
${ADDR%/*}  srv1.lab.local srv1
HOSTS

section "Diagnosing network startup issues"
cat <<'TXT'
  1. Link up?            ip link show eth0 ; ethtool eth0 (Link detected: yes)
  2. Address assigned?   ip addr ; journalctl -u systemd-networkd -b ; journalctl -u NetworkManager
  3. Config valid?       netplan --debug generate ; nmcli con show
  4. Gateway reachable?  ping -c3 <gateway> ; ip neigh (ARP entry FAILED = L2 problem)
  5. DNS?                resolvectl status ; dig example.com
  6. Interface renamed?  dmesg | grep -i eth  (eth0 -> ens33 predictable names)
TXT
