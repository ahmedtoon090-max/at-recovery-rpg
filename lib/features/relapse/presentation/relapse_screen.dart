import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/retro_icons.dart';
import '../../../core/theme/retro_theme.dart';
import '../../home/application/guild_controller.dart';
import '../../home/domain/quit_porn_models.dart';

/// TAB 3: RELAPSE — Dedicated Relapse & Close-Call Recorder, Editable History,
/// Pattern Insights (#1 Trigger, Peak Risk Hour, Clean %, Avg Streak), and
/// 30-Day Clean/Relapse/Close-Call Calendar Grid.
class RelapseScreen extends ConsumerStatefulWidget {
  const RelapseScreen({super.key});

  @override
  ConsumerState<RelapseScreen> createState() => _RelapseScreenState();
}

class _RelapseScreenState extends ConsumerState<RelapseScreen> {
  bool _isFullRelapse = true;
  DateTime _selectedDateTime = clock.now();
  final Set<String> _selectedTriggers = {'Late Night'};
  String _selectedContext = 'Bedroom';
  final _noteCtrl = TextEditingController();
  String? _bannerMsg;

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
    );
    if (!mounted) return;
    setState(() {
      _selectedDateTime = DateTime(
        date.year,
        date.month,
        date.day,
        time?.hour ?? _selectedDateTime.hour,
        time?.minute ?? _selectedDateTime.minute,
      );
    });
  }

  Future<void> _submit() async {
    await ref.read(guildControllerProvider.notifier).recordRelapse(
          isFullRelapse: _isFullRelapse,
          timestampLocal: _selectedDateTime,
          triggers: _selectedTriggers.toList(),
          context: _selectedContext,
          note: _noteCtrl.text,
        );
    _noteCtrl.clear();
    setState(() {
      _selectedDateTime = clock.now();
      _bannerMsg = _isFullRelapse
          ? 'Relapse logged honestly. Streak reset, 72h Chaser Shield active. Level, Gold, Pets & Journal preserved!'
          : 'Close Call logged! Streak kept intact (+15 XP wisdom bonus).';
    });
  }

  Future<void> _openEditDialog(RelapseRecord rec, RetroPalette p) async {
    final editNote = TextEditingController(text: rec.note);
    var editContext = rec.context;
    final editTriggers = Set<String>.from(rec.triggers);

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          backgroundColor: p.cardBg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(p.radius),
            side: BorderSide(color: p.border, width: 2),
          ),
          title: Text('EDIT ENTRY', style: p.heading(15)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Triggers', style: p.body(12, weight: FontWeight.w700)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final t in kRelapseTriggers)
                      FilterChip(
                        label: Text(t, style: p.body(11)),
                        selected: editTriggers.contains(t),
                        onSelected: (v) => setLocal(() {
                          if (v) {
                            editTriggers.add(t);
                          } else if (editTriggers.length > 1) {
                            editTriggers.remove(t);
                          }
                        }),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Text('Context', style: p.body(12, weight: FontWeight.w700)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  children: [
                    for (final c in kRelapseContexts)
                      ChoiceChip(
                        label: Text(c, style: p.body(11)),
                        selected: editContext == c,
                        onSelected: (_) => setLocal(() => editContext = c),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: editNote,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Lesson / Note'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text('Cancel', style: p.body(13, color: p.textSecondary)),
            ),
            RetroButton(
              label: 'SAVE',
              compact: true,
              color: p.cleanEmerald,
              onTap: () async {
                await ref.read(guildControllerProvider.notifier).updateRelapse(
                      rec.copyWith(
                        triggers: editTriggers.toList(),
                        contextDevice: editContext,
                        note: editNote.text.trim().isEmpty ? rec.note : editNote.text.trim(),
                      ),
                    );
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
            ),
          ],
        ),
      ),
    );
    editNote.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = ref.watch(paletteProvider);
    final session = ref.watch(guildControllerProvider).value;
    if (session == null) return const SizedBox.shrink();

    final hero = session.hero;
    final nowUtc = clock.now().toUtc();
    final history = hero.activeRelapses;
    final dateFmt = DateFormat('MMM d, y · h:mm a');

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
                  Text(
                    p.isSystem ? '[RELAPSE & PATTERN RECORDER]' : 'RELAPSE RECORDER',
                    style: p.heading(17, color: p.textPrimary),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Zero-shame honest logging. Full relapses reset the streak & activate the 72h Chaser Shield while keeping your Level, Gold, Pets, and Journal.',
                    style: p.body(13, color: p.textSecondary),
                  ),

                  if (_bannerMsg != null) ...[
                    const SizedBox(height: 10),
                    RetroCard(
                      color: p.cleanEmerald.withValues(alpha: 0.14),
                      padding: const EdgeInsets.all(12),
                      child: Text(_bannerMsg!, style: p.body(13, weight: FontWeight.w600)),
                    ),
                  ],

                  const SizedBox(height: 14),

                  // 1. LOG FORM
                  RetroCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('LOG AN EVENT', style: p.heading(13)),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: RetroButton(
                                label: 'FULL RELAPSE (-25 HP)',
                                compact: true,
                                color: _isFullRelapse ? p.danger : p.cardSubBg,
                                textColor: _isFullRelapse ? Colors.white : p.textSecondary,
                                onTap: () => setState(() => _isFullRelapse = true),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: RetroButton(
                                label: 'CLOSE CALL (-10 HP)',
                                compact: true,
                                color: !_isFullRelapse ? p.amber : p.cardSubBg,
                                textColor: !_isFullRelapse
                                    ? const Color(0xFF1F1633)
                                    : p.textSecondary,
                                onTap: () => setState(() => _isFullRelapse = false),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        GestureDetector(
                          onTap: _pickDateTime,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              color: p.cardSubBg,
                              borderRadius: BorderRadius.circular(p.radius),
                              border: Border.all(color: p.borderSoft, width: 1.5),
                            ),
                            child: Row(
                              children: [
                                RetroIcon(RetroIconType.calendar, size: 16, color: p.accent),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'When: ${dateFmt.format(_selectedDateTime)}',
                                    style: p.body(13, weight: FontWeight.w600),
                                  ),
                                ),
                                Text('CHANGE', style: p.heading(10, color: p.accent)),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text('WHAT TRIGGERED IT?', style: p.heading(11, color: p.textSecondary)),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final t in kRelapseTriggers)
                              GestureDetector(
                                onTap: () => setState(() {
                                  if (_selectedTriggers.contains(t)) {
                                    if (_selectedTriggers.length > 1) {
                                      _selectedTriggers.remove(t);
                                    }
                                  } else {
                                    _selectedTriggers.add(t);
                                  }
                                }),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: _selectedTriggers.contains(t)
                                        ? p.accent
                                        : p.cardSubBg,
                                    borderRadius: BorderRadius.circular(p.radius),
                                    border: Border.all(
                                      color: _selectedTriggers.contains(t)
                                          ? p.border
                                          : p.borderSoft,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: Text(
                                    t,
                                    style: p.body(
                                      12,
                                      color: _selectedTriggers.contains(t)
                                          ? Colors.white
                                          : p.textPrimary,
                                      weight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text('DEVICE / CONTEXT', style: p.heading(11, color: p.textSecondary)),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            for (final c in kRelapseContexts)
                              GestureDetector(
                                onTap: () => setState(() => _selectedContext = c),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: _selectedContext == c ? p.xpGold : p.cardSubBg,
                                    borderRadius: BorderRadius.circular(p.radius),
                                    border: Border.all(color: p.borderSoft, width: 1.5),
                                  ),
                                  child: Text(
                                    c,
                                    style: p.body(
                                      12,
                                      color: _selectedContext == c
                                          ? const Color(0xFF1F1633)
                                          : p.textPrimary,
                                      weight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _noteCtrl,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: 'Lesson learned / what will I change next time?',
                            hintText: 'e.g. Leave phone outside bedroom after 10:30 PM',
                          ),
                        ),
                        const SizedBox(height: 12),
                        RetroButton(
                          label: _isFullRelapse
                              ? 'SAVE RELAPSE & ACTIVATE 72H SHIELD'
                              : 'SAVE CLOSE CALL (KEEP STREAK)',
                          color: _isFullRelapse ? p.danger : p.amber,
                          textColor: _isFullRelapse ? Colors.white : const Color(0xFF1F1633),
                          onTap: _submit,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // 2. PATTERN INSIGHTS + 30-DAY CALENDAR GRID
                  RetroCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('PATTERN INSIGHTS', style: p.heading(13)),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            _InsightTile(p: p, label: '#1 TRIGGER', value: hero.topRelapseTrigger()),
                            _InsightTile(p: p, label: 'DANGER HOUR', value: hero.mostDangerousHourLabel()),
                            _InsightTile(p: p, label: 'CLEAN %', value: '${hero.cleanPercent(nowUtc)}%'),
                            _InsightTile(
                              p: p,
                              label: 'AVG STREAK',
                              value: '${hero.averageStreakDays(nowUtc).toStringAsFixed(1)}d',
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text('LAST 30 DAYS CALENDAR', style: p.heading(11, color: p.textSecondary)),
                        const SizedBox(height: 8),
                        _ThirtyDayGrid(palette: p, hero: hero, nowUtc: nowUtc),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // 3. COMPLETE RELAPSE HISTORY
                  RetroCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('RELAPSE & CLOSE-CALL HISTORY (${history.length})', style: p.heading(13)),
                        const SizedBox(height: 10),
                        if (history.isEmpty)
                          Text(
                            'No relapses logged yet. Every clean day strengthens your rewiring!',
                            style: p.body(13, color: p.textSecondary),
                          )
                        else
                          for (final rec in history)
                            Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: p.cardSubBg,
                                borderRadius: BorderRadius.circular(p.radius),
                                border: Border.all(
                                  color: rec.isFullRelapse ? p.danger : p.amber,
                                  width: 1.5,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: rec.isFullRelapse ? p.danger : p.amber,
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          rec.isFullRelapse ? 'RELAPSE' : 'CLOSE CALL',
                                          style: p.heading(
                                            9,
                                            color: rec.isFullRelapse
                                                ? Colors.white
                                                : const Color(0xFF1F1633),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          dateFmt.format(rec.timestampUtc.toLocal()),
                                          style: p.body(11, color: p.textSecondary, weight: FontWeight.w600),
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: () => _openEditDialog(rec, p),
                                        child: RetroIcon(RetroIconType.edit, size: 16, color: p.accent),
                                      ),
                                      const SizedBox(width: 10),
                                      GestureDetector(
                                        onTap: () => ref
                                            .read(guildControllerProvider.notifier)
                                            .deleteRelapse(rec.id),
                                        child: RetroIcon(RetroIconType.trash, size: 16, color: p.danger),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Triggers: ${rec.triggers.join(", ")} · ${rec.context} · Before: ${formatDurationCompact(rec.streakSecondsBeforeRelapse)}',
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
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InsightTile extends StatelessWidget {
  const _InsightTile({required this.p, required this.label, required this.value});
  final RetroPalette p;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 140),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: p.cardSubBg,
        borderRadius: BorderRadius.circular(p.radius),
        border: Border.all(color: p.borderSoft, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: p.body(10, color: p.textSecondary, weight: FontWeight.w700)),
          const SizedBox(height: 3),
          Text(value, style: p.body(13, weight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _ThirtyDayGrid extends StatelessWidget {
  const _ThirtyDayGrid({
    required this.palette,
    required this.hero,
    required this.nowUtc,
  });

  final RetroPalette palette;
  final GuildHeroState hero;
  final DateTime nowUtc;

  @override
  Widget build(BuildContext context) {
    final today = nowUtc.toLocal();
    final fullDays = <String>{};
    final closeDays = <String>{};
    for (final r in hero.activeRelapses) {
      final key = formatDateKey(r.timestampUtc);
      if (r.isFullRelapse) {
        fullDays.add(key);
      } else {
        closeDays.add(key);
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
            if (fullDays.contains(key)) {
              fill = palette.danger;
            } else if (closeDays.contains(key)) {
              fill = palette.amber;
            } else if (!d.isBefore(hero.startTimeUtc.toLocal())) {
              fill = palette.cleanEmerald;
            } else {
              fill = palette.cardSubBg;
            }
            return Tooltip(
              message: key,
              child: Container(
                width: 22,
                height: 22,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: fill,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: palette.borderSoft, width: 1.2),
                ),
                child: Text(
                  '${d.day}',
                  style: palette.mono(
                    9,
                    color: fill == palette.cardSubBg ? palette.textSecondary : Colors.white,
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 4,
          children: [
            _LegendDot(color: palette.cleanEmerald, label: 'Clean', p: palette),
            _LegendDot(color: palette.amber, label: 'Close Call', p: palette),
            _LegendDot(color: palette.danger, label: 'Relapse', p: palette),
          ],
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label, required this.p});
  final Color color;
  final String label;
  final RetroPalette p;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
        ),
        const SizedBox(width: 4),
        Text(label, style: p.body(11, color: p.textSecondary)),
      ],
    );
  }
}
