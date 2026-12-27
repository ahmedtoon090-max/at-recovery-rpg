import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/pixel_icons.dart';
import '../../../core/theme/snes_rpg_theme.dart';
import '../../home/application/rpg_controller.dart';
import '../../home/domain/rpg_models.dart';

/// Dedicated CBT Thought Reframer + ACT Values Compass + 5-4-3-2-1 Somatic Grounding page.
class CbtActToolkitPage extends ConsumerStatefulWidget {
  const CbtActToolkitPage({super.key});

  @override
  ConsumerState<CbtActToolkitPage> createState() => _CbtActToolkitPageState();
}

class _CbtActToolkitPageState extends ConsumerState<CbtActToolkitPage> {
  final _situationCtrl = TextEditingController();
  final _thoughtCtrl = TextEditingController();
  final _reframeCtrl = TextEditingController();
  String _distortion = kCbtDistortions.first.name;
  final Set<int> _groundingDone = {};
  String? _status;

  static const _groundingSteps = [
    '5 THINGS YOU CAN SEE right now in the room',
    '4 THINGS YOU CAN PHYSICALLY TOUCH (chair, feet, fabric)',
    '3 SOUNDS YOU CAN HEAR in the background',
    '2 SCENTS YOU CAN SMELL (or take two slow breaths)',
    '1 GOOD THING YOU VALUE about staying clean tonight',
  ];

