import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/retro_icons.dart';
import '../../../core/theme/retro_theme.dart';
import '../../home/application/guild_controller.dart';
import '../../home/domain/quit_porn_models.dart';

/// TAB 4: JOURNAL — Guided Milestone Chronicle Scrolls (Day 7, 14, 21, 30, 45,
/// 60, 90, 180, 365 granting +100 XP) + Daily Reflections, Search, Filters &
/// 1-Tap Markdown Export.
class JournalScreen extends ConsumerStatefulWidget {
  const JournalScreen({super.key});

  @override
  ConsumerState<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends ConsumerState<JournalScreen> {
  static const _moods = ['Strong', 'Calm', 'Grateful', 'Tested', 'Focused'];

  int? _selectedMilestoneDay;
  String _mood = 'Strong';
  String _search = '';
  bool _milestonesOnly = false;
  String? _statusMsg;

  final _howCtrl = TextEditingController();
  final _diffCtrl = TextEditingController();
  final _workedCtrl = TextEditingController();
  final _futureCtrl = TextEditingController();

  @override
  void dispose() {
    _howCtrl.dispose();
    _diffCtrl.dispose();
    _workedCtrl.dispose();
    _futureCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveScroll() async {
    if (_howCtrl.text.trim().isEmpty &&
        _diffCtrl.text.trim().isEmpty &&
        _workedCtrl.text.trim().isEmpty &&
        _futureCtrl.text.trim().isEmpty) {
      setState(() => _statusMsg = 'Write at least one answer before sealing the scroll.');
      return;
    }
    final isMile = _selectedMilestoneDay != null;
    await ref.read(guildControllerProvider.notifier).saveMilestoneScroll(
          milestoneDay: _selectedMilestoneDay,
          mood: _mood,
          howCompleted: _howCtrl.text,
          hardestDifficulties: _diffCtrl.text,
          whatWorked: _workedCtrl.text,
          messageToFutureSelf: _futureCtrl.text,
        );
    _howCtrl.clear();
    _diffCtrl.clear();
    _workedCtrl.clear();
    _futureCtrl.clear();
    setState(() {
      _statusMsg = isMile
          ? 'Day $_selectedMilestoneDay Milestone Scroll sealed! +100 XP & +50 Gold!'
          : 'Daily Reflection saved! +20 XP & +10 Gold.';
      _selectedMilestoneDay = null;
    });
  }

  Future<void> _exportMarkdown(List<MilestoneScroll> scrolls) async {
    final buf = StringBuffer('# Recovery Milestone Journal\n\n');
    for (final s in scrolls) {
      final tag = s.milestoneDay != null ? 'Day ${s.milestoneDay} Milestone' : 'Daily Reflection';
      buf
        ..writeln('## $tag (${formatDateKey(s.createdAtUtc)} · ${s.mood})')
        ..writeln('- **How I made it:** ${s.howCompleted}')
        ..writeln('- **Hardest difficulties:** ${s.hardestDifficulties}')
        ..writeln('- **What worked best:** ${s.whatWorked}')
        ..writeln('- **Message to future self:** ${s.messageToFutureSelf}')
        ..writeln();
    }
    await Clipboard.setData(ClipboardData(text: buf.toString()));
    setState(() => _statusMsg = 'Copied ${scrolls.length} journal scroll(s) as Markdown!');
  }

  @override
  Widget build(BuildContext context) {
    final p = ref.watch(paletteProvider);
    final session = ref.watch(guildControllerProvider).value;
    if (session == null) return const SizedBox.shrink();

    final hero = session.hero;
    final currentDays = hero.currentDays(clock.now().toUtc());
    final allScrolls = hero.activeScrolls;
    final sealedMilestoneDays = allScrolls
        .where((s) => s.milestoneDay != null)
        .map((s) => s.milestoneDay!)
        .toSet();

    final filtered = allScrolls.where((s) {
      if (_milestonesOnly && s.milestoneDay == null) return false;
      if (_search.trim().isEmpty) return true;
      final q = _search.toLowerCase();
      return s.howCompleted.toLowerCase().contains(q) ||
          s.hardestDifficulties.toLowerCase().contains(q) ||
          s.whatWorked.toLowerCase().contains(q) ||
          s.messageToFutureSelf.toLowerCase().contains(q) ||
          s.mood.toLowerCase().contains(q) ||
          (s.milestoneDay != null && 'day ${s.milestoneDay}'.contains(q));
    }).toList();

    final dateFmt = DateFormat('MMM d, y');

    return Scaffold(
      backgroundColor: p.scaffoldBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 880),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Text(
                        p.isSystem ? '[MILESTONE CHRONICLE]' : 'MILESTONE JOURNAL',
                        style: p.heading(17),
                      ),
                      RetroButton(
                        label: 'EXPORT MD',
                        compact: true,
                        outlined: true,
                        icon: RetroIcon(RetroIconType.copy, size: 14, color: p.textPrimary),
                        onTap: () => _exportMarkdown(allScrolls),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Seal Milestone Scrolls to lock in your lessons (+100 XP) or write a daily reflection anytime.',
                    style: p.body(13, color: p.textSecondary),
                  ),

                  if (_statusMsg != null) ...[
                    const SizedBox(height: 10),
                    RetroCard(
                      color: p.cleanEmerald.withValues(alpha: 0.14),
                      padding: const EdgeInsets.all(12),
                      child: Text(_statusMsg!, style: p.body(13, weight: FontWeight.w600)),
                    ),
                  ],

                  const SizedBox(height: 12),

                  // 1. MILESTONE BADGE STRIP
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _MilestoneChip(
                          p: p,
                          label: 'Daily Note',
                          selected: _selectedMilestoneDay == null,
                          completed: false,
                          reached: true,
                          onTap: () => setState(() => _selectedMilestoneDay = null),
                        ),
                        const SizedBox(width: 8),
                        for (final day in kMilestoneScrollDays) ...[
                          _MilestoneChip(
                            p: p,
                            label: 'Day $day',
                            selected: _selectedMilestoneDay == day,
                            completed: sealedMilestoneDays.contains(day),
                            reached: currentDays >= day,
                            onTap: () => setState(() => _selectedMilestoneDay = day),
                          ),
                          const SizedBox(width: 8),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // 2. GUIDED 4-PROMPT COMPOSER
                  RetroCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          _selectedMilestoneDay != null
                              ? 'DAY $_selectedMilestoneDay MILESTONE SCROLL (+100 XP)'
                              : 'NEW DAILY REFLECTION (+20 XP)',
                          style: p.heading(13, color: p.accent),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final m in _moods)
                              GestureDetector(
                                onTap: () => setState(() => _mood = m),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: _mood == m ? p.xpGold : p.cardSubBg,
                                    borderRadius: BorderRadius.circular(p.radius),
                                    border: Border.all(color: p.borderSoft, width: 1.4),
                                  ),
                                  child: Text(
                                    m,
                                    style: p.body(
                                      12,
                                      color: _mood == m ? const Color(0xFF1F1633) : p.textPrimary,
                                      weight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _howCtrl,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: '1. How did I complete this stretch?',
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _diffCtrl,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: '2. What were the hardest urges / difficulties?',
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _workedCtrl,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: '3. What tactics worked best?',
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _futureCtrl,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: '4. Message to my future self',
                          ),
                        ),
                        const SizedBox(height: 12),
                        RetroButton(
                          label: _selectedMilestoneDay != null
                              ? 'SEAL DAY $_selectedMilestoneDay SCROLL'
                              : 'SAVE JOURNAL ENTRY',
                          color: p.cleanEmerald,
                          onTap: _saveScroll,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // 3. SEARCH & FILTER
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          onChanged: (v) => setState(() => _search = v),
                          decoration: const InputDecoration(
                            labelText: 'Search scrolls...',
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      RetroButton(
                        label: _milestonesOnly ? 'MILESTONES' : 'ALL',
                        compact: true,
                        color: _milestonesOnly ? p.xpGold : p.cardSubBg,
                        textColor: _milestonesOnly ? const Color(0xFF1F1633) : p.textPrimary,
                        onTap: () => setState(() => _milestonesOnly = !_milestonesOnly),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // 4. SCROLLS LIST
                  if (filtered.isEmpty)
                    RetroCard(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'No matching journal scrolls yet. Seal your first reflection above!',
                        style: p.body(13, color: p.textSecondary),
                      ),
                    )
                  else
                    for (final s in filtered) ...[
                      RetroCard(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: s.milestoneDay != null ? p.xpGold : p.accent,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    s.milestoneDay != null
                                        ? 'DAY ${s.milestoneDay} SCROLL'
                                        : 'DAILY',
                                    style: p.heading(
                                      9,
                                      color: s.milestoneDay != null
                                          ? const Color(0xFF1F1633)
                                          : Colors.white,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    '${dateFmt.format(s.createdAtUtc.toLocal())} · ${s.mood}',
                                    style: p.body(11, color: p.textSecondary, weight: FontWeight.w600),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () => ref
                                      .read(guildControllerProvider.notifier)
                                      .deleteMilestoneScroll(s.id),
                                  child: RetroIcon(RetroIconType.trash, size: 16, color: p.danger),
                                ),
                              ],
                            ),
                            if (s.howCompleted.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text('How: ${s.howCompleted}', style: p.body(13)),
                            ],
                            if (s.hardestDifficulties.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                'Hardest: ${s.hardestDifficulties}',
                                style: p.body(12, color: p.textSecondary),
                              ),
                            ],
                            if (s.whatWorked.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                'Worked: ${s.whatWorked}',
                                style: p.body(12, color: p.cleanEmerald, weight: FontWeight.w600),
                              ),
                            ],
                            if (s.messageToFutureSelf.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                'To Future Self: "${s.messageToFutureSelf}"',
                                style: p.body(12, color: p.textPrimary, weight: FontWeight.w500),
                              ),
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
      ),
    );
  }
}

class _MilestoneChip extends StatelessWidget {
  const _MilestoneChip({
    required this.p,
    required this.label,
    required this.selected,
    required this.completed,
    required this.reached,
    required this.onTap,
  });

  final RetroPalette p;
  final String label;
  final bool selected;
  final bool completed;
  final bool reached;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = selected
        ? p.accent
        : completed
            ? p.cleanEmerald.withValues(alpha: 0.18)
            : p.cardBg;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(p.radius),
          border: Border.all(
            color: selected ? p.border : (completed ? p.cleanEmerald : p.borderSoft),
            width: 1.8,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (completed) ...[
              RetroIcon(
                RetroIconType.check,
                size: 13,
                color: selected ? Colors.white : p.cleanEmerald,
              ),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: p.body(
                12,
                color: selected ? Colors.white : p.textPrimary,
                weight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
