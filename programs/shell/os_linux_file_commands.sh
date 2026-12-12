#!/usr/bin/env bash
# Course: CSC264 Operating Systems
# Lab: Learn basic Linux commands - files and directories
# Annotated walkthrough of pwd, ls, mkdir, cd, touch, cp, mv, rm, cat, ln,
# find, du, stat. Everything happens inside a temporary directory that is
# deleted at the end, so it is safe to run.
# Run: bash os_linux_file_commands.sh
set -euo pipefail

# demo: print a command (like a prompt) and then run it
demo() {
    printf '\n$ %s\n' "$*"
    eval "$@"
}

WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
cd "$WORK"

echo "== Where am I and what is here? =="
demo pwd                         # print working directory
demo ls -la                      # long listing, including hidden files

echo; echo "== Creating directories and files =="
demo mkdir -p project/src project/docs   # -p creates parent directories too
demo touch project/src/main.c project/docs/readme.txt  # create empty files
demo 'echo "Hello, Linux" > project/docs/readme.txt'   # > redirects output into a file
demo 'echo "second line" >> project/docs/readme.txt'   # >> appends
demo cat project/docs/readme.txt                       # print file contents
demo ls -R project                                     # recursive listing

echo; echo "== Copy, move/rename, delete =="
demo cp project/docs/readme.txt project/docs/readme.bak
demo mv project/docs/readme.bak project/notes.txt      # mv renames or moves
demo cp -r project project_copy                        # -r copies a directory tree
demo rm project_copy/notes.txt
demo rm -r project_copy                                # remove a directory tree
demo ls project

echo; echo "== Links =="
demo ln project/notes.txt hardlink.txt       # hard link: same inode
demo ln -s project/notes.txt symlink.txt     # symbolic link: a path pointer
demo ls -li hardlink.txt symlink.txt project/notes.txt

echo; echo "== Viewing and inspecting files =="
demo 'seq 1 30 > numbers.txt'
demo head -n 5 numbers.txt                   # first lines
demo tail -n 3 numbers.txt                   # last lines
demo wc -l numbers.txt                       # count lines
demo file numbers.txt project 2>/dev/null || true   # guess file type
demo stat -c "'%n: %s bytes, inode %i, mode %A'" numbers.txt

echo; echo "== Searching =="
demo find . -name "'*.txt'"                  # find files by name
demo find . -type d                          # only directories
demo du -sh project                          # disk usage of a directory

echo; echo "Done. Temporary directory $WORK will now be removed."
