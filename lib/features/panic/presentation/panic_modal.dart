import 'dart:async';
import 'dart:math' as math;

import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_icons.dart';
import '../../../core/theme/v10_theme.dart';
import '../../home/application/recovery_controller.dart';
import '../../home/domain/recovery_models.dart';
import '../../orb/seed_orb_3d.dart';

/// Full-Screen Panic Modal launched from Home's Big Red Panic Button.
/// Clean 2-mode toggle: Boss Battle (Gamified) | Calm Relief (Minimal 3D Orb).
class PanicModalScreen extends ConsumerStatefulWidget {
  const PanicModalScreen({super.key, this.initialCalmMode = false});

  final bool initialCalmMode;

  @override
  ConsumerState<PanicModalScreen> createState() => _PanicModalScreenState();
}

class _PanicModalScreenState extends ConsumerState<PanicModalScreen>
    with SingleTickerProviderStateMixin {
  late bool _calmMode;
  int _bossIdx = 0;
  int _bossHp = 100;
  bool _hitFlash = false;
  bool _completed = false;
  String _feedback = 'Choose any step below to weaken the urge right now.';
  double _breathScale = 1.0;
  String? _breathLabel;
  int _delaySecs = 0;
  Timer? _breathTimer;
  Timer? _delayTimer;
  late final AnimationController _shakeCtrl;

  @override
  void initState() {
    super.initState();
    _calmMode = widget.initialCalmMode;
    _shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
  }

  @override
  void dispose() {
    _breathTimer?.cancel();
    _delayTimer?.cancel();
    _shakeCtrl.dispose();
    super.dispose();
  }

  UrgeBossDef get _boss => kUrgeBosses[_bossIdx];

  Future<void> _applyStep(int damage, String message) async {
    if (_completed) return;
    HapticFeedback.mediumImpact();
    _shakeCtrl.forward(from: 0);
    final nextHp = (_bossHp - damage).clamp(0, 100);
    setState(() {
      _bossHp = nextHp;
      _hitFlash = true;
      _feedback = message;
    });
    Future<void>.delayed(const Duration(milliseconds: 140), () {
      if (mounted) setState(() => _hitFlash = false);
    });
    if (nextHp == 0) {
      setState(() => _completed = true);
      await ref.read(recoveryControllerProvider.notifier).recordPanicVictory();
    }
  }

  void _runBreathCycle() {
    _breathTimer?.cancel();
    var phaseIdx = 0;
    const phases = [('INHALE', 4, 1.22), ('HOLD', 7, 1.22), ('EXHALE', 8, 0.88)];
    var left = phases[0].$2;
    setState(() {
      _breathLabel = '${phases[0].$1} ($left s)';
      _breathScale = phases[0].$3;
    });
    _breathTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (left > 1) {
        left -= 1;
        setState(() => _breathLabel = '${phases[phaseIdx].$1} ($left s)');
      } else {
        phaseIdx += 1;
        if (phaseIdx >= phases.length) {
          t.cancel();
          setState(() {
            _breathLabel = null;
            _breathScale = 1.0;
          });
          _applyStep(30, '4-7-8 calm breath complete! Heart rate slowed and urge dropped.');
        } else {
          left = phases[phaseIdx].$2;
          setState(() {
            _breathLabel = '${phases[phaseIdx].$1} ($left s)';
            _breathScale = phases[phaseIdx].$3;
          });
        }
      }
    });
  }

  void _toggleDelay() {
    if (_delaySecs > 0) {
      _delayTimer?.cancel();
      setState(() => _delaySecs = 0);
      return;
    }
    setState(() => _delaySecs = 600);
    _delayTimer?.cancel();
    _delayTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_delaySecs <= 1) {
        t.cancel();
        setState(() => _delaySecs = 0);
        _applyStep(35, '10-minute delay complete! The peak craving wave passed.');
      } else {
        setState(() => _delaySecs -= 1);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette p = ref.watch<AppPalette>(appPaletteProvider);
    final session = ref.watch(recoveryControllerProvider).value;
    if (session == null) return const SizedBox.shrink();
    final data = session.data;
    final stage = orbStageForDays(data.currentDays(clock.now().toUtc()));
    final spells = data.activeSpells;

    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Top header + Close
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _calmMode ? 'CALM RELIEF' : 'URGE BOSS BATTLE',
                          style: p.heading(16, color: p.panicCoral),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: p.surface,
                            borderRadius: BorderRadius.circular(p.radius),
                            border: Border.all(color: p.borderSoft),
                          ),
                          child: AppIcon(AppIconType.close, size: 18, color: p.textPrimary),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // 2-Mode Toggle: Boss Battle | Calm Relief
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          label: 'BOSS BATTLE',
                          compact: true,
                          color: !_calmMode ? p.panicCoral : p.surface,
                          textColor: !_calmMode ? Colors.white : p.textSecondary,
                          onTap: () => setState(() => _calmMode = false),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: AppButton(
                          label: 'CALM RELIEF',
                          compact: true,
                          color: _calmMode ? p.emerald : p.surface,
                          textColor: _calmMode ? const Color(0xFF070A12) : p.textSecondary,
                          onTap: () => setState(() => _calmMode = true),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Single Focal Centerpiece (Boss Arena OR 3D Breathing Orb)
                  AnimatedBuilder(
                    animation: _shakeCtrl,
                    builder: (context, child) {
                      final dx = math.sin(_shakeCtrl.value * math.pi * 6) *
                          6 *
                          (1 - _shakeCtrl.value);
                      return Transform.translate(offset: Offset(dx, 0), child: child);
                    },
                    child: AppCard(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (!_calmMode) ...[
                            Row(
                              children: [
                                Expanded(
                                  child: Text(_boss.name.toUpperCase(), style: p.heading(14)),
                                ),
                                GestureDetector(
                                  onTap: () => setState(() => _bossIdx = (_bossIdx + 1) % kUrgeBosses.length),
                                  child: Text('SWITCH BOSS', style: p.mono(10, color: p.accent)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            AppStatBar(
                              label: 'URGE INTENSITY / HP',
                              valueText: '$_bossHp / 100',
                              progress: _bossHp / 100.0,
                              fillColor: p.ruby,
                            ),
                            const SizedBox(height: 16),
                            Center(
                              child: AnimatedOpacity(
                                duration: const Duration(milliseconds: 120),
                                opacity: _hitFlash ? 0.35 : 1.0,
                                child: Image.asset(
                                  _completed ? ThemeAssets.lootChest : _boss.asset,
                                  width: 112,
                                  height: 112,
                                  filterQuality: FilterQuality.none,
                                ),
                              ),
                            ),
                          ] else ...[
                            Safe3DOrbViewport(
                              stage: stage,
                              height: 190,
                              breathScale: _breathScale,
                            ),
                            const SizedBox(height: 8),
                            AppStatBar(
                              label: 'URGE INTENSITY',
                              valueText: '$_bossHp%',
                              progress: _bossHp / 100.0,
                              fillColor: p.emerald,
                            ),
                          ],
                          if (_breathLabel != null) ...[
                            const SizedBox(height: 10),
                            Center(
                              child: Text(
                                '4-7-8 BREATHING · $_breathLabel',
                                style: p.heading(13, color: p.emerald),
                              ),
                            ),
                          ],
                          const SizedBox(height: 12),
                          Text(
                            _completed
                                ? 'URGE DEFEATED! Loot Chest opened: +75 XP, +40 Gold, +10 HP.'
                                : _feedback,
                            textAlign: TextAlign.center,
                            style: p.body(
                              13,
                              color: _completed ? p.emerald : p.textPrimary,
                              weight: FontWeight.w600,
                            ),
                          ),
                          if (_completed) ...[
                            const SizedBox(height: 14),
                            AppButton(
                              label: 'RETURN TO HOME',
                              color: p.emerald,
                              textColor: const Color(0xFF070A12),
                              onTap: () => Navigator.of(context).pop(),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Personal "Why I'm Quitting" Vow Banner
                  AppCard(
                    color: p.surfaceAlt,
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('WHY I AM QUITTING', style: p.mono(10, color: p.gold)),
                        const SizedBox(height: 4),
                        Text(data.whyQuitting, style: p.body(13, weight: FontWeight.w600)),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // 4 Fast Action Steps
                  AppButton(
                    label: '1. 4-7-8 BREATHING (-30 HP)',
                    color: p.emerald,
                    textColor: const Color(0xFF070A12),
                    icon: AppIcon(AppIconType.wind, size: 16, color: const Color(0xFF070A12)),
                    onTap: () {
                      _runBreathCycle();
                      _applyStep(30, 'Inhale 4s · Hold 7s · Exhale 8s. Watch the urge crest and drop.');
                    },
                  ),
                  const SizedBox(height: 10),
                  AppButton(
                    label: '2. PLAY THE TAPE FORWARD (-30 HP)',
                    color: p.accent,
                    icon: AppIcon(AppIconType.brain, size: 16, color: Colors.white),
                    onTap: () => _applyStep(
                      30,
                      '15m after caving = fog & regret. 15m after holding = pride & clarity. ${_boss.reframe}',
                    ),
                  ),
                  const SizedBox(height: 10),
                  AppButton(
                    label: '3. CAST IF-THEN SPELL (-40 CRIT!)',
                    color: p.gold,
                    textColor: const Color(0xFF1F1633),
                    icon: AppIcon(AppIconType.sparkle, size: 16, color: const Color(0xFF1F1633)),
                    onTap: () async {
                      final sp = spells.isNotEmpty ? spells.first : null;
                      if (sp != null) {
                        await ref.read(recoveryControllerProvider.notifier).castSpell(sp.id);
                      }
                      await _applyStep(
                        40,
                        sp != null
                            ? 'IF ${sp.triggerCue} -> THEN ${sp.actionPlan}'
                            : 'Put the phone in another room immediately!',
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: AppButton(
                          label: '4. PHYSICAL RESET (-35 HP)',
                          color: p.panicCoral,
                          icon: AppIcon(AppIconType.flame, size: 16, color: Colors.white),
                          onTap: () => _applyStep(
                            35,
                            'Stand up now: 20 pushups, cold water splash, or walk into another room!',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: AppButton(
                          label: _delaySecs > 0
                              ? '${(_delaySecs ~/ 60).toString().padLeft(2, '0')}:${(_delaySecs % 60).toString().padLeft(2, '0')}'
                              : '10M LOCK',
                          compact: true,
                          outlined: true,
                          onTap: _toggleDelay,
                        ),
                      ),
                    ],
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
