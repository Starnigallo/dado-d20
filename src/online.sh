#!/bin/sh
# Puts the app's files, as they are in the last commit, on the branch that GitHub Pages serves. The sources stay on main
set -eu
cd "$(dirname "$0")/.."
git fetch -q origin gh-pages
was=$(git rev-parse --verify 'FETCH_HEAD^{commit}')   # what is online now. FETCH_HEAD is there in every clone, origin/gh-pages is not
list=$(git ls-tree HEAD .nojekyll OFL.txt fx-a.jpg fx-b.jpg icon-180.png icon-512.png index.html manifest.webmanifest sounds.m4a sw.js)
if [ "$(printf '%s\n' "$list" | wc -l)" -ne 10 ]; then
  echo "Mancano dei file dell'app: non cambio niente" >&2
  exit 1
fi
tree=$(printf '%s\n' "$list" | git mktree)
if [ "$tree" = "$(git rev-parse --verify "$was^{tree}")" ]; then
  echo "Online c'è già questa versione"
  exit
fi
new=$(git commit-tree "$tree" -p "$was" -m "$(git log -1 --format=%B)")
# An empty name before the colon would delete the branch, so nothing goes out without a commit
git push origin "${new:?}:refs/heads/gh-pages"
