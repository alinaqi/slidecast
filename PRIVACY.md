# Privacy Policy

_Last updated: 2026-05-30_

**slidecast** is an open-source Claude Code plugin that runs entirely on your own machine. It has no servers, no backend, no accounts, and no telemetry.

## What we collect

**Nothing.** slidecast does not collect, store, transmit, sell, or share any personal data, usage analytics, or telemetry. The authors of slidecast receive no information about you, your prompts, your decks, or your usage.

## How slidecast works (and what stays local)

- Your slide decks, narration text, generated audio, rendered images, and final videos are created and stored **only on your local machine**, in the folder where you run the plugin.
- The plugin's scripts use the Python standard library, `ffmpeg`, and a local Chrome/Chromium install. None of these phone home to us.

## Third-party services you choose to use

slidecast's video feature requires **text-to-speech from [ElevenLabs](https://elevenlabs.io)**, using **your own API key** that you supply via the `ELEVENLABS_API_KEY` environment variable.

When you build a video:

- The **narration text** for each slide and your chosen **voice/model settings** are sent **directly from your machine to ElevenLabs' API** so it can generate the audio.
- This request goes to ElevenLabs, **not** to us. We never see, proxy, or log it.
- That data is handled under **ElevenLabs' own privacy policy and terms**: <https://elevenlabs.io/privacy> and <https://elevenlabs.io/terms>. Please review them, and avoid putting sensitive or personal information into narration text you don't want sent to ElevenLabs.

Your ElevenLabs API key is read from your environment only. slidecast does not store it, log it, or send it anywhere except to ElevenLabs' API in the authorization header of your own requests.

## Children's privacy

slidecast is a developer tool and is not directed at children. It collects no data from anyone.

## Changes

Any changes to this policy will be committed to this repository, so the git history is the full record.

## Contact

Questions or concerns: open an issue at <https://github.com/alinaqi/slidecast/issues>.
