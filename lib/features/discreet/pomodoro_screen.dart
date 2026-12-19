import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_icons.dart';
import '../../core/theme/seed_theme.dart';
import '../home/application/seed_controller.dart';

/// Clean, legitimate ATP Pomodoro Focus Timer powering 1-tap Discreet Mode.
/// Long-press the header title (or tap the subtle unlock icon) to return.
class PomodoroDiscreetScreen extends ConsumerStatefulWidget {
  const PomodoroDiscreetScreen({super.key});

  @override
  ConsumerState<PomodoroDiscreetScreen> createState() => _PomodoroDiscreetScreenState();
}

class _PomodoroDiscreetScreenState extends ConsumerState<PomodoroDiscreetScreen> {
  int _presetMinutes = 25;
  int _remainingSeconds = 25 * 60;
  bool _running = false;
  int _completedSessions = 0;
  Timer? _timer;
  final _taskCtrl = TextEditingController();
  final List<({String text, bool done})> _tasks = [
    (text: 'Deep focus block — silence notifications', done: false),
    (text: 'Review study or work notes', done: false),
  ];

  @override
  void dispose() {
    _timer?.cancel();
    _taskCtrl.dispose();
    super.dispose();
  }

  void _selectPreset(int mins) {
    _timer?.cancel();
    setState(() {
      _presetMinutes = mins;
      _remainingSeconds = mins * 60;
      _running = false;
    });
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
      if (_remainingSeconds <= 1) {
        t.cancel();
        setState(() {
          _running = false;
          _completedSessions++;
          _remainingSeconds = _presetMinutes * 60;
        });
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final m = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (_remainingSeconds % 60).toString().padLeft(2, '0');

    return Scaffold(
      backgroundColor: SeedColors.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      GestureDetector(
                        onLongPress: () => ref.read(seedControllerProvider.notifier).toggleDiscreetMode(),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const SeedIcon(SeedIconType.clock, size: 22, color: SeedColors.emerald),
                            const SizedBox(width: 10),
                            Text('ATP Pomodoro', style: SeedType.display(20)),
                          ],
                        ),
                      ),
                      SeedPressScale(
                        onTap: () => ref.read(seedControllerProvider.notifier).toggleDiscreetMode(),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: SeedColors.surface,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: SeedColors.border),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const SeedIcon(SeedIconType.eye, size: 15, color: SeedColors.textSecondary),
                              const SizedBox(width: 6),
                              Text('Exit Mask', style: SeedType.body(12)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  SeedCard(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                    child: Column(
                      children: [
                        Wrap(
                          spacing: 8,
                          children: [
                            for (final p in [15, 25, 50])
                              ChoiceChip(
                                label: Text('${p}m'),
                                selected: _presetMinutes == p,
                                onSelected: (_) => _selectPreset(p),
                              ),
                          ],
                        ),
                        const SizedBox(height: 28),
                        Text('$m : $s', style: SeedType.mono(54, weight: FontWeight.w700)),
                        const SizedBox(height: 8),
                        Text(
                          'Sessions completed: $_completedSessions',
                          style: SeedType.body(13),
                        ),
                        const SizedBox(height: 24),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            SeedPillButton(
                              label: _running ? 'Pause' : 'Start Focus',
                              leading: SeedIcon(
                                _running ? SeedIconType.pause : SeedIconType.play,
                                size: 16,
                                color: SeedColors.bg,
                              ),
                              onTap: _toggleTimer,
                            ),
                            SeedPillButton(
                              label: 'Reset',
                              outlined: true,
                              color: SeedColors.textSecondary,
                              leading: const SeedIcon(
                                SeedIconType.refresh,
                                size: 16,
                                color: SeedColors.textSecondary,
                              ),
                              onTap: () => _selectPreset(_presetMinutes),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  SeedCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Focus Tasks', style: SeedType.display(16)),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _taskCtrl,
                                decoration: const InputDecoration(
                                  hintText: 'Add a focus task...',
                                  isDense: true,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            SeedPillButton(
                              compact: true,
                              label: 'Add',
                              onTap: () {
                                if (_taskCtrl.text.trim().isEmpty) return;
                                setState(() {
                                  _tasks.add((text: _taskCtrl.text.trim(), done: false));
                                  _taskCtrl.clear();
                                });
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        for (var i = 0; i < _tasks.length; i++)
                          GestureDetector(
                            onTap: () => setState(() {
                              _tasks[i] = (text: _tasks[i].text, done: !_tasks[i].done);
                            }),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Row(
                                children: [
                                  Container(
                                    width: 22,
                                    height: 22,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: _tasks[i].done ? SeedColors.emerald : Colors.transparent,
                                      border: Border.all(
                                        color: _tasks[i].done ? SeedColors.emerald : SeedColors.borderStrong,
                                      ),
                                    ),
                                    child: _tasks[i].done
                                        ? const SeedIcon(SeedIconType.check, size: 13, color: SeedColors.bg)
                                        : null,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      _tasks[i].text,
                                      style: SeedType.body(
                                        14,
                                        color: _tasks[i].done ? SeedColors.textMuted : SeedColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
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
