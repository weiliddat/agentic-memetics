#!/bin/bash
# Removes one or more time ranges from a video and re-encodes it.
# usage: cut.sh IN.mp4 OUT.mp4 START-END [START-END ...]   (seconds, e.g. 45.7-46.98)
set -euo pipefail
in=$1 out=$2
shift 2
expr=""
for range in "$@"; do
	expr+="${expr:++}between(t,${range%-*},${range#*-})"
done
ffmpeg -loglevel error -y -i "$in" -vf "select='not($expr)',setpts=N/FRAME_RATE/TB" -an \
	-c:v libx264 -crf 18 -preset medium -pix_fmt yuv420p -movflags +faststart "$out"
ffprobe -v error -show_entries format=duration -of csv=p=0 "$out"
