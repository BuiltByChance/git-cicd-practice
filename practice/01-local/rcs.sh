#!/bin/sh
set -eu
export LC_ALL=C
d=$(mktemp -d)
printf 'Lab: %s\n' "$d"
cd "$d"
mkdir RCS
printf 'Blue Sea\n' >title.txt
ci -q -i -u -t-"title history" -mfirst title.txt
co -q -l title.txt
printf 'Blue Sea, revised\n' >title.txt
ci -q -u -mrevised title.txt
rlog -N title.txt
co -q -p1.1 title.txt >first.txt
co -q -p1.2 title.txt >second.txt
test "$(cat first.txt)" = 'Blue Sea'
test "$(cat second.txt)" = 'Blue Sea, revised'
printf 'RCS 1.1 and 1.2 restored\n'
