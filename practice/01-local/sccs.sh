#!/bin/sh
set -eu
export LC_ALL=C
d=$(mktemp -d)
printf 'Lab: %s\n' "$d"
cd "$d"
mkdir SCCS
printf 'Blue Sea\n' >initial.txt
sccs admin -iinitial.txt -yfirst title.txt
sccs get -e title.txt
printf 'Blue Sea, revised\n' >title.txt
sccs delta -yrevised title.txt
sccs prs -e '-d:I: :C:' title.txt
sccs get -s -p -r1.1 title.txt >first.txt
sccs get -s -p -r1.2 title.txt >second.txt
test "$(cat first.txt)" = 'Blue Sea'
test "$(cat second.txt)" = 'Blue Sea, revised'
printf 'SCCS 1.1 and 1.2 restored\n'
