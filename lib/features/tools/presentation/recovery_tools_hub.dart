import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/engine/rpg_sfx_service.dart';
import '../../../core/theme/app_theme_engine.dart';
import '../../../core/theme/rpg_sigils.dart';
import '../../../core/theme/rpg_widgets.dart';
import '../../sanctuary/application/app_providers.dart';
import '../../sanctuary/application/recovery_controller.dart';
import '../../sanctuary/domain/recovery_models.dart';

/// Unified v6.0 Evidence-Based Tools Hub:
/// - Offline Audio Rewiring Player (6 scripts + 3 ambient loops)
/// - 30-Lesson Neuroscience & Dopamine Rewiring Codex
/// - Energy-Matched Dopamine Menu + 15s Doomscroll Friction Pause
/// - Play-the-Tape-Forward Dual Simulator
/// - Perimeter Fortification Checklist, 11 PM Curfew & Flatline Forecaster
class RecoveryToolsHub extends ConsumerStatefulWidget {
  const RecoveryToolsHub({super.key});

  @override
  ConsumerState<RecoveryToolsHub> createState() => _RecoveryToolsHubState();
}

class _RecoveryToolsHubState extends ConsumerState<RecoveryToolsHub> {
  int _section = 0;
  String _energyFilter = 'All';
  String? _activeAudioId;
  int _audioStep = 0;
  int _doomscrollSecs = 0;
  Timer? _doomTimer;

  @override
  void dispose() {
    _doomTimer?.cancel();
    super.dispose();
  }

