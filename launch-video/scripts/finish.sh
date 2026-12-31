#!/bin/bash
# Mux the captured picture masters without a second video encode.
set -euo pipefail
cd "$(dirname "$0")/.."
for format in "$@"; do
  src=review/${format}-picture.mp4
  score=audio/voiceover/mix.wav
  duration=64
  if [ "$format" = teaser ]; then score=audio/teaser.wav; duration=15; fi
  ffmpeg -nostdin -v error -y -i "$src" -i "$score" -map 0:v:0 -map 1:a:0 -metadata title="IRL Sidequest · Sundae on a Tuesday" -c:v copy -c:a aac -b:a 224k -ar 48000 -movflags +faststart -t "$duration" renders/"$format".mp4
  python scripts/qa.py "$format"
done

