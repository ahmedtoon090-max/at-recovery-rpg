# AT Recovery RPG — The Eclipse Chronicle v6.0 (`ATP Pomodoro`)

An open-source, zero-shame, clinically grounded **2D/3D Hybrid Dark-Fantasy Recovery & Focus RPG** for **Android, Windows Desktop, Web, and iOS**.

> **Discreet Launcher & Mask:** Installs as **`ATP Pomodoro`** with a 1-tap **Discreet Mask** that transforms the interface into a legitimate Pomodoro focus timer (with PIN & biometric lock).

---

## Highlights (v6.0)

### 1. Five Switchable Realm Themes + Discreet Mask
- **Celestial Eclipse (Default):** iOS 27-inspired translucent Liquid Glass HUD, twilight indigo, molten gold, and arcane emerald.
- **Shadow Monarch:** Electric cyan & abyssal violet `[SYSTEM]` hunter HUD with glowing dungeon gate backdrop.
- **16-Bit Pixel Tavern:** Classic mahogany RPG quest board with crisp Retro-HD pixel hero & evolving companion sprites.
- **Retro CRT Dungeon:** High-contrast dark arcade UI with toggleable GLSL CRT scanline shader & chiptune SFX.
- **Sovereign Dawn:** Minimal OLED black & gold for calm late-night reflection.
- **1-Tap `ATP Pomodoro` Discreet Mask:** Instant switch to a working focus timer.

### 2. Hybrid 2D Animated World + Real Interactive 3D (`flame` + `three_js`)
- **Full-Bleed Animated Citadel (`flame`):** Evolves across 4 painted dark-fantasy architectural tiers, with drifting embers, tappable `+5 G` Ember Wisps, animated hero sprites, and 5 Gold-upgradable Castle Forge structures.
- **7-Tier Interactive 3D Eclipse Core (`three_js`):** Drag-to-orbit evolving 3D core (*Smoldering Ember Seed → Celestial Sovereign Core*) with Breath-Sync mode and 3D Relic Pedestal inspector inside a cross-platform `Safe3DViewport` (with Windows ANGLE `NoToneMapping` guard & graceful 2.5D/GLSL fallback).

### 3. 30 Evidence-Based Recovery & Focus Systems
- **5 Named Shadow Bosses (Crisis Arena):** *Midnight Mirage*, *Boredom Leviathan*, *Stress Wraith*, *Chaser Hydra*, and *Doomscroll Siren* — defeated via ACT Cognitive Defusion, 4-7-8 / Physiological Sigh Breath-Wave surfing, Gollwitzer `IF -> THEN` Counter-Spells (`Rank I–V`), 10-Minute Sovereign Delay Lock, and Somatic micro-quests.
- **Milestone Chronicle Journal:** Guided Milestone Scrolls (Days 7, 14, 21, 30, 45, 60, 75, 90, 120, 180, 365) + daily entries with search, filters, and 1-tap Markdown export.
- **30-Lesson Neuroscience & Dopamine Rewiring Codex** with mastery checks, **Offline Audio Rewiring Player** (6 scripts + 3 synthesized ambient loops: Campfire, Rain, Brown Noise), **Energy-Matched Dopamine Menu + 15s Doomscroll Pause**, **Play-the-Tape-Forward Simulator**, **Flatline Weather Forecaster**, **72-Hour Chaser Shield**, **Perimeter Fortifications & 11 PM Curfew Guardian**, and **HALT-B 5-Orb Radar**.
- **7-Act Playable Story Map** with 2-option moral vignettes, **Zero-Shame Roguelite Campfire** (preserves Citadel, Stats, Relics, Journal & Sovereignty %), and **8-Question Adaptive Onboarding Ritual**.
- **Dual-Mode AI Coach & Local AI Bridge:** 100% free offline CBT/ACT coach + optional BYOK OpenAI-compatible/Ollama endpoint + 1-tap Copy AI Context Snapshot + opt-in Desktop Local AI Bridge (`Documents\ATP-Chronicle-AI-Bridge\`).
- **Zero-Cost Encrypted Cross-Device Sync:** PBKDF2 + AES-256-GCM Private GitHub Gist sync with 1-tap QR pairing (`qr_flutter`), UUID entity-level merge across Android/Windows/Web, optional Supabase adapter (`supabase/schema.sql`), and offline `.atp` backup/restore.

---

## Architecture & Build

- **Stack:** Flutter (explicit `flutter_riverpod` Notifiers, `go_router`, `flame`, `three_js`, `fl_chart`, `flutter_tilt`, `audioplayers`, `sqflite` / `sqflite_common_ffi`, `cryptography`). Zero `build_runner` codegen.
- **Platform Isolation:** `dart:io`, `window_manager`, `sqflite_common_ffi`, and desktop AI Bridge writes live strictly behind conditional imports under `lib/core/platform/` and `lib/core/storage/`.

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release
flutter build windows --release
flutter build web --release
```

## License

MIT License — see [LICENSE](LICENSE).
