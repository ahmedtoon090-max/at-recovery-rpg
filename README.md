# ATP Pomodoro: 16-Bit SNES/GBA Pixel RPG Quit-Porn Recovery App (v11.0)

> **100% Free, Open-Source, Privacy-First Quit-Porn RPG** crafted as an authentic **16-Bit SNES/GBA Pixel RPG** (inspired by *Chrono Trigger* and *Stardew Valley*) with Day (**Daylight Woods**) and Night (**Starlit Camp**) palettes, a **Living 16-Bit Pixel Camp**, **7-Region Overworld Campaign Map**, **Urge Boss Arena with Combos & Retro SFX**, **Global RPG Search (`Ctrl+K`)**, **4 Hero Classes**, **Pet Evolution**, **20 Achievement Trophies**, **20-Lesson Neuroscience Codex**, and **1-Tap `ATP Pomodoro` Discreet Mode**.

---

## Key Features (v11.0)

- **Authentic 16-Bit SNES/GBA Pixel RPG Craft:** Double-beveled JRPG windows (`JrpgWindow`), tactile stepped pixel buttons (`JrpgButton`), segmented HP/XP gauges (`JrpgBar`), and bespoke pixel-grid icons (`PixelIcon`) with zero Material `Icons.` in `lib/features/`.
- **Daylight Woods + Starlit Camp Palettes + 1-Tap `ATP Pomodoro` Stealth:** Switch between warm parchment daylight and midnight starlit camp in one tap, or mask the entire app behind a working 25-minute Pomodoro timer.
- **4 Focused RPG Tabs + Global Search (`Ctrl+K`):**
  1. **CAMP:** Full-width animated **Living 16-Bit Pixel Camp** that visibly upgrades as your streak grows (Campfire -> Timber Watchpost -> Stone Keep -> Twin-Tower Citadel -> Sovereign Castle), animated Hero & evolving Pixel Pet, live streak clock, 2x2 JRPG command box, **HALT Vulnerability Radar & Risk Forecast**, **72h Chaser Shield**, and **Daily Recovery Quests**.
  2. **WORLD:** Interactive **7-Region Overworld Campaign Map (Day 1 to Day 365)** with tappable Milestone Shrines & claimable **Treasure Chests**, 2x2 Key Metrics, 30-day Camp Log Heatmap, and full **Zero-Shame Relapse & Close-Call Recorder** backed by SQLite `relapses` table.
  3. **SCROLLS:** Guided 4-prompt **Milestone Chronicle Scrolls** (Days 7, 14, 21, 30, 45, 60, 90, 120, 180, 365 granting `+100 XP`), mood tags, keyword search/filter, and 1-tap Markdown export.
  4. **GUILD:** Clean Guild Hall menu for **Hero Armory (4 Classes: Paladin/Ranger/Sage/Monk, Pixel Pets evolving at Days 7/30/90, Equippable Gear & Relics, Potions, Custom Rewards)**, **20 Achievement Trophies**, **IF-THEN Counter-Spellbook**, **20-Lesson Neuroscience Codex**, **Offline Calm Audio & 16-Bit SFX**, **Offline CBT/ACT AI Sage + BYOK LLM + Copy AI Context**, **PBKDF2 + AES-256-GCM Encrypted GitHub Private Gist Sync + QR Pairing**, and **PIN/Biometric Lock**.
- **Global RPG Search (`Ctrl+K`):** Instant search across Journal Scrolls, Relapses & Triggers, Overworld Milestones, Science Codex, IF-THEN Spells, Armory Gear/Pets, and Achievement Trophies.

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

MIT. See [LICENSE](LICENSE).
