import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/retro_icons.dart';
import '../../../core/theme/retro_theme.dart';
import '../../home/application/guild_controller.dart';
import '../../home/domain/quit_porn_models.dart';

/// TAB 2: BOSS SOS — 16-Bit SNES/GBA Urge Boss Arena with 3 selectable pixel
/// bosses, 4 evidence-based combat moves, hit-flash, screen shake, floating
/// damage text, 10-min delay timer, loot chest victory, and If-Then Spellbook.
class BossSosScreen extends ConsumerStatefulWidget {
  const BossSosScreen({super.key});

  @override
  ConsumerState<BossSosScreen> createState() => _BossSosScreenState();
}

class _BossSosScreenState extends ConsumerState<BossSosScreen>
    with SingleTickerProviderStateMixin {
  int _bossIndex = 0;
  int _bossHp = 100;
  bool _hitFlash = false;
  bool _victory = false;
  String? _floatingDmg;
  String _combatLog = 'An Urge Boss blocks your path! Strike it with a proven move.';
  int _delaySeconds = 0;
  Timer? _delayTimer;
  Timer? _breathTimer;
  String? _breathPhase;
  int _breathCountdown = 0;
  late final AnimationController _shakeCtrl;

  final _ifCtrl = TextEditingController();
  final _thenCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    );
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _breathTimer?.cancel();
    _shakeCtrl.dispose();
    _ifCtrl.dispose();
    _thenCtrl.dispose();
    super.dispose();
  }

  UrgeBossDef get _boss => kUrgeBosses[_bossIndex];

  void _selectBoss(int idx) {
    setState(() {
      _bossIndex = idx;
      _bossHp = 100;
      _victory = false;
      _floatingDmg = null;
      _combatLog = '${kUrgeBosses[idx].name} whispers: ${kUrgeBosses[idx].whisper}';
    });
  }

  Future<void> _strikeBoss({
    required int damage,
    required String label,
    required String logMessage,
  }) async {
    if (_victory) return;
    HapticFeedback.mediumImpact();
    _shakeCtrl.forward(from: 0);
    final nextHp = (_bossHp - damage).clamp(0, 100);
    setState(() {
      _bossHp = nextHp;
      _hitFlash = true;
      _floatingDmg = label;
      _combatLog = logMessage;
    });
    Future<void>.delayed(const Duration(milliseconds: 140), () {
      if (mounted) setState(() => _hitFlash = false);
    });
    Future<void>.delayed(const Duration(milliseconds: 900), () {
      if (mounted && _floatingDmg == label) setState(() => _floatingDmg = null);
    });

    if (nextHp == 0) {
      setState(() => _victory = true);
      await ref.read(guildControllerProvider.notifier).recordBossDefeated();
    }
  }

  void _startBreathGuide() {
    _breathTimer?.cancel();
    var step = 0;
    const phases = [('INHALE', 4), ('HOLD', 7), ('EXHALE', 8)];
    setState(() {
      _breathPhase = phases[0].$1;
      _breathCountdown = phases[0].$2;
    });
    _breathTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_breathCountdown > 1) {
        setState(() => _breathCountdown -= 1);
      } else {
        step += 1;
        if (step >= phases.length) {
          t.cancel();
          setState(() {
            _breathPhase = null;
            _breathCountdown = 0;
          });
          _strikeBoss(
            damage: 30,
            label: '-30 BREATH!',
            logMessage: '4-7-8 calm breath complete! Cortisol dropped and urge weakened.',
          );
        } else {
          setState(() {
            _breathPhase = phases[step].$1;
            _breathCountdown = phases[step].$2;
          });
        }
      }
    });
  }

  void _toggleDelayTimer() {
    if (_delaySeconds > 0) {
      _delayTimer?.cancel();
      setState(() => _delaySeconds = 0);
      return;
    }
    setState(() => _delaySeconds = 600);
    _delayTimer?.cancel();
    _delayTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_delaySeconds <= 1) {
        t.cancel();
        setState(() => _delaySeconds = 0);
        _strikeBoss(
          damage: 35,
          label: '-35 DELAY!',
          logMessage: '10-minute delay survived! Most urges peak and fade inside 10 minutes.',
        );
      } else {
        setState(() => _delaySeconds -= 1);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = ref.watch(paletteProvider);
    final session = ref.watch(guildControllerProvider).value;
    if (session == null) return const SizedBox.shrink();
    final hero = session.hero;
    final spells = hero.activeSpells;

    return Scaffold(
      backgroundColor: p.scaffoldBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 880),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header + Boss Selector
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        p.isSystem ? '[URGENT QUEST: BOSS SOS]' : 'PANIC BOSS SOS',
                        style: p.heading(16, color: p.danger),
                      ),
                      Wrap(
                        spacing: 6,
                        children: [
                          for (var i = 0; i < kUrgeBosses.length; i++)
                            GestureDetector(
                              onTap: () => _selectBoss(i),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: _bossIndex == i ? p.danger : p.cardBg,
                                  borderRadius: BorderRadius.circular(p.radius),
                                  border: Border.all(color: p.border, width: 1.6),
                                ),
                                child: Text(
                                  kUrgeBosses[i].name.split(' ').first,
                                  style: p.body(
                                    11,
                                    color: _bossIndex == i ? Colors.white : p.textPrimary,
                                    weight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // SNES BATTLE ARENA
                  AnimatedBuilder(
                    animation: _shakeCtrl,
                    builder: (context, child) {
                      final dx = math.sin(_shakeCtrl.value * math.pi * 6) *
                          6 *
                          (1 - _shakeCtrl.value);
                      return Transform.translate(offset: Offset(dx, 0), child: child);
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(p.radius),
                        border: Border.all(color: p.border, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: p.shadowColor,
                            offset: const Offset(0, 3),
                            blurRadius: p.isHardShadow ? 0 : 10,
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular((p.radius - 2).clamp(0, 20)),
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: Image.asset(ThemeAssets.battleArenaBg, fit: BoxFit.cover),
                            ),
                            Positioned.fill(
                              child: Container(
                                color: const Color(0xFF0E0918).withValues(alpha: 0.65),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              _boss.name.toUpperCase(),
                                              style: p.heading(15, color: Colors.white),
                                            ),
                                            Text(
                                              _boss.subtitle,
                                              style: p.body(11, color: const Color(0xFFD9CFEF)),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Text(
                                        '$_bossHp / 100 HP',
                                        style: p.mono(13, color: p.hpRuby),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  RetroStatBar(
                                    label: 'URGE BOSS HP',
                                    valueText: '$_bossHp%',
                                    progress: _bossHp / 100.0,
                                    fillColor: p.hpRuby,
                                    textColor: Colors.white,
                                  ),
                                  const SizedBox(height: 16),
                                  Center(
                                    child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        AnimatedOpacity(
                                          duration: const Duration(milliseconds: 120),
                                          opacity: _hitFlash ? 0.35 : 1.0,
                                          child: Image.asset(
                                            _victory ? ThemeAssets.lootChest : _boss.asset,
                                            width: 112,
                                            height: 112,
                                            filterQuality: FilterQuality.none,
                                          ),
                                        ),
                                        if (_floatingDmg != null)
                                          Positioned(
                                            top: 0,
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 10,
                                                vertical: 4,
                                              ),
                                              decoration: BoxDecoration(
                                                color: p.coinGold,
                                                borderRadius: BorderRadius.circular(4),
                                                border: Border.all(
                                                  color: const Color(0xFF1F1633),
                                                  width: 2,
                                                ),
                                              ),
                                              child: Text(
                                                _floatingDmg!,
                                                style: p.heading(12, color: const Color(0xFF1F1633)),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF140D24).withValues(alpha: 0.9),
                                      borderRadius: BorderRadius.circular(p.radius),
                                      border: Border.all(
                                        color: _victory ? p.cleanEmerald : p.coinGold,
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Text(
                                      _victory
                                          ? 'VICTORY! Loot Chest unlocked: +75 XP, +40 Gold, +10 HP!'
                                          : _combatLog,
                                      style: p.body(
                                        13,
                                        color: _victory ? p.cleanEmerald : Colors.white,
                                        weight: FontWeight.w600,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                  if (_victory) ...[
                                    const SizedBox(height: 10),
                                    RetroButton(
                                      label: 'FIGHT ANOTHER URGE BOSS',
                                      color: p.cleanEmerald,
                                      onTap: () => _selectBoss((_bossIndex + 1) % kUrgeBosses.length),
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

                  const SizedBox(height: 12),

                  // 4-7-8 BREATHING LIVE INDICATOR (when active)
                  if (_breathPhase != null) ...[
                    RetroCard(
                      color: p.cleanEmerald.withValues(alpha: 0.14),
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          RetroIcon(RetroIconType.wind, size: 22, color: p.cleanEmerald),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '4-7-8 BREATHING: $_breathPhase ($_breathCountdown s)',
                              style: p.heading(13, color: p.cleanEmerald),
                            ),
                          ),
                          RetroButton(
                            label: 'STRIKE NOW',
                            compact: true,
                            color: p.cleanEmerald,
                            onTap: () {
                              _breathTimer?.cancel();
                              setState(() => _breathPhase = null);
                              _strikeBoss(
                                damage: 30,
                                label: '-30 BREATH!',
                                logMessage: 'Deep breath completed! Your nervous system is calming down.',
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // 2x2 COMBAT MOVES
                  Row(
                    children: [
                      Expanded(
                        child: RetroButton(
                          label: 'BREATHE (-30 HP)',
                          color: p.cleanEmerald,
                          icon: RetroIcon(RetroIconType.wind, size: 15, color: Colors.white),
                          onTap: _startBreathGuide,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: RetroButton(
                          label: 'PLAY TAPE (-30 HP)',
                          color: p.accent,
                          icon: RetroIcon(RetroIconType.scroll, size: 15, color: Colors.white),
                          onTap: () => _strikeBoss(
                            damage: 30,
                            label: '-30 CLARITY!',
                            logMessage: 'Vow: "${hero.whyQuitting}" — ${_boss.reframe}',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: RetroButton(
                          label: 'IF-THEN (-40 CRIT)',
                          color: p.xpGold,
                          textColor: const Color(0xFF1F1633),
                          icon: RetroIcon(RetroIconType.sparkle, size: 15, color: const Color(0xFF1F1633)),
                          onTap: () async {
                            final spell = spells.isNotEmpty ? spells.first : null;
                            if (spell != null) {
                              await ref
                                  .read(guildControllerProvider.notifier)
                                  .castIfThenSpell(spell.id);
                            }
                            await _strikeBoss(
                              damage: 40,
                              label: '-40 CRIT!',
                              logMessage: spell != null
                                  ? 'CAST: IF ${spell.triggerCue} -> THEN ${spell.actionResponse}'
                                  : 'IF-THEN Spell cast! Close the trigger app immediately.',
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: RetroButton(
                          label: 'RESET (-35 HP)',
                          color: p.danger,
                          icon: RetroIcon(RetroIconType.flame, size: 15, color: Colors.white),
                          onTap: () => _strikeBoss(
                            damage: 35,
                            label: '-35 RESET!',
                            logMessage: 'Physical Reset: Stand up, 20 pushups or cold water on face!',
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // 10-MINUTE DELAY TIMER
                  RetroCard(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        RetroIcon(RetroIconType.timer, size: 22, color: p.accent),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('10-MINUTE URGE DELAY', style: p.heading(12)),
                              Text(
                                _delaySeconds > 0
                                    ? 'Hold out: ${(_delaySeconds ~/ 60).toString().padLeft(2, '0')}:${(_delaySeconds % 60).toString().padLeft(2, '0')} remaining'
                                    : 'Promise to wait 10 minutes before acting — urges peak and pass.',
                                style: p.body(12, color: p.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        RetroButton(
                          label: _delaySeconds > 0 ? 'STOP' : 'START 10M',
                          compact: true,
                          color: _delaySeconds > 0 ? p.danger : p.accent,
                          onTap: _toggleDelayTimer,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // IF-THEN SPELLBOOK MANAGER
                  RetroCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('IF-THEN COUNTER-SPELLS', style: p.heading(13)),
                        const SizedBox(height: 6),
                        Text(
                          'Pre-commit your exact response so urges cannot improvise.',
                          style: p.body(12, color: p.textSecondary),
                        ),
                        const SizedBox(height: 10),
                        for (final s in spells)
                          Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: p.cardSubBg,
                              borderRadius: BorderRadius.circular(p.radius),
                              border: Border.all(color: p.borderSoft, width: 1.4),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('IF ${s.triggerCue}', style: p.body(12, weight: FontWeight.w700)),
                                      Text('THEN ${s.actionResponse}', style: p.body(12, color: p.textSecondary)),
                                    ],
                                  ),
                                ),
                                Text('x${s.timesCast}', style: p.mono(11, color: p.xpGold)),
                                const SizedBox(width: 6),
                                GestureDetector(
                                  onTap: () => ref
                                      .read(guildControllerProvider.notifier)
                                      .deleteIfThenSpell(s.id),
                                  child: RetroIcon(RetroIconType.trash, size: 16, color: p.textSecondary),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _ifCtrl,
                          decoration: const InputDecoration(labelText: 'IF (trigger)...'),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _thenCtrl,
                          decoration: const InputDecoration(labelText: 'THEN (instant action)...'),
                        ),
                        const SizedBox(height: 10),
                        RetroButton(
                          label: 'ADD IF-THEN SPELL',
                          color: p.accent,
                          onTap: () async {
                            if (_ifCtrl.text.trim().isEmpty || _thenCtrl.text.trim().isEmpty) {
                              return;
                            }
                            await ref
                                .read(guildControllerProvider.notifier)
                                .addIfThenSpell(_ifCtrl.text, _thenCtrl.text);
                            _ifCtrl.clear();
                            _thenCtrl.clear();
                          },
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
