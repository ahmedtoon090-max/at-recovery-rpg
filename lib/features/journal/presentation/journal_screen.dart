import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_icons.dart';
import '../../../core/theme/seed_theme.dart';
import '../../home/application/seed_controller.dart';
import '../../home/domain/seed_models.dart';

/// TAB 3 — JOURNAL: Milestone Checkpoints (Day 7..365), Clean Guided Entries,
/// Search/Filter, Markdown Export, and Zero-Shame Relapse Reset.
class JournalScreen extends ConsumerStatefulWidget {
  const JournalScreen({super.key});

  @override
  ConsumerState<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends ConsumerState<JournalScreen> {
  String _query = '';
  String _filter = 'all';

  Future<void> _openEntrySheet({int? milestoneDay}) async {
    final howCtrl = TextEditingController();
    final hardCtrl = TextEditingController();
    final workedCtrl = TextEditingController();
    final futureCtrl = TextEditingController();
    var mood = 'Steady';

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: SeedColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.viewInsetsOf(ctx).bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  milestoneDay != null ? 'Day $milestoneDay Milestone' : 'New Daily Note',
                  style: SeedType.display(20),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: howCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: '1. How did I complete this milestone / how was today?',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: hardCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: '2. What were the hardest urges or difficulties?',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: workedCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: '3. What actually worked to keep me clean?',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: futureCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: '4. Note to my future self (optional)',
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final m in ['Strong', 'Steady', 'Struggling'])
                      ChoiceChip(
                        label: Text(m),
                        selected: mood == m,
                        onSelected: (_) => setModal(() => mood = m),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                SeedPillButton(
                  label: 'Save Entry',
                  onTap: () async {
                    await ref.read(seedControllerProvider.notifier).saveJournalEntry(
                          milestoneDay: milestoneDay,
                          howCompleted: howCtrl.text.isEmpty ? 'Stayed present and kept my promise.' : howCtrl.text,
                          hardestMoments: hardCtrl.text.isEmpty ? 'No major urges today.' : hardCtrl.text,
                          whatWorked: workedCtrl.text.isEmpty ? 'Breathing & keeping phone away at night.' : workedCtrl.text,
                          futureNote: futureCtrl.text,
                          mood: mood,
                        );
                    if (ctx.mounted) Navigator.of(ctx).pop();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openZeroShameResetSheet() async {
    var trigger = 'Late Night';
    final noteCtrl = TextEditingController();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: SeedColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.viewInsetsOf(ctx).bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Zero-Shame Reset', style: SeedType.display(20)),
                const SizedBox(height: 6),
                Text(
                  'One slip does not erase your progress. Best Streak, Clean %, Hours Saved, and Journal entries stay permanently.',
                  style: SeedType.body(13.5),
                ),
                const SizedBox(height: 14),
                Text('1. What triggered it?', style: SeedType.display(14)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final t in kCommonTriggers)
                      ChoiceChip(
                        label: Text(t),
                        selected: trigger == t,
                        onSelected: (_) => setModal(() => trigger = t),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: noteCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: '2. Short lesson for next time (optional)',
                  ),
                ),
                const SizedBox(height: 16),
                SeedPillButton(
                  label: 'Reset Timer & Activate 72h Guard',
                  color: SeedColors.amber,
                  onTap: () async {
                    await ref.read(seedControllerProvider.notifier).resetStreakZeroShame(
                          trigger: trigger,
                          note: noteCtrl.text,
                        );
                    if (ctx.mounted) {
                      Navigator.of(ctx).pop();
                      ScaffoldMessenger.of(ctx).showSnackBar(
                        const SnackBar(
                          content: Text('Timer reset gently. 72-Hour Extra Guard is now active.'),
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = ref.watch(seedControllerProvider).value;
    final nowUtc = ref.read(clockProvider).now().toUtc();
    if (app == null) return const Center(child: CircularProgressIndicator());

    final user = app.user;
    final bestDays = user.effectiveBestDays(nowUtc);
    final recordedMilestones = user.activeJournal
        .where((j) => j.milestoneDay != null)
        .map((j) => j.milestoneDay!)
        .toSet();

    final entries = user.activeJournal.where((e) {
      if (_filter == 'milestone' && e.milestoneDay == null) return false;
      if (_filter == 'daily' && e.milestoneDay != null) return false;
      if (_query.trim().isNotEmpty) {
        final q = _query.toLowerCase();
        return e.title.toLowerCase().contains(q) ||
            e.howCompleted.toLowerCase().contains(q) ||
            e.hardestMoments.toLowerCase().contains(q) ||
            e.whatWorked.toLowerCase().contains(q) ||
            e.futureNote.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 112),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Text('Journal', style: SeedType.display(24)),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        SeedPillButton(
                          compact: true,
                          outlined: true,
                          color: SeedColors.textSecondary,
                          label: 'Reset Streak',
                          onTap: _openZeroShameResetSheet,
                        ),
                        SeedPillButton(
                          compact: true,
                          label: '+ Daily Note',
                          onTap: () => _openEntrySheet(),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Milestone Checkpoint Row
                Text('MILESTONE CHECKPOINTS', style: SeedType.label(11)),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final day in kMilestoneDays) ...[
                        _MilestoneChip(
                          day: day,
                          unlocked: bestDays >= day,
                          sealed: recordedMilestones.contains(day),
                          remaining: (day - bestDays).clamp(0, 999),
                          onTap: bestDays >= day ? () => _openEntrySheet(milestoneDay: day) : null,
                        ),
                        const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Search, Filter & Export
                TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: const InputDecoration(
                    hintText: 'Search your notes & tactics...',
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    for (final f in [('all', 'All'), ('milestone', 'Milestones'), ('daily', 'Daily')])
                      ChoiceChip(
                        label: Text(f.$2, style: const TextStyle(fontSize: 12)),
                        selected: _filter == f.$1,
                        onSelected: (_) => setState(() => _filter = f.$1),
                      ),
                    ActionChip(
                      avatar: const SeedIcon(SeedIconType.copy, size: 14, color: SeedColors.emerald),
                      label: const Text('Export Markdown', style: TextStyle(fontSize: 12)),
                      onPressed: () async {
                        final md = user.activeJournal.isEmpty
                            ? '# Recovery Journal\n\nNo entries yet.'
                            : user.activeJournal.map((e) => e.toMarkdown()).join('\n\n---\n\n');
                        await Clipboard.setData(ClipboardData(text: md));
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Journal Markdown copied to clipboard.')),
                          );
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                if (entries.isEmpty)
                  SeedCard(
                    child: Text(
                      'No entries yet. Tap "+ Daily Note" or an unlocked Milestone badge to record what helps you stay clear.',
                      style: SeedType.body(14),
                    ),
                  )
                else
                  for (final entry in entries) ...[
                    SeedCard(
                      padding: const EdgeInsets.all(16),
                      borderColor: entry.milestoneDay != null
                          ? SeedColors.emerald.withValues(alpha: 0.4)
                          : SeedColors.border,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  entry.title,
                                  style: SeedType.display(
                                    15.5,
                                    color: entry.milestoneDay != null
                                        ? SeedColors.emerald
                                        : SeedColors.textPrimary,
                                  ),
                                ),
                              ),
                              Text(
                                '${entry.mood} · ${formatDateKey(entry.createdAtUtc)}',
                                style: SeedType.mono(11, color: SeedColors.textMuted),
                              ),
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: () => ref
                                    .read(seedControllerProvider.notifier)
                                    .deleteJournalEntry(entry.id),
                                child: const SeedIcon(SeedIconType.trash, size: 15, color: SeedColors.textMuted),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(entry.howCompleted, style: SeedType.body(13.5, color: SeedColors.textPrimary)),
                          if (entry.whatWorked.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text('What worked: ${entry.whatWorked}', style: SeedType.body(12.5, color: SeedColors.emerald)),
                          ],
                          if (entry.futureNote.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text('Future self: "${entry.futureNote}"', style: SeedType.body(12.5, color: SeedColors.textSecondary)),
                          ],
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
    );
  }
}

class _MilestoneChip extends StatelessWidget {
  const _MilestoneChip({
    required this.day,
    required this.unlocked,
    required this.sealed,
    required this.remaining,
    required this.onTap,
  });

  final int day;
  final bool unlocked;
  final bool sealed;
  final int remaining;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SeedPressScale(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: unlocked ? SeedColors.emerald.withValues(alpha: 0.14) : SeedColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: unlocked ? SeedColors.emerald.withValues(alpha: 0.55) : SeedColors.border,
          ),
        ),
        child: Column(
          children: [
            Text(
              'Day $day',
              style: SeedType.mono(
                13,
                color: unlocked ? SeedColors.emerald : SeedColors.textMuted,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              sealed ? 'Saved ✓' : (unlocked ? 'Write' : '${remaining}d left'),
              style: SeedType.body(11, color: unlocked ? SeedColors.textPrimary : SeedColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}
