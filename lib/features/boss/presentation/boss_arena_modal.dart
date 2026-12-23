import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/pixel_icons.dart';
import '../../../core/theme/snes_rpg_theme.dart';
import '../../home/application/rpg_controller.dart';
import '../../home/domain/rpg_models.dart';

/// Full-Screen 16-Bit SNES/GBA Urge Boss Arena with Combo Multiplier,
/// Hero Class & Gear bonus damage, 16-bit retro SFX, 4-7-8 breathing,
/// Play the Tape, IF-THEN Crit Spell, and Physical Reset + 10-Min Lock.
class BossArenaModal extends ConsumerStatefulWidget {
  const BossArenaModal({super.key});

  @override
  ConsumerState<BossArenaModal> createState() => _BossArenaModalState();
}

class _BossArenaModalState extends ConsumerState<BossArenaModal>
    with SingleTickerProviderStateMixin {
  int _bossIdx = 0;
  int _bossHp = 100;
  int _combo = 0;
  bool _hitFlash = false;
  bool _victory = false;
  String? _dmgPopup;
  String _dialogue = 'An Urge Boss blocks the trail. Pick a command to strike!';
  String? _breathText;
  int _delaySecs = 0;
  Timer? _breathTimer;
  Timer? _delayTimer;
  late final AnimationController _shakeCtrl;

  @override
  void initState() {
    super.initState();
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

  Future<void> _strike({
    required int baseDmg,
    required bool isCrit,
    required String message,
  }) async {
    if (_victory) return;
    final hero = ref.read(rpgControllerProvider).value?.hero;
    final classBonus = hero?.heroClass.bossBonusDmg ?? 0;
    final gearBonus = hero?.equippedGearId == 'gear_dawn_blade' ? 8 : 0;
    final nextCombo = _combo + 1;
    final totalDmg = baseDmg + classBonus + gearBonus + (nextCombo >= 3 ? 6 : 0);

    HapticFeedback.mediumImpact();
    ref.read(calmAudioProvider).playSfx(isCrit ? AudioAssets.sfxCrit : AudioAssets.sfxHit);
    _shakeCtrl.forward(from: 0);

    final nextHp = (_bossHp - totalDmg).clamp(0, 100);
    final popup = isCrit ? '-$totalDmg CRIT!' : '-$totalDmg HP';
    setState(() {
      _combo = nextCombo;
      _bossHp = nextHp;
      _hitFlash = true;
      _dmgPopup = popup;
      _dialogue = message;
    });
    Future<void>.delayed(const Duration(milliseconds: 140), () {
      if (mounted) setState(() => _hitFlash = false);
    });
    Future<void>.delayed(const Duration(milliseconds: 850), () {
      if (mounted && _dmgPopup == popup) setState(() => _dmgPopup = null);
    });

    if (nextHp == 0) {
      setState(() => _victory = true);
      await ref.read(rpgControllerProvider.notifier).recordBossVictory(
            comboBonus: _combo * 5,
          );
    }
  }

  void _startBreath() {
    _breathTimer?.cancel();
    var idx = 0;
    const phases = [('INHALE', 4), ('HOLD', 7), ('EXHALE', 8)];
    var left = phases[0].$2;
    setState(() => _breathText = '${phases[0].$1} ($left s)');
    _breathTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (left > 1) {
        left -= 1;
        setState(() => _breathText = '${phases[idx].$1} ($left s)');
      } else {
        idx += 1;
        if (idx >= phases.length) {
          t.cancel();
          setState(() => _breathText = null);
          _strike(
            baseDmg: 30,
            isCrit: false,
            message: '4-7-8 calm breath complete! Heart rate steadied and craving weakened.',
          );
        } else {
          left = phases[idx].$2;
          setState(() => _breathText = '${phases[idx].$1} ($left s)');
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
        _strike(
          baseDmg: 35,
          isCrit: true,
          message: '10-minute delay survived! The peak urge wave passed cleanly.',
        );
      } else {
        setState(() => _delaySecs -= 1);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final SnesPalette p = ref.watch<SnesPalette>(snesPaletteProvider);
    final hero = ref.watch(rpgControllerProvider).value?.hero;
    if (hero == null) return const SizedBox.shrink();
    final spells = hero.activeSpells;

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
                          'URGE BOSS ARENA',
                          style: p.pixel(14, color: p.crimson),
                        ),
                      ),
                      if (_combo > 0) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          color: p.gold,
                          child: Text(
                            'COMBO x$_combo',
                            style: p.pixel(9, color: const Color(0xFF231810)),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => Navigator.of(context, rootNavigator: true).maybePop(),
                        child: Container(
                          width: 44,
                          height: 44,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: p.panel,
                            border: Border.all(color: p.borderInk, width: 2),
                          ),
                          child: PixelIcon(PixelIconType.close, size: 18, color: p.ink),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // 16-BIT BATTLE STAGE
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
                        border: Border.all(color: p.borderInk, width: 3),
                        boxShadow: [
                          BoxShadow(
                            color: p.shadowInk.withValues(alpha: 0.45),
                            offset: const Offset(0, 4),
                            blurRadius: 0,
                          ),
                        ],
                      ),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: Image.asset(
                              ThemeAssets.retroBanner,
                              fit: BoxFit.cover,
                              filterQuality: FilterQuality.none,
                            ),
                          ),
                          Positioned.fill(
                            child: Container(color: const Color(0xFF100A1E).withValues(alpha: 0.72)),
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
                                            style: p.pixel(13, color: Colors.white),
                                          ),
                                          Text(
                                            _boss.subtitle,
                                            style: p.body(11.5, color: const Color(0xFFD5CBEB)),
                                          ),
                                        ],
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: () => setState(() {
                                        _bossIdx = (_bossIdx + 1) % kUrgeBosses.length;
                                        _bossHp = 100;
                                        _combo = 0;
                                        _victory = false;
                                        _dialogue = '${_boss.name} whispers: ${_boss.whisper}';
                                      }),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                                        color: const Color(0xFF2B2042),
                                        child: Text('NEXT FOE', style: p.pixel(8.5, color: const Color(0xFFF4B942))),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                JrpgBar(
                                  label: 'BOSS HP',
                                  valueText: '$_bossHp/100',
                                  progress: _bossHp / 100.0,
                                  fillColor: p.crimson,
                                ),
                                const SizedBox(height: 16),
                                Center(
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      AnimatedOpacity(
                                        duration: const Duration(milliseconds: 110),
                                        opacity: _hitFlash ? 0.3 : 1.0,
                                        child: Image.asset(
                                          _victory ? ThemeAssets.lootChest : _boss.asset,
                                          width: 112,
                                          height: 112,
                                          filterQuality: FilterQuality.none,
                                        ),
                                      ),
                                      if (_dmgPopup != null)
                                        Positioned(
                                          top: 0,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                            color: const Color(0xFFF4B942),
                                            child: Text(
                                              _dmgPopup!,
                                              style: p.pixel(10.5, color: const Color(0xFF231810)),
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
                                    color: const Color(0xFF171128).withValues(alpha: 0.92),
                                    border: Border.all(
                                      color: _victory ? const Color(0xFF38D399) : const Color(0xFFF4B942),
                                      width: 2,
                                    ),
                                  ),
                                  child: Text(
                                    _victory
                                        ? 'VICTORY! Loot Chest opened: +${75 + _combo * 5} XP, +40 Gold, +10 HP.'
                                        : _dialogue,
                                    textAlign: TextAlign.center,
                                    style: p.body(
                                      13,
                                      color: _victory ? const Color(0xFF38D399) : Colors.white,
                                      weight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                if (_victory) ...[
                                  const SizedBox(height: 12),
                                  JrpgButton(
                                    label: 'RETURN TO CAMP',
                                    color: p.emerald,
                                    onTap: () => Navigator.of(context).pop(),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  if (_breathText != null) ...[
                    JrpgWindow(
                      color: p.emerald.withValues(alpha: 0.16),
                      accentBorder: p.emerald,
                      padding: const EdgeInsets.all(12),
                      showStuds: false,
                      child: Text(
                        '4-7-8 BREATHING: $_breathText',
                        textAlign: TextAlign.center,
                        style: p.pixel(11, color: p.emerald),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // PERSONAL VOW BANNER
                  JrpgWindow(
                    color: p.panelInset,
                    padding: const EdgeInsets.all(12),
                    showStuds: false,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('YOUR PERSONAL VOW', style: p.pixel(9, color: p.gold)),
                        const SizedBox(height: 4),
                        Text(hero.whyQuitting, style: p.body(13, weight: FontWeight.w600)),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // 2x2 JRPG BATTLE COMMANDS
                  Row(
                    children: [
                      Expanded(
                        child: JrpgButton(
                          label: 'BREATHE',
                          color: p.emerald,
                          icon: PixelIcon(
                            PixelIconType.wind,
                            size: 16,
                            color: p.isNight ? const Color(0xFF0A1014) : Colors.white,
                          ),
                          onTap: () {
                            _startBreath();
                            _strike(
                              baseDmg: 25,
                              isCrit: false,
                              message: 'Inhale 4s, hold 7s, exhale 8s. Watching the urge wave pass.',
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: JrpgButton(
                          label: 'PLAY TAPE',
                          color: p.cobalt,
                          textColor: Colors.white,
                          icon: const PixelIcon(PixelIconType.brain, size: 16, color: Colors.white),
                          onTap: () => _strike(
                            baseDmg: 28,
                            isCrit: false,
                            message: '15m after caving = fog and regret. 15m after holding = pride. ${_boss.reframe}',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: JrpgButton(
                          label: 'IF-THEN CRIT',
                          color: p.gold,
                          textColor: const Color(0xFF231810),
                          icon: const PixelIcon(PixelIconType.scroll, size: 16, color: Color(0xFF231810)),
                          onTap: () async {
                            final sp = spells.isNotEmpty ? spells.first : null;
                            if (sp != null) {
                              await ref.read(rpgControllerProvider.notifier).castSpell(sp.id);
                            }
                            await _strike(
                              baseDmg: 36,
                              isCrit: true,
                              message: sp != null
                                  ? 'CAST: IF ${sp.triggerCue}, THEN ${sp.actionPlan}'
                                  : 'Put the phone in another room immediately!',
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: JrpgButton(
                          label: 'RESET BODY',
                          color: p.crimson,
                          textColor: Colors.white,
                          icon: const PixelIcon(PixelIconType.flame, size: 16, color: Colors.white),
                          onTap: () => _strike(
                            baseDmg: 32,
                            isCrit: false,
                            message: 'Stand up now: 20 pushups, cold water on face, or step outside!',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  JrpgButton(
                    label: _delaySecs > 0
                        ? '10M DELAY ACTIVE: ${(_delaySecs ~/ 60).toString().padLeft(2, '0')}:${(_delaySecs % 60).toString().padLeft(2, '0')} (TAP TO STOP)'
                        : 'START 10-MINUTE URGE DELAY LOCK',
                    outlined: true,
                    icon: PixelIcon(PixelIconType.timer, size: 16, color: p.ink),
                    onTap: _toggleDelay,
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
