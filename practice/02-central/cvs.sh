#!/bin/sh
set -eu
export LC_ALL=C
d=$(mktemp -d)
printf 'Lab: %s\n' "$d"
cd "$d"
export CVSROOT="$d/repository"
mkdir repository
cvs -f init
mkdir seed
cd seed
printf 'Blue Sea\n' >title.txt
cvs -f import -m first library SOURCE RELEASE_1
cd "$d"
cvs -f checkout -d author library
cvs -f checkout -d reader library
cd author
printf 'Blue Sea, revised\n' >title.txt
cvs -f commit -m revised title.txt
cd ../reader
test "$(cat title.txt)" = 'Blue Sea'
cvs -f update -dP
test "$(cat title.txt)" = 'Blue Sea, revised'
cvs -f status title.txt
cvs -f update -p -r RELEASE_1 title.txt >"$d/first.txt"
test "$(cat "$d/first.txt")" = 'Blue Sea'
printf 'CVS author -> repository -> reader OK\n'
