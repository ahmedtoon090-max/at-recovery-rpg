import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/pixel_icons.dart';
import '../../../core/theme/snes_rpg_theme.dart';
import '../../home/application/rpg_controller.dart';
import '../../home/domain/rpg_models.dart';

/// TAB 3: SCROLLS - Diegetic Travelogue Tome switching between:
/// 1) Milestone Chronicle Scrolls (Days 7 to 365 granting +100 XP) & Daily Camp Reflections
/// 2) CBT ABC Functional Trigger-Chain Forensics (Antecedent -> Impulse -> Illusion vs Reality -> Replacement)
class JournalScreen extends ConsumerStatefulWidget {
  const JournalScreen({super.key});

  @override
  ConsumerState<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends ConsumerState<JournalScreen> {
  static const _moods = ['Strong', 'Steady', 'Struggling'];

  bool _abcMode = false;
  int? _milestoneDay;
  String _mood = 'Strong';
  String _filter = 'All';
  String _search = '';
  String? _toast;

  // Milestone / Camp Scroll controllers
  final _howCtrl = TextEditingController();
  final _hardCtrl = TextEditingController();
  final _workedCtrl = TextEditingController();
  final _futureCtrl = TextEditingController();

  // ABC Functional Trigger-Chain controllers
  final _abcAntecedentCtrl = TextEditingController();
  final _abcImpulseCtrl = TextEditingController();
  final _abcIllusionCtrl = TextEditingController();
  final _abcRealityCtrl = TextEditingController();
  final _abcReplacementCtrl = TextEditingController();

  @override
  void dispose() {
    _howCtrl.dispose();
    _hardCtrl.dispose();
    _workedCtrl.dispose();
    _futureCtrl.dispose();
    _abcAntecedentCtrl.dispose();
    _abcImpulseCtrl.dispose();
    _abcIllusionCtrl.dispose();
    _abcRealityCtrl.dispose();
    _abcReplacementCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_howCtrl.text.trim().isEmpty &&
        _hardCtrl.text.trim().isEmpty &&
        _workedCtrl.text.trim().isEmpty &&
        _futureCtrl.text.trim().isEmpty) {
      setState(() => _toast = 'Write at least one answer before sealing the scroll.');
      return;
    }
    final day = _milestoneDay;
    await ref.read(rpgControllerProvider.notifier).saveScroll(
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
          ? 'Day $day Milestone Scroll sealed! +100 XP, +50 Gold.'
          : 'Daily Camp Entry saved! +20 XP, +10 Gold.';
    });
  }

  Future<void> _saveAbc() async {
    if (_abcAntecedentCtrl.text.trim().isEmpty ||
        _abcReplacementCtrl.text.trim().isEmpty) {
      setState(() => _toast = 'Enter the Antecedent trigger cue and your Replacement action.');
      return;
    }
    await ref.read(rpgControllerProvider.notifier).saveAbcChain(
          antecedent: _abcAntecedentCtrl.text,
          behaviorImpulse: _abcImpulseCtrl.text,
          shortTermIllusion: _abcIllusionCtrl.text,
          longTermReality: _abcRealityCtrl.text,
          replacementAction: _abcReplacementCtrl.text,
        );
    _abcAntecedentCtrl.clear();
    _abcImpulseCtrl.clear();
    _abcIllusionCtrl.clear();
    _abcRealityCtrl.clear();
    _abcReplacementCtrl.clear();
    setState(() => _toast = 'ABC Functional Trigger Chain sealed! +30 XP, +20 G, -30 Raid DMG.');
  }

  Future<void> _exportMarkdown(
    List<MilestoneScroll> scrolls,
    List<AbcTriggerChain> chains,
  ) async {
    final buf = StringBuffer('# ATP Pomodoro Travelogue Tome\n\n');
    for (final s in scrolls) {
      buf
        ..writeln('## ${s.title} (${formatDateKey(s.createdAtUtc)}, ${s.mood})')
        ..writeln('- How it went: ${s.howCompleted}')
        ..writeln('- Hardest moments: ${s.hardestMoments}')
        ..writeln('- What worked: ${s.whatHelped}')
        ..writeln('- To future self: ${s.futureMessage}')
        ..writeln();
    }
    if (chains.isNotEmpty) {
      buf.writeln('# ABC Functional Trigger Chains\n');
      for (final c in chains) {
        buf
          ..writeln('## ${formatDateKey(c.timestampUtc)}: ${c.antecedent}')
          ..writeln('- Impulse: ${c.behaviorImpulse}')
          ..writeln('- 10s Illusion: ${c.shortTermIllusion}')
          ..writeln('- 24h Reality: ${c.longTermReality}')
          ..writeln('- Replacement Action: ${c.replacementAction}')
          ..writeln();
      }
    }
    await Clipboard.setData(ClipboardData(text: buf.toString()));
    setState(
      () => _toast =
          'Copied ${scrolls.length} scroll(s) and ${chains.length} ABC chain(s) as Markdown.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final SnesPalette p = ref.watch<SnesPalette>(snesPaletteProvider);
    final hero = ref.watch(rpgControllerProvider).value?.hero;
    if (hero == null) return const SizedBox.shrink();

    final all = hero.activeScrolls;
    final abcChains = hero.activeAbcChains;
    final sealedDays =
        all.where((s) => s.milestoneDay != null).map((s) => s.milestoneDay!).toSet();
    final currentDays = hero.currentDays(clock.now().toUtc());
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
                      Expanded(child: Text('TRAVELOGUE TOME', style: p.pixel(15))),
                      JrpgButton(
                        label: 'EXPORT MD',
                        compact: true,
                        outlined: true,
                        icon: PixelIcon(PixelIconType.copy, size: 14, color: p.ink),
                        onTap: () => _exportMarkdown(all, abcChains),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Seal Milestone Scrolls (+100 XP) or dissect trigger loops with CBT ABC Forensics.',
                    style: p.body(12.5, color: p.inkMuted),
                  ),

                  const SizedBox(height: 12),

                  // DIEGETIC TOME MODE SWITCHER
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _abcMode = false),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: !_abcMode ? p.emerald : p.panel,
                              border: Border.all(color: p.borderOuter, width: 2),
                            ),
                            child: Text(
                              'MILESTONE SCROLLS (${all.length})',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: p.pixel(
                                8.5,
                                color: !_abcMode
                                    ? (p.isNight ? const Color(0xFF071018) : Colors.white)
                                    : p.ink,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _abcMode = true),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: _abcMode ? p.gold : p.panel,
                              border: Border.all(color: p.borderOuter, width: 2),
                            ),
                            child: Text(
                              'ABC TRIGGER CHAINS (${abcChains.length})',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: p.pixel(
                                8.5,
                                color: _abcMode ? const Color(0xFF1A120B) : p.ink,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  if (_toast != null) ...[
                    const SizedBox(height: 10),
                    JrpgWindow(
                      color: p.emerald.withValues(alpha: 0.16),
                      accentBorder: p.emerald,
                      padding: const EdgeInsets.all(12),
                      showStuds: false,
                      child: Text(_toast!, style: p.body(12.5, weight: FontWeight.w700)),
                    ),
                  ],

                  const SizedBox(height: 12),

                  if (_abcMode) ...[
                    JrpgWindow(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'CBT ABC FUNCTIONAL TRIGGER ANALYSIS (+30 XP)',
                            style: p.pixel(10.5, color: p.gold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Expose the 10-second dopamine lie vs. 24-hour reality and wire a concrete replacement behavior.',
                            style: p.body(12, color: p.inkMuted),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _abcAntecedentCtrl,
                            decoration: const InputDecoration(
                              labelText: 'A - Antecedent Cue / Emotion (Where, when, feeling?)',
                              hintText: 'e.g. Alone in bedroom at 11:30 PM feeling drained',
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _abcImpulseCtrl,
                            decoration: const InputDecoration(
                              labelText: 'B - Automatic Habit Impulse',
                              hintText: 'e.g. Open incognito tab or scroll triggering feeds',
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _abcIllusionCtrl,
                            decoration: const InputDecoration(
                              labelText: 'C1 - 10-Second Dopamine Illusion (What urge promises)',
                              hintText: 'e.g. Instant numbness and stress relief',
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _abcRealityCtrl,
                            decoration: const InputDecoration(
                              labelText: 'C2 - 24-Hour Reality (Actual aftermath)',
                              hintText: 'e.g. Lost sleep, heavy brain fog, Chaser cravings',
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _abcReplacementCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Replacement Action (Next time A fires, I do this)',
                              hintText: 'e.g. Dock phone in kitchen + 50s Stanford Cyclic Sigh',
                            ),
                          ),
                          const SizedBox(height: 14),
                          JrpgButton(
                            label: 'SEAL ABC TRIGGER CHAIN (+30 XP)',
                            color: p.gold,
                            textColor: const Color(0xFF1A120B),
                            onTap: _saveAbc,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (abcChains.isEmpty)
                      JrpgWindow(
                        showStuds: false,
                        child: Text(
                          'No ABC Trigger Chains dissected yet. Map your top trigger loop above!',
                          style: p.body(13, color: p.inkMuted),
                        ),
                      )
                    else
                      for (final c in abcChains) ...[
                        JrpgWindow(
                          padding: const EdgeInsets.all(14),
                          showStuds: false,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                    color: p.gold,
                                    child: Text(
                                      'ABC SEAL',
                                      style: p.pixel(7.5, color: const Color(0xFF1A120B)),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      '${fmt.format(c.timestampUtc.toLocal())} | ${c.antecedent}',
                                      style: p.pixel(8.5, color: p.gold),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => ref
                                        .read(rpgControllerProvider.notifier)
                                        .deleteAbcChain(c.id),
                                    child: PixelIcon(PixelIconType.trash, size: 16, color: p.crimson),
                                  ),
                                ],
                              ),
                              if (c.behaviorImpulse.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text('Impulse: ${c.behaviorImpulse}', style: p.body(12)),
                              ],
                              if (c.shortTermIllusion.isNotEmpty || c.longTermReality.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  '10s Lie: "${c.shortTermIllusion}" -> 24h Truth: "${c.longTermReality}"',
                                  style: p.body(12, color: p.inkMuted),
                                ),
                              ],
                              const SizedBox(height: 4),
                              Text(
                                'Replacement: ${c.replacementAction}',
                                style: p.body(12.5, color: p.emerald, weight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                  ] else ...[
                    // 1. MILESTONE SEAL SHELF
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _SealChip(
                            p: p,
                            label: '+ DAILY',
                            selected: _milestoneDay == null,
                            completed: false,
                            reached: true,
                            onTap: () => setState(() => _milestoneDay = null),
                          ),
                          const SizedBox(width: 8),
                          for (final d in kMilestoneScrollDays) ...[
                            _SealChip(
                              p: p,
                              label: 'DAY $d',
                              selected: _milestoneDay == d,
                              completed: sealedDays.contains(d),
                              reached: currentDays >= d,
                              onTap: () => setState(() => _milestoneDay = d),
                            ),
                            const SizedBox(width: 8),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // 2. GUIDED 4-PROMPT EDITOR
                    JrpgWindow(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            _milestoneDay != null
                                ? 'DAY $_milestoneDay MILESTONE SCROLL (+100 XP)'
                                : 'DAILY CAMP ENTRY (+20 XP)',
                            style: p.pixel(11, color: p.emerald),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            children: [
                              for (final m in _moods)
                                GestureDetector(
                                  onTap: () => setState(() => _mood = m),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: _mood == m ? p.gold : p.panelInset,
                                      border: Border.all(color: p.borderInk, width: 1.6),
                                    ),
                                    child: Text(
                                      m,
                                      style: p.body(
                                        12,
                                        color: _mood == m ? const Color(0xFF231810) : p.ink,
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
                            controller: _hardCtrl,
                            maxLines: 2,
                            decoration: const InputDecoration(
                              labelText: '2. What were the hardest urges or moments?',
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _workedCtrl,
                            maxLines: 2,
                            decoration: const InputDecoration(
                              labelText: '3. What tactics or mindset worked best?',
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _futureCtrl,
                            maxLines: 2,
                            decoration: const InputDecoration(
                              labelText: '4. Advice to my future self',
                            ),
                          ),
                          const SizedBox(height: 14),
                          JrpgButton(
                            label: _milestoneDay != null ? 'SEAL MILESTONE SCROLL' : 'SAVE ENTRY',
                            color: p.emerald,
                            onTap: _save,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // 3. SEARCH & FILTER
                    TextField(
                      onChanged: (v) => setState(() => _search = v),
                      decoration: const InputDecoration(
                        labelText: 'Filter scrolls by keyword...',
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final f in ['All', 'Milestones', 'Daily'])
                          GestureDetector(
                            onTap: () => setState(() => _filter = f),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                              decoration: BoxDecoration(
                                color: _filter == f ? p.emerald : p.panel,
                                border: Border.all(color: p.borderInk, width: 1.6),
                              ),
                              child: Text(
                                f.toUpperCase(),
                                style: p.pixel(
                                  8.5,
                                  color: _filter == f
                                      ? (p.isNight ? const Color(0xFF0A1014) : Colors.white)
                                      : p.ink,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    if (filtered.isEmpty)
                      JrpgWindow(
                        showStuds: false,
                        child: Text(
                          'No matching scrolls yet. Seal your first reflection above!',
                          style: p.body(13, color: p.inkMuted),
                        ),
                      )
                    else
                      for (final s in filtered) ...[
                        JrpgWindow(
                          padding: const EdgeInsets.all(14),
                          showStuds: false,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${s.title} | ${fmt.format(s.createdAtUtc.toLocal())} | ${s.mood}',
                                      style: p.pixel(
                                        8.5,
                                        color: s.milestoneDay != null ? p.gold : p.emerald,
                                      ),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => ref
                                        .read(rpgControllerProvider.notifier)
                                        .deleteScroll(s.id),
                                    child: PixelIcon(PixelIconType.trash, size: 16, color: p.crimson),
                                  ),
                                ],
                              ),
                              if (s.howCompleted.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Text(s.howCompleted, style: p.body(13)),
                              ],
                              if (s.hardestMoments.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text('Hardest: ${s.hardestMoments}', style: p.body(12, color: p.inkMuted)),
                              ],
                              if (s.whatHelped.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text('Worked: ${s.whatHelped}', style: p.body(12, color: p.emerald, weight: FontWeight.w700)),
                              ],
                              if (s.futureMessage.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text('Future self: "${s.futureMessage}"', style: p.body(12, weight: FontWeight.w600)),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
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
    required this.reached,
    required this.onTap,
  });

  final SnesPalette p;
  final String label;
  final bool selected;
  final bool completed;
  final bool reached;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = selected
        ? p.emerald
        : completed
            ? p.gold.withValues(alpha: 0.22)
            : p.panel;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
        decoration: BoxDecoration(
          color: bg,
          border: Border.all(
            color: selected ? p.borderInk : (completed ? p.gold : p.borderMuted),
            width: 2,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (completed) ...[
              PixelIcon(
                PixelIconType.check,
                size: 12,
                color: selected ? Colors.white : p.gold,
              ),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: p.pixel(
                9,
                color: selected
                    ? (p.isNight ? const Color(0xFF0A1014) : Colors.white)
                    : p.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
