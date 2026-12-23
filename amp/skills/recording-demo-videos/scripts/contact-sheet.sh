#!/bin/bash
# Writes a contact sheet of a video for frame-by-frame review.
# usage: contact-sheet.sh VIDEO OUT.png [FPS] [START_S] [DURATION_S]
#   Whole video at one frame per 3 s:   contact-sheet.sh demo.mp4 /tmp/sheet.png
#   Zoom on 40-50 s at 4 frames/s:      contact-sheet.sh demo.mp4 /tmp/zoom.png 4 40 10
# Zoomed sheets label each tile with its timestamp, for finding cut points.
set -euo pipefail
video=$1 out=$2 fps=${3:-1/3} start=${4:-0} duration=${5:-}
frames=$(mktemp -d)
trap 'rm -rf "$frames"' EXIT
ffmpeg -loglevel error -ss "$start" ${duration:+-t "$duration"} -i "$video" -vf "fps=$fps,scale=420:-1" "$frames/f%04d.png"
if [ -n "$duration" ]; then
	step=$(python3 -c "print(1/($fps))")
	i=0
	for f in "$frames"/f*.png; do
		t=$(python3 -c "print(f'{$start + $i * $step:.2f}s')")
		magick "$f" -gravity south -background '#111' -fill white -pointsize 16 -splice 0x22 -annotate +0+2 "$t" "$f"
		i=$((i + 1))
	done
fi
magick montage "$frames"/f*.png -tile "$([ -n "$duration" ] && echo 8x || echo 5x)" -geometry +3+3 "$out"
echo "$out ($(ls "$frames" | wc -l) frames)"
