import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_icons.dart';
import '../../../core/theme/seed_theme.dart';
import '../../orb/seed_orb_3d.dart';
import '../application/seed_controller.dart';

/// TAB 1 — HOME: Interactive 3D Evolving Orb, live tabular streak counter,
/// unmistakable Panic button, Daily Pledge, and editable daily check-ins.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String? _affirmation;

  Future<void> _addHabitDialog() async {
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: SeedColors.surface,
        title: Text('Add Daily Check-In', style: SeedType.display(18)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'e.g. Read 10 pages before bed'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
          SeedPillButton(
            compact: true,
            label: 'Add',
            onTap: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );
    if (ok == true && ctrl.text.trim().isNotEmpty) {
      await ref.read(seedControllerProvider.notifier).addHabit(ctrl.text.trim());
    }
    ctrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final asyncApp = ref.watch(seedControllerProvider);
    final nowUtc = ref.watch(liveClockProvider).value ?? ref.read(clockProvider).now().toUtc();

    return asyncApp.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => Center(
        child: SeedPillButton(
          label: 'Retry',
          onTap: () => ref.invalidate(seedControllerProvider),
        ),
      ),
      data: (app) {
        final user = app.user;
        final elapsed = user.currentStreak(nowUtc);
        final days = elapsed.inDays;
        final hours = (elapsed.inHours % 24).toString().padLeft(2, '0');
        final mins = (elapsed.inMinutes % 60).toString().padLeft(2, '0');
        final secs = (elapsed.inSeconds % 60).toString().padLeft(2, '0');
        final stage = user.stageAt(nowUtc);
        final nowLocal = nowUtc.toLocal();
        final pledged = user.hasPledgedToday(nowLocal);
        final extraGuard = user.isExtraGuardActive(nowUtc);

        return SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 112),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Minimal Top Bar
                    Row(
                      children: [
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                            decoration: BoxDecoration(
                              color: SeedColors.surface,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: stage.coreColor.withValues(alpha: 0.45)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: stage.coreColor,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    'Stage ${stage.stageNumber} · ${stage.name}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: SeedType.body(12.5, color: SeedColors.textPrimary, weight: FontWeight.w600),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _TopIconButton(
                          tooltip: 'Discreet Pomodoro Mode',
                          icon: SeedIconType.eyeOff,
                          onTap: () => ref.read(seedControllerProvider.notifier).toggleDiscreetMode(),
                        ),
                        const SizedBox(width: 8),
                        _TopIconButton(
                          tooltip: 'Progress & Sync',
                          icon: SeedIconType.settings,
                          onTap: () => context.go('/progress'),
                        ),
                      ],
                    ),
                    if (extraGuard) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: SeedColors.amber.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: SeedColors.amber.withValues(alpha: 0.4)),
                        ),
                        child: Row(
                          children: [
                            const SeedIcon(SeedIconType.shield, size: 16, color: SeedColors.amber),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                '72-Hour Extra Guard active — protect tonight so one slip stays just one.',
                                style: SeedType.body(12.5, color: SeedColors.textPrimary),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),

                    // Centerpiece: Interactive 3D Evolving Orb
                    Center(
                      child: Safe3DOrbViewport(
                        stage: stage,
                        size: 248,
                        onTapOrb: () => setState(() => _affirmation = stage.affirmation),
                      ),
                    ),
                    if (_affirmation != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        _affirmation!,
                        textAlign: TextAlign.center,
                        style: SeedType.body(13, color: stage.coreColor),
                      ),
                    ],
                    const SizedBox(height: 8),

                    // Big Live Streak Timer
                    Text(
                      '$days ${days == 1 ? 'DAY' : 'DAYS'}',
                      textAlign: TextAlign.center,
                      style: SeedType.display(46, weight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$hours : $mins : $secs',
                      textAlign: TextAlign.center,
                      style: SeedType.mono(18, color: SeedColors.textSecondary),
                    ),
                    const SizedBox(height: 18),

                    // Compact 3-Stat Pill Strip
                    Row(
                      children: [
                        Expanded(
                          child: _StatPill(
                            label: 'BEST STREAK',
                            value: '${user.effectiveBestDays(nowUtc)}d',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StatPill(
                            label: 'CLEAN %',
                            value: '${user.cleanPercent(nowUtc)}%',
                            accent: SeedColors.emerald,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StatPill(
                            label: 'HOURS SAVED',
                            value: '${user.hoursSaved(nowUtc).toStringAsFixed(1)}h',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Unmistakable Coral-Red Panic Button
                    SeedPillButton(
                      label: "Panic Button — I'm Having an Urge",
                      color: SeedColors.panicCoral,
                      textColor: SeedColors.textPrimary,
                      leading: const SeedIcon(
                        SeedIconType.shield,
                        size: 18,
                        color: SeedColors.textPrimary,
                      ),
                      onTap: () => context.go('/panic'),
                    ),
                    const SizedBox(height: 20),

                    // Simple Daily Pledge & Editable Check-Ins Card
                    SeedCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 12,
                            runSpacing: 10,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Daily Pledge', style: SeedType.display(17)),
                                  const SizedBox(height: 2),
                                  Text(
                                    pledged
                                        ? 'Committed for today. Stay steady.'
                                        : 'Lock in your commitment for the next 24 hours.',
                                    style: SeedType.body(13),
                                  ),
                                ],
                              ),
                              SeedPillButton(
                                compact: true,
                                label: pledged ? 'Pledged' : 'Pledge Today',
                                outlined: pledged,
                                color: SeedColors.emerald,
                                leading: SeedIcon(
                                  pledged ? SeedIconType.check : SeedIconType.sparkle,
                                  size: 15,
                                  color: pledged ? SeedColors.emerald : SeedColors.bg,
                                ),
                                onTap: pledged
                                    ? null
                                    : () async {
                                        final ok = await ref
                                            .read(seedControllerProvider.notifier)
                                            .pledgeToday();
                                        if (ok && mounted) {
                                          setState(() => _affirmation = 'Pledge sealed for today.');
                                        }
                                      },
                              ),
                            ],
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 14),
                            child: Divider(height: 1),
                          ),
                          Row(
                            children: [
                              Text('DAILY CHECK-INS', style: SeedType.label(11)),
                              const Spacer(),
                              GestureDetector(
                                onTap: _addHabitDialog,
                                child: Row(
                                  children: [
                                    const SeedIcon(SeedIconType.plus, size: 14, color: SeedColors.emerald),
                                    const SizedBox(width: 4),
                                    Text('Add', style: SeedType.body(12.5, color: SeedColors.emerald, weight: FontWeight.w600)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          for (final habit in user.activeHabits)
                            _HabitRow(
                              title: habit.title,
                              done: habit.isDoneOn(nowLocal),
                              onToggle: () => ref
                                  .read(seedControllerProvider.notifier)
                                  .toggleHabit(habit.id),
                              onDelete: () => ref
                                  .read(seedControllerProvider.notifier)
                                  .deleteHabit(habit.id),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TopIconButton extends StatelessWidget {
  const _TopIconButton({
    required this.tooltip,
    required this.icon,
    required this.onTap,
  });

  final String tooltip;
  final SeedIconType icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: SeedPressScale(
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: SeedColors.surface,
            shape: BoxShape.circle,
            border: Border.all(color: SeedColors.border),
          ),
          child: SeedIcon(icon, size: 18, color: SeedColors.textSecondary),
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.label,
    required this.value,
    this.accent = SeedColors.textPrimary,
  });

  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: SeedColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: SeedColors.border),
      ),
      child: Column(
        children: [
          Text(value, style: SeedType.mono(16, color: accent, weight: FontWeight.w700)),
          const SizedBox(height: 3),
          Text(
            label,
            style: SeedType.label(9.5, color: SeedColors.textMuted),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _HabitRow extends StatelessWidget {
  const _HabitRow({
    required this.title,
    required this.done,
    required this.onToggle,
    required this.onDelete,
  });

  final String title;
  final bool done;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          GestureDetector(
            onTap: onToggle,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done ? SeedColors.emerald : Colors.transparent,
                border: Border.all(
                  color: done ? SeedColors.emerald : SeedColors.borderStrong,
                  width: 1.5,
                ),
              ),
              child: done
                  ? const SeedIcon(SeedIconType.check, size: 14, color: SeedColors.bg)
                  : null,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: GestureDetector(
              onTap: onToggle,
              child: Text(
                title,
                style: SeedType.body(
                  14,
                  color: done ? SeedColors.textMuted : SeedColors.textPrimary,
                  weight: FontWeight.w500,
                ),
              ),
            ),
          ),
          GestureDetector(
            onTap: onDelete,
            child: const Padding(
              padding: EdgeInsets.all(4),
              child: SeedIcon(SeedIconType.trash, size: 15, color: SeedColors.textMuted),
            ),
          ),
        ],
      ),
    );
  }
}
