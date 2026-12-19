import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_icons.dart';
import '../../../core/theme/v10_theme.dart';
import '../../home/application/recovery_controller.dart';
import '../../home/domain/recovery_models.dart';

/// TAB 3: JOURNAL — Milestone Chronicle Scrolls (Day 7, 14, 21, 30, 45, 60,
/// 90, 180, 365 granting +100 XP) + Daily Entries, Guided 4-Prompt Editor,
/// Mood Picker, Search/Filter & 1-Tap Markdown Export.
class JournalScreen extends ConsumerStatefulWidget {
  const JournalScreen({super.key});

  @override
  ConsumerState<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends ConsumerState<JournalScreen> {
  static const _moods = ['Strong', 'Steady', 'Struggling'];

  int? _milestoneDay;
  String _mood = 'Strong';
  String _filter = 'All';
  String _search = '';
  String? _toast;

  final _howCtrl = TextEditingController();
  final _hardCtrl = TextEditingController();
  final _workedCtrl = TextEditingController();
  final _futureCtrl = TextEditingController();

  @override
  void dispose() {
    _howCtrl.dispose();
    _hardCtrl.dispose();
    _workedCtrl.dispose();
    _futureCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_howCtrl.text.trim().isEmpty &&
        _hardCtrl.text.trim().isEmpty &&
        _workedCtrl.text.trim().isEmpty &&
        _futureCtrl.text.trim().isEmpty) {
      setState(() => _toast = 'Write at least one reflection before saving.');
      return;
    }
    final day = _milestoneDay;
    await ref.read(recoveryControllerProvider.notifier).saveScroll(
          milestoneDay: day,
          mood: _mood,
          howCompleted: _howCtrl.text,
          hardestMoments: _hardCtrl.text,
          whatHelped: _workedCtrl.text,
          futureMessage: _futureCtrl.text,
        );
    _howCtrl.clear();
    _hardCtrl.clear();
    _workedCtrl.clear();
    _futureCtrl.clear();
    setState(() {
      _milestoneDay = null;
      _toast = day != null
          ? 'Day $day Milestone Scroll sealed! +100 XP · +50 Gold'
          : 'Daily Journal entry saved! +20 XP · +10 Gold';
    });
  }

