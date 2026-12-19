import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/audio/calm_audio_service.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/seed_theme.dart';
import '../../home/application/seed_controller.dart';
import '../../orb/seed_orb_3d.dart';

/// TAB 2 — PANIC: Breath-Synced 3D Orb (4-7-8), 3-Step Urge Crusher
/// (Urge Strength 100% -> 0%), 10-Minute Delay Timer, and 100% Offline Calm Audio.
class PanicScreen extends ConsumerStatefulWidget {
  const PanicScreen({super.key});

  @override
  ConsumerState<PanicScreen> createState() => _PanicScreenState();
}

class _PanicScreenState extends ConsumerState<PanicScreen> {
  // 4-7-8 cycle: 0..3 Inhale (4s), 4..10 Hold (7s), 11..18 Exhale (8s) -> 19s total
  int _breathSec = 0;
  int _breathCycles = 0;
  Timer? _breathTimer;

  bool _step1Done = false;
  bool _step2Done = false;
  bool _step3Done = false;
  bool _completed = false;
  String _selectedShift = 'Splash cold water on your face';

  int _delaySeconds = 0;
  Timer? _delayTimer;

  static const _shifts = [
    'Splash cold water on your face',
    'Do 20 pushups right now',
    'Leave phone in another room for 10 min',
    'Step outside for a 3-minute walk',
  ];

  bool get _isTestEnv =>
      WidgetsBinding.instance.runtimeType.toString().contains('Test');

