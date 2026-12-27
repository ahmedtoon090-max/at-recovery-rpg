import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/pixel_icons.dart';
import '../../../core/theme/retro_fx_widgets.dart';
import '../../../core/theme/snes_rpg_theme.dart';
import '../../home/application/rpg_controller.dart';

/// Full-Screen 90-Second Pixel Wave Urge Surfer (ACT / MBRP Cue Extinction).
/// Trains inhibitory learning: observe the craving wave rise, crest, and fade
/// without acting out -> earns a permanent Cue Extinction Rep +35 XP, +25 G.
class UrgeSurferModal extends ConsumerStatefulWidget {
  const UrgeSurferModal({super.key});

  @override
  ConsumerState<UrgeSurferModal> createState() => _UrgeSurferModalState();
}

class _UrgeSurferModalState extends ConsumerState<UrgeSurferModal>
    with SingleTickerProviderStateMixin {
  static const int _totalSecs = 90;
  int _secsLeft = _totalSecs;
  bool _running = false;
  bool _finished = false;
  int _urgeBefore = 7;
  int _urgeAfter = 2;
  Timer? _timer;
  late final AnimationController _waveCtrl;

  @override
  void initState() {
    super.initState();
    _waveCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _waveCtrl.dispose();
    super.dispose();
  }

  void _startSurf() {
    _timer?.cancel();
    setState(() {
      _running = true;
      _finished = false;
      _secsLeft = _totalSecs;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_secsLeft <= 1) {
        t.cancel();
        setState(() {
          _secsLeft = 0;
          _running = false;
          _finished = true;
        });
      } else {
        setState(() => _secsLeft -= 1);
      }
    });
  }

  String _phaseGuidance() {
    final elapsed = _totalSecs - _secsLeft;
    if (!_running && !_finished) {
      return 'Neuroscience (ACT / MBRP): A craving wave peaks and subsides in ~90 seconds if you do not feed it. Tap START 90S SURF and watch it pass.';
    }
    if (_finished) {
      return 'Wave survived! Your brain just recorded a Cue Extinction Rep: a trigger fired, you stayed calm, and the craving faded.';
    }
    if (elapsed < 30) {
      return 'PHASE 1 (RISE): Notice where the urge sits in your body (chest, stomach, hands). Do not fight it; simply label it "just a craving wave."';
    }
    if (elapsed < 60) {
      return 'PHASE 2 (CREST): Breathe in 4s, exhale slowly for 6s. Imagine standing on a pixel raft riding over the crest of the wave.';
    }
    return 'PHASE 3 (EBB): Feel the peak softening. Every second you ride without peeking rewires your striatum toward freedom.';
  }

  Future<void> _saveRep() async {
    await ref.read(rpgControllerProvider.notifier).completeUrgeSurf(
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
    final progress = (_totalSecs - _secsLeft) / _totalSecs;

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
                            child: Text('90S URGE SURFER', style: p.pixel(14, color: p.cobalt)),
                          ),
                          Text(
                            'REPS: ${hero.extinctionReps}',
                            style: p.mono(11.5, color: p.gold),
                          ),
                          const SizedBox(width: 10),
                          GestureDetector(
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

                      // 60FPS 16-BIT PIXEL OCEAN WAVE CANVAS
                      Container(
                        height: 200,
                        decoration: BoxDecoration(
                          color: const Color(0xFF0A142E),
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
                                animation: _waveCtrl,
                                builder: (context, _) => CustomPaint(
                                  painter: _PixelOceanWavePainter(
                                    phase: _waveCtrl.value,
                                    progress: progress,
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              top: 12,
                              left: 12,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                color: const Color(0xFF0D1433).withValues(alpha: 0.9),
                                child: Text(
                                  '${_secsLeft}s REMAINING',
                                  style: p.pixel(11, color: const Color(0xFF34E0A1)),
                                ),
                              ),
                            ),
                            Positioned(
                              top: 12,
                              right: 12,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                                color: const Color(0xFF0D1433).withValues(alpha: 0.9),
                                child: Text(
                                  'MBRP EXTINCTION',
                                  style: p.pixel(8.5, color: const Color(0xFFFFCA4B)),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),
                      JrpgBar(
                        label: 'WAVE PROGRESS',
                        valueText: '${(progress * 100).round()}%',
                        progress: progress,
                        fillColor: p.cobalt,
                      ),
                      const SizedBox(height: 12),

                      TypewriterDialogueBox(
                        speaker: 'URGE SURFER SAGE',
                        portraitAsset: hero.activePet.asset,
                        accentColor: p.cobalt,
                        text: _phaseGuidance(),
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
                                Expanded(child: Text('URGE START: $_urgeBefore/10', style: p.pixel(9.5, color: p.crimson))),
                                Expanded(child: Text('URGE NOW: $_urgeAfter/10', textAlign: TextAlign.end, style: p.pixel(9.5, color: p.emerald))),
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
                                  onTap: () => setState(() => _urgeBefore = (_urgeBefore - 1).clamp(1, 10)),
                                ),
                                JrpgButton(
                                  label: 'START +1',
                                  compact: true,
                                  outlined: true,
                                  onTap: () => setState(() => _urgeBefore = (_urgeBefore + 1).clamp(1, 10)),
                                ),
                                JrpgButton(
                                  label: 'NOW -1',
                                  compact: true,
                                  outlined: true,
                                  onTap: () => setState(() => _urgeAfter = (_urgeAfter - 1).clamp(1, 10)),
                                ),
                                JrpgButton(
                                  label: 'NOW +1',
                                  compact: true,
                                  outlined: true,
                                  onTap: () => setState(() => _urgeAfter = (_urgeAfter + 1).clamp(1, 10)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),
                      if (!_running && !_finished)
                        JrpgButton(
                          label: 'START 90-SECOND PIXEL WAVE SURF',
                          color: p.cobalt,
                          textColor: Colors.white,
                          icon: const PixelIcon(PixelIconType.wind, size: 16, color: Colors.white),
                          onTap: _startSurf,
                        )
                      else
                        JrpgButton(
                          label: _finished
                              ? 'CLAIM EXTINCTION REP (+35 XP, +25 G)'
                              : 'WAVE SUBSIDED EARLY -> LOG REP (+35 XP)',
                          color: p.emerald,
                          icon: PixelIcon(
                            PixelIconType.check,
                            size: 16,
                            color: p.isNight ? const Color(0xFF071018) : Colors.white,
                          ),
                          onTap: _saveRep,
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

class _PixelOceanWavePainter extends CustomPainter {
  const _PixelOceanWavePainter({required this.phase, required this.progress});
  final double phase;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Twinkling night sky pixels
    final starP = Paint()..color = const Color(0xFFFFE599).withValues(alpha: 0.8);
    for (var i = 0; i < 12; i++) {
      final sx = ((i * 57 + 18) % w.toInt()).toDouble();
      final sy = 18.0 + (i * 19) % 58;
      canvas.drawRect(Rect.fromLTWH(sx, sy, 3, 3), starP);
    }

    // Wave height peaks at 50% progress then subsides (true urge wave curve)
    final envelope = math.sin(progress.clamp(0.05, 0.95) * math.pi);
    final amp = 10.0 + envelope * 26.0;
    final baseY = h * 0.66 - envelope * 16.0;

    // Stepped 16-bit pixel columns for back & front ocean waves
    const colW = 8.0;
    final backWave = Paint()..color = const Color(0xFF1F4B8F);
    final frontWave = Paint()..color = const Color(0xFF34A8C7);
    final foam = Paint()..color = const Color(0xFFD8F6FF);

    for (var x = 0.0; x < w; x += colW) {
      final yBack = baseY - 12 + math.sin((x / 52) + phase * math.pi * 2) * (amp * 0.7);
      canvas.drawRect(Rect.fromLTWH(x, yBack, colW, h - yBack), backWave);

      final yFront = baseY + math.sin((x / 38) - phase * math.pi * 2) * amp;
      canvas.drawRect(Rect.fromLTWH(x, yFront, colW, h - yFront), frontWave);
      canvas.drawRect(Rect.fromLTWH(x, yFront, colW, 4), foam);
    }

    // Little pixel lantern raft riding the wave center
    final raftX = w * 0.5;
    final raftY = baseY + math.sin((raftX / 38) - phase * math.pi * 2) * amp - 12;
    canvas.drawRect(Rect.fromLTWH(raftX - 16, raftY + 6, 32, 6), Paint()..color = const Color(0xFF8C5A32));
    canvas.drawRect(Rect.fromLTWH(raftX - 6, raftY - 10, 12, 16), Paint()..color = const Color(0xFF34E0A1));
    canvas.drawRect(Rect.fromLTWH(raftX - 3, raftY - 16, 6, 6), Paint()..color = const Color(0xFFFFCA4B));
  }

  @override
  bool shouldRepaint(covariant _PixelOceanWavePainter old) =>
      old.phase != phase || old.progress != progress;
}
