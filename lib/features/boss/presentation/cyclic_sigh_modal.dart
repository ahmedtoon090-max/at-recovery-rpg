import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/pixel_icons.dart';
import '../../../core/theme/retro_fx_widgets.dart';
import '../../../core/theme/snes_rpg_theme.dart';
import '../../home/application/rpg_controller.dart';

/// Stanford RCT Cyclic Physiological Sighing Bio-Resonator
/// (Balban, Spiegel & Huberman, Cell Reports Medicine 2023).
/// Pattern: 2.5s primary nasal inhale -> 1.5s sharp alveoli top-off inhale ->
/// 6.0s extended vagal exhale (10s cycle x 5 = 50s rapid autonomic reset).
class CyclicSighModal extends ConsumerStatefulWidget {
  const CyclicSighModal({super.key});

  @override
  ConsumerState<CyclicSighModal> createState() => _CyclicSighModalState();
}

class _CyclicSighModalState extends ConsumerState<CyclicSighModal>
    with SingleTickerProviderStateMixin {
  static const int _totalMs = 50000; // 5 cycles x 10,000 ms
  static const int _cycleMs = 10000;
  int _elapsedMs = 0;
  bool _running = false;
  bool _finished = false;
  int _urgeBefore = 7;
  int _urgeAfter = 2;
  Timer? _timer;
  late final AnimationController _shimmerCtrl;

  @override
  void initState() {
    super.initState();
    _shimmerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _shimmerCtrl.dispose();
    super.dispose();
  }

  void _startResonator() {
    _timer?.cancel();
    HapticFeedback.mediumImpact();
    setState(() {
      _running = true;
      _finished = false;
      _elapsedMs = 0;
    });
    _timer = Timer.periodic(const Duration(milliseconds: 100), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      final next = _elapsedMs + 100;
      if (next >= _totalMs) {
        t.cancel();
        HapticFeedback.heavyImpact();
        setState(() {
          _elapsedMs = _totalMs;
          _running = false;
          _finished = true;
        });
      } else {
        // Gentle haptic cue at each phase boundary inside the 10s cycle
        final inCyclePrev = _elapsedMs % _cycleMs;
        final inCycleNext = next % _cycleMs;
        if ((inCyclePrev < 2500 && inCycleNext >= 2500) ||
            (inCyclePrev < 4000 && inCycleNext >= 4000) ||
            inCycleNext < inCyclePrev) {
          HapticFeedback.selectionClick();
        }
        setState(() => _elapsedMs = next);
      }
    });
  }

  ({String label, double expansion, Color accent, String cue}) _currentPhase(SnesPalette p) {
    if (!_running && !_finished) {
      return (
        label: 'READY: 5 CYCLES (50S)',
        expansion: 0.30,
        accent: p.emerald,
        cue: 'Stanford RCT (Cell Reports Medicine 2023): Double nasal inhale pops collapsed alveoli; long slow mouth exhale triggers vagus nerve calm faster than mindfulness.',
      );
    }
    if (_finished) {
      return (
        label: '5/5 VAGAL CYCLES COMPLETE',
        expansion: 0.45,
        accent: p.gold,
        cue: 'Autonomic brake engaged! Heart-rate variability boosted and sympathetic urge arousal dropped. Claim your Vagal Sigh reward below.',
      );
    }
    final inCycle = _elapsedMs % _cycleMs;
    if (inCycle < 2500) {
      final t = inCycle / 2500.0;
      return (
        label: '1. NASAL INHALE (2.5S)',
        expansion: 0.22 + 0.53 * t, // 22% -> 75%
        accent: p.cobalt,
        cue: 'Breathe in steadily through your nose to fill ~75% of your lungs.',
      );
    }
    if (inCycle < 4000) {
      final t = (inCycle - 2500) / 1500.0;
      return (
        label: '2. SHARP TOP-OFF SIP (1.5S)',
        expansion: 0.75 + 0.25 * t, // 75% -> 100%
        accent: p.gold,
        cue: 'Take a second quick nasal sip on top to pop open collapsed lung alveoli and maximize CO2 offload!',
      );
    }
    final t = (inCycle - 4000) / 6000.0;
    return (
      label: '3. LONG VAGAL EXHALE (6.0S)',
      expansion: 1.0 - 0.78 * t, // 100% -> 22%
      accent: p.emerald,
      cue: 'Exhale slowly and completely through parted lips. Feel your heart rate slow down via the vagus nerve.',
    );
  }

  Future<void> _claimSigh() async {
    await ref.read(rpgControllerProvider.notifier).completeCyclicSigh(
          urgeBefore: _urgeBefore,
          urgeAfter: _urgeAfter,
        );
    if (mounted) Navigator.of(context, rootNavigator: true).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final SnesPalette p = ref.watch<SnesPalette>(snesPaletteProvider);
    final hero = ref.watch(rpgControllerProvider).value?.hero;
    if (hero == null) return const SizedBox.shrink();

    final progress = (_elapsedMs / _totalMs).clamp(0.0, 1.0);
    final cycleNum = _finished ? 5 : ((_elapsedMs ~/ _cycleMs) + 1).clamp(1, 5);
    final secsLeft = ((_totalMs - _elapsedMs) / 1000).ceil().clamp(0, 50);
    final phase = _currentPhase(p);

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.of(context, rootNavigator: true).maybePop(),
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          backgroundColor: p.ground,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 660),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'CYCLIC VAGAL SIGH',
                              style: p.pixel(14, color: p.emerald),
                            ),
                          ),
                          Text(
                            'DONE: ${hero.vagalSighSessions}',
                            style: p.mono(11.5, color: p.gold),
                          ),
                          const SizedBox(width: 10),
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => Navigator.of(context, rootNavigator: true).maybePop(),
                            child: Container(
                              width: 44,
                              height: 44,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: p.panel,
                                border: Border.all(color: p.borderOuter, width: 2),
                              ),
                              child: PixelIcon(PixelIconType.close, size: 18, color: p.ink),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // 60FPS 16-BIT DUAL-CHAMBER VAGAL RESONATOR STAGE
                      Container(
                        height: 214,
                        decoration: BoxDecoration(
                          color: const Color(0xFF0A1226),
                          border: Border.all(color: p.borderOuter, width: 3),
                          boxShadow: [
                            BoxShadow(
                              color: p.shadowInk.withValues(alpha: 0.6),
                              offset: const Offset(0, 4),
                              blurRadius: 0,
                            ),
                          ],
                        ),
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: AnimatedBuilder(
                                animation: _shimmerCtrl,
                                builder: (context, _) => CustomPaint(
                                  painter: _PixelVagalResonatorPainter(
                                    expansion: phase.expansion,
                                    shimmer: _shimmerCtrl.value,
                                    accent: phase.accent,
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              top: 10,
                              left: 10,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                                color: const Color(0xFF0D1433).withValues(alpha: 0.92),
                                child: Text(
                                  _running
                                      ? 'CYCLE $cycleNum/5 | ${secsLeft}S'
                                      : (_finished ? 'COMPLETE' : 'STANFORD RCT'),
                                  style: p.pixel(9.5, color: const Color(0xFF34E0A1)),
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 10,
                              left: 12,
                              right: 12,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF0D1433).withValues(alpha: 0.92),
                                  border: Border.all(color: phase.accent, width: 1.8),
                                ),
                                child: Text(
                                  phase.label,
                                  textAlign: TextAlign.center,
                                  style: p.pixel(10, color: Colors.white),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),
                      JrpgBar(
                        label: 'RESONANCE CYCLES',
                        valueText: '${(progress * 100).round()}%',
                        progress: progress,
                        fillColor: phase.accent,
                      ),
                      const SizedBox(height: 12),

                      TypewriterDialogueBox(
                        speaker: 'STANFORD NEURO-PROTOCOL',
                        portraitAsset: hero.activePet.asset,
                        accentColor: phase.accent,
                        text: phase.cue,
                      ),

                      const SizedBox(height: 12),
                      JrpgWindow(
                        padding: const EdgeInsets.all(14),
                        showStuds: false,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'URGE START: $_urgeBefore/10',
                                    style: p.pixel(9.5, color: p.crimson),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    'URGE NOW: $_urgeAfter/10',
                                    textAlign: TextAlign.end,
                                    style: p.pixel(9.5, color: p.emerald),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                JrpgButton(
                                  label: 'START -1',
                                  compact: true,
                                  outlined: true,
                                  onTap: () => setState(
                                    () => _urgeBefore = (_urgeBefore - 1).clamp(1, 10),
                                  ),
                                ),
                                JrpgButton(
                                  label: 'START +1',
                                  compact: true,
                                  outlined: true,
                                  onTap: () => setState(
                                    () => _urgeBefore = (_urgeBefore + 1).clamp(1, 10),
                                  ),
                                ),
                                JrpgButton(
                                  label: 'NOW -1',
                                  compact: true,
                                  outlined: true,
                                  onTap: () => setState(
                                    () => _urgeAfter = (_urgeAfter - 1).clamp(1, 10),
                                  ),
                                ),
                                JrpgButton(
                                  label: 'NOW +1',
                                  compact: true,
                                  outlined: true,
                                  onTap: () => setState(
                                    () => _urgeAfter = (_urgeAfter + 1).clamp(1, 10),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),
                      if (!_running && !_finished)
                        JrpgButton(
                          label: 'START 50S CYCLIC SIGH (2-INHALE + LONG EXHALE)',
                          color: p.emerald,
                          icon: PixelIcon(
                            PixelIconType.wind,
                            size: 16,
                            color: p.isNight ? const Color(0xFF071018) : Colors.white,
                          ),
                          onTap: _startResonator,
                        )
                      else
                        JrpgButton(
                          label: _finished
                              ? 'CLAIM VAGAL SIGH (+30 XP, +20 G)'
                              : 'CALM RESTORED -> LOG VAGAL SIGH (+30 XP)',
                          color: p.gold,
                          textColor: const Color(0xFF1A120B),
                          icon: const PixelIcon(
                            PixelIconType.check,
                            size: 16,
                            color: Color(0xFF1A120B),
                          ),
                          onTap: _claimSigh,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PixelVagalResonatorPainter extends CustomPainter {
  const _PixelVagalResonatorPainter({
    required this.expansion,
    required this.shimmer,
    required this.accent,
  });

  final double expansion;
  final double shimmer;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.5;
    final cy = size.height * 0.46;

    // Subtle 16-bit background grid lines
    final gridP = Paint()
      ..color = const Color(0xFF233463).withValues(alpha: 0.45)
      ..strokeWidth = 1;
    for (var x = 0.0; x < size.width; x += 16) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridP);
    }
    for (var y = 0.0; y < size.height; y += 16) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridP);
    }

    // Concentric pixel vagal aura squares
    final maxR = math.min(size.width, size.height) * 0.34;
    final r = (18.0 + maxR * expansion).clamp(18.0, maxR + 18.0);
    final outerP = Paint()
      ..color = accent.withValues(alpha: 0.22)
      ..style = PaintingStyle.fill;
    final midP = Paint()
      ..color = accent.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    final coreP = Paint()
      ..color = accent
      ..style = PaintingStyle.fill;

    canvas.drawRect(Rect.fromCenter(center: Offset(cx, cy), width: r * 2.4, height: r * 1.65), outerP);
    canvas.drawRect(Rect.fromCenter(center: Offset(cx, cy), width: r * 1.9, height: r * 1.3), midP);

    // Dual pixel lung chambers (left + right alveoli blocks)
    final chamberW = (18.0 + 36.0 * expansion).roundToDouble();
    final chamberH = (24.0 + 44.0 * expansion).roundToDouble();
    canvas.drawRect(
      Rect.fromCenter(center: Offset(cx - chamberW * 0.65, cy), width: chamberW, height: chamberH),
      coreP,
    );
    canvas.drawRect(
      Rect.fromCenter(center: Offset(cx + chamberW * 0.65, cy), width: chamberW, height: chamberH),
      coreP,
    );

    // Central vagus nerve stem + alveoli top-off sparkles when expansion > 0.75
    canvas.drawRect(
      Rect.fromCenter(center: Offset(cx, cy - chamberH * 0.45), width: 8, height: 18),
      Paint()..color = const Color(0xFFFFE599),
    );
    if (expansion >= 0.76) {
      final sparkP = Paint()..color = const Color(0xFFFFF3C4);
      for (var i = 0; i < 6; i++) {
        final ang = (i / 6.0) * math.pi * 2 + shimmer * math.pi * 2;
        final sx = cx + math.cos(ang) * (r * 1.15);
        final sy = cy + math.sin(ang) * (r * 0.75);
        canvas.drawRect(Rect.fromLTWH(sx - 3, sy - 3, 6, 6), sparkP);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PixelVagalResonatorPainter old) =>
      old.expansion != expansion || old.shimmer != shimmer || old.accent != accent;
}
