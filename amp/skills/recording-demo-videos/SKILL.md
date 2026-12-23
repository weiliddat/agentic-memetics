---
name: recording-demo-videos
description: "Records polished product demo videos of a web app with agent-browser: full-screen title cards, a numbered story card that tracks each step, a real moving pointer, slow waits (AI replies, backend jobs) cut out, and an optional ElevenLabs voiceover. Use when asked to record, showcase, or walk through a feature in a video or screencast for stakeholders."
---

# Recording demo videos

Produces one MP4 per walkthrough (typically 60–120 s) for people who were not in the thread. It builds on the
`using-agent-browser` recorder (`action-video.mjs`), which drives real input and removes the idle time between
commands. This skill adds narration overlays, off-camera waiting and the checks that keep takes clean.

Load `using-agent-browser` first for agent-browser basics. Requires Node, ffmpeg and ImageMagick (preinstalled in orbs).

## 1. Plan before recording

- Brainstorm candidate scenarios, then pick the few with the highest impact: what a stakeholder would ask first
  (does it handle real inputs, can it do the hard case, is it safe). **One story per video.**
- Make the data realistic and reset it before recording; takes that write data need a clean baseline.
- Run each scenario once without recording (API or browser) and note the replies, so you know what to expect
  and which buttons appear.
- Write a story card per video: a title, one sentence of context, and 4–7 short steps in the viewer's words
  ("Untick a row, add a note, apply"), not the UI's.
- End each video with evidence: a follow-up query, the result table, or a status list that shows the outcome.

## 2. Record in stages

```bash
export DEMO_SESSION=demo DEMO_EYEBROW="Product name"   # optional: DEMO_CARD_Z, DEMO_NO_BLUR, DEMO_RECORDER
source <skill dir>/scripts/demo.sh
demo_open http://localhost:3000/some/page    # prints "true dpr=2"; log in/navigate unrecorded with $B
OUT=$PWD/.amp/in/artifacts/videos; mkdir -p "$OUT"

$REC start /tmp/v1-raw.mp4
titlecard "From a messy file to a reviewed change" "One sentence on why this matters." 4500
storycard "Customer file → change set" "Context sentence." "Attach the file|It asks about unclear rows|Review and apply"
step 1
$REC upload "input[type=file]" /path/to/file.csv
$REC type "textarea" "Assign the people in this file to groups."
$REC press Enter
hold 2500                                   # show work starting
wait_gone 'button[aria-label="Stop response"]'   # unrecorded: the recorder cuts this wait
peek /tmp/s1.png                            # unrecorded screenshot; inspect before continuing
```

Then continue in later shell calls with the same exports and `source`, one stage at a time. Inspect each `peek`
with view_media before recording the next stage, so a wrong reply is caught before you build on it.
Finish with `step <last+1>` (ticks all steps), `hold 3500`, and `$REC stop "$OUT/1-name.mp4"`.

Helpers (`scripts/demo.sh`):

| Helper | Recorded | Use |
|---|---|---|
| `titlecard TITLE SUBTITLE [MS]` | yes | Opening card, held then removed |
| `storycard TITLE SUBTITLE "a\|b\|c"` | yes | Step card at the top right |
| `step N [HOLD_MS]` | yes | Highlight step N, tick earlier ones |
| `hold [MS]` | yes | Let viewers read |
| `tag NAME CSS [EXACT_TEXT]` | no | Set `data-demo=NAME` on the last match, for `$REC click '[data-demo=NAME]'` |
| `wait_until JS [TIMEOUT_S]` / `wait_gone CSS` | no | Wait off camera |
| `peek [PATH]`, `clear_overlays` | no | Check a stage; reset before a retake |

`$REC <agent-browser command>` records an action (`click`, `hover`, `type`, `fill`, `upload`, `press`,
`mouse move X Y`, `wait MS`, `eval`). `$B <command>` runs one without recording.

## 3. Make it read well

- Move the pointer like a person: `hover` the rows of a table or the reply you want viewers to read before
  clicking, and `mouse move` over a reply after it arrives.
- Hold 2.5–4.5 s on every reply, question or review dialog that matters; the recorder only keeps time that
  belongs to recorded commands.
- Keep the step card below the app's modal overlay (`DEMO_CARD_Z`, default 40) so dialogs dim it instead of
  being covered. If the app's overlay uses a lower z-index, lower `DEMO_CARD_Z`. Check this in the first
  dialog `peek`.
