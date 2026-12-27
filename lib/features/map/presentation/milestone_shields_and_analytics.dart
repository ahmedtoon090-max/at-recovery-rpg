import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/pixel_icons.dart';
import '../../../core/theme/snes_rpg_theme.dart';
import '../../analytics/domain/jitai_engine.dart';
import '../../analytics/presentation/urge_mood_sheet.dart';
import '../../home/domain/rpg_models.dart';

/// Collectible Pixel Milestone Shields Vault (24h -> 365d) with celebration inspect modal.
class MilestoneShieldsVaultSection extends StatelessWidget {
  const MilestoneShieldsVaultSection({
    super.key,
    required this.p,
    required this.hero,
    required this.nowUtc,
  });

  final SnesPalette p;
  final RpgHeroState hero;
  final DateTime nowUtc;

  void _inspectShield(BuildContext context, MilestoneShieldDef s, bool unlocked, int currentHours) {
    final targetHours = s.days * 24;
    final pct = ((currentHours / targetHours) * 100).clamp(0, 100).round();
    showDialog<void>(
      context: context,
      useRootNavigator: true,
      builder: (ctx) => CallbackShortcuts(
        bindings: <ShortcutActivator, VoidCallback>{
          const SingleActivator(LogicalKeyboardKey.escape): () =>
              Navigator.of(ctx, rootNavigator: true).maybePop(),
        },
        child: Focus(
          autofocus: true,
          child: Dialog(
            backgroundColor: Colors.transparent,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: JrpgWindow(
                accentBorder: unlocked ? p.gold : p.borderMuted,
                padding: const EdgeInsets.all(18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: unlocked ? p.gold : p.panelInset,
                            border: Border.all(color: p.borderInk, width: 2),
                          ),
                          child: PixelIcon(
                            PixelIconType.shield,
                            size: 22,
                            color: unlocked ? const Color(0xFF231810) : p.inkMuted,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(s.rankName.toUpperCase(), style: p.pixel(11.5)),
                              Text(
                                '${s.label} MILESTONE | ${unlocked ? 'UNLOCKED' : '$pct% COMPLETE'}',
                                style: p.mono(10.5, color: unlocked ? p.emerald : p.gold),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    JrpgBar(
                      label: 'PROGRESS',
                      valueText: '$pct%',
                      progress: (currentHours / targetHours).clamp(0.0, 1.0),
                      fillColor: unlocked ? p.emerald : p.gold,
                    ),
                    const SizedBox(height: 12),
                    Text('NEUROSCIENCE & RECOVERY BENEFIT', style: p.pixel(8.5, color: p.gold)),
                    const SizedBox(height: 4),
                    Text(s.motto, style: p.body(13)),
                    const SizedBox(height: 14),
                    JrpgButton(
                      label: 'CLOSE',
                      compact: true,
                      color: unlocked ? p.emerald : p.panelInset,
                      textColor: unlocked ? null : p.ink,
                      onTap: () => Navigator.of(ctx, rootNavigator: true).pop(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentHours = hero.currentStreak(nowUtc).inHours;
    final unlockedCount = kMilestoneShields.where((s) => currentHours >= s.days * 24).length;

    return JrpgWindow(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              PixelIcon(PixelIconType.shield, size: 18, color: p.gold),
              const SizedBox(width: 8),
              Expanded(child: Text('MILESTONE SHIELDS VAULT', style: p.pixel(11.5))),
              Text(
                '$unlockedCount/${kMilestoneShields.length}',
                style: p.mono(11.5, color: p.gold),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Tap any pixel shield (24h to 365d) to inspect your progress and brain recovery benefit.',
            style: p.body(12, color: p.inkMuted),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in kMilestoneShields)
                Builder(
                  builder: (ctx) {
                    final unlocked = currentHours >= s.days * 24;
                    return GestureDetector(
                      onTap: () => _inspectShield(ctx, s, unlocked, currentHours),
                      child: Container(
                        width: 102,
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                        decoration: BoxDecoration(
                          color: unlocked ? p.gold.withValues(alpha: 0.2) : p.panelInset,
                          border: Border.all(
                            color: unlocked ? p.gold : p.borderMuted,
                            width: 2,
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            PixelIcon(
                              PixelIconType.shield,
                              size: 22,
                              color: unlocked ? p.gold : p.inkMuted,
                            ),
                            const SizedBox(height: 5),
                            Text(
                              s.label,
                              style: p.pixel(
                                10.5,
                                color: unlocked ? p.ink : p.inkMuted,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              s.rankName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: p.body(10.5, color: unlocked ? p.emerald : p.inkMuted, weight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Advanced Scientific Analytics Lab:
/// Mood vs Urge Intensity, Time-of-Day Risk, Tactic Effectiveness Leaderboard,
/// and Weekly Clinical Recovery Severity Trend.
class AdvancedAnalyticsLabSection extends ConsumerWidget {
  const AdvancedAnalyticsLabSection({
    super.key,
    required this.p,
    required this.hero,
    required this.nowUtc,
    required this.onAnnounce,
  });

  final SnesPalette p;
  final RpgHeroState hero;
  final DateTime nowUtc;
  final ValueChanged<String> onAnnounce;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final moodStats = JitaiEngine.computeMoodStats(hero);
    final timeCounts = JitaiEngine.timeWindowCounts(hero);
    final tactics = JitaiEngine.computeTacticEffectiveness(hero);
    final clinical = hero.activeClinicalCheckIns;
    final maxTimeCount = timeCounts.values.fold<int>(1, (a, b) => a > b ? a : b);
    final fmt = DateFormat('MMM d');

    return JrpgWindow(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              PixelIcon(PixelIconType.brain, size: 18, color: p.emerald),
              const SizedBox(width: 8),
              Expanded(child: Text('JITAI ANALYTICS LAB', style: p.pixel(11.5))),
              JrpgButton(
                label: '+ EMA LOG',
                compact: true,
                color: p.emerald,
                onTap: () async {
                  final msg = await showUrgeMoodSheet(context);
                  if (msg != null) onAnnounce(msg);
                },
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Evidence-based telemetry from your EMA urge/mood check-ins, boss battles, and weekly clinical scores.',
            style: p.body(12, color: p.inkMuted),
          ),

          const SizedBox(height: 14),
          Text('TACTIC EFFECTIVENESS LEADERBOARD', style: p.pixel(9.5, color: p.gold)),
          const SizedBox(height: 8),
          if (tactics.isEmpty)
            Text(
              'Log an urge/mood check-in or defeat a Boss to rank which recovery tactics drop your urge intensity fastest.',
              style: p.body(12, color: p.inkMuted),
            )
          else
            for (final t in tactics.take(4)) ...[
              JrpgBar(
                label: '${t.tactic} (${t.uses}x | ${t.winRatePct}% win)',
                valueText: '-${t.avgDrop.toStringAsFixed(1)} urge',
                progress: (t.avgDrop / 8.0).clamp(0.1, 1.0),
                fillColor: p.emerald,
              ),
              const SizedBox(height: 8),
            ],

          const SizedBox(height: 10),
          Text('MOOD VS. AVERAGE URGE INTENSITY', style: p.pixel(9.5, color: p.gold)),
          const SizedBox(height: 8),
          if (moodStats.isEmpty)
            Text(
              'No mood check-ins logged yet. Tap + EMA LOG above to map your emotional triggers.',
              style: p.body(12, color: p.inkMuted),
            )
          else
            for (final m in moodStats.take(4)) ...[
              JrpgBar(
                label: '${m.mood} (${m.count} logs)',
                valueText: '${m.avgIntensity.toStringAsFixed(1)}/10',
                progress: (m.avgIntensity / 10.0).clamp(0.0, 1.0),
                fillColor: m.avgIntensity >= 7 ? p.crimson : p.amber,
              ),
              const SizedBox(height: 8),
            ],

          const SizedBox(height: 10),
          Text('TIME-OF-DAY RISK DISTRIBUTION', style: p.pixel(9.5, color: p.gold)),
          const SizedBox(height: 8),
          for (final entry in timeCounts.entries) ...[
            JrpgBar(
              label: entry.key,
              valueText: '${entry.value}',
              progress: entry.value == 0 ? 0.0 : (entry.value / maxTimeCount).clamp(0.08, 1.0),
              fillColor: entry.key.startsWith('Late') ? p.crimson : p.cobalt,
            ),
            const SizedBox(height: 7),
          ],

          const SizedBox(height: 10),
          Text('WEEKLY CLINICAL RECOVERY SEVERITY (0-24)', style: p.pixel(9.5, color: p.gold)),
          const SizedBox(height: 6),
          if (clinical.isEmpty)
            Text(
              'Complete your first 6-question Weekly Clinical Check-In in the GUILD tab to track severity drops over time.',
              style: p.body(12, color: p.inkMuted),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in clinical.take(6))
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                    decoration: BoxDecoration(
                      color: p.panelInset,
                      border: Border.all(
                        color: c.totalScore <= 8
                            ? p.emerald
                            : c.totalScore <= 15
                                ? p.amber
                                : p.crimson,
                        width: 1.8,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(fmt.format(c.timestampUtc.toLocal()), style: p.pixel(8, color: p.inkMuted)),
                        Text(
                          '${c.totalScore}/24 (${c.severityBand})',
                          style: p.mono(11, color: p.ink),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