  void _startDoomscrollPause() {
    _doomTimer?.cancel();
    setState(() => _doomscrollSecs = 15);
    _doomTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_doomscrollSecs <= 1) {
        t.cancel();
        setState(() => _doomscrollSecs = 0);
      } else {
        setState(() => _doomscrollSecs--);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = ref.watch(recoveryProvider).value;
    final theme = ref.watch(activeThemeSpecProvider);
    if (app == null) return const SizedBox.shrink();

    final state = app.streakState;
    final nowUtc = ref.read(clockProvider).now().toUtc();
    final days = state.currentDays(nowUtc);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final tab in [
              (0, 'Audio', RpgSigilType.audioWaves),
              (1, '30 Codex', RpgSigilType.spellbook),
              (2, 'Dopamine', RpgSigilType.bolt),
              (3, 'Tape Sim', RpgSigilType.analyticsEye),
              (4, 'Shields', RpgSigilType.lockShield),
            ])
              ChoiceChip(
                avatar: RpgSigil(tab.$3, size: 14, color: _section == tab.$1 ? theme.gold : theme.textSecondary),
                label: Text(tab.$2, style: const TextStyle(fontSize: 11.5)),
                selected: _section == tab.$1,
                onSelected: (_) => setState(() => _section = tab.$1),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (_section == 0) _buildAudioPlayer(theme),
        if (_section == 1) _buildNeuroCodex(state, theme),
        if (_section == 2) _buildDopamineMenu(state, theme),
        if (_section == 3) _buildPlayTapeForward(state, theme),
        if (_section == 4) _buildPerimeterAndFlatline(state, days, nowUtc, theme),
      ],
    );
  }

  Widget _buildAudioPlayer(RpgThemeSpec theme) {
    final sfx = ref.read(sfxServiceProvider);
    final activeSession = kAudioRewiringSessions.where((s) => s.id == _activeAudioId).firstOrNull;
    return OrnateRpgFrame(
      accentColor: theme.secondary,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              RpgSigil(RpgSigilType.audioWaves, size: 18, color: theme.secondary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  theme.formatSystemTitle('OFFLINE AUDIO REWIRING'),
                  style: theme.displayStyle(size: 14, color: theme.textPrimary),
                ),
              ),
              if (sfx.activeAmbient != null || activeSession != null)
                RpgBevelButton(
                  compact: true,
                  variant: RpgButtonVariant.twilight,
                  sigil: RpgSigilType.pause,
                  label: 'Stop',
                  onPressed: () async {
                    await sfx.stopAmbient();
                    setState(() => _activeAudioId = null);
                  },
                ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final amb in AmbientSoundscape.values)
                ActionChip(
                  avatar: RpgSigil(RpgSigilType.volumeOn, size: 14, color: theme.primary),
                  label: Text(amb.label, style: const TextStyle(fontSize: 11)),
                  onPressed: () async {
                    await sfx.startAmbient(amb);
                    if (mounted) setState(() {});
                  },
                ),
            ],
          ),
          if (activeSession != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.bgVoid.withValues(alpha: 0.78),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: theme.primary.withValues(alpha: 0.5)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${activeSession.title} · Step ${_audioStep + 1}/${activeSession.steps.length}',
                    style: theme.monoStyle(size: 11, color: theme.gold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    activeSession.steps[_audioStep],
                    style: TextStyle(fontSize: 13.5, color: theme.textPrimary, height: 1.4),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      RpgBevelButton(
                        compact: true,
                        variant: RpgButtonVariant.emerald,
                        sigil: RpgSigilType.chevronRight,
                        label: _audioStep + 1 < activeSession.steps.length ? 'Next Cue' : 'Finish Session',
                        onPressed: () async {
                          if (_audioStep + 1 < activeSession.steps.length) {
                            setState(() => _audioStep++);
                          } else {
                            await sfx.stopAmbient();
                            setState(() {
                              _activeAudioId = null;
                              _audioStep = 0;
                            });
                          }
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 10),
          for (final session in kAudioRewiringSessions) ...[
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: RpgSigil(RpgSigilType.play, size: 18, color: theme.primary),
              title: Text(session.title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: theme.textPrimary)),
              subtitle: Text('${session.durationLabel} · Offline script + ambient loop', style: TextStyle(fontSize: 11, color: theme.textSecondary)),
              onTap: () async {
                final amb = switch (session.soundscapeKey) {
                  'rain' => AmbientSoundscape.rain,
                  'brownNoise' => AmbientSoundscape.brownNoise,
                  _ => AmbientSoundscape.campfire,
                };
                await sfx.startAmbient(amb);
                setState(() {
                  _activeAudioId = session.id;
                  _audioStep = 0;
                });
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildNeuroCodex(StreakState state, RpgThemeSpec theme) {
    final completed = state.completedCodexLessons.toSet();
    return OrnateRpgFrame(
      accentColor: theme.gold,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              RpgSigil(RpgSigilType.spellbook, size: 18, color: theme.gold),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  theme.formatSystemTitle('30-LESSON NEUROSCIENCE CODEX'),
                  style: theme.displayStyle(size: 13.5, color: theme.gold),
                ),
              ),
              Text(
                '${completed.length}/30',
                style: theme.monoStyle(size: 12, color: theme.primary),
              ),
            ],
          ),
          const SizedBox(height: 8),
          HadesProgressBar(
            value: completed.length / 30.0,
            fillColor: theme.primary,
            height: 8,
          ),
          const SizedBox(height: 10),
          for (final lesson in kNeuroCodexLessons) ...[
            _CodexLessonTile(
              lesson: lesson,
              done: completed.contains(lesson.id),
              theme: theme,
              onMastered: () => ref.read(recoveryProvider.notifier).completeCodexLesson(lesson.id),
            ),
            const SizedBox(height: 6),
          ],
        ],
      ),
    );
  }

  Widget _buildDopamineMenu(StreakState state, RpgThemeSpec theme) {
    final items = kDopamineMenuItems
        .where((i) => _energyFilter == 'All' || i.energy == _energyFilter)
        .toList();
    return OrnateRpgFrame(
      accentColor: theme.primary,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              RpgSigil(RpgSigilType.bolt, size: 18, color: theme.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  theme.formatSystemTitle('ENERGY-MATCHED DOPAMINE MENU'),
                  style: theme.displayStyle(size: 13.5, color: theme.textPrimary),
                ),
              ),
              Text('${state.dopamineCompletions} done', style: theme.monoStyle(size: 11, color: theme.gold)),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: theme.bgVoid.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: theme.danger.withValues(alpha: 0.4)),
            ),
            child: Row(
              children: [
                RpgSigil(RpgSigilType.lockShield, size: 18, color: theme.danger),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _doomscrollSecs > 0
                        ? 'Doomscroll Shield Active: breathe for ${_doomscrollSecs}s...'
                        : 'Caught in a short-video scroll loop? Trigger a 15s friction pause.',
                    style: TextStyle(fontSize: 12, color: theme.textPrimary),
                  ),
                ),
                RpgBevelButton(
                  compact: true,
                  variant: RpgButtonVariant.crimson,
                  label: _doomscrollSecs > 0 ? '${_doomscrollSecs}s' : '15s Pause',
                  onPressed: _doomscrollSecs > 0 ? null : _startDoomscrollPause,
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            children: [
              for (final e in ['All', 'Low', 'Medium', 'High'])
                ChoiceChip(
                  label: Text('$e Energy', style: const TextStyle(fontSize: 11)),
                  selected: _energyFilter == e,
                  onSelected: (_) => setState(() => _energyFilter = e),
                ),
            ],
          ),
          const SizedBox(height: 8),
          for (final item in items) ...[
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(item.title, style: TextStyle(fontSize: 12.5, color: theme.textPrimary)),
              subtitle: Text('${item.energy} Energy · ${item.minutes}m · +${item.xp} XP', style: TextStyle(fontSize: 11, color: theme.textSecondary)),
              trailing: RpgBevelButton(
                compact: true,
                variant: RpgButtonVariant.emerald,
                label: 'Do',
                onPressed: () => ref.read(recoveryProvider.notifier).completeDopamineItem(item),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPlayTapeForward(StreakState state, RpgThemeSpec theme) {
    final latestQuote = state.activeMilestoneEntries.isNotEmpty
        ? state.activeMilestoneEntries.first.futureMessage
        : state.whyIStarted;
    return OrnateRpgFrame(
      accentColor: theme.gold,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            theme.formatSystemTitle('PLAY THE TAPE FORWARD'),
            style: theme.displayStyle(size: 14, color: theme.gold),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: theme.danger.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: theme.danger.withValues(alpha: 0.45)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('IF I SURRENDER', style: theme.monoStyle(size: 11, color: theme.danger)),
                      const SizedBox(height: 6),
                      const Text('+15 min: Brain fog, dopamine crash, immediate regret.', style: TextStyle(fontSize: 11.5)),
                      const SizedBox(height: 4),
                      const Text('+24 hr: 72h Chaser Hydra activated, drained energy.', style: TextStyle(fontSize: 11.5)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: theme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: theme.primary.withValues(alpha: 0.45)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('IF I HOLD THE LINE', style: theme.monoStyle(size: 11, color: theme.primary)),
                      const SizedBox(height: 6),
                      const Text('+15 min: Craving wave dissolves; prefrontal pride surges.', style: TextStyle(fontSize: 11.5)),
                      const SizedBox(height: 4),
                      const Text('+24 hr: Clear morning focus, stronger Sovereignty %.', style: TextStyle(fontSize: 11.5)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Your Own Words: "$latestQuote"',
            style: TextStyle(fontSize: 12, color: theme.gold, fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }

  Widget _buildPerimeterAndFlatline(
    StreakState state,
    int days,
    DateTime nowUtc,
    RpgThemeSpec theme,
  ) {
    final forecast = flatlineForecastForDay(days);
    final chaser = state.isChaserShieldActive(nowUtc);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (chaser) ...[
          OrnateRpgFrame(
            accentColor: theme.danger,
            padding: const EdgeInsets.all(12),
            child: Text(
              '72-HOUR CHASER SHIELD ACTIVE — Heightened protection window after a recent slip. Prioritize friction & low-energy wins.',
              style: TextStyle(fontSize: 12, color: theme.danger, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 10),
        ],
        OrnateRpgFrame(
          accentColor: theme.secondary,
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                theme.formatSystemTitle('FLATLINE & WITHDRAWAL FORECAST'),
                style: theme.displayStyle(size: 13.5, color: theme.secondary),
              ),
              const SizedBox(height: 6),
              Text(forecast.phase, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: theme.gold)),
              const SizedBox(height: 4),
              Text(forecast.forecast, style: TextStyle(fontSize: 12, color: theme.textPrimary)),
              const SizedBox(height: 4),
              Text('Guidance: ${forecast.guidance}', style: TextStyle(fontSize: 11.5, color: theme.primary)),
            ],
          ),
        ),
        const SizedBox(height: 10),
        OrnateRpgFrame(
          accentColor: theme.primary,
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      theme.formatSystemTitle('PERIMETER FORTIFICATIONS'),
                      style: theme.displayStyle(size: 13.5, color: theme.textPrimary),
                    ),
                  ),
                  Text('DEF ${state.perimeterDefenseScore()}%', style: theme.monoStyle(size: 12, color: theme.primary)),
                ],
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('11 PM Curfew Guardian (${state.curfewHour}:00)', style: const TextStyle(fontSize: 13)),
                subtitle: const Text('Dimmed evening shield & bedtime checklist', style: TextStyle(fontSize: 11)),
                value: state.curfewEnabled,
                onChanged: (v) => ref.read(recoveryProvider.notifier).setCurfewConfig(
                      enabled: v,
                      hour: state.curfewHour,
                    ),
              ),
              for (final item in kPerimeterFortifications)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  value: state.perimeterFortifications.contains(item.id),
                  title: Text(item.title, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                  subtitle: Text(item.detail, style: TextStyle(fontSize: 11, color: theme.textSecondary)),
                  onChanged: (_) => ref.read(recoveryProvider.notifier).togglePerimeterFortification(item.id),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CodexLessonTile extends StatelessWidget {
  const _CodexLessonTile({
    required this.lesson,
    required this.done,
    required this.theme,
    required this.onMastered,
  });

  final NeuroCodexLesson lesson;
  final bool done;
  final RpgThemeSpec theme;
  final Future<bool> Function() onMastered;

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      tilePadding: const EdgeInsets.symmetric(horizontal: 10),
      collapsedBackgroundColor: theme.bgVoid.withValues(alpha: 0.65),
      backgroundColor: theme.bgVoid.withValues(alpha: 0.85),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: (done ? theme.primary : theme.borderGlow).withValues(alpha: 0.35)),
      ),
      collapsedShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: (done ? theme.primary : theme.borderGlow).withValues(alpha: 0.25)),
      ),
      leading: RpgSigil(
        done ? RpgSigilType.check : RpgSigilType.spellbook,
        size: 16,
        color: done ? theme.primary : theme.gold,
      ),
      title: Text(
        '${lesson.index}. ${lesson.title}',
        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: theme.textPrimary),
      ),
      subtitle: Text(lesson.category, style: TextStyle(fontSize: 10.5, color: theme.textSecondary)),
      childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      children: [
        Text(lesson.summary, style: TextStyle(fontSize: 12, color: theme.textPrimary, height: 1.4)),
        const SizedBox(height: 8),
        Text('Mastery Check: ${lesson.question}', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: theme.gold)),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (var i = 0; i < lesson.options.length; i++)
              ActionChip(
                label: Text(lesson.options[i], style: const TextStyle(fontSize: 11)),
                onPressed: () async {
                  if (i == lesson.correctIndex) {
                    await onMastered();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Mastered: ${lesson.title} (+25 XP · +30 WIS)')),
                      );
                    }
                  } else if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Not quite — re-read the principle and try again.')),
                    );
                  }
                },
              ),
          ],
        ),
      ],
    );
  }
}
