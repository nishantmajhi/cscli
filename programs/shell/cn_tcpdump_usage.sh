#!/usr/bin/env bash
# Course: CSC263 Computer Networks
# Lab 8: Packet capture and header analysis with tcpdump (Wireshark CLI style)
# Prints annotated tcpdump command lines with filters. Capturing needs root,
# so by default the commands are only shown. With --capture (as root) it
# captures 10 loopback packets while generating a ping.
# Run: bash cn_tcpdump_usage.sh [--capture]
set -uo pipefail

ex() { printf '\n# %s\n$ sudo %s\n' "$1" "$2"; }

echo "===== Choosing an interface ====="
ex "List interfaces tcpdump can capture on" "tcpdump -D"
ex "Capture on eth0, numeric addresses/ports (-n), stop after 20 packets (-c)" "tcpdump -i eth0 -n -c 20"

echo; echo "===== Capture filters (BPF syntax) ====="
ex "Only traffic to or from one host" "tcpdump -n host 192.168.1.10"
ex "Only one protocol" "tcpdump -n icmp"
ex "Only HTTP (TCP port 80)" "tcpdump -n tcp port 80"
ex "DNS queries and answers" "tcpdump -n udp port 53"
ex "A subnet, but not SSH" "tcpdump -n net 192.168.1.0/24 and not port 22"
ex "Only TCP SYN packets (connection attempts)" "tcpdump -n 'tcp[tcpflags] & tcp-syn != 0'"

echo; echo "===== Looking inside packets ====="
ex "Verbose IP header fields (TTL, id, flags, length)" "tcpdump -n -v icmp"
ex "Show link-layer (Ethernet MAC) header too" "tcpdump -n -e arp"
ex "Hex + ASCII dump of payload" "tcpdump -n -X -c 5 port 80"
ex "Save to a file for Wireshark" "tcpdump -i eth0 -w capture.pcap"
ex "Read a saved file back" "tcpdump -n -r capture.pcap"

cat <<'TXT'

----- Reading a TCP line -----
  12:00:01.1 IP 192.168.1.10.54321 > 93.184.216.34.80: Flags [S], seq 1000, win 64240
  Flags: [S]=SYN  [S.]=SYN-ACK  [.]=ACK  [P.]=PSH-ACK  [F.]=FIN-ACK  [R]=RST
  The first three lines of a connection are the 3-way handshake: [S], [S.], [.]
TXT

if [ "${1:-}" = "--capture" ]; then
    if [ "$(id -u)" -ne 0 ] || ! command -v tcpdump >/dev/null 2>&1; then
        echo "--capture needs root and tcpdump installed"; exit 1
    fi
    echo; echo "Capturing 10 packets on lo while pinging 127.0.0.1 ..."
    (sleep 1; ping -c 4 127.0.0.1 >/dev/null) &
    timeout 15 tcpdump -i lo -n -c 10 icmp
    wait
fi
