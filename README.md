# slidecast

Turn any topic into a polished **HTML slide deck** — then narrate it into a **slide-synced MP4 video** with [ElevenLabs](https://elevenlabs.io) text-to-speech. A [Claude Code](https://code.claude.com) plugin.

> Ask Claude: *"make a presentation about X"* → get a self-contained `.html` deck.
> Ask: *"turn it into a narrated video"* → get an `.mp4` with a voiceover, each slide timed to its narration.

**Bring your own ElevenLabs API key.** slidecast never bundles credentials — TTS runs on your account.

---

## What you get

- **`create-presentation`** — generates a clean, branded, self-contained HTML deck (16:9, keyboard-navigable, themeable accent colour, optional dimmed logo watermark).
- **`narrate-to-video`** — renders each slide headless, generates per-slide narration via ElevenLabs, and stitches a synced MP4 with ffmpeg. Idempotent and re-runnable.

Both are model-invoked skills — just describe what you want.

## Requirements

| Tool | Why | Install |
|---|---|---|
| `ELEVENLABS_API_KEY` | text-to-speech (your account) | https://elevenlabs.io → Profile → API Keys |
| `ffmpeg` + `ffprobe` | audio/video assembly | `brew install ffmpeg` · `apt install ffmpeg` |
| Google Chrome / Chromium | headless slide rendering | any recent build (auto-detected; or set `CHROME_BIN`) |
| `python3` | helper scripts (stdlib only) | preinstalled on macOS/Linux |

## Install

```text
/plugin marketplace add your-org/slidecast
/plugin install slidecast@slidecast
```

Then export your key in the session (or your shell profile):

```text
! export ELEVENLABS_API_KEY=sk_your_key_here
```

## Use

```text
> Create a 10-slide presentation about our Q3 roadmap, dark theme, accent #6366f1.
  …Claude writes roadmap.html

> Now make it into a narrated video with a calm female voice.
  …Claude writes narration.json, picks a voice, runs the build → roadmap.mp4
```

The MP4 lands next to the deck. Re-running after small edits only regenerates what changed.

## Local development

Test without installing:

```bash
git clone https://github.com/your-org/slidecast
claude --plugin-dir ./slidecast/plugins/slidecast
```

Validate before publishing:

```bash
claude plugin validate ./plugins/slidecast
```

## How it works

1. The deck is one HTML file with a tiny slide engine: `#N` jumps to slide N; `?render=1` hides the nav chrome (used for clean frames); arrow keys navigate.
2. `build_video.sh` reads `narration.json` (one `{slide, text}` per slide), calls ElevenLabs per segment, screenshots each slide via headless Chrome, builds a per-slide ffmpeg clip held for the audio's duration (+ a short tail), and concatenates them.
3. Everything is reusable: edit `narration.json` and re-run; nothing is hard-coded.

## Tuning (env vars)

| Var | Default | Effect |
|---|---|---|
| `SLIDECAST_TAIL` | `0.6` | seconds of silence held after each line |
| `SLIDECAST_WIDTH` / `SLIDECAST_HEIGHT` | `1920` / `1080` | output resolution |
| `SLIDECAST_FORCE` | `0` | `1` = regenerate all audio/renders |
| `SLIDECAST_STABILITY` / `SLIDECAST_SIMILARITY` / `SLIDECAST_STYLE` | `0.5` / `0.75` / `0.0` | ElevenLabs voice settings |
| `CHROME_BIN` | auto | explicit Chrome/Chromium path |

## License

MIT — see [LICENSE](./LICENSE).
