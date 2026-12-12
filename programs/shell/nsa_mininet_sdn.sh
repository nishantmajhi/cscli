#!/usr/bin/env bash
# Course: CSC486 Network and System Administration
# Unit 3.5-3.7 / Labs 11-12: Mininet topologies, SDN controller and OpenFlow routing
# Prints Mininet commands to build single, linear and tree topologies, writes
# a custom Python topology file, shows how to attach a remote SDN controller
# (OpenDaylight/Ryu/POX) and how to install OpenFlow flow rules with
# ovs-ofctl. Mininet needs root and a Linux VM.
# SAFE BY DEFAULT: runs in dry-run mode and only prints the commands and
# config files; add --apply (as root, on a lab VM) to really execute them.
# Run: bash nsa_mininet_sdn.sh [--apply]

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

section "Install"
run apt-get install -y mininet openvswitch-switch

section "Built-in topologies (each opens the mininet> CLI)"
run mn --topo single,3 --test pingall            # 1 switch, 3 hosts
run mn --topo linear,4 --test pingall            # 4 switches in a line
run mn --topo tree,depth=2,fanout=3 --test iperf
cat <<'TXT'
  Inside the CLI:  nodes  net  dump  pingall  h1 ping -c3 h2  h1 ifconfig  iperf h1 h2  exit
TXT

section "Custom topology (two switches, four hosts, link limits)"
write_file /opt/mininet/lab_topo.py <<'PY'
from mininet.topo import Topo
from mininet.link import TCLink

class LabTopo(Topo):
    """h1,h2 - s1 ==== s2 - h3,h4  (10 Mbit/s, 5 ms core link)"""
    def build(self):
        s1, s2 = self.addSwitch('s1'), self.addSwitch('s2')
        for i, sw in ((1, s1), (2, s1), (3, s2), (4, s2)):
            host = self.addHost('h%d' % i, ip='10.0.0.%d/24' % i)
            self.addLink(host, sw)
        self.addLink(s1, s2, cls=TCLink, bw=10, delay='5ms')

topos = {'labtopo': (lambda: LabTopo())}
PY
run mn --custom /opt/mininet/lab_topo.py --topo labtopo --link tc --test pingall

section "Remote SDN controller (control plane separated from data plane)"
run mn --topo tree,2 --controller=remote,ip=127.0.0.1,port=6653 --switch ovsk,protocols=OpenFlow13
echo "Start a controller first, e.g.  ryu-manager ryu.app.simple_switch_13   or OpenDaylight karaf"

section "Programming the data plane by hand (OpenFlow rules)"
run ovs-ofctl -O OpenFlow13 dump-flows s1
run ovs-ofctl -O OpenFlow13 add-flow s1 "priority=100,in_port=1,actions=output:2"
run ovs-ofctl -O OpenFlow13 add-flow s1 "priority=100,in_port=2,actions=output:1"
run ovs-ofctl -O OpenFlow13 add-flow s1 "priority=200,ip,nw_dst=10.0.0.3,actions=output:3"
run ovs-ofctl -O OpenFlow13 del-flows s1
run mn -c                                        # clean up after a crashed run