  @override
  void dispose() {
    _situationCtrl.dispose();
    _thoughtCtrl.dispose();
    _reframeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final SnesPalette p = ref.watch<SnesPalette>(snesPaletteProvider);
    final hero = ref.watch(rpgControllerProvider).value?.hero;
    if (hero == null) return const SizedBox.shrink();
    final ctrl = ref.read(rpgControllerProvider.notifier);

    return Scaffold(
      backgroundColor: p.ground,
      body: SafeArea(
        child: Column(
          children: [
            _ClinicalHeader(p: p, title: 'CBT / ACT TOOLKIT'),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 700),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_status != null) ...[
                          JrpgWindow(
                            color: p.emerald.withValues(alpha: 0.16),
                            accentBorder: p.emerald,
                            padding: const EdgeInsets.all(12),
                            showStuds: false,
                            child: Text(_status!, style: p.body(12.5, weight: FontWeight.w700)),
                          ),
                          const SizedBox(height: 12),
                        ],

                        // 1. 5-4-3-2-1 SOMATIC GROUNDING
                        JrpgWindow(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  PixelIcon(PixelIconType.wind, size: 18, color: p.emerald),
                                  const SizedBox(width: 8),
                                  Expanded(child: Text('5-4-3-2-1 SOMATIC GROUNDING', style: p.pixel(10.5))),
                                  Text('${_groundingDone.length}/5', style: p.mono(11, color: p.emerald)),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Pulls your brain out of autopilot craving into present-moment sensory awareness.',
                                style: p.body(12, color: p.inkMuted),
                              ),
                              const SizedBox(height: 10),
                              for (var i = 0; i < _groundingSteps.length; i++)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 7),
                                  child: GestureDetector(
                                    onTap: () async {
                                      setState(() {
                                        if (_groundingDone.contains(i)) {
                                          _groundingDone.remove(i);
                                        } else {
                                          _groundingDone.add(i);
                                        }
                                      });
                                      if (_groundingDone.length == 5) {
                                        await ctrl.recordUrgeWin();
                                        if (mounted) {
                                          setState(() => _status = '5-4-3-2-1 Grounding complete! Nervous system settled (+25 XP, +15 G).');
                                        }
                                      }
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: _groundingDone.contains(i)
                                            ? p.emerald.withValues(alpha: 0.18)
                                            : p.panelInset,
                                        border: Border.all(
                                          color: _groundingDone.contains(i) ? p.emerald : p.borderMuted,
                                          width: 1.6,
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 22,
                                            height: 22,
                                            alignment: Alignment.center,
                                            color: _groundingDone.contains(i) ? p.emerald : p.panel,
                                            child: _groundingDone.contains(i)
                                                ? PixelIcon(
                                                    PixelIconType.check,
                                                    size: 13,
                                                    color: p.isNight ? const Color(0xFF0A1014) : Colors.white,
                                                  )
                                                : Text('${5 - i}', style: p.mono(10, color: p.inkMuted)),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Text(
                                              _groundingSteps[i],
                                              style: p.body(12.5, weight: FontWeight.w600),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 14),

                        // 2. ACT VALUES COMPASS
                        JrpgWindow(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  PixelIcon(PixelIconType.crown, size: 18, color: p.gold),
                                  const SizedBox(width: 8),
                                  Expanded(child: Text('ACT VALUES COMPASS', style: p.pixel(10.5))),
                                  Text('${hero.actValues.length} ACTIVE', style: p.mono(10.5, color: p.gold)),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Tap the life values you are choosing over short-term dopamine:',
                                style: p.body(12, color: p.inkMuted),
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  for (final v in kActValueDomains)
                                    GestureDetector(
                                      onTap: () => ctrl.toggleActValue(v),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                        decoration: BoxDecoration(
                                          color: hero.actValues.contains(v) ? p.gold : p.panelInset,
                                          border: Border.all(color: p.borderInk, width: 1.8),
                                        ),
                                        child: Text(
                                          v,
                                          style: p.body(
                                            12,
                                            color: hero.actValues.contains(v)
                                                ? const Color(0xFF231810)
                                                : p.ink,
                                            weight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 14),

                        // 3. CBT THOUGHT REFRAMER
                        JrpgWindow(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  PixelIcon(PixelIconType.brain, size: 18, color: p.cobalt),
                                  const SizedBox(width: 8),
                                  Expanded(child: Text('CBT THOUGHT REFRAMER', style: p.pixel(10.5))),
                                ],
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: _situationCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Triggering Situation',
                                  hintText: 'e.g. Alone at 11 PM after a stressful day',
                                ),
                              ),
                              const SizedBox(height: 10),
                              TextField(
                                controller: _thoughtCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Automatic Urge Thought',
                                  hintText: 'e.g. Just one quick peek will help me relax',
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text('SPOT THE COGNITIVE TRAP', style: p.pixel(8.5, color: p.gold)),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  for (final d in kCbtDistortions)
                                    GestureDetector(
                                      onTap: () => setState(() => _distortion = d.name),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: _distortion == d.name ? p.cobalt : p.panelInset,
                                          border: Border.all(color: p.borderInk, width: 1.5),
                                        ),
                                        child: Text(
                                          d.name,
                                          style: p.body(
                                            11.5,
                                            color: _distortion == d.name ? Colors.white : p.ink,
                                            weight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              TextField(
                                controller: _reframeCtrl,
                                maxLines: 2,
                                decoration: const InputDecoration(
                                  labelText: 'Balanced Truth / Reframe',
                                  hintText: 'e.g. A peek never relaxes me. 10 min of rest will.',
                                ),
                              ),
                              const SizedBox(height: 12),
                              JrpgButton(
                                label: 'SAVE CBT REFRAME (+25 XP)',
                                color: p.emerald,
                                onTap: () async {
                                  if (_thoughtCtrl.text.trim().isEmpty ||
                                      _reframeCtrl.text.trim().isEmpty) {
                                    setState(() => _status = 'Fill in the automatic thought and balanced reframe first.');
                                    return;
                                  }
                                  await ctrl.saveThoughtRecord(
                                    distortion: _distortion,
                                    automaticThought: _thoughtCtrl.text.trim(),
                                    reframe: _reframeCtrl.text.trim(),
                                  );
                                  _situationCtrl.clear();
                                  _thoughtCtrl.clear();
                                  _reframeCtrl.clear();
                                  if (mounted) {
                                    setState(() => _status = 'CBT Thought Reframe saved! +25 XP, +15 Gold.');
                                  }
                                },
                              ),
                              if (hero.activeThoughtRecords.isNotEmpty) ...[
                                const SizedBox(height: 14),
                                Text('RECENT REFRAMES', style: p.pixel(9, color: p.inkMuted)),
                                const SizedBox(height: 6),
                                for (final tr in hero.activeThoughtRecords.take(4))
                                  Container(
                                    margin: const EdgeInsets.only(bottom: 8),
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: p.panelInset,
                                      border: Border.all(color: p.borderMuted, width: 1.5),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(tr.distortion.toUpperCase(), style: p.pixel(8, color: p.cobalt)),
                                        const SizedBox(height: 2),
                                        Text('Trap: "${tr.automaticThought}"', style: p.body(12, color: p.inkMuted)),
                                        Text('Truth: "${tr.reframe}"', style: p.body(12.5, weight: FontWeight.w700)),
                                      ],
                                    ),
                                  ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Weekly 6-Question Clinical Recovery Check-In (Adapted ICD-11 / CSBD-19 Domains, 0-24).
class ClinicalCheckInPage extends ConsumerStatefulWidget {
  const ClinicalCheckInPage({super.key});

  @override
  ConsumerState<ClinicalCheckInPage> createState() => _ClinicalCheckInPageState();
}

class _ClinicalCheckInPageState extends ConsumerState<ClinicalCheckInPage> {
  final List<int> _scores = List<int>.filled(6, 1);
  final List<int> _bpsScores = List<int>.filled(5, 0);
  final _noteCtrl = TextEditingController();
  String? _savedMsg;

  static const _scaleLabels = ['0 Never', '1 Rare', '2 Some', '3 Often', '4 Daily'];
  static const _bpsLabels = ['0 Never', '1 Occas.', '2 Often'];

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final SnesPalette p = ref.watch<SnesPalette>(snesPaletteProvider);
    final hero = ref.watch(rpgControllerProvider).value?.hero;
    if (hero == null) return const SizedBox.shrink();
    final total = _scores.fold<int>(0, (a, b) => a + b);
    final bpsTotal = _bpsScores.fold<int>(0, (a, b) => a + b);
    final bpsHistory = hero.activeBpsAssessments;
    final fmt = DateFormat('MMM d, y');

    return Scaffold(
      backgroundColor: p.ground,
      body: SafeArea(
        child: Column(
          children: [
            _ClinicalHeader(p: p, title: 'CLINICAL CHECK-IN'),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 700),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_savedMsg != null) ...[
                          JrpgWindow(
                            color: p.emerald.withValues(alpha: 0.16),
                            accentBorder: p.emerald,
                            padding: const EdgeInsets.all(12),
                            showStuds: false,
                            child: Text(_savedMsg!, style: p.body(12.5, weight: FontWeight.w700)),
                          ),
                          const SizedBox(height: 12),
                        ],

                        // VALIDATED BRIEF PORNOGRAPHY SCREEN (BPS-5; Kraus, Gola, Potenza et al.)
                        JrpgWindow(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text('VALIDATED BPS-5 SCREEN', style: p.pixel(10.5)),
                                  ),
                                  Text(
                                    '$bpsTotal/10',
                                    style: p.mono(
                                      15,
                                      color: bpsTotal < 4 ? p.emerald : p.amber,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Peer-reviewed 5-item Brief Pornography Screen (Kraus & Gola; past 2 weeks, 0-10; clinical cut-off >= 4). Self-monitoring only.',
                                style: p.body(12, color: p.inkMuted),
                              ),
                              const SizedBox(height: 12),
                              for (var i = 0; i < kBpsQuestions.length; i++) ...[
                                Text(
                                  '${i + 1}. ${kBpsQuestions[i]}',
                                  style: p.body(12.5, weight: FontWeight.w700),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    for (var v = 0; v <= 2; v++)
                                      Expanded(
                                        child: GestureDetector(
                                          onTap: () => setState(() => _bpsScores[i] = v),
                                          child: Container(
                                            margin: const EdgeInsets.symmetric(horizontal: 3),
                                            padding: const EdgeInsets.symmetric(vertical: 8),
                                            alignment: Alignment.center,
                                            decoration: BoxDecoration(
                                              color: _bpsScores[i] == v ? p.cobalt : p.panelInset,
                                              border: Border.all(color: p.borderInk, width: 1.5),
                                            ),
                                            child: Text(
                                              _bpsLabels[v],
                                              style: p.mono(
                                                10.5,
                                                color: _bpsScores[i] == v ? Colors.white : p.ink,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                              ],
                              JrpgButton(
                                label: 'SAVE BPS-5 SCREEN (+30 XP)',
                                color: p.cobalt,
                                textColor: Colors.white,
                                onTap: () async {
                                  await ref
                                      .read(rpgControllerProvider.notifier)
                                      .saveBpsAssessment(List<int>.from(_bpsScores));
                                  if (mounted) {
                                    setState(
                                      () => _savedMsg =
                                          'BPS-5 Screen saved ($bpsTotal/10 - ${bpsTotal < 4 ? "Below Cut-off" : "Elevated Vigilance"})! +30 XP, +20 G.',
                                    );
                                  }
                                },
                              ),
                              if (bpsHistory.isNotEmpty) ...[
                                const SizedBox(height: 12),
                                Text('BPS-5 LOGS', style: p.pixel(8.5, color: p.inkMuted)),
                                const SizedBox(height: 6),
                                for (var idx = 0; idx < bpsHistory.take(5).length; idx++)
                                  Builder(
                                    builder: (context) {
                                      final cur = bpsHistory[idx];
                                      final prior = idx + 1 < bpsHistory.length ? bpsHistory[idx + 1] : null;
                                      final delta = prior == null ? null : cur.totalScore - prior.totalScore;
                                      final deltaLabel = delta == null
                                          ? '-'
                                          : (delta == 0
                                              ? '0 vs prior'
                                              : '${delta > 0 ? "+$delta" : "$delta"} vs prior');
                                      return Container(
                                        margin: const EdgeInsets.only(bottom: 6),
                                        padding: const EdgeInsets.all(9),
                                        decoration: BoxDecoration(
                                          color: p.panelInset,
                                          border: Border.all(color: p.borderMuted, width: 1.5),
                                        ),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                fmt.format(cur.timestampUtc.toLocal()),
                                                style: p.pixel(8.5),
                                              ),
                                            ),
                                            Text(
                                              '${cur.totalScore}/10 ($deltaLabel)',
                                              style: p.mono(
                                                11,
                                                color: cur.totalScore < 4 ? p.emerald : p.amber,
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                              ],
                            ],
                          ),
                        ),

                        const SizedBox(height: 14),
                        JrpgWindow(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text('WEEKLY 6-DOMAIN SCORE', style: p.pixel(10.5)),
                                  ),
                                  Text(
                                    '$total/24',
                                    style: p.mono(
                                      15,
                                      color: total <= 6
                                          ? p.emerald
                                          : total <= 14
                                              ? p.amber
                                              : p.crimson,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Adapted from ICD-11 / CSBD recovery domains (self-tracking, not medical diagnosis). Lower scores show stronger neural recovery.',
                                style: p.body(12, color: p.inkMuted),
                              ),
                              const SizedBox(height: 14),
                              for (var i = 0; i < kClinicalQuestions.length; i++) ...[
                                Text('${i + 1}. ${kClinicalQuestions[i]}', style: p.body(13, weight: FontWeight.w700)),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    for (var v = 0; v <= 4; v++)
                                      Expanded(
                                        child: GestureDetector(
                                          onTap: () => setState(() => _scores[i] = v),
                                          child: Container(
                                            margin: const EdgeInsets.symmetric(horizontal: 2),
                                            padding: const EdgeInsets.symmetric(vertical: 7),
                                            alignment: Alignment.center,
                                            decoration: BoxDecoration(
                                              color: _scores[i] == v ? p.emerald : p.panelInset,
                                              border: Border.all(color: p.borderInk, width: 1.5),
                                            ),
                                            child: Text(
                                              _scaleLabels[v].split(' ').first,
                                              style: p.mono(
                                                11,
                                                color: _scores[i] == v
                                                    ? (p.isNight ? const Color(0xFF0A1014) : Colors.white)
                                                    : p.ink,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                              ],
                              TextField(
                                controller: _noteCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Weekly reflection note (optional)',
                                ),
                              ),
                              const SizedBox(height: 14),
                              JrpgButton(
                                label: 'SAVE WEEKLY CHECK-IN (+30 XP)',
                                color: p.emerald,
                                onTap: () async {
                                  await ref
                                      .read(rpgControllerProvider.notifier)
                                      .saveClinicalCheckIn(List<int>.from(_scores));
                                  _noteCtrl.clear();
                                  if (mounted) {
                                    setState(() => _savedMsg = 'Weekly Clinical Check-In saved ($total/24)! +30 XP, +20 Gold.');
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                        if (hero.activeClinicalCheckIns.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          JrpgWindow(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text('CHECK-IN HISTORY', style: p.pixel(10.5)),
                                const SizedBox(height: 10),
                                for (final c in hero.activeClinicalCheckIns.take(8))
                                  Container(
                                    margin: const EdgeInsets.only(bottom: 8),
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: p.panelInset,
                                      border: Border.all(color: p.borderMuted, width: 1.5),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(fmt.format(c.timestampUtc.toLocal()), style: p.pixel(9)),
                                        ),
                                        Text(
                                          '${c.totalScore}/24 (${c.severityBand})',
                                          style: p.mono(11.5, color: c.totalScore <= 8 ? p.emerald : p.amber),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ClinicalHeader extends StatelessWidget {
  const _ClinicalHeader({required this.p, required this.title});
  final SnesPalette p;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: p.panel,
                border: Border.all(color: p.borderInk, width: 2),
              ),
              child: Text('BACK', style: p.pixel(9.5)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: p.pixel(13),
            ),
          ),
        ],
      ),
    );
  }
}
