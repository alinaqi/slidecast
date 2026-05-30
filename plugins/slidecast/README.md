# slidecast (plugin)

Generate self-contained HTML presentations and convert them into voiced, slide-synced MP4 videos with ElevenLabs. See the [repository README](../../README.md) for full docs.

## Skills
- **create-presentation** — author a branded HTML deck from a topic/outline/document.
- **narrate-to-video** — render + narrate the deck into a synced MP4 (your `ELEVENLABS_API_KEY`).

## Layout
```
slidecast/
├── .claude-plugin/plugin.json
├── skills/
│   ├── create-presentation/SKILL.md
│   └── narrate-to-video/SKILL.md
├── scripts/
│   ├── build_video.sh      # deck.html + narration.json -> mp4
│   ├── tts.py              # ElevenLabs TTS (reads ELEVENLABS_API_KEY)
│   └── list_voices.py      # browse account / shared voices
└── templates/
    ├── deck-template.html  # the reusable, themeable deck
    └── narration.example.json
```

## Requirements
`ELEVENLABS_API_KEY` · ffmpeg/ffprobe · Google Chrome or Chromium · python3.
