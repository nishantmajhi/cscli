#!/usr/bin/env bash
# Course: CSC264 Operating Systems
# Lab: Learn basic Linux commands - text processing and pipes
# Builds a small CSV file and processes it with grep, cut, sort, uniq, tr,
# sed, awk, wc, tee, xargs and pipelines.
# Run: bash os_linux_text_processing.sh
set -euo pipefail

demo() { printf '\n$ %s\n' "$*"; eval "$@"; }

WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
cd "$WORK"

cat > students.csv <<'CSV'
roll,name,program,semester,marks
1,Ram,CSIT,4,78
2,Sita,CSIT,4,91
3,Hari,BIT,2,65
4,Gita,CSIT,6,84
5,Shyam,BIT,4,58
6,Rita,BCA,2,72
CSV
demo cat students.csv

echo; echo "== grep: search lines =="
demo grep CSIT students.csv
demo grep -c BIT students.csv            # count matching lines
demo grep -v CSIT students.csv           # invert match
demo "grep -E ',(9[0-9]|8[0-9])$' students.csv"   # regex: marks 80-99

echo; echo "== cut / sort / uniq =="
demo cut -d, -f2,5 students.csv          # fields 2 and 5
demo 'tail -n +2 students.csv | sort -t, -k5 -nr'   # sort by marks, descending
demo 'tail -n +2 students.csv | cut -d, -f3 | sort | uniq -c'  # count per program

echo; echo "== tr / sed =="
demo "tr 'a-z' 'A-Z' < students.csv | head -n 3"   # translate characters
demo "sed 's/CSIT/B.Sc. CSIT/' students.csv"       # substitute
demo "sed -n '2,4p' students.csv"                  # print lines 2-4
demo "sed '1d' students.csv | wc -l"               # delete header, count

echo; echo "== awk: a small language for columns =="
demo "awk -F, 'NR>1 {print \$2, \$5}' students.csv"
demo "awk -F, 'NR>1 {sum+=\$5; n++} END {printf \"average = %.2f\\n\", sum/n}' students.csv"
demo "awk -F, 'NR>1 && \$5>=80 {print \$2 \" has distinction\"}' students.csv"

echo; echo "== tee and xargs =="
demo "cut -d, -f2 students.csv | tail -n +2 | tee names.txt | wc -l"
demo cat names.txt
demo "head -n 3 names.txt | xargs -I{} touch {}.txt && ls *.txt"
