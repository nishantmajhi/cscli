#!/usr/bin/env bash
# Course: CSC264 Operating Systems
# Lab: Learn basic Linux commands - processes
# Demonstrates ps, pstree, top (batch mode), background jobs (&, jobs, wait),
# kill with signals, nice/renice and /proc. Only processes started by this
# script are signalled.
# Run: bash os_linux_process_commands.sh
set -uo pipefail

demo() { printf '\n$ %s\n' "$*"; eval "$@"; }
have() { command -v "$1" >/dev/null 2>&1; }

echo "== This shell's process =="
demo 'echo "PID of this script = $$, parent PID = $PPID"'
demo ps -o pid,ppid,stat,ni,cmd -p $$

echo; echo "== Listing processes =="
demo 'ps aux | head -n 5'             # all processes, BSD style
demo 'ps -ef --forest | tail -n 5'    # full format with process tree
if have pstree; then demo 'pstree -p $$'; fi
if have top; then demo 'top -b -n 1 | head -n 12'; fi   # one snapshot of top

echo; echo "== Background jobs =="
demo 'sleep 30 & JOB1=$!'             # & runs in background, $! is its PID
demo 'sleep 31 & JOB2=$!'
demo jobs -l
demo 'ps -o pid,stat,cmd -p $JOB1,$JOB2'

echo; echo "== Signals =="
demo kill -l | head -n 3              # list signal names
demo 'kill -STOP $JOB1'               # pause (state T)
demo 'ps -o pid,stat,cmd -p $JOB1'
demo 'kill -CONT $JOB1'               # resume
demo 'kill -TERM $JOB1'               # polite termination request
demo 'kill -9 $JOB2'                  # SIGKILL cannot be caught
demo 'wait 2>/dev/null; jobs -l; echo "background jobs finished"'

echo; echo "== Priorities =="
demo 'nice -n 10 sleep 5 & NJOB=$!'   # start with lower priority (nice 10)
demo 'ps -o pid,ni,cmd -p $NJOB'
demo 'renice -n 15 -p $NJOB'          # raising niceness needs no root
demo 'ps -o pid,ni,cmd -p $NJOB'
demo 'kill $NJOB; wait $NJOB 2>/dev/null; true'

echo; echo "== The /proc file system =="
demo 'head -n 6 /proc/$$/status'      # kernel's view of this process
demo 'cat /proc/loadavg'
demo 'uptime'
