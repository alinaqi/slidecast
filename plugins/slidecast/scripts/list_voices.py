#!/usr/bin/env python3
"""List ElevenLabs voices to choose one for narration.

Usage:
  list_voices.py                       # your account voices
  list_voices.py --shared              # shared library (filter with flags)
  list_voices.py --shared --language fr --gender female

Reads ELEVENLABS_API_KEY from the environment. Prints "voice_id | name | accent".
"""
import argparse
import json
import os
import urllib.parse
import urllib.request


def get(url: str, key: str):
    req = urllib.request.Request(url, headers={"xi-api-key": key})
    with urllib.request.urlopen(req) as r:
        return json.load(r)


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--shared", action="store_true", help="search the public shared library")
    ap.add_argument("--language", default="")
    ap.add_argument("--gender", default="")
    ap.add_argument("--accent", default="")
    ap.add_argument("--limit", type=int, default=40)
    a = ap.parse_args()

    key = os.environ.get("ELEVENLABS_API_KEY", "").strip()
    if not key:
        print("ELEVENLABS_API_KEY is not set")
        return 1

    if a.shared:
        q = {"page_size": a.limit}
        if a.language:
            q["language"] = a.language
        if a.gender:
            q["gender"] = a.gender
        if a.accent:
            q["accent"] = a.accent
        data = get("https://api.elevenlabs.io/v1/shared-voices?" + urllib.parse.urlencode(q), key)
        for v in data.get("voices", [])[: a.limit]:
            print(f"{v.get('voice_id')} | {v.get('name')} | accent:{v.get('accent')} | {v.get('descriptive','')}")
    else:
        data = get("https://api.elevenlabs.io/v1/voices", key)
        for v in data.get("voices", []):
            lb = v.get("labels", {}) or {}
            print(f"{v.get('voice_id')} | {v.get('name')} | {lb.get('gender','')} {lb.get('accent','')}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
