import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_icons.dart';
import '../../../core/theme/v10_theme.dart';
import '../../home/application/recovery_controller.dart';
import '../../home/domain/recovery_models.dart';
import '../../orb/seed_orb_3d.dart';
import 'relapse_sheet.dart';

/// TAB 2: PROGRESS — QUITTR Rewiring Analytics + Full Relapse History & Patterns
/// + 30-Day Heatmap + 7-Stage 3D Orb Evolution Gallery.
class ProgressScreen extends ConsumerStatefulWidget {
  const ProgressScreen({super.key});

  @override
  ConsumerState<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends ConsumerState<ProgressScreen> {
  int _galleryIdx = 0;
  String? _toast;

  void _show(String msg) {
    setState(() => _toast = msg);
    Future<void>.delayed(const Duration(seconds: 3), () {
      if (mounted && _toast == msg) setState(() => _toast = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette p = ref.watch<AppPalette>(appPaletteProvider);
    final session = ref.watch(recoveryControllerProvider).value;
    if (session == null) return const SizedBox.shrink();

    final data = session.data;
    final nowUtc = clock.now().toUtc();
    final days = data.currentDays(nowUtc);
    final history = data.activeRelapses;
    final fmt = DateFormat('MMM d, y · h:mm a');
    final previewStage = kOrbStages[_galleryIdx.clamp(0, kOrbStages.length - 1)];

    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    p.isSystem ? '[PROGRESS & ANALYTICS]' : 'PROGRESS',
                    style: p.heading(20),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Track your 90-day neural rewiring, clean rate, and trigger patterns.',
                    style: p.body(13, color: p.textSecondary),
                  ),

                  if (_toast != null) ...[
                    const SizedBox(height: 12),
                    AppCard(
                      color: p.emerald.withValues(alpha: 0.14),
                      borderColor: p.emerald,
                      padding: const EdgeInsets.all(12),
                      child: Text(_toast!, style: p.body(12.5, weight: FontWeight.w600)),
                    ),
                  ],

                  const SizedBox(height: 18),

                  // 1. KEY METRICS 2x2 GRID
                  Row(
                    children: [
                      Expanded(child: _MetricCard(p: p, label: 'BEST STREAK', value: '${data.effectiveBestDays(nowUtc)}d')),
                      const SizedBox(width: 12),
                      Expanded(child: _MetricCard(p: p, label: 'CLEAN DAYS', value: '${data.cleanPercent(nowUtc)}%')),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _MetricCard(p: p, label: 'HOURS SAVED', value: '${data.hoursReclaimed(nowUtc).toStringAsFixed(1)}h')),
                      const SizedBox(width: 12),
                      Expanded(child: _MetricCard(p: p, label: 'URGES WON', value: '${data.urgesSurvived}')),
                    ],
                  ),

                  const SizedBox(height: 22),

                  // 2. 90-DAY BRAIN REWIRING TIMELINE
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('90-DAY BRAIN REWIRING', style: p.heading(14)),
                        const SizedBox(height: 14),
                        for (final m in kRewiringMilestones)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 44,
                                  padding: const EdgeInsets.symmetric(vertical: 5),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: days >= m.day ? p.emerald : p.surfaceAlt,
                                    borderRadius: BorderRadius.circular(p.isRetro ? 4 : 8),
                                    border: Border.all(color: p.borderSoft),
                                  ),
                                  child: Text(
                                    'D${m.day}',
                                    style: p.mono(
                                      11,
                                      color: days >= m.day ? const Color(0xFF070A12) : p.textSecondary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(m.title, style: p.body(13.5, weight: FontWeight.w700)),
                                      Text(m.detail, style: p.body(12, color: p.textSecondary)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 3. 30-DAY CALENDAR HEATMAP
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('30-DAY CALENDAR', style: p.heading(14)),
                        const SizedBox(height: 12),
                        _CalendarHeatmap(p: p, data: data, nowUtc: nowUtc),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 4. RELAPSE RECORDER & PATTERN INSIGHTS
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text('RELAPSE & PATTERNS', style: p.heading(14)),
                            ),
                            AppButton(
                              label: '+ RECORD',
                              compact: true,
                              color: p.panicCoral,
                              textColor: Colors.white,
                              onTap: () async {
                                final msg = await showRelapseRecorderSheet(context);
                                if (msg != null && mounted) _show(msg);
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            _PatternChip(p: p, label: '#1 Trigger', value: data.topRelapseTrigger()),
                            _PatternChip(p: p, label: 'Danger Window', value: data.mostDangerousHourLabel()),
                            _PatternChip(
                              p: p,
                              label: 'Avg Streak',
                              value: '${data.averageStreakDays(nowUtc).toStringAsFixed(1)}d',
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        if (history.isEmpty)
                          Text(
                            'No relapses or close calls recorded yet. Tap + RECORD anytime for zero-shame pattern tracking.',
                            style: p.body(13, color: p.textSecondary),
                          )
                        else
                          for (final rec in history)
                            Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: p.surfaceAlt,
                                borderRadius: BorderRadius.circular(p.radius),
                                border: Border.all(
                                  color: rec.isFullRelapse ? p.panicCoral : p.amber,
                                  width: 1.4,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: rec.isFullRelapse ? p.panicCoral : p.amber,
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          rec.isFullRelapse ? 'RELAPSE' : 'CLOSE CALL',
                                          style: p.mono(
                                            9.5,
                                            color: rec.isFullRelapse ? Colors.white : const Color(0xFF1F1633),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          fmt.format(rec.timestampUtc.toLocal()),
                                          style: p.body(11.5, color: p.textSecondary, weight: FontWeight.w600),
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: () async {
                                          final msg = await showRelapseRecorderSheet(context, editing: rec);
                                          if (msg != null && mounted) _show(msg);
                                        },
                                        child: AppIcon(AppIconType.edit, size: 16, color: p.accent),
                                      ),
                                      const SizedBox(width: 12),
                                      GestureDetector(
                                        onTap: () => ref
                                            .read(recoveryControllerProvider.notifier)
                                            .deleteRelapse(rec.id),
                                        child: AppIcon(AppIconType.trash, size: 16, color: p.panicCoral),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Before: ${formatDurationCompact(rec.streakSecondsBeforeRelapse)} · ${rec.contextDevice} · ${rec.triggers.join(", ")}',
                                    style: p.body(12, weight: FontWeight.w600),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(rec.note, style: p.body(12, color: p.textSecondary)),
                                ],
                              ),
                            ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 5. 7-STAGE 3D ORB EVOLUTION GALLERY
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('3D ORB EVOLUTION GALLERY', style: p.heading(14)),
                        const SizedBox(height: 4),
                        Text(
                          'Stage ${previewStage.stage}: ${previewStage.name} — ${previewStage.subtitle}',
                          style: p.body(12, color: p.textSecondary),
                        ),
                        const SizedBox(height: 10),
                        Safe3DOrbViewport(stage: previewStage, height: 185),
                        const SizedBox(height: 10),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (var i = 0; i < kOrbStages.length; i++) ...[
                                GestureDetector(
                                  onTap: () => setState(() => _galleryIdx = i),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                                    decoration: BoxDecoration(
                                      color: _galleryIdx == i ? kOrbStages[i].coreColor : p.surfaceAlt,
                                      borderRadius: BorderRadius.circular(p.radius),
                                      border: Border.all(color: p.borderSoft),
                                    ),
                                    child: Text(
                                      'D${kOrbStages[i].minDays}+ ${kOrbStages[i].name}',
                                      style: p.body(
                                        11.5,
                                        color: _galleryIdx == i ? const Color(0xFF070A12) : p.textPrimary,
                                        weight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                              ],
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

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.p, required this.label, required this.value});
  final AppPalette p;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: p.mono(10, color: p.textSecondary)),
          const SizedBox(height: 6),
          Text(value, style: p.mono(22, color: p.textPrimary)),
        ],
      ),
    );
  }
}

class _PatternChip extends StatelessWidget {
  const _PatternChip({required this.p, required this.label, required this.value});
  final AppPalette p;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: p.surfaceAlt,
        borderRadius: BorderRadius.circular(p.radius),
        border: Border.all(color: p.borderSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: p.body(10.5, color: p.textSecondary, weight: FontWeight.w600)),
          const SizedBox(height: 2),
          Text(value, style: p.body(13, weight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _CalendarHeatmap extends StatelessWidget {
  const _CalendarHeatmap({required this.p, required this.data, required this.nowUtc});
  final AppPalette p;
  final RecoveryState data;
  final DateTime nowUtc;

  @override
  Widget build(BuildContext context) {
    final today = nowUtc.toLocal();
    final full = <String>{};
    final close = <String>{};
    for (final r in data.activeRelapses) {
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
          spacing: 6,
          runSpacing: 6,
          children: List.generate(30, (i) {
            final d = today.subtract(Duration(days: 29 - i));
            final key = formatDateKey(d);
            Color fill;
            if (full.contains(key)) {
              fill = p.panicCoral;
            } else if (close.contains(key)) {
              fill = p.amber;
            } else if (!d.isBefore(data.startTimeUtc.toLocal())) {
              fill = p.emerald;
            } else {
              fill = p.surfaceAlt;
            }
            return Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: fill,
                borderRadius: BorderRadius.circular(p.isRetro ? 4 : 6),
                border: Border.all(color: p.borderSoft),
              ),
              child: Text(
                '${d.day}',
                style: p.mono(
                  9.5,
                  color: fill == p.surfaceAlt ? p.textSecondary : const Color(0xFF070A12),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 14,
          children: [
            _DotLegend(p: p, color: p.emerald, label: 'Clean'),
            _DotLegend(p: p, color: p.amber, label: 'Close Call'),
            _DotLegend(p: p, color: p.panicCoral, label: 'Relapse'),
          ],
        ),
      ],
    );
  }
}

class _DotLegend extends StatelessWidget {
  const _DotLegend({required this.p, required this.color, required this.label});
  final AppPalette p;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 10, height: 10, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
          const SizedBox(width: 5),
          Text(label, style: p.body(11.5, color: p.textSecondary)),
        ],
      );
}
