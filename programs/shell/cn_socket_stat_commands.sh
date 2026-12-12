#!/usr/bin/env bash
# Course: CSC263 Computer Networks
# Lab 2: Basic networking commands - netstat and ss (sockets and ports)
# Starts a temporary listener on port 5555 (if python3 is present) so there
# is something to see, then lists listening sockets, connections and
# statistics with ss and netstat. The listener is stopped at the end.
# Run: bash cn_socket_stat_commands.sh
set -uo pipefail

show() {
    local note=$1; shift
    printf '\n# %s\n$ %s\n' "$note" "$*"
    if command -v "$1" >/dev/null 2>&1; then
        "$@" 2>&1 | head -n 15
    else
        echo "($1 is not installed here; netstat is in net-tools, ss in iproute2)"
    fi
}

LISTENER=""
if command -v python3 >/dev/null 2>&1; then
    python3 -c 'import socket,time; s=socket.socket(); s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1); s.bind(("127.0.0.1",5555)); s.listen(); time.sleep(30)' &
    LISTENER=$!
    trap 'kill $LISTENER 2>/dev/null' EXIT
    sleep 0.5
    echo "Started a demo TCP listener on 127.0.0.1:5555 (PID $LISTENER)"
fi

echo; echo "===== ss (socket statistics, modern) ====="
show "Listening TCP sockets, numeric (-t tcp, -l listening, -n numeric)" ss -tln
show "Listening TCP+UDP with owning process (-p, may need root)" ss -tulnp
show "Established TCP connections" ss -tn state established
show "Summary counts per protocol" ss -s
show "Only our demo port" ss -tln sport = :5555

echo; echo "===== netstat (legacy) ====="
show "Listening TCP/UDP ports with programs" netstat -tulpn
show "All connections, numeric" netstat -an
show "Kernel routing table (same as route -n)" netstat -rn
show "Per-interface statistics" netstat -i
show "Protocol statistics (IP, ICMP, TCP, UDP counters)" netstat -s

cat <<'TXT'

----- TCP states you will see -----
  LISTEN       server waiting for connections
  SYN-SENT     client sent SYN (3-way handshake started)
  ESTABLISHED  data can flow
  TIME-WAIT    connection closed, waiting 2*MSL before the port is reused
  Windows: netstat -ano  (o = owning process ID)
TXT
