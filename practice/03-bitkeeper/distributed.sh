#!/bin/sh
set -eu
export LC_ALL=C
d=$(mktemp -d)
printf 'Lab: %s\n' "$d"
cd "$d"
bk setup -f -Fcheckout=get library
cd library
printf 'Blue Sea\n' >title.txt
bk new title.txt
bk commit -yfirst
cd ..
bk clone library reader
cd library
bk edit title.txt
printf 'Blue Sea, revised\n' >title.txt
bk delta -yrevised title.txt
bk commit -ysecond
cd ../reader
test "$(cat title.txt)" = 'Blue Sea'
bk pull
test "$(cat title.txt)" = 'Blue Sea, revised'
bk changes -r+
printf 'BitKeeper local changeset pulled\n'
