#!/usr/bin/env bash
# Course: CSC264 Operating Systems
# Lab: Learn basic Linux commands - system, memory, disk and archives
# Read-only commands that show what the OS is managing: kernel version,
# CPU, memory, swap, mounted file systems, block devices, kernel modules,
# environment variables, plus tar/gzip in a temporary directory.
# Run: bash os_linux_system_info.sh
set -uo pipefail

demo() { printf '\n$ %s\n' "$*"; eval "$@" 2>&1 || echo "(command not available here)"; }

echo "== Kernel and OS =="
demo uname -a                           # kernel name, release, machine
demo 'cat /etc/os-release | head -n 3'
demo hostname
demo date

echo; echo "== CPU and memory =="
demo nproc
demo 'grep -m1 "model name" /proc/cpuinfo'
demo free -h                            # RAM and swap usage
demo 'head -n 5 /proc/meminfo'

echo; echo "== Disks and file systems =="
demo df -h /                            # free space per mounted file system
demo 'mount | head -n 5'
demo 'lsblk 2>/dev/null | head -n 8'
demo 'lsmod 2>/dev/null | head -n 5'    # loaded kernel modules (Unit 7)

echo; echo "== Environment and shell =="
demo 'echo "SHELL=$SHELL HOME=$HOME"'
demo 'echo "$PATH" | tr ":" "\n" | head -n 5'
demo 'type cd ls'                       # built-in versus external command
demo 'which ls'
demo 'history | tail -n 3'

echo; echo "== Archives and compression =="
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
cd "$WORK"
demo 'mkdir data && seq 1 1000 > data/numbers.txt'
demo tar -czf data.tar.gz data          # c=create z=gzip f=file
demo tar -tzf data.tar.gz               # t=list contents
demo 'ls -l data/numbers.txt data.tar.gz'
demo 'rm -r data && tar -xzf data.tar.gz && wc -l data/numbers.txt'   # x=extract
