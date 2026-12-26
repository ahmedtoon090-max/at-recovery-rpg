import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/pixel_icons.dart';
import '../../../core/theme/snes_rpg_theme.dart';
import '../../home/application/rpg_controller.dart';
import '../../home/domain/rpg_models.dart';
import 'milestone_shields_and_analytics.dart';
import 'pixel_overworld_canvas.dart';
import 'relapse_sheet.dart';

/// TAB 2: WORLD - Interactive 16-Bit Overworld Campaign Map (7 Regions,
/// Day 1 to Day 365, Claimable Milestone Chests & Shrines) + 2x2 Key Metrics +
/// 30-Day Heatmap + Full Relapse Recorder & Pattern Insights.
class OverworldMapScreen extends ConsumerStatefulWidget {
  const OverworldMapScreen({super.key});

  @override
  ConsumerState<OverworldMapScreen> createState() => _OverworldMapScreenState();
}

class _OverworldMapScreenState extends ConsumerState<OverworldMapScreen> {
  String? _banner;

  void _say(String msg) {
    setState(() => _banner = msg);
    Future<void>.delayed(const Duration(seconds: 4), () {
      if (mounted && _banner == msg) setState(() => _banner = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final SnesPalette p = ref.watch<SnesPalette>(snesPaletteProvider);
    final hero = ref.watch(rpgControllerProvider).value?.hero;
    if (hero == null) return const SizedBox.shrink();

    final nowUtc = clock.now().toUtc();
    final days = hero.currentDays(nowUtc);
    final history = hero.activeRelapses;
    final fmt = DateFormat('MMM d, y | h:mm a');
    final ctrl = ref.read(rpgControllerProvider.notifier);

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
                      Expanded(
                        child: Text('OVERWORLD CAMPAIGN', style: p.pixel(15)),
                      ),
                      Text(
                        '${hero.claimedMilestoneDays.length}/${kOverworldMilestones.length} CHESTS',
                        style: p.pixel(9.5, color: p.gold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Travel 7 pixel regions from Day 1 to Day 365. Open unlocked Shrine Chests for Gold and XP.',
                    style: p.body(12.5, color: p.inkMuted),
                  ),

                  if (_banner != null) ...[
                    const SizedBox(height: 10),
                    JrpgWindow(
                      color: p.emerald.withValues(alpha: 0.16),
                      accentBorder: p.emerald,
                      padding: const EdgeInsets.all(12),
                      showStuds: false,
                      child: Text(_banner!, style: p.body(12.5, weight: FontWeight.w700)),
                    ),
                  ],

                  const SizedBox(height: 14),

                  // 0. INTERACTIVE 16-BIT PIXEL OVERWORLD MAP CANVAS
                  PixelOverworldCanvas(
                    hero: hero,
                    nowUtc: nowUtc,
                    onClaimChest: (m) async {
                      final msg = await ctrl.claimOverworldChest(m);
                      _say(msg);
                    },
                  ),

                  const SizedBox(height: 14),

                  // 1. KEY METRICS 2x2
                  Row(
                    children: [
                      Expanded(child: _PixelStatBox(p: p, label: 'BEST STREAK', value: '${hero.effectiveBestDays(nowUtc)}d')),
                      const SizedBox(width: 10),
                      Expanded(child: _PixelStatBox(p: p, label: 'CLEAN RATE', value: '${hero.cleanPercent(nowUtc)}%')),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: _PixelStatBox(p: p, label: 'HOURS SAVED', value: '${hero.hoursReclaimed(nowUtc).toStringAsFixed(1)}h')),
                      const SizedBox(width: 10),
                      Expanded(child: _PixelStatBox(p: p, label: 'URGES WON', value: '${hero.urgesSurvived}')),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // 2. COLLECTIBLE PIXEL MILESTONE SHIELDS VAULT (24h -> 365d)
                  MilestoneShieldsVaultSection(p: p, hero: hero, nowUtc: nowUtc),

                  const SizedBox(height: 16),

                  // 3. ADVANCED JITAI ANALYTICS LAB
                  AdvancedAnalyticsLabSection(
                    p: p,
                    hero: hero,
                    nowUtc: nowUtc,
                    onAnnounce: _say,
                  ),

                  const SizedBox(height: 16),

                  // 4. WINDING 16-BIT OVERWORLD MILESTONE TRAIL
                  JrpgWindow(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('7-REGION MILESTONE MAP', style: p.pixel(11.5)),
                        const SizedBox(height: 12),
                        for (var i = 0; i < kOverworldMilestones.length; i++) ...[
                          _MilestoneShrineTile(
                            p: p,
                            milestone: kOverworldMilestones[i],
                            reached: days >= kOverworldMilestones[i].day,
                            claimed: hero.claimedMilestoneDays.contains(kOverworldMilestones[i].day),
                            isCurrent: days < kOverworldMilestones[i].day &&
                                (i == 0 || days >= kOverworldMilestones[i - 1].day),
                            indentRight: i.isOdd,
                            onClaim: () async {
                              final msg = await ctrl.claimOverworldChest(kOverworldMilestones[i]);
                              _say(msg);
                            },
                            onOpenScroll: () => context.go('/journal'),
                          ),
                          if (i < kOverworldMilestones.length - 1)
                            Center(
                              child: Container(
                                width: 4,
                                height: 14,
                                color: days >= kOverworldMilestones[i].day
                                    ? p.emerald
                                    : p.borderMuted,
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // 3. 30-DAY HEATMAP
                  JrpgWindow(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('30-DAY CAMP LOG', style: p.pixel(11.5)),
                        const SizedBox(height: 10),
                        _HeatmapGrid(p: p, hero: hero, nowUtc: nowUtc),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // 4. RELAPSE RECORDER & PATTERN INSIGHTS
                  JrpgWindow(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(child: Text('RELAPSE & PATTERNS', style: p.pixel(11.5))),
                            JrpgButton(
                              label: '+ LOG SLIP',
                              compact: true,
                              color: p.crimson,
                              textColor: Colors.white,
                              onTap: () async {
                                final msg = await showRelapseRecorderSheet(context);
                                if (msg != null && mounted) _say(msg);
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _InsightBox(p: p, label: 'TOP TRIGGER', value: hero.topRelapseTrigger()),
                            _InsightBox(p: p, label: 'DANGER HOUR', value: hero.mostDangerousHourLabel()),
                            _InsightBox(
                              p: p,
                              label: 'AVG STREAK',
                              value: '${hero.averageStreakDays(nowUtc).toStringAsFixed(1)}d',
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        if (history.isEmpty)
                          Text(
                            'No relapses or close calls recorded yet. Tap + LOG SLIP anytime for zero-shame pattern tracking.',
                            style: p.body(12.5, color: p.inkMuted),
                          )
                        else
                          for (final rec in history)
                            Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: p.panelInset,
                                border: Border.all(
                                  color: rec.isFullRelapse ? p.crimson : p.amber,
                                  width: 2,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                        color: rec.isFullRelapse ? p.crimson : p.amber,
                                        child: Text(
                                          rec.isFullRelapse ? 'RELAPSE' : 'CLOSE CALL',
                                          style: p.pixel(
                                            8,
                                            color: rec.isFullRelapse ? Colors.white : const Color(0xFF231810),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          fmt.format(rec.timestampUtc.toLocal()),
                                          style: p.body(11, color: p.inkMuted, weight: FontWeight.w600),
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: () async {
                                          final msg = await showRelapseRecorderSheet(context, editing: rec);
                                          if (msg != null && mounted) _say(msg);
                                        },
                                        child: PixelIcon(PixelIconType.edit, size: 16, color: p.emerald),
                                      ),
                                      const SizedBox(width: 12),
                                      GestureDetector(
                                        onTap: () => ctrl.deleteRelapse(rec.id),
                                        child: PixelIcon(PixelIconType.trash, size: 16, color: p.crimson),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Before: ${formatDurationCompact(rec.streakSecondsBeforeRelapse)} | ${rec.contextDevice} | ${rec.triggers.join(", ")}',
                                    style: p.body(12, weight: FontWeight.w700),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(rec.note, style: p.body(12, color: p.inkMuted)),
                                ],
                              ),
                            ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MilestoneShrineTile extends StatelessWidget {
  const _MilestoneShrineTile({
    required this.p,
    required this.milestone,
    required this.reached,
    required this.claimed,
    required this.isCurrent,
    required this.indentRight,
    required this.onClaim,
    required this.onOpenScroll,
  });

  final SnesPalette p;
  final OverworldMilestoneDef milestone;
  final bool reached;
  final bool claimed;
  final bool isCurrent;
  final bool indentRight;
  final VoidCallback onClaim;
  final VoidCallback onOpenScroll;

  @override
  Widget build(BuildContext context) {
    final borderCol = isCurrent
        ? p.gold
        : reached
            ? p.emerald
            : p.borderMuted;

    return Padding(
      padding: EdgeInsets.only(
        left: indentRight ? 18 : 0,
        right: indentRight ? 0 : 18,
      ),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: reached ? p.emerald.withValues(alpha: 0.12) : p.panelInset,
          border: Border.all(color: borderCol, width: 2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                  color: reached ? p.emerald : p.borderMuted,
                  child: Text(
                    'DAY ${milestone.day}',
                    style: p.pixel(
                      8.5,
                      color: reached ? (p.isNight ? const Color(0xFF0A1014) : Colors.white) : p.ink,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    milestone.shrineName,
                    style: p.pixel(10, color: p.ink),
                  ),
                ),
                if (isCurrent)
                  Text('NEXT', style: p.pixel(8.5, color: p.gold)),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              '${milestone.region} | Unlocks ${milestone.campTierLabel}',
              style: p.body(11, color: p.gold, weight: FontWeight.w700),
            ),
            const SizedBox(height: 3),
            Text(milestone.brainChange, style: p.body(12, color: p.inkMuted)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (reached && !claimed)
                  JrpgButton(
                    label: 'OPEN CHEST (+${milestone.chestGold}G)',
                    compact: true,
                    color: p.gold,
                    textColor: const Color(0xFF231810),
                    onTap: onClaim,
                  )
                else if (claimed)
                  Text('CHEST CLAIMED', style: p.pixel(8.5, color: p.emerald))
                else
                  Text(
                    'CHEST: +${milestone.chestXp} XP, +${milestone.chestGold} G',
                    style: p.mono(10.5, color: p.inkMuted),
                  ),
                if (kMilestoneScrollDays.contains(milestone.day))
                  GestureDetector(
                    onTap: onOpenScroll,
                    child: Text('SCROLL ->', style: p.pixel(8.5, color: p.cobalt)),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PixelStatBox extends StatelessWidget {
  const _PixelStatBox({required this.p, required this.label, required this.value});
  final SnesPalette p;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return JrpgWindow(
      padding: const EdgeInsets.all(14),
      showStuds: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: p.pixel(8.5, color: p.inkMuted)),
          const SizedBox(height: 5),
          Text(value, style: p.mono(20, color: p.ink)),
        ],
      ),
    );
  }
}

class _InsightBox extends StatelessWidget {
  const _InsightBox({required this.p, required this.label, required this.value});
  final SnesPalette p;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: p.panelInset,
        border: Border.all(color: p.borderMuted, width: 1.6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: p.pixel(8, color: p.inkMuted)),
          const SizedBox(height: 2),
          Text(value, style: p.body(12.5, weight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _HeatmapGrid extends StatelessWidget {
  const _HeatmapGrid({required this.p, required this.hero, required this.nowUtc});
  final SnesPalette p;
  final RpgHeroState hero;
  final DateTime nowUtc;

  @override
  Widget build(BuildContext context) {
    final today = nowUtc.toLocal();
    final full = <String>{};
    final close = <String>{};
    for (final r in hero.activeRelapses) {
      final k = formatDateKey(r.timestampUtc);
      if (r.isFullRelapse) {
        full.add(k);
      } else {
        close.add(k);
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 5,
          runSpacing: 5,
          children: List.generate(30, (i) {
            final d = today.subtract(Duration(days: 29 - i));
            final key = formatDateKey(d);
            Color fill;
            if (full.contains(key)) {
              fill = p.crimson;
            } else if (close.contains(key)) {
              fill = p.amber;
            } else if (!d.isBefore(hero.startTimeUtc.toLocal())) {
              fill = p.emerald;
            } else {
              fill = p.panelInset;
            }
            return Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: fill,
                border: Border.all(color: p.borderInk, width: 1.4),
              ),
              child: Text(
                '${d.day}',
                style: p.mono(
                  9.5,
                  color: fill == p.panelInset ? p.inkMuted : Colors.white,
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 14,
          children: [
            _HeatLegend(p: p, color: p.emerald, label: 'Clean'),
            _HeatLegend(p: p, color: p.amber, label: 'Close Call'),
            _HeatLegend(p: p, color: p.crimson, label: 'Relapse'),
          ],
        ),
      ],
    );
  }
}

class _HeatLegend extends StatelessWidget {
  const _HeatLegend({required this.p, required this.color, required this.label});
  final SnesPalette p;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 10, height: 10, color: color),
          const SizedBox(width: 5),
          Text(label, style: p.body(11.5, color: p.inkMuted)),
        ],
      );
}