- The card is 340 px wide, 16 px from the right edge (x 1084–1424 at 1440 px). Keep the app's fixed panels and
  drawers clear of it: the card sits below z-50 chrome, so an overlapping panel hides its edge. In the first
  `peek`, compare the card's box with the panel's (`$B get box`), and shrink the panel or widen the viewport
  if they touch.
- The title card is an opaque indigo gradient. The story card is dark tinted glass (a translucent fill over a
  backdrop blur) set in a serif, so viewers do not mistake it for the app's own UI. `demo_open` installs the
  serif, Newsreader, and falls back to Georgia or DejaVu Serif. Steps are aligned optically with CSS
  `text-box` and the `cap`/`ex` units, which need Chromium 133 or later (agent-browser's Chromium qualifies). Both are styled by one injected `<style id="demo-style">` block in `scripts/overlays.js`;
  change the look there, starting with the `--demo-*` variables. `demo_open` renders the overlays once off
  camera, because the first blur in a fresh browser can make the recorder abort with "encoder fell more than
  500 ms behind capture". If that still happens on a slow machine, set `DEMO_NO_BLUR=1`.

## 4. Voiceover (optional)

Add narration after the silent video is final, because cuts shift every timestamp.

1. Find when each beat happens in the final video: `scripts/contact-sheet.sh VIDEO /tmp/z.png 1 START 20`
   (timestamped tiles), for each step change, reply, dialog open and click you want to narrate.
2. Write `narration.json` with one line per beat, in the viewer's words, about 2.5 words per second of the time
   until the next beat. Narrate what happens and why it matters, not the UI ("I untick Max and leave a note").
   ```json
   {"voice_id": "XrExE9yKIg1WjnnlVkGX", "model_id": "eleven_v4",
    "segments": [{"at": 0.3, "text": "Customer data rarely arrives clean."}, {"at": 4.75, "text": "I attach the file..."}]}
   ```
3. `python3 -I scripts/voiceover.py narration.json IN.mp4 OUT.mp4`. Each line starts at its `at`. When a line runs
   past the next beat, the frame is held until it ends, so lines never overlap; the script prints each hold. Audio is
   normalised to -16 LUFS. Lines are cached next to the JSON, so editing one line regenerates only that line.
4. If a hold is long (more than about 3 s), shorten that line rather than freezing the screen.

Needs `ELEVENLABS_API_KEY` with text-to-speech permission. If it is missing, store it with `manage_amp` (topic
`secrets`, operation `set`, personal scope, no value, so the user enters it in a masked dialog), then run
`amp orb restart-processes` so the orb sees it. A 401 from `/v1/user` only means the key lacks `user_read`; test
with a one-word text-to-speech call instead. Default voice: Matilda (American, professional). List others with
`GET /v2/voices?category=premade`.

## 5. Check, fix, deliver

- `scripts/contact-sheet.sh VIDEO /tmp/sheet.png` (one frame per 3 s), then view it: confirm the sequence,
  no blank frames, no errors, no overlay on top of a dialog.
- Zoom on a suspect stretch with timestamps: `scripts/contact-sheet.sh VIDEO /tmp/z.png 4 40 10`.
- Remove a bad stretch: `scripts/cut.sh IN.mp4 OUT.mp4 45.7-46.98 [more ranges]`, then re-check that spot.
- Check narrated videos with view_media and an objective naming the lines and the screen states they should match.
- Report each video with a one-paragraph summary of what it shows, embedded as
  `![Title](file:///abs/path/video.mp4)`, and mention data the takes changed.

## Pitfalls

- The recorder accepts CSS selectors and `@refs`, **not XPath**; an XPath selector fails silently mid-take
  and the next actions land in the wrong place. Use `tag` for elements found by text.
- `@refs` from `snapshot` go stale after the page changes; prefer `tag` or stable attributes such as `aria-label`.
- Keep `AGENT_BROWSER_NAMESPACE` and `ACTION_VIDEO_SESSION` the same from `start` to `stop` (sourcing
  `demo.sh` with the same `DEMO_SESSION` does this).
- A failed take: `$REC stop /tmp/discard.mp4`, delete it, check what the app actually did (the actions were
  real), reset data if needed, `clear_overlays`, and start again.
- Clips over 30 s get no looping WebP; that is expected for demos.
- Close the session when done: `$B close`.
