import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/pixel_icons.dart';
import '../../../core/theme/snes_rpg_theme.dart';
import '../../home/application/rpg_controller.dart';

class PomodoroScreen extends ConsumerStatefulWidget {
  const PomodoroScreen({super.key});

  @override
  ConsumerState<PomodoroScreen> createState() => _PomodoroScreenState();
}

class _PomodoroScreenState extends ConsumerState<PomodoroScreen> {
  static const _focusSecs = 25 * 60;
  static const _breakSecs = 5 * 60;

  int _remaining = _focusSecs;
  bool _isBreak = false;
  bool _running = false;
  int _done = 0;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _toggle() {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
      return;
    }
    setState(() => _running = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_remaining <= 1) {
        t.cancel();
        setState(() {
          _running = false;
          if (!_isBreak) _done += 1;
          _isBreak = !_isBreak;
          _remaining = _isBreak ? _breakSecs : _focusSecs;
        });
      } else {
        setState(() => _remaining -= 1);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final SnesPalette p = ref.watch<SnesPalette>(snesPaletteProvider);
    final mins = (_remaining ~/ 60).toString().padLeft(2, '0');
    final secs = (_remaining % 60).toString().padLeft(2, '0');

    return Scaffold(
      backgroundColor: p.ground,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  GestureDetector(
                    onLongPress: () => ref.read(rpgControllerProvider.notifier).toggleDiscreetMode(),
                    child: JrpgWindow(
                      padding: const EdgeInsets.all(14),
                      showStuds: false,
                      child: Row(
                        children: [
                          PixelIcon(PixelIconType.timer, size: 22, color: p.emerald),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('ATP POMODORO', style: p.pixel(13)),
                                Text('Hold header or tap eye to exit stealth', style: p.body(11, color: p.inkMuted)),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: () => ref.read(rpgControllerProvider.notifier).toggleDiscreetMode(),
                            child: PixelIcon(PixelIconType.eyeOn, size: 20, color: p.inkMuted),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  JrpgWindow(
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            JrpgButton(
                              label: 'FOCUS 25M',
                              compact: true,
                              color: !_isBreak ? p.emerald : p.panelInset,
                              textColor: !_isBreak ? null : p.inkMuted,
                              onTap: () {
                                _timer?.cancel();
                                setState(() {
                                  _isBreak = false;
                                  _running = false;
                                  _remaining = _focusSecs;
                                });
                              },
                            ),
                            const SizedBox(width: 10),
                            JrpgButton(
                              label: 'BREAK 5M',
                              compact: true,
                              color: _isBreak ? p.gold : p.panelInset,
                              textColor: _isBreak ? const Color(0xFF231810) : p.inkMuted,
                              onTap: () {
                                _timer?.cancel();
                                setState(() {
                                  _isBreak = true;
                                  _running = false;
                                  _remaining = _breakSecs;
                                });
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Text('$mins:$secs', style: p.mono(46)),
                        const SizedBox(height: 8),
                        Text('Sessions completed: $_done', style: p.body(13, color: p.inkMuted)),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: JrpgButton(
                                label: _running ? 'PAUSE' : 'START',
                                color: _running ? p.amber : p.emerald,
                                onTap: _toggle,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: JrpgButton(
                                label: 'RESET',
                                outlined: true,
                                onTap: () {
                                  _timer?.cancel();
                                  setState(() {
                                    _running = false;
                                    _remaining = _isBreak ? _breakSecs : _focusSecs;
                                  });
                                },
                              ),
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
      ),
    );
  }
}
