#!/bin/sh
set -eu
export LC_ALL=C
d=$(mktemp -d)
printf 'Lab: %s\n' "$d"
cd "$d"
svnadmin create repository
url="file://$d/repository"
mkdir seed
printf 'Blue Sea\n' >seed/title.txt
svn import seed "$url/trunk" -m first
svn checkout "$url/trunk" author
svn checkout "$url/trunk" reader
printf 'Blue Sea, revised\n' >author/title.txt
printf 'ready\n' >author/state.txt
svn add author/state.txt
svn diff author
svn commit author -m revised
test "$(cat reader/title.txt)" = 'Blue Sea'
svn update reader
test "$(cat reader/title.txt)" = 'Blue Sea, revised'
test "$(cat reader/state.txt)" = ready
svn log -v -r 2 "$url"
svn cat -r 1 "$url/trunk/title.txt" >first.txt
test "$(cat first.txt)" = 'Blue Sea'
printf 'SVN r1 restored, r2 contains both changes\n'
