#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p review renders captions
if [[ ${1:-} == all ]]; then
 python src/speech.py
 python src/score.py
 python src/render.py keynote --silent --end 1306
 python src/render.py keynote --silent --start 1306 --end 2234
 python src/render.py keynote --silent --start 2234 --end 3075
 python src/render.py keynote --silent --start 3075
fi
if [[ ${1:-} == web ]]; then
 for i in 0 1306 2234 3075; do
  if [[ ! -f review/small$i.mp4 || review/keynote$i-picture.mp4 -nt review/small$i.mp4 ]];then
   ffmpeg -v error -threads 1 -i "review/keynote$i-picture.mp4" -filter_threads 1 -vf scale=1280:720:flags=bilinear -preset superfast -crf 23 -c:v libx264 -threads 1 -an -movflags +faststart -y "review/tmp$i.mp4"
   mv "review/tmp$i.mp4" "review/small$i.mp4"
  fi
 done
 printf "file 'small%s.mp4'\n" 0 1306 2234 3075 >review/order-${1:-main}.txt
 OUT=renders/watch.mp4
else
 printf "file 'keynote%s-picture.mp4'\n" 0 1306 2234 3075 >review/order-${1:-main}.txt
 OUT=renders/SideQuest-IRL.mp4
fi
ffmpeg -v error -y -f concat -safe 0 -i review/order-${1:-main}.txt -i audio/voiceover/mix.wav -map 0:v -map 1:a -c:v copy -c:a aac -ar 48000 -b:a 224k -movflags +faststart -video_track_timescale 90000 "$OUT"
ffprobe -v error -show_entries stream=nb_frames,duration,codec_name,width,height,avg_frame_rate "$OUT"
if [[ ${1:-} == all ]];then bash scripts/finish.sh web;fi
