import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme_engine.dart';
import '../../../core/theme/rpg_sigils.dart';
import '../../../core/theme/rpg_widgets.dart';
import '../../sanctuary/application/app_providers.dart';
import '../../sanctuary/application/recovery_controller.dart';
import '../../sanctuary/domain/recovery_models.dart';

/// Guided Milestone Scrolls (Day 7..365) + Daily Chronicle Journal with search,
/// filters, and 1-tap Markdown export.
class MilestoneChronicleSection extends ConsumerStatefulWidget {
  const MilestoneChronicleSection({super.key});

  @override
  ConsumerState<MilestoneChronicleSection> createState() =>
      _MilestoneChronicleSectionState();
}

class _MilestoneChronicleSectionState
    extends ConsumerState<MilestoneChronicleSection> {
  String _filter = 'all';
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final app = ref.watch(recoveryProvider).value;
    final theme = ref.watch(activeThemeSpecProvider);
    if (app == null) return const SizedBox.shrink();

    final nowUtc = ref.read(clockProvider).now().toUtc();
    final state = app.streakState;
    final nextMilestone = state.nextUnlockedMilestoneScrollDay(nowUtc);
    final entries = state.activeMilestoneEntries.where((e) {
      if (_filter != 'all' && e.entryType != _filter) return false;
      if (_query.trim().isNotEmpty) {
        final q = _query.toLowerCase();
        return e.displayTitle.toLowerCase().contains(q) ||
            e.howCompleted.toLowerCase().contains(q) ||
            e.hardestMoments.toLowerCase().contains(q) ||
            e.whatWorked.toLowerCase().contains(q) ||
            e.futureMessage.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (nextMilestone != null) ...[
          OrnateRpgFrame(
            accentColor: theme.gold,
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                RpgSigil(RpgSigilType.crown, size: 24, color: theme.gold, glow: true),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'DAY $nextMilestone MILESTONE SCROLL UNLOCKED',
                        style: theme.displayStyle(size: 13, color: theme.gold),
                      ),
                      Text(
                        'Seal your tactics & message to future self (+55 XP · +25 G).',
                        style: TextStyle(fontSize: 12, color: theme.textSecondary),
                      ),
                    ],
                  ),
                ),
                RpgBevelButton(
                  compact: true,
                  variant: RpgButtonVariant.gold,
                  sigil: RpgSigilType.journalQuill,
                  label: 'Seal',
                  onPressed: () => _openComposer(context, milestoneDay: nextMilestone),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        OrnateRpgFrame(
          accentColor: theme.primary,
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  RpgSigil(RpgSigilType.journalQuill, size: 18, color: theme.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      theme.formatSystemTitle('MILESTONE CHRONICLE JOURNAL'),
                      style: theme.displayStyle(size: 14, color: theme.textPrimary),
                    ),
                  ),
                  RpgBevelButton(
                    compact: true,
                    variant: RpgButtonVariant.emerald,
                    sigil: RpgSigilType.add,
                    label: 'New Scroll',
                    onPressed: () => _openComposer(context),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: const InputDecoration(
                  hintText: 'Search scrolls, tactics, or future messages...',
                  isDense: true,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  for (final f in [
                    ('all', 'All'),
                    ('milestone', 'Milestones'),
                    ('daily', 'Daily'),
                    ('campfire', 'Campfire'),
                  ])
                    ChoiceChip(
                      label: Text(f.$2, style: const TextStyle(fontSize: 11)),
                      selected: _filter == f.$1,
                      onSelected: (_) => setState(() => _filter = f.$1),
                    ),
                  ActionChip(
                    avatar: RpgSigil(RpgSigilType.copyScroll, size: 14, color: theme.gold),
                    label: const Text('Export Markdown', style: TextStyle(fontSize: 11)),
                    onPressed: () async {
                      final md = state.activeMilestoneEntries.isEmpty
                          ? '# Milestone Chronicle Journal\n\nNo entries recorded yet.'
                          : state.activeMilestoneEntries.map((e) => e.toMarkdown()).join('\n---\n');
                      await Clipboard.setData(ClipboardData(text: md));
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Chronicle Markdown copied to clipboard.')),
                        );
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (entries.isEmpty)
                Text(
                  'No scrolls yet. Seal a Daily Chronicle or Milestone Scroll (Days 7, 14, 21, 30, 45, 60, 75, 90+) to build your playbook.',
                  style: TextStyle(fontSize: 12.5, color: theme.textSecondary),
                )
              else
                for (final entry in entries.take(12)) ...[
                  _ScrollEntryCard(
                    entry: entry,
                    theme: theme,
                    onDelete: () => ref
                        .read(recoveryProvider.notifier)
                        .softDeleteMilestoneEntry(entry.id),
                  ),
                  const SizedBox(height: 8),
                ],
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _openComposer(BuildContext context, {int? milestoneDay}) async {
    final howCtrl = TextEditingController();
    final hardCtrl = TextEditingController();
    final workedCtrl = TextEditingController();
    final futureCtrl = TextEditingController();
    var entryType = milestoneDay != null ? 'milestone' : 'daily';
    var selectedMilestone = milestoneDay;
    var mood = 'Steady';
    var energy = 3;
    var urgePeak = 4;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.twilightDeep,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Padding(
          padding: EdgeInsets.fromLTRB(
            18,
            18,
            18,
            MediaQuery.viewInsetsOf(ctx).bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  selectedMilestone != null
                      ? 'Seal Day $selectedMilestone Milestone Scroll'
                      : 'Seal Chronicle Scroll',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.moltenGold,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    ChoiceChip(
                      label: const Text('Daily'),
                      selected: entryType == 'daily',
                      onSelected: (_) => setModal(() {
                        entryType = 'daily';
                        selectedMilestone = null;
                      }),
                    ),
                    for (final d in kMilestoneScrollDays.take(6))
                      ChoiceChip(
                        label: Text('Day $d'),
                        selected: selectedMilestone == d,
                        onSelected: (_) => setModal(() {
                          entryType = 'milestone';
                          selectedMilestone = d;
                        }),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: howCtrl,
                  decoration: const InputDecoration(
                    labelText: '1. How did I complete this milestone / day?',
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: hardCtrl,
                  decoration: const InputDecoration(
                    labelText: '2. Hardest urges, moments, or difficulties?',
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: workedCtrl,
                  decoration: const InputDecoration(
                    labelText: '3. Which spells, habits, or tactics actually worked?',
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: futureCtrl,
                  decoration: const InputDecoration(
                    labelText: '4. Message / warning to my future self',
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: mood,
                        decoration: const InputDecoration(labelText: 'Mood', isDense: true),
                        items: const ['Steady', 'Focused', 'Restless', 'Grateful', 'Flatline']
                            .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                            .toList(),
                        onChanged: (v) => setModal(() => mood = v ?? 'Steady'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Energy: $energy/5 · Peak Urge: $urgePeak/10',
                              style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                          Slider(
                            value: urgePeak.toDouble(),
                            min: 1,
                            max: 10,
                            divisions: 9,
                            onChanged: (v) => setModal(() => urgePeak = v.round()),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                RpgBevelButton(
                  variant: RpgButtonVariant.gold,
                  sigil: RpgSigilType.journalQuill,
                  label: 'Seal Chronicle Scroll',
                  onPressed: () async {
                    await ref.read(recoveryProvider.notifier).saveMilestoneJournalEntry(
                          entryType: entryType,
                          milestoneDay: selectedMilestone,
                          howCompleted: howCtrl.text.isEmpty ? 'Held the line with steady focus.' : howCtrl.text,
                          hardestMoments: hardCtrl.text.isEmpty ? 'Brief evening impulse wave.' : hardCtrl.text,
                          whatWorked: workedCtrl.text.isEmpty ? 'Breath-wave + physical reset.' : workedCtrl.text,
                          futureMessage: futureCtrl.text.isEmpty ? 'Do not trade sovereignty for 30 seconds of noise.' : futureCtrl.text,
                          mood: mood,
                          energyLevel: energy,
                          urgePeak: urgePeak,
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
}

class _ScrollEntryCard extends StatelessWidget {
  const _ScrollEntryCard({
    required this.entry,
    required this.theme,
    required this.onDelete,
  });

  final MilestoneJournalEntry entry;
  final RpgThemeSpec theme;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final isMilestone = entry.milestoneDay != null;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.bgVoid.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(theme.isPixel ? 4 : 14),
        border: Border.all(
          color: (isMilestone ? theme.gold : theme.primary).withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              RpgSigil(
                isMilestone ? RpgSigilType.crown : RpgSigilType.journalQuill,
                size: 16,
                color: isMilestone ? theme.gold : theme.primary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  entry.displayTitle,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: isMilestone ? theme.gold : theme.textPrimary,
                  ),
                ),
              ),
              Text(
                '${entry.mood} · Urge ${entry.urgePeak}/10',
                style: theme.monoStyle(size: 10, color: theme.textSecondary),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: onDelete,
                child: RpgSigil(RpgSigilType.deleteTrash, size: 15, color: theme.textSecondary),
              ),
            ],
          ),
          if (entry.howCompleted.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text('Completed: ${entry.howCompleted}', style: TextStyle(fontSize: 12, color: theme.textPrimary)),
          ],
          if (entry.whatWorked.isNotEmpty)
            Text('Worked: ${entry.whatWorked}', style: TextStyle(fontSize: 11.5, color: theme.primary)),
          if (entry.futureMessage.isNotEmpty)
            Text('To Future Self: "${entry.futureMessage}"', style: TextStyle(fontSize: 11.5, color: theme.gold, fontStyle: FontStyle.italic)),
        ],
      ),
    );
  }
}
