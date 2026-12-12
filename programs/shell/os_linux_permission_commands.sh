#!/usr/bin/env bash
# Course: CSC264 Operating Systems
# Lab: Learn basic Linux commands - users and file permissions
# Shows id, whoami, groups, the rwx permission bits, chmod in symbolic and
# octal form, umask, and what chown/chgrp would do (printed, not run, since
# they need root). Works inside a temporary directory.
# Run: bash os_linux_permission_commands.sh
set -euo pipefail

demo() { printf '\n$ %s\n' "$*"; eval "$@"; }

WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
cd "$WORK"

echo "== Who am I? =="
demo whoami
demo id                      # uid, gid and supplementary groups
demo groups

echo; echo "== Reading permission bits =="
demo 'echo "#!/bin/sh" > script.sh; echo "echo running script" >> script.sh'
demo ls -l script.sh
cat <<'TXT'
   -rw-r--r--  : first char = type (- file, d dir, l link)
                 then 3 triplets: user (owner), group, others
                 r = read (4), w = write (2), x = execute (1)
TXT

echo "== chmod: symbolic mode =="
demo chmod u+x script.sh         # add execute for the owner
demo ls -l script.sh
demo ./script.sh
demo chmod go-r script.sh        # remove read for group and others
demo ls -l script.sh

echo; echo "== chmod: octal mode =="
demo chmod 755 script.sh         # rwxr-xr-x  (7=4+2+1, 5=4+1)
demo ls -l script.sh
demo chmod 640 script.sh         # rw-r-----
demo ls -l script.sh
demo mkdir private; demo chmod 700 private   # only the owner may enter
demo ls -ld private

echo; echo "== umask: default permissions for new files =="
demo umask                       # e.g. 0022 -> new files 644, dirs 755
demo '(umask 077; touch secret.txt; ls -l secret.txt)'   # subshell keeps umask local

echo; echo "== Special bits (shown on a copy) =="
demo 'mkdir shared && chmod 1777 shared && ls -ld shared'   # t = sticky bit, as on /tmp
demo ls -l /usr/bin/passwd 2>/dev/null || true             # s = setuid bit

echo; echo "== Ownership (needs root, so only printed) =="
echo '$ sudo chown alice:developers report.txt   # change owner and group'
echo '$ sudo chgrp developers report.txt         # change group only'
echo '$ sudo chown -R alice /home/alice/project  # recursive'
