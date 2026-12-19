import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/retro_icons.dart';
import '../../../core/theme/retro_theme.dart';
import '../../home/application/guild_controller.dart';

/// 1-Tap Discreet Mask: Clean, fully functional 25-minute ATP Pomodoro Timer.
/// Long-press the header or tap Unlock to return to the recovery app.
class PomodoroScreen extends ConsumerStatefulWidget {
  const PomodoroScreen({super.key});

  @override
  ConsumerState<PomodoroScreen> createState() => _PomodoroScreenState();
}

class _PomodoroScreenState extends ConsumerState<PomodoroScreen> {
  static const _focusSeconds = 25 * 60;
  static const _breakSeconds = 5 * 60;

  int _remaining = _focusSeconds;
  bool _isBreak = false;
  bool _running = false;
  int _completedSessions = 0;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _toggleTimer() {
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
          if (!_isBreak) _completedSessions += 1;
          _isBreak = !_isBreak;
          _remaining = _isBreak ? _breakSeconds : _focusSeconds;
        });
      } else {
        setState(() => _remaining -= 1);
      }
    });
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _running = false;
      _remaining = _isBreak ? _breakSeconds : _focusSeconds;
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = ref.watch(paletteProvider);
    final mins = (_remaining ~/ 60).toString().padLeft(2, '0');
    final secs = (_remaining % 60).toString().padLeft(2, '0');

    return Scaffold(
      backgroundColor: p.scaffoldBg,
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
                    onLongPress: () =>
                        ref.read(guildControllerProvider.notifier).toggleDiscreetMode(),
                    child: RetroCard(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          RetroIcon(RetroIconType.timer, size: 22, color: p.accent),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('ATP Pomodoro', style: p.heading(16)),
                                Text(
                                  'Focus Timer · Hold header to exit discreet mode',
                                  style: p.body(11, color: p.textSecondary),
                                ),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: () => ref
                                .read(guildControllerProvider.notifier)
                                .toggleDiscreetMode(),
                            child: RetroIcon(RetroIconType.eye, size: 20, color: p.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  RetroCard(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            RetroButton(
                              label: 'FOCUS 25M',
                              compact: true,
                              color: !_isBreak ? p.accent : p.cardSubBg,
                              textColor: !_isBreak ? Colors.white : p.textSecondary,
                              onTap: () {
                                _timer?.cancel();
                                setState(() {
                                  _isBreak = false;
                                  _running = false;
                                  _remaining = _focusSeconds;
                                });
                              },
                            ),
                            const SizedBox(width: 10),
                            RetroButton(
                              label: 'BREAK 5M',
                              compact: true,
                              color: _isBreak ? p.cleanEmerald : p.cardSubBg,
                              textColor: _isBreak ? Colors.white : p.textSecondary,
                              onTap: () {
                                _timer?.cancel();
                                setState(() {
                                  _isBreak = true;
                                  _running = false;
                                  _remaining = _breakSeconds;
                                });
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Text(
                          '$mins : $secs',
                          style: p.mono(48, color: p.textPrimary),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Sessions completed today: $_completedSessions',
                          style: p.body(13, color: p.textSecondary),
                        ),
                        const SizedBox(height: 22),
                        Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: RetroButton(
                                label: _running ? 'PAUSE' : 'START TIMER',
                                color: _running ? p.amber : p.cleanEmerald,
                                textColor: _running ? const Color(0xFF1F1633) : Colors.white,
                                onTap: _toggleTimer,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: RetroButton(
                                label: 'RESET',
                                outlined: true,
                                onTap: _reset,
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
