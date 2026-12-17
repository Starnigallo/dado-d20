#!/bin/sh
# Carves the figures and packs them into the app's 2 pictures, fx-a.jpg and fx-b.jpg, and atlas.json, which tells where each part is
# It needs g++, and python3 with numpy, scipy and opencv. After it, run src/build.py
set -e
cd "$(dirname "$0")"
mkdir -p raw
for f in goblin orc knight mage dragon mimic reaper kraken chicken; do
  g++ -O3 -march=native -ffast-math -fopenmp -w "$f.cpp" -o "raw/$f"
  "raw/$f" 200 3
done
python3 pack.py 88
