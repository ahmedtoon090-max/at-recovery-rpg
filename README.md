# ATP Pomodoro — Gamified Quit-Porn Recovery App (v10.0 QUITTR × Seed Edition)

> **100% Free, Open-Source, Privacy-First Quit-Porn Recovery App** combining the **calm, airy QUITTR × Seed 4-tab layout** with **gamified RPG mechanics** (Interactive 3D Evolving Orb, Urge Boss Panic Modal, Pixel Pets & Gold Armory, 90-Day Brain Rewiring Timeline, Dedicated Relapse Recorder, Milestone Journal, 15-Lesson Science Library, Offline Calm Audio, and 1-Tap `ATP Pomodoro` Discreet Mode).

---

## Key Features (v10.0)

- **Pure Quit-Porn Focus (Zero Habit-Tracker Bloat):** No Habits, Dailies, or To-Do checklists — every screen is built strictly to help you quit porn.
- **3 Flagship Themes Over One Disciplined Layout:**
  - **Custom Retro RPG (Light & Dark):** Cozy 16-bit parchment/twilight plum, crisp `2px` borders, solid offset shadows, and custom pixel art (`assets/theme/`).
  - **Solo Leveling `[SYSTEM]`:** Abyssal obsidian, sharp glowing cyan frames, and Hunter rank titles (`E-Rank → Shadow Monarch`).
  - **Seed Obsidian:** Ultra-calm cosmic black, hairline borders, and ambient stage glow.
  - **1-Tap Discreet Mode (`ATP Pomodoro`):** Turns the entire app into a clean, working 25-minute Pomodoro timer.
- **Exact 4-Tab QUITTR × Seed Architecture:**
  1. **Home:** Minimal top bar, unobstructed interactive **3D Evolving Orb** (`three_js` with Windows `NoToneMapping` guard + 2.5D depth-sorted fallback), big `JetBrains Mono` streak counter, QUITTR **`XX% Rewired`** bar, 4 circular Quick Actions (**Pledge**, **Breathe**, **Relapse**, **Urge Win**), full-width red **Panic Button**, and below-the-fold **72h Chaser Shield** + **Companion & Next Milestone** card.
  2. **Full-Screen Panic Modal:** Switch cleanly between **Boss Battle** (Nano Banana pixel Urge Bosses + 100 HP bar + Loot Chest victory `+75 XP / +40 G`) and **Calm Relief** (3D Orb synced to 4-7-8 breathing) with 4 proven action steps + 10-minute delay lock.
  3. **Progress:** 2×2 Key Metrics, 90-Day Brain Rewiring Timeline, 30-Day Calendar Heatmap, full **Relapse & Close-Call Recorder** (SQLite `relapses` table, zero-shame preservation, Pattern Insights, editable history), and 7-Stage 3D Orb Evolution Gallery.
  4. **Journal:** Top Milestone Shelf (Days `7, 14, 21, 30, 45, 60, 90, 180, 365` granting `+100 XP`), guided 4-prompt editor, mood picker, search/filters, and 1-tap Markdown export.
  5. **Toolkit:** Clean vertical hub list (zero nested sub-tabs) opening focused screens for **Hero Armory & Pixel Pets**, **IF → THEN Counter-Spells**, **15-Lesson Science Library (`+15 XP`)**, **Offline Calm Audio Player** (`soft_rain.wav`, `brown_noise.wav`, `warm_night.wav`), **Offline CBT/ACT AI Coach + BYOK LLM + Copy AI Context**, **PBKDF2 + AES-256-GCM Encrypted GitHub Private Gist Sync + QR Pairing**, and **Appearance/PIN/Discreet Mode**.

---

## Building From Source

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release
flutter build windows --release
flutter build web --release
```

## License

MIT — see [LICENSE](LICENSE).
