import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_icons.dart';
import '../../../core/theme/v10_theme.dart';
import '../../home/application/recovery_controller.dart';
import '../../home/domain/recovery_models.dart';
import 'toolkit_pages.dart';

/// TAB 4: TOOLKIT — Clean QUITTR/Apple-style vertical hub list (ZERO nested
/// sub-tabs). Each card opens a focused, distraction-free full-screen view.
class ToolkitScreen extends ConsumerWidget {
  const ToolkitScreen({super.key});

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette p = ref.watch<AppPalette>(appPaletteProvider);
    final data = ref.watch(recoveryControllerProvider).value?.data;
    if (data == null) return const SizedBox.shrink();

    final items = [
      (
        icon: AppIconType.coin,
        color: p.gold,
        title: 'Hero Armory & Pixel Pets',
        subtitle: '${data.gold} Gold · ${petById(data.activePetId).name} · Titles & Potions',
        page: const ArmoryPage(),
      ),
      (
        icon: AppIconType.sparkle,
        color: p.accent,
        title: 'IF → THEN Counter-Spells',
        subtitle: '${data.activeSpells.length} active battle plans for Panic Mode',
        page: const SpellsPage(),
      ),
      (
        icon: AppIconType.book,
        color: p.emerald,
        title: 'Science Library (Learn)',
        subtitle: '${data.completedLessonIds.length}/${kScienceLessons.length} neuroscience lessons completed (+15 XP)',
        page: const ScienceLibraryPage(),
      ),
      (
        icon: AppIconType.audio,
        color: p.emerald,
        title: 'Calm Audio Player',
        subtitle: 'Offline Soft Rain, Brown Noise & Warm Night loops',
        page: const CalmAudioPage(),
      ),
      (
        icon: AppIconType.brain,
        color: p.accent,
        title: 'AI Recovery Coach & Bridge',
        subtitle: 'Free offline CBT/ACT Coach, BYOK LLM & Copy AI Context',
        page: const AiCoachPage(),
      ),
      (
        icon: AppIconType.sync,
        color: p.gold,
        title: 'Cross-Device Sync & Backup',
        subtitle: 'AES-256-GCM GitHub Private Gist, QR Pairing & JSON backup',
        page: const SyncBackupPage(),
      ),
      (
        icon: AppIconType.palette,
        color: p.textPrimary,
        title: 'Appearance, Security & Stealth',
        subtitle: 'Theme (${p.mode.shortLabel}), Hero Vow, PIN Lock & ATP Pomodoro',
        page: const AppearanceSecurityPage(),
      ),
    ];

    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    p.isSystem ? '[SYSTEM TOOLKIT]' : 'TOOLKIT',
                    style: p.heading(20),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Everything you need to rewire, stay calm, and customize your sanctuary.',
                    style: p.body(13, color: p.textSecondary),
                  ),
                  const SizedBox(height: 18),
                  for (final item in items) ...[
                    AppCard(
                      padding: const EdgeInsets.all(16),
                      onTap: () => _open(context, item.page),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: item.color.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(p.isRetro ? 6 : 12),
                              border: Border.all(color: item.color.withValues(alpha: 0.4)),
                            ),
                            child: AppIcon(item.icon, size: 20, color: item.color),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.title, style: p.heading(13.5)),
                                const SizedBox(height: 2),
                                Text(item.subtitle, style: p.body(12, color: p.textSecondary)),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          AppIcon(AppIconType.chevronRight, size: 16, color: p.textSecondary),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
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
