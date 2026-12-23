#!/bin/bash
# Helpers for recording narrated product demos with agent-browser. Source this file:
#   source <skill dir>/scripts/demo.sh
# Configure before sourcing (all optional):
#   DEMO_SESSION    agent-browser session name (default: demo)
#   DEMO_NAMESPACE  agent-browser namespace (default: demo)
#   DEMO_EYEBROW    small caps line above every title card (default: empty)
#   DEMO_CARD_Z     z-index of the story card; keep it below the app's modal overlay so dialogs dim it (default: 40)
#   DEMO_NO_BLUR    set to 1 to drop the glass backdrop blur, if recordings stutter on a slow machine
#   DEMO_RECORDER   path to action-video.mjs (default: found in the using-agent-browser skill)

DEMO_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
export AGENT_BROWSER_NAMESPACE=${DEMO_NAMESPACE:-demo}
export ACTION_VIDEO_SESSION=${DEMO_SESSION:-demo}
DEMO_CARD_Z=${DEMO_CARD_Z:-40}
if [ -z "${DEMO_RECORDER:-}" ]; then
	for candidate in "$HOME"/.agents/skills/using-agent-browser/scripts/action-video.mjs \
		"$HOME"/.config/agents/skills/using-agent-browser/scripts/action-video.mjs \
		"$HOME"/.cache/amp/global-skills/*/using-agent-browser/scripts/action-video.mjs; do
		[ -f "$candidate" ] && DEMO_RECORDER=$candidate && break
	done
fi
[ -f "${DEMO_RECORDER:-}" ] || echo "demo.sh: action-video.mjs not found; set DEMO_RECORDER" >&2
# REC: recorded command (kept in the video). B: unrecorded command (setup, polling, tagging).
REC="node $DEMO_RECORDER"
B="agent-browser --session $ACTION_VIDEO_SESSION --restore"

# Installs Newsreader, the overlays' serif, as a user font (works regardless of the app's CSP). Overlays fall
# back to Georgia or DejaVu Serif when the download fails.
demo_fonts() {
	fc-list | grep -qi newsreader && return 0
	local dir="$HOME/.local/share/fonts/demo" base=https://raw.githubusercontent.com/google/fonts/main/ofl/newsreader
	mkdir -p "$dir"
	curl -fsSL -o "$dir/Newsreader[opsz,wght].ttf" "$base/Newsreader%5Bopsz%2Cwght%5D.ttf" &&
		fc-cache -f >/dev/null 2>&1 || echo "demo.sh: Newsreader download failed; overlays use a fallback serif" >&2
}

# Launches the session with a desktop pointer (the recorder refuses (hover: none)) at a 2x viewport.
demo_open() { # URL [WIDTH] [HEIGHT]
	demo_fonts
	cat >/tmp/chrome-desktop-pointer.sh <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
chrome=$(ls -d "$HOME"/.agent-browser/browsers/chrome-*/chrome | sort -V | tail -n 1)
exec "$chrome" '--blink-settings=primaryHoverType=2,availableHoverTypes=2,primaryPointerType=4,availablePointerTypes=4' "$@"
EOF
	chmod +x /tmp/chrome-desktop-pointer.sh
	$B close >/dev/null 2>&1 || true
	$B --executable-path /tmp/chrome-desktop-pointer.sh open "$1" >/dev/null
	$B set viewport "${2:-1440}" "${3:-900}" 2 >/dev/null
	# Render both overlays once, unrecorded: the first backdrop blur in a fresh browser is slow and
	# can make the recorder abort with "encoder fell more than 500 ms behind capture".
	$B eval "$(node "$DEMO_DIR/overlays.js" titlecard "" "warm-up" "")" >/dev/null
	$B eval "$(node "$DEMO_DIR/overlays.js" storycard "warm-up" "" "a|b" "$DEMO_CARD_Z")" >/dev/null
	sleep 1
	clear_overlays
	$B eval "matchMedia('(hover: hover)').matches + ' dpr=' + devicePixelRatio"
}

_no_blur() {
	[ "${DEMO_NO_BLUR:-}" = 1 ] && $B eval "document.getElementById('demo-style').textContent += '.demo-ov{backdrop-filter:none!important;-webkit-backdrop-filter:none!important}'" >/dev/null
	return 0
}

# Full-screen title card, held for MS (recorded).
titlecard() { # TITLE SUBTITLE [MS]
	$REC eval "$(node "$DEMO_DIR/overlays.js" titlecard "${DEMO_EYEBROW:-}" "$1" "$2")" >/dev/null
	_no_blur
	$REC wait "${3:-4000}" >/dev/null
	$REC eval "document.getElementById('demo-title')?.remove()" >/dev/null
}

# Story card on the right with numbered steps (recorded). Steps are separated by '|'.
storycard() { # TITLE SUBTITLE "step 1|step 2|..."
	$REC eval "$(node "$DEMO_DIR/overlays.js" storycard "$1" "$2" "$3" "$DEMO_CARD_Z")" >/dev/null
	_no_blur
}

# Highlights step N, ticks off earlier steps; N past the last step ticks off all (recorded).
step() { # N [HOLD_MS]
	$REC eval "window.__demoStep($1)" >/dev/null
	$REC wait "${2:-1200}" >/dev/null
}

# Pause on screen so viewers can read (recorded).
hold() { $REC wait "${1:-2500}" >/dev/null; }

# Removes the overlays without recording (before a retake or between videos).
clear_overlays() { $B eval "document.getElementById('demo-card')?.remove(); document.getElementById('demo-title')?.remove()" >/dev/null; }


# JSON-quotes a value for embedding in JavaScript.
_js() { node -e 'console.log(JSON.stringify(process.argv[1]))' "$1"; }

# Marks an element with data-demo=NAME so recorded commands can target '[data-demo=NAME]'.
# The recorder only takes CSS selectors; use this for elements found by their text. Picks the last
# match, so the newest card in a chat wins. Unrecorded.
tag() { # NAME CSS_SELECTOR [EXACT_TEXT]
	$B eval "(() => { const text = $(_js "${3:-}");
		const el = [...document.querySelectorAll($(_js "$2"))].filter(e => !text || e.textContent.trim() === text).pop();
		if (!el) return 'missing'; el.dataset.demo = $(_js "$1"); return 'ok'; })()" | tail -1
}

# Waits, unrecorded, until a JavaScript expression is truthy. The recorder cuts this stretch,
# so slow backends or AI replies do not appear as dead time.
wait_until() { # JS_EXPR [TIMEOUT_S]
	local deadline=$((SECONDS + ${2:-360}))
	while [ $SECONDS -lt $deadline ]; do
		[ "$($B eval "!!($1)" 2>/dev/null | tail -1)" = "true" ] && return 0
		sleep 2
	done
	echo "wait_until timed out: $1" >&2
	return 1
}

# Waits, unrecorded, until no element matching CSS_SELECTOR exists, e.g. a "Stop" button while streaming.
wait_gone() { # CSS_SELECTOR [TIMEOUT_S]
	sleep 2
	wait_until "!document.querySelector($(_js "$1"))" "${2:-360}"
}

# Unrecorded screenshot for checking a stage before recording the next one.
peek() { $B screenshot "${1:-/tmp/demo-peek.png}" >/dev/null && echo "${1:-/tmp/demo-peek.png}"; }
