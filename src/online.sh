#!/bin/sh
# Puts the app's files, as they are in the last commit, on the branch that GitHub Pages serves. The sources stay on main
set -e
cd "$(dirname "$0")/.."
git fetch -q origin gh-pages
tree=$(git ls-tree HEAD .nojekyll OFL.txt fx-a.jpg fx-b.jpg icon-180.png icon-512.png index.html manifest.webmanifest sw.js | git mktree)
if [ "$tree" = "$(git rev-parse 'origin/gh-pages^{tree}')" ]; then
  echo "Online c'è già questa versione"
  exit
fi
git push origin "$(git commit-tree "$tree" -p origin/gh-pages -m "$(git log -1 --format=%B)"):refs/heads/gh-pages"
