#!/usr/bin/env bash
# slidecast: build a voiced, slide-synced MP4 from an HTML deck + narration.json.
#
# Usage:
#   build_video.sh <deck.html> <narration.json> [output.mp4]
#
# Requirements:
#   - ELEVENLABS_API_KEY in the environment (bring your own key)
#   - ffmpeg + ffprobe on PATH
#   - Google Chrome / Chromium (auto-detected, or set CHROME_BIN)
#   - python3
#
# Idempotent: existing per-slide audio/renders are reused. Set SLIDECAST_FORCE=1
# to regenerate everything. Tune the trailing silence with SLIDECAST_TAIL (sec).
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

abspath() { python3 -c "import os,sys;print(os.path.abspath(sys.argv[1]))" "$1"; }

DECK="${1:-}"; NARR="${2:-}"
if [ -z "$DECK" ] || [ -z "$NARR" ]; then
  echo "usage: build_video.sh <deck.html> <narration.json> [output.mp4]" >&2; exit 2
fi
DECK="$(abspath "$DECK")"; NARR="$(abspath "$NARR")"
OUT="${3:-${DECK%.html}.mp4}"; OUT="$(abspath "$OUT")"
WORK="$(dirname "$DECK")/.slidecast"
TAIL="${SLIDECAST_TAIL:-0.6}"
W="${SLIDECAST_WIDTH:-1920}"; H="${SLIDECAST_HEIGHT:-1080}"

# --- dependency checks ---
[ -f "$DECK" ] || { echo "deck not found: $DECK" >&2; exit 1; }
[ -f "$NARR" ] || { echo "narration not found: $NARR" >&2; exit 1; }
[ -n "${ELEVENLABS_API_KEY:-}" ] || { echo "ELEVENLABS_API_KEY is not set. Export your key first." >&2; exit 1; }
command -v ffmpeg  >/dev/null 2>&1 || { echo "ffmpeg is required (brew install ffmpeg / apt install ffmpeg)" >&2; exit 1; }
command -v ffprobe >/dev/null 2>&1 || { echo "ffprobe is required (ships with ffmpeg)" >&2; exit 1; }

find_chrome() {
  if [ -n "${CHROME_BIN:-}" ] && [ -x "$CHROME_BIN" ]; then echo "$CHROME_BIN"; return; fi
  local c
  for c in \
    "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
    "/Applications/Chromium.app/Contents/MacOS/Chromium" \
    "$(command -v google-chrome 2>/dev/null || true)" \
    "$(command -v google-chrome-stable 2>/dev/null || true)" \
    "$(command -v chromium 2>/dev/null || true)" \
    "$(command -v chromium-browser 2>/dev/null || true)" \
    "$(command -v chrome 2>/dev/null || true)"; do
    [ -n "$c" ] && [ -x "$c" ] && { echo "$c"; return; }
  done
  return 1
}
CHROME="$(find_chrome)" || { echo "Chrome/Chromium not found. Install it or set CHROME_BIN." >&2; exit 1; }

VOICE="$(python3 -c "import json;print(json.load(open('$NARR')).get('voice_id',''))")"
MODEL="$(python3 -c "import json;print(json.load(open('$NARR')).get('model','eleven_multilingual_v2'))")"
N="$(python3 -c "import json;print(len(json.load(open('$NARR'))['segments']))")"
[ -n "$VOICE" ] || { echo "narration.json is missing 'voice_id'" >&2; exit 1; }
echo "deck:   $DECK"
echo "voice:  $VOICE   model: $MODEL   segments: $N"

mkdir -p "$WORK/audio" "$WORK/slides" "$WORK/seg"
: > "$WORK/concat.txt"
[ "${SLIDECAST_FORCE:-0}" = "1" ] && rm -f "$WORK"/audio/*.mp3 "$WORK"/slides/*.png 2>/dev/null || true

for idx in $(seq 1 "$N"); do
  pad="$(printf '%02d' "$idx")"
  slide="$(python3 -c "import json;print(json.load(open('$NARR'))['segments'][$idx-1].get('slide',$idx))")"
  text="$(python3 -c "import json;print(json.load(open('$NARR'))['segments'][$idx-1]['text'])")"
  mp3="$WORK/audio/seg-$pad.mp3"; png="$WORK/slides/slide-$pad.png"; seg="$WORK/seg/seg-$pad.mp4"

  if [ ! -s "$mp3" ]; then
    echo "[$pad] tts (slide $slide)"
    python3 "$SCRIPT_DIR/tts.py" "$VOICE" "$MODEL" "$mp3" "$text"
  fi
  if [ ! -s "$png" ]; then
    echo "[$pad] render (slide $slide)"
    "$CHROME" --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=1 \
      --window-size="$W,$H" --screenshot="$png" \
      "file://$DECK?render=1#$slide" --virtual-time-budget=2800 >/dev/null 2>&1
  fi
  dur="$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$mp3")"
  total="$(python3 -c "print(round($dur+$TAIL,3))")"
  echo "[$pad] segment ${total}s"
  ffmpeg -y -loglevel error -loop 1 -framerate 30 -i "$png" -i "$mp3" \
    -af "apad=pad_dur=$TAIL" -t "$total" \
    -c:v libx264 -preset medium -tune stillimage -pix_fmt yuv420p \
    -vf "scale=$W:$H:flags=lanczos" -r 30 \
    -c:a aac -b:a 192k -ar 44100 -ac 2 "$seg"
  echo "file '$seg'" >> "$WORK/concat.txt"
done

echo "concatenating"
ffmpeg -y -loglevel error -f concat -safe 0 -i "$WORK/concat.txt" -c copy "$OUT"
dur="$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$OUT")"
echo "DONE -> $OUT  (${dur}s)"
