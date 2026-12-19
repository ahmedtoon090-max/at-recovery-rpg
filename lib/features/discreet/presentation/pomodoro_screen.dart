import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_icons.dart';
import '../../../core/theme/v10_theme.dart';
import '../../home/application/recovery_controller.dart';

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
    final AppPalette p = ref.watch<AppPalette>(appPaletteProvider);
    final mins = (_remaining ~/ 60).toString().padLeft(2, '0');
    final secs = (_remaining % 60).toString().padLeft(2, '0');

    return Scaffold(
      backgroundColor: p.bg,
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
                    onLongPress: () => ref.read(recoveryControllerProvider.notifier).toggleDiscreetMode(),
                    child: AppCard(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          AppIcon(AppIconType.timer, size: 22, color: p.accent),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('ATP Pomodoro', style: p.heading(16)),
                                Text('Hold header or tap eye to exit discreet mode', style: p.body(11, color: p.textSecondary)),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: () => ref.read(recoveryControllerProvider.notifier).toggleDiscreetMode(),
                            child: AppIcon(AppIconType.eyeOn, size: 20, color: p.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  AppCard(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AppButton(
                              label: 'FOCUS 25M',
                              compact: true,
                              color: !_isBreak ? p.accent : p.surfaceAlt,
                              textColor: !_isBreak ? Colors.white : p.textSecondary,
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
                            AppButton(
                              label: 'BREAK 5M',
                              compact: true,
                              color: _isBreak ? p.emerald : p.surfaceAlt,
                              textColor: _isBreak ? const Color(0xFF070A12) : p.textSecondary,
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
                        const SizedBox(height: 26),
                        Text('$mins : $secs', style: p.mono(48)),
                        const SizedBox(height: 8),
                        Text('Sessions completed: $_done', style: p.body(13, color: p.textSecondary)),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: AppButton(
                                label: _running ? 'PAUSE' : 'START',
                                color: _running ? p.amber : p.emerald,
                                textColor: const Color(0xFF070A12),
                                onTap: _toggle,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: AppButton(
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
