# PawGuide 🐾

**Wherever you feel lost, Mira guides the way.**

PawGuide is a hackathon iOS app for Mira, a robot guide dog (Unitree Go2) that helps travelers find their way through airports. Book Mira before you arrive, or scan the QR code on an available robot on the spot, tell her where you want to go, and follow her.

## App structure

Instagram-style tab bar:

| Tab | What it does |
|---|---|
| **Book** (home) | Landing page with the full advance-booking flow: airport → arrival details → meeting point → support journey → assistance preferences → review → confirmation |
| **Mira** (center button) | AI chat with Mira — talk or type. Active once a robot is connected. Live Claude-powered personality with mission phases (onboarding → en route → arrival), spoken replies |
| **Scan** | Camera QR scanner to connect to a Mira at the airport (`https://pawguide.app/mira/<robot-id>`), with a demo-connect fallback for the simulator |

Starting guidance opens a full-screen fake navigation view (animated route, remaining time/distance) and an arrival screen with continue options.

## Mira's brain

The chat personality is ported from the **K9-PO-Identidy** project: Claude (`claude-opus-5`) with structured JSON replies (`speech` / `action` / `destination_id`) and a mission-status note injected each turn. Voice output uses OpenAI TTS ("nova"), falling back to the built-in iOS voice.

⚠️ **API keys are not in this repo.** `PawGuide/Services/MiraBrain/MiraConfig.swift` is gitignored — on a fresh clone, copy `MiraConfig.template.swift` from the repo root to that path and fill in your Anthropic and OpenAI keys (or set `ANTHROPIC_API_KEY` / `OPENAI_API_KEY` in the Xcode scheme). Without keys, the chat falls back to an offline keyword-matching demo brain — the whole app works offline.

## Building

Open `PawGuide.xcodeproj` in Xcode 16+ and run (iOS 17+). Or from the CLI:

```sh
xcodebuild -project PawGuide.xcodeproj -target PawGuide -sdk iphonesimulator -configuration Debug build CODE_SIGNING_ALLOWED=NO
```

Camera scanning and speech recognition need a real device; the scanner and chat include demo buttons for the simulator.
