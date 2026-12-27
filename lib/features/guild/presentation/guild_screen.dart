import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/pixel_icons.dart';
import '../../../core/theme/snes_rpg_theme.dart';
import '../../home/application/rpg_controller.dart';
import '../../home/domain/rpg_models.dart';
import '../../search/presentation/global_search_modal.dart';
import 'clinical_cbt_pages.dart';
import 'guild_pages.dart';
import 'science_protocols_page.dart';

/// TAB 4: GUILD - Clean JRPG Guild Hall Menu opening 8 focused screens
/// (zero nested sub-tabs, zero SaaS clutter).
class GuildScreen extends ConsumerWidget {
  const GuildScreen({super.key});

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final SnesPalette p = ref.watch<SnesPalette>(snesPaletteProvider);
    final hero = ref.watch(rpgControllerProvider).value?.hero;
    if (hero == null) return const SizedBox.shrink();
    final nowUtc = clock.now().toUtc();
    final earnedTrophies = kTrophies.where((t) => t.isUnlocked(hero, nowUtc)).length;

    final entries = [
      (
        icon: PixelIconType.crown,
        color: p.gold,
        title: 'Hero Armory, Classes & Pets',
        subtitle: '${hero.heroClass.name} | ${hero.gold} G | ${hero.equippedGear.name}',
        page: const ArmoryPage(),
      ),
      (
        icon: PixelIconType.trophy,
        color: p.gold,
        title: 'Achievement Trophy Hall',
        subtitle: '$earnedTrophies / ${kTrophies.length} pixel trophies unlocked',
        page: const TrophiesPage(),
      ),
      (
        icon: PixelIconType.shield,
        color: p.emerald,
        title: 'Recovery Science Lab (TIPP & Armor)',
        subtitle: 'Perimeter Armor ${hero.perimeterArmorPercent}%, DBT TIPP, Vision Crystal & Identity Creed',
        page: const ScienceProtocolsPage(),
      ),
      (
        icon: PixelIconType.brain,
        color: p.emerald,
        title: 'CBT Thought Reframer & ACT Compass',
        subtitle: '5-4-3-2-1 Somatic Grounding, Core Values & ${hero.activeThoughtRecords.length} reframes',
        page: const CbtActToolkitPage(),
      ),
      (
        icon: PixelIconType.quest,
        color: p.cobalt,
        title: 'BPS-5 & Clinical Recovery Check-In',
        subtitle: 'Validated BPS-5 (${hero.activeBpsAssessments.length}) & 6-domain ICD-11/CSBD (${hero.activeClinicalCheckIns.length})',
        page: const ClinicalCheckInPage(),
      ),
      (
        icon: PixelIconType.scroll,
        color: p.emerald,
        title: 'IF-THEN Counter-Spellbook',
        subtitle: '${hero.activeSpells.length} active battle plans for Boss SOS',
        page: const SpellsPage(),
      ),
      (
        icon: PixelIconType.book,
        color: p.cobalt,
        title: 'Neuroscience Codex (20 Lessons)',
        subtitle: '${hero.completedLessonIds.length}/${kScienceLessons.length} lessons completed (+15 XP)',
        page: const ScienceCodexPage(),
      ),
      (
        icon: PixelIconType.audio,
        color: p.emerald,
        title: 'Calm Audio & 16-Bit SFX',
        subtitle: 'Woodland Rain, Brown Noise, Campfire Hum, Retro SFX',
        page: const CalmAudioPage(),
      ),
      (
        icon: PixelIconType.brain,
        color: p.cobalt,
        title: 'AI Sage Coach & Bridge',
        subtitle: 'Free offline CBT/ACT Sage, BYOK LLM, and Copy AI Context',
        page: const AiCoachPage(),
      ),
      (
        icon: PixelIconType.sync,
        color: p.gold,
        title: 'Cross-Device Sync & Backup',
        subtitle: 'AES-256-GCM GitHub Private Gist, QR Pairing, and JSON',
        page: const SyncBackupPage(),
      ),
      (
        icon: PixelIconType.lock,
        color: p.ink,
        title: 'Camp Settings, PIN & Stealth',
        subtitle: 'Day/Night lighting, Hero Vow, 4-Digit PIN, ATP Pomodoro',
        page: const CampSettingsPage(),
      ),
    ];

    return Scaffold(
      backgroundColor: p.ground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 30),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 740),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text('GUILD HALL', style: p.pixel(15))),
                      JrpgButton(
                        label: 'SEARCH',
                        compact: true,
                        outlined: true,
                        icon: PixelIcon(PixelIconType.search, size: 14, color: p.emerald),
                        onTap: () => showGlobalRpgSearch(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Gear up your hero, unlock trophies, study the Codex, and sync your save.',
                    style: p.body(12.5, color: p.inkMuted),
                  ),
                  const SizedBox(height: 14),
                  for (final e in entries) ...[
                    JrpgWindow(
                      padding: const EdgeInsets.all(14),
                      showStuds: false,
                      onTap: () => _open(context, e.page),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: p.panelInset,
                              border: Border.all(color: p.borderInk, width: 2),
                            ),
                            child: PixelIcon(e.icon, size: 20, color: e.color),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(e.title, style: p.pixel(10.5)),
                                const SizedBox(height: 3),
                                Text(e.subtitle, style: p.body(12, color: p.inkMuted)),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          PixelIcon(PixelIconType.chevronRight, size: 16, color: p.inkMuted),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