  Future<void> _exportMarkdown(List<MilestoneScroll> scrolls) async {
    final buf = StringBuffer('# ATP Pomodoro — Milestone Journal\n\n');
    for (final s in scrolls) {
      buf
        ..writeln('## ${s.title} (${formatDateKey(s.createdAtUtc)} · ${s.mood})')
        ..writeln('- **How it went:** ${s.howCompleted}')
        ..writeln('- **Hardest moments:** ${s.hardestMoments}')
        ..writeln('- **What worked:** ${s.whatHelped}')
        ..writeln('- **To future self:** ${s.futureMessage}')
        ..writeln();
    }
    await Clipboard.setData(ClipboardData(text: buf.toString()));
    setState(() => _toast = 'Copied ${scrolls.length} entry(s) as Markdown.');
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette p = ref.watch<AppPalette>(appPaletteProvider);
    final session = ref.watch(recoveryControllerProvider).value;
    if (session == null) return const SizedBox.shrink();

    final data = session.data;
    final all = data.activeScrolls;
    final sealedDays = all.where((s) => s.milestoneDay != null).map((s) => s.milestoneDay!).toSet();
    final currentDays = data.currentDays(clock.now().toUtc());
    final fmt = DateFormat('MMM d, y');

    final filtered = all.where((s) {
      if (_filter == 'Milestones' && s.milestoneDay == null) return false;
      if (_filter == 'Daily' && s.milestoneDay != null) return false;
      if (_search.trim().isEmpty) return true;
      final q = _search.toLowerCase();
      return s.howCompleted.toLowerCase().contains(q) ||
          s.hardestMoments.toLowerCase().contains(q) ||
          s.whatHelped.toLowerCase().contains(q) ||
          s.futureMessage.toLowerCase().contains(q) ||
          s.title.toLowerCase().contains(q);
    }).toList();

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
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          p.isSystem ? '[MILESTONE CHRONICLE]' : 'JOURNAL',
                          style: p.heading(20),
                        ),
                      ),
                      AppButton(
                        label: 'EXPORT MD',
                        compact: true,
                        outlined: true,
                        icon: AppIcon(AppIconType.copy, size: 14, color: p.textPrimary),
                        onTap: () => _exportMarkdown(all),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Seal Milestone Scrolls (+100 XP) or write a daily reflection.',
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

                  const SizedBox(height: 16),

                  // 1. TOP MILESTONE SHELF
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _SealChip(
                          p: p,
                          label: '+ Daily Entry',
                          selected: _milestoneDay == null,
                          completed: false,
                          unlocked: true,
                          onTap: () => setState(() => _milestoneDay = null),
                        ),
                        const SizedBox(width: 8),
                        for (final d in kMilestoneScrollDays) ...[
                          _SealChip(
                            p: p,
                            label: 'Day $d',
                            selected: _milestoneDay == d,
                            completed: sealedDays.contains(d),
                            unlocked: currentDays >= d,
                            onTap: () => setState(() => _milestoneDay = d),
                          ),
                          const SizedBox(width: 8),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // 2. GUIDED 4-PROMPT EDITOR
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          _milestoneDay != null
                              ? 'DAY $_milestoneDay MILESTONE SCROLL (+100 XP)'
                              : 'DAILY REFLECTION (+20 XP)',
                          style: p.heading(13, color: p.accent),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          children: [
                            for (final m in _moods)
                              GestureDetector(
                                onTap: () => setState(() => _mood = m),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: _mood == m ? p.gold : p.surfaceAlt,
                                    borderRadius: BorderRadius.circular(p.radius),
                                    border: Border.all(color: p.borderSoft),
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
                        const SizedBox(height: 14),
                        TextField(
                          controller: _howCtrl,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: '1. How did I complete this milestone / how was today?',
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _hardCtrl,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: '2. What were the hardest urges or difficulties?',
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _workedCtrl,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: '3. What tactics or mindset actually worked?',
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _futureCtrl,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: '4. Advice / warning to my future self',
                          ),
                        ),
                        const SizedBox(height: 14),
                        AppButton(
                          label: _milestoneDay != null ? 'SEAL MILESTONE SCROLL' : 'SAVE JOURNAL ENTRY',
                          color: p.emerald,
                          textColor: const Color(0xFF070A12),
                          onTap: _save,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // 3. SEARCH & FILTER PILLS
                  TextField(
                    onChanged: (v) => setState(() => _search = v),
                    decoration: const InputDecoration(labelText: 'Search entries...', isDense: true),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final f in ['All', 'Milestones', 'Daily'])
                        GestureDetector(
                          onTap: () => setState(() => _filter = f),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: _filter == f ? p.accent : p.surface,
                              borderRadius: BorderRadius.circular(p.radius),
                              border: Border.all(color: p.borderSoft),
                            ),
                            child: Text(
                              f,
                              style: p.body(
                                12,
                                color: _filter == f ? Colors.white : p.textPrimary,
                                weight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // 4. ENTRIES LIST
                  if (filtered.isEmpty)
                    AppCard(
                      child: Text(
                        'No journal entries yet. Seal your first scroll above!',
                        style: p.body(13, color: p.textSecondary),
                      ),
                    )
                  else
                    for (final s in filtered) ...[
                      AppCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${s.title} · ${fmt.format(s.createdAtUtc.toLocal())} · ${s.mood}',
                                    style: p.mono(11, color: s.milestoneDay != null ? p.gold : p.accent),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () => ref
                                      .read(recoveryControllerProvider.notifier)
                                      .deleteScroll(s.id),
                                  child: AppIcon(AppIconType.trash, size: 16, color: p.panicCoral),
                                ),
                              ],
                            ),
                            if (s.howCompleted.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text(s.howCompleted, style: p.body(13.5)),
                            ],
                            if (s.hardestMoments.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text('Hardest: ${s.hardestMoments}', style: p.body(12.5, color: p.textSecondary)),
                            ],
                            if (s.whatHelped.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text('Worked: ${s.whatHelped}', style: p.body(12.5, color: p.emerald, weight: FontWeight.w600)),
                            ],
                            if (s.futureMessage.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text('Future self: "${s.futureMessage}"', style: p.body(12.5, weight: FontWeight.w500)),
                            ],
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

class _SealChip extends StatelessWidget {
  const _SealChip({
    required this.p,
    required this.label,
    required this.selected,
    required this.completed,
    required this.unlocked,
    required this.onTap,
  });

  final AppPalette p;
  final String label;
  final bool selected;
  final bool completed;
  final bool unlocked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = selected
        ? p.accent
        : completed
            ? p.emerald.withValues(alpha: 0.16)
            : p.surface;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(p.radius),
          border: Border.all(
            color: selected ? p.border : (completed ? p.emerald : p.borderSoft),
            width: p.borderWidth,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (completed) ...[
              AppIcon(AppIconType.check, size: 13, color: selected ? Colors.white : p.emerald),
              const SizedBox(width: 5),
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
