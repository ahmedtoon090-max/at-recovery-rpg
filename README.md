# ATP Pomodoro — Gamified Quit-Porn Recovery RPG (v9.0)

> **100% Free, Open-Source, Privacy-First Quit-Porn RPG** with a custom **16-Bit Retro RPG Theme**, **Solo Leveling `[SYSTEM]`** dark-cyan toggle, **Interactive 3D Rewiring Orb**, **Dedicated Relapse Recorder**, **Urge Boss Battles**, **Milestone Journal**, and **1-Tap Discreet Pomodoro Mask (`ATP Pomodoro`)**.

---

## Highlights (v9.0 Clean Slate)

- **Pure Gamified Quit-Porn Focus (Zero Task-Tracker Bloat):** Built exclusively for porn recovery — no generic Habits, Dailies, or To-Do checklists.
- **Custom 16-Bit Retro RPG Theme + 3 Switchable Modes:**
  - **Retro Guild Light (Default):** Warm parchment-lavender canvas, Royal Plum pixel banner, crisp `2px` borders, hard retro offset shadows, and custom 16-bit pixel artwork (`assets/theme/`).
  - **Retro Tavern Dark:** Cozy dark twilight plum & torchlight gold.
  - **Solo Leveling `[SYSTEM]`:** Abyssal obsidian, sharp cyan `[SYSTEM]` borders, and Hunter rank titles (`E-Rank Hunter → Shadow Monarch`).
  - **1-Tap Discreet Mode (`ATP Pomodoro`):** Instantly turns the entire app into a working 25-minute Pomodoro timer.
- **5 Focused Tabs:**
  1. **Home:** Pixel Hero + animated Pixel Pet banner, HP/XP/Gold bars, live `JetBrains Mono` Clean Streak timer, side-by-side **Panic Boss SOS** & **Record Relapse** buttons, **Daily Clean Pledge (`+30 XP / +20 G`)**, **+ Survived an Urge (`+25 XP / +15 G`)**, and automatic **72h Chaser Shield** banner.
  2. **Boss SOS:** Classic 16-bit SNES/GBA Urge Boss Arena (*Shadow Mirage*, *Void Slime King*, *Crimson Storm Wraith*) with 4 proven moves (**4-7-8 Breathe**, **Play the Tape**, **If-Then Spell**, **Physical Reset**), 10-minute Urge Delay timer, Loot Chest victory (`+75 XP / +40 G`), and inline If-Then Spellbook.
  3. **Relapse Recorder:** Dedicated zero-shame Relapse & Close-Call logger (editable date/time, multi-select triggers, context, lesson note) backed by SQLite `relapses` table. Full relapses reset the streak (`-25 HP`) and activate the 72h Chaser Shield while preserving your Level, Gold, Pets, Titles, Best Streak, and Journal. Includes full editable history, Pattern Insights (#1 Trigger, Danger Hour, Clean %, Avg Streak), and a 30-day calendar grid.
  4. **Milestone Journal:** Guided 4-prompt Milestone Scrolls for Days `7, 14, 21, 30, 45, 60, 90, 180, 365` (`+100 XP`) + Daily reflections, mood tags, search/filters, and 1-tap Markdown export.
  5. **Rewards & 3D Orb:** Pixel Pet Shop (*Ember Fox*, *Shield Owl*, *Emerald Drake*), Hero Titles, Health Potions, Custom Real-Life Rewards, interactive **3D Rewiring Orb** (`three_js` with Windows `NoToneMapping` guard + 7-stage previewer + 90-day timeline), **PBKDF2 + AES-256-GCM Encrypted GitHub Private Gist Sync + 1-Tap QR Pairing**, JSON backup/restore, 1-tap AI Summary export, and 4-digit PIN/Biometric lock.

---

## Asset Pipeline (`tool/generate_with_nano_banana.py`)

Theme artwork lives in `assets/theme/`. You can regenerate or customize the 16-bit pixel assets anytime with your own Google Gemini API key (`GEMINI_API_KEY` or `GOOGLE_API_KEY`):

```bash
python tool/generate_with_nano_banana.py
```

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
