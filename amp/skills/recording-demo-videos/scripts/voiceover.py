#!/usr/bin/env python3
"""Adds an ElevenLabs voiceover to a demo video.

usage: voiceover.py SCRIPT.json IN.mp4 OUT.mp4

SCRIPT.json:
  {"voice_id": "...", "model_id": "eleven_v4",          # both optional
   "segments": [{"at": 0.3, "text": "Opening line."}, {"at": 4.75, "text": "..."}]}

Each segment's line starts at its `at` timestamp (seconds in IN.mp4). When a line is longer than the
video until the next segment, the last frame before that segment is held until the line ends, so lines
never overlap or get cut. Lines are cached in .voiceover-cache next to SCRIPT.json, keyed by voice,
model and text, so rerunning after editing one line only regenerates that line.
Needs ELEVENLABS_API_KEY with text_to_speech permission, plus ffmpeg and ffprobe.
"""

import hashlib
import json
import os
import subprocess
import sys
import urllib.request
from pathlib import Path

DEFAULT_VOICE = "XrExE9yKIg1WjnnlVkGX"  # Matilda: American, knowledgeable, professional
GAP = 0.45  # silence kept after each line before the next one starts


def tts(text: str, voice: str, model: str, previous: str, following: str, cache: Path) -> Path:
    key = hashlib.sha256(json.dumps([voice, model, text]).encode()).hexdigest()[:16]
    path = cache / f"{key}.mp3"
    if path.exists():
        return path
    body = {"text": text, "model_id": model, "previous_text": previous, "next_text": following}
    request = urllib.request.Request(
        f"https://api.elevenlabs.io/v1/text-to-speech/{voice}?output_format=mp3_44100_128",
        data=json.dumps(body).encode(),
        headers={"xi-api-key": os.environ["ELEVENLABS_API_KEY"], "Content-Type": "application/json"},
    )
    try:
        with urllib.request.urlopen(request, timeout=120) as response:
            path.write_bytes(response.read())
    except urllib.error.HTTPError as error:
        sys.exit(f"ElevenLabs {error.code} for {text[:40]!r}: {error.read().decode()[:300]}")
    return path


def duration(path: Path) -> float:
    out = subprocess.run(
        ["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", str(path)],
        capture_output=True, text=True, check=True,
    )
    return float(out.stdout)


def main() -> None:
    script_path, source, output = map(Path, sys.argv[1:4])
    script = json.loads(script_path.read_text())
    voice, model = script.get("voice_id", DEFAULT_VOICE), script.get("model_id", "eleven_v4")
    segments = sorted(script["segments"], key=lambda s: s["at"])
    cache = script_path.parent / ".voiceover-cache"
    cache.mkdir(exist_ok=True)
    texts = [s["text"] for s in segments]
    clips = [
        tts(t, voice, model, " ".join(texts[:i])[-500:], " ".join(texts[i + 1:])[:500], cache)
        for i, t in enumerate(texts)
    ]

    length = duration(source)
    cuts = [0.0, *[s["at"] for s in segments], length]
    filters, video_parts, audio_parts = [], [], []
    timeline = 0.0
    for index in range(len(cuts) - 1):
        start, end = cuts[index], cuts[index + 1]
        hold = 0.0
        if index > 0:  # piece `index` carries the line of segment index-1
            clip = clips[index - 1]
            hold = max(0.0, duration(clip) + GAP - (end - start))
            delay = int(timeline * 1000)
            audio_parts.append(f"[a{index}]")
            filters.append(f"[{index}:a]adelay={delay}|{delay},aformat=channel_layouts=stereo[a{index}]")
            print(f"{timeline:6.2f}s  line {duration(clip):4.1f}s  hold +{hold:3.1f}s  {texts[index - 1][:60]}")
        filters.append(
            f"[0:v]trim=start={start}:end={end},setpts=PTS-STARTPTS,"
            f"tpad=stop_mode=clone:stop_duration={hold:.3f}[v{index}]"
        )
        video_parts.append(f"[v{index}]")
        timeline += end - start + hold
    filters.append(f"{''.join(video_parts)}concat=n={len(video_parts)}:v=1:a=0[outv]")
    filters.append(
        f"{''.join(audio_parts)}amix=inputs={len(audio_parts)}:normalize=0:duration=longest,"
        f"loudnorm=I=-16:TP=-1.5:LRA=11,apad,atrim=0:{timeline:.3f}[outa]"
    )
    inputs = ["-i", str(source)]
    for clip in clips:
        inputs += ["-i", str(clip)]
    subprocess.run(
        ["ffmpeg", "-loglevel", "error", "-y", *inputs, "-filter_complex", ";".join(filters),
         "-map", "[outv]", "-map", "[outa]", "-c:v", "libx264", "-crf", "18", "-preset", "medium",
         "-pix_fmt", "yuv420p", "-c:a", "aac", "-b:a", "192k", "-movflags", "+faststart", str(output)],
        check=True,
    )
    print(f"{length:.1f}s -> {timeline:.1f}s: {output}")


if __name__ == "__main__":
    main()
