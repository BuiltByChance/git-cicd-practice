#!/usr/bin/env bash
set -euo pipefail
export GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null
export GIT_AUTHOR_NAME='Study Author' GIT_COMMITTER_NAME='Study Author'
export GIT_AUTHOR_EMAIL='author@example.invalid' GIT_COMMITTER_EMAIL='author@example.invalid'
d="$(mktemp -d)"
printf 'Lab: %s\n' "$d"
cd "$d"
git init --bare -b main upstream.git
git init -b main author
cd author
git remote add origin "$d/upstream.git"
printf 'Blue Sea\n' >title.txt
git add title.txt
git diff --cached
git commit -m "Add original title"
git push -u origin main

git switch -c revision
printf 'Blue Sea, revised\n' >title.txt
git diff
git add title.txt
git commit -m "Show edition"
git switch main
printf 'Blue Sea [17]\n' >title.txt
git add title.txt
git commit -m "Show catalog id"
git log --oneline --graph --all

if git merge --no-edit revision; then
  echo "Expected a conflict" >&2
  exit 1
fi
test "$(git diff --name-only --diff-filter=U)" = "title.txt"
git status --short
git show :1:title.txt
git show :2:title.txt
git show :3:title.txt
printf 'Blue Sea, revised [17]\n' >title.txt
git add title.txt
git diff --cached --check
git commit -m "Keep edition and catalog id"
test "$(git rev-list --parents -n 1 HEAD | awk '{print NF}')" = 3
git tag -a v1.0.0 -m "Reviewed title"
git push origin main refs/tags/v1.0.0

git clone "$d/upstream.git" "$d/reader"
cd "$d/reader"
test "$(cat title.txt)" = 'Blue Sea, revised [17]'
test "$(git rev-parse HEAD)" = "$(git rev-parse 'v1.0.0^{commit}')"
printf 'wrong\n' >title.txt
git add title.txt
git commit -m "Demonstrate a bad edit"
git revert --no-edit HEAD
git diff --exit-code v1.0.0 HEAD -- title.txt
test -z "$(git status --porcelain)"
git log --oneline --graph --all
echo "conflict resolved, tag verified, bad edit reverted"