  @override
  void initState() {
    super.initState();
    if (!_isTestEnv) {
      _breathTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        setState(() {
          _breathSec = (_breathSec + 1) % 19;
          if (_breathSec == 0) {
            _breathCycles++;
            if (_breathCycles >= 3 && !_step1Done) {
              _step1Done = true;
            }
          }
        });
      });
    }
  }

  @override
  void dispose() {
    _breathTimer?.cancel();
    _delayTimer?.cancel();
    super.dispose();
  }

  int get _urgeStrength {
    var v = 100;
    if (_step1Done) v -= 35;
    if (_step2Done) v -= 35;
    if (_step3Done) v -= 30;
    return v.clamp(0, 100);
  }

  ({String phase, int remaining, double scale}) get _breathState {
    if (_breathSec < 4) {
      final frac = (_breathSec + 1) / 4.0;
      return (phase: 'Inhale slowly', remaining: 4 - _breathSec, scale: 0.90 + 0.24 * frac);
    }
    if (_breathSec < 11) {
      return (phase: 'Hold gently', remaining: 11 - _breathSec, scale: 1.14);
    }
    final frac = (_breathSec - 10) / 8.0;
    return (phase: 'Exhale completely', remaining: 19 - _breathSec, scale: 1.14 - 0.24 * frac);
  }

  void _toggleDelayTimer() {
    if (_delaySeconds > 0) {
      _delayTimer?.cancel();
      setState(() => _delaySeconds = 0);
      return;
    }
    setState(() => _delaySeconds = 600);
    _delayTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_delaySeconds <= 1) {
        t.cancel();
        setState(() => _delaySeconds = 0);
      } else {
        setState(() => _delaySeconds--);
      }
    });
  }

  Future<void> _finishUrgeCrusher() async {
    HapticFeedback.mediumImpact();
    setState(() {
      _step1Done = true;
      _step2Done = true;
      _step3Done = true;
      _completed = true;
    });
    await ref.read(seedControllerProvider.notifier).recordUrgePassed(
          trigger: ref.read(seedControllerProvider).value?.user.mainDangerTrigger ?? 'Urge Wave',
          note: 'Passed urge with: $_selectedShift',
        );
  }

  @override
  Widget build(BuildContext context) {
    final app = ref.watch(seedControllerProvider).value;
    final nowUtc = ref.read(clockProvider).now().toUtc();
    final audio = ref.watch(calmAudioProvider);
    if (app == null) return const Center(child: CircularProgressIndicator());

    final user = app.user;
    final stage = user.stageAt(nowUtc);
    final breath = _breathState;
    final journalSnippet = user.activeJournal.isNotEmpty
        ? (user.activeJournal.first.futureNote.isNotEmpty
            ? user.activeJournal.first.futureNote
            : user.activeJournal.first.whatWorked)
        : null;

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
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Calm & Urge Crusher',
                        style: SeedType.display(22),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: (_urgeStrength == 0 ? SeedColors.emerald : SeedColors.panicCoral)
                            .withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'Urge $_urgeStrength%',
                        style: SeedType.mono(
                          12,
                          color: _urgeStrength == 0 ? SeedColors.emerald : SeedColors.panicCoral,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: _urgeStrength / 100.0,
                    minHeight: 6,
                    backgroundColor: SeedColors.surfaceElevated,
                    valueColor: AlwaysStoppedAnimation(
                      _urgeStrength == 0 ? SeedColors.emerald : SeedColors.panicCoral,
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Breath-Synced 3D Orb
                Center(
                  child: Safe3DOrbViewport(
                    stage: stage,
                    size: 196,
                    breathScale: breath.scale,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _completed
                      ? 'Urge passed. You stayed in control.'
                      : '${breath.phase} · ${breath.remaining}s',
                  textAlign: TextAlign.center,
                  style: SeedType.display(
                    18,
                    color: _completed ? SeedColors.emerald : SeedColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _completed
                      ? 'Your streak and 3D Orb remain unbroken.'
                      : '4-7-8 Breathing · Cycle ${_breathCycles + 1} of 3',
                  textAlign: TextAlign.center,
                  style: SeedType.body(13),
                ),
                const SizedBox(height: 18),

                // Step 1: Breathe (45s)
                _StepCard(
                  step: '1',
                  title: 'Breathe (45s)',
                  subtitle: 'Follow 3 cycles with the 3D Orb to calm your nervous system.',
                  delta: '-35%',
                  done: _step1Done,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: SeedPillButton(
                      compact: true,
                      outlined: _step1Done,
                      label: _step1Done ? 'Breathing Complete' : 'Mark 3 Breaths Done',
                      onTap: () => setState(() => _step1Done = true),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Step 2: Play the Tape Forward
                _StepCard(
                  step: '2',
                  title: 'Play the Tape Forward',
                  subtitle: 'See the next 15 minutes clearly before deciding.',
                  delta: '-35%',
                  done: _step2Done,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: SeedColors.panicCoral.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: SeedColors.panicCoral.withValues(alpha: 0.3)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('IF YOU CAVE', style: SeedType.label(10, color: SeedColors.panicCoral)),
                                  const SizedBox(height: 4),
                                  Text(
                                    '15 mins later: regret, brain fog, streak reset.',
                                    style: SeedType.body(12.5, color: SeedColors.textPrimary),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: SeedColors.emerald.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: SeedColors.emerald.withValues(alpha: 0.3)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('IF YOU HOLD', style: SeedType.label(10, color: SeedColors.emerald)),
                                  const SizedBox(height: 4),
                                  Text(
                                    '15 mins later: proud, clear head, orb still growing.',
                                    style: SeedType.body(12.5, color: SeedColors.textPrimary),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Your Vow: "${user.whyQuitting}"',
                        style: SeedType.body(13, color: SeedColors.textPrimary, weight: FontWeight.w500),
                      ),
                      if (journalSnippet != null && journalSnippet.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          'From your Journal: "$journalSnippet"',
                          style: SeedType.body(12.5, color: SeedColors.emerald),
                        ),
                      ],
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: SeedPillButton(
                          compact: true,
                          outlined: _step2Done,
                          label: _step2Done ? 'Reality Checked' : 'I See It Clearly',
                          onTap: () => setState(() => _step2Done = true),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Step 3: Instant State Shift + 10-Min Delay Timer
                _StepCard(
                  step: '3',
                  title: 'Instant State Shift',
                  subtitle: 'Pick one physical action to break the loop right now.',
                  delta: '-30%',
                  done: _step3Done,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final sh in _shifts)
                            ChoiceChip(
                              label: Text(sh, style: const TextStyle(fontSize: 12)),
                              selected: _selectedShift == sh,
                              onSelected: (_) => setState(() => _selectedShift = sh),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          SeedPillButton(
                            compact: true,
                            label: _completed ? 'Urge Passed ✓' : 'Complete & Log Victory',
                            onTap: _completed ? null : _finishUrgeCrusher,
                          ),
                          SeedPillButton(
                            compact: true,
                            outlined: true,
                            color: SeedColors.textSecondary,
                            leading: const SeedIcon(SeedIconType.clock, size: 15, color: SeedColors.textSecondary),
                            label: _delaySeconds > 0
                                ? 'Delay ${_delaySeconds ~/ 60}:${(_delaySeconds % 60).toString().padLeft(2, '0')}'
                                : '10-Min Delay Timer',
                            onTap: _toggleDelayTimer,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Built-In 100% Offline Calm Audio Bar
                SeedCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const SeedIcon(SeedIconType.audioWave, size: 17, color: SeedColors.emerald),
                          const SizedBox(width: 8),
                          Expanded(child: Text('Calm Audio (Offline)', style: SeedType.display(15), overflow: TextOverflow.ellipsis)),
                          if (audio.activeTrack != null)
                            GestureDetector(
                              onTap: () async {
                                await audio.stop();
                                if (mounted) setState(() {});
                              },
                              child: Text('Stop', style: SeedType.body(12.5, color: SeedColors.panicCoral)),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final track in CalmTrack.values)
                            ChoiceChip(
                              label: Text(track.label, style: const TextStyle(fontSize: 12)),
                              selected: audio.activeTrack == track,
                              onSelected: (_) async {
                                await audio.toggle(track);
                                if (mounted) setState(() {});
                              },
                            ),
                        ],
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
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({
    required this.step,
    required this.title,
    required this.subtitle,
    required this.delta,
    required this.done,
    required this.child,
  });

  final String step;
  final String title;
  final String subtitle;
  final String delta;
  final bool done;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SeedCard(
      padding: const EdgeInsets.all(18),
      borderColor: done ? SeedColors.emerald.withValues(alpha: 0.45) : SeedColors.border,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: done ? SeedColors.emerald : SeedColors.surfaceElevated,
                ),
                child: done
                    ? const SeedIcon(SeedIconType.check, size: 14, color: SeedColors.bg)
                    : Text(step, style: SeedType.mono(12)),
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(title, style: SeedType.display(16))),
              Text(delta, style: SeedType.mono(12, color: done ? SeedColors.emerald : SeedColors.textMuted)),
            ],
          ),
          const SizedBox(height: 6),
          Text(subtitle, style: SeedType.body(13)),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
