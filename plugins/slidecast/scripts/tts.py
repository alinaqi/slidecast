#!/usr/bin/env python3
"""ElevenLabs text-to-speech helper for slidecast.

Usage: tts.py <voice_id> <model_id> <out.mp3> <text>
Reads the API key from the ELEVENLABS_API_KEY environment variable.
Exits non-zero with a readable message on failure.
"""
import json
import os
import sys
import urllib.error
import urllib.request


def main() -> int:
    if len(sys.argv) < 5:
        print("usage: tts.py <voice_id> <model_id> <out.mp3> <text>", file=sys.stderr)
        return 2
    voice_id, model_id, out_path, text = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4]
    key = os.environ.get("ELEVENLABS_API_KEY", "").strip()
    if not key:
        print("ELEVENLABS_API_KEY is not set", file=sys.stderr)
        return 1

    body = json.dumps(
        {
            "text": text,
            "model_id": model_id,
            "voice_settings": {
                "stability": float(os.environ.get("SLIDECAST_STABILITY", "0.5")),
                "similarity_boost": float(os.environ.get("SLIDECAST_SIMILARITY", "0.75")),
                "style": float(os.environ.get("SLIDECAST_STYLE", "0.0")),
                "use_speaker_boost": True,
            },
        }
    ).encode()

    url = (
        f"https://api.elevenlabs.io/v1/text-to-speech/{voice_id}"
        f"?output_format={os.environ.get('SLIDECAST_FORMAT', 'mp3_44100_128')}"
    )
    req = urllib.request.Request(
        url, data=body, headers={"xi-api-key": key, "Content-Type": "application/json"}
    )
    try:
        with urllib.request.urlopen(req) as resp:
            data = resp.read()
    except urllib.error.HTTPError as exc:
        detail = exc.read().decode(errors="replace")[:400]
        print(f"ElevenLabs HTTP {exc.code}: {detail}", file=sys.stderr)
        return 1
    except urllib.error.URLError as exc:
        print(f"Network error reaching ElevenLabs: {exc.reason}", file=sys.stderr)
        return 1

    with open(out_path, "wb") as fh:
        fh.write(data)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
