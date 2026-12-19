# ATP Pomodoro — Clean 3D Recovery App (v7.0 Seed Edition)

An ultra-clean, calm, open-source porn-recovery & focus app for **Android, Windows Desktop, Web, and iOS**.

> **Discreet Launcher & Mask:** Installs as **`ATP Pomodoro`** with a 1-tap **Discreet Mask** that transforms the entire app into a clean, working Pomodoro focus timer (plus optional 4-digit PIN & biometric lock).

---

## Core Experience

- **Interactive 3D Evolving Orb (`Safe3DOrbViewport`):** Drag to spin in 3D, tap for a soothing pulse, and watch it evolve across **7 streak stages** (*Seed Spark → First Light → Emerald Pulse → Sapphire Sphere → Amethyst Core → Solar Halo → Celestial Prism*). Powered by `three_js` (with Windows ANGLE `NoToneMapping` guard) and a pure-Flutter **3D Raymarched GLSL Plasma Shader (`assets/shaders/seed_orb.frag`) + 3D depth-sorted orbital rings** fail-safe.
- **4 Simple Tabs:**
  1. **Home:** Interactive 3D Orb, live tabular streak counter (`DAYS` + `HH:MM:SS`), Best Streak / Clean % / Hours Saved, coral-red Panic button, Daily Pledge, and editable daily check-ins.
  2. **Panic:** Breath-synced 3D Orb (4-7-8 breathing), 3-Step Urge Crusher (`100% → 0%`), Play-the-Tape-Forward reality card, 10-Minute Delay Timer, and 100% offline calm ambient audio (**Soft Rain**, **Deep Brown Noise**, **Warm Night Hum**).
  3. **Journal:** Milestone checkpoints (Days `7, 14, 21, 30, 60, 90, 180, 365`), guided entries, search/filter, 1-tap Markdown export, and **Zero-Shame Relapse Reset** (preserves Best Streak, Clean %, Hours Saved & Journal while activating a calm 72-Hour Extra Guard).
  4. **Progress:** 90-Day Brain Rewiring Timeline, 30-Day Calendar Grid, Top Trigger Breakdown, interactive **Preview All 7 3D Orb Stages**, PBKDF2 + AES-256-GCM Encrypted GitHub Private Gist Sync + QR Device Pairing, `.json` Backup/Restore, and 1-tap **Copy AI Summary**.

---

## Build & Verify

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
