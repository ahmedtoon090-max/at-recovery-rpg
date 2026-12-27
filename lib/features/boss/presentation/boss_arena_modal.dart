import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/pixel_icons.dart';
import '../../../core/theme/retro_fx_widgets.dart';
import '../../../core/theme/snes_rpg_theme.dart';
import '../../analytics/domain/jitai_engine.dart';
import '../../home/application/rpg_controller.dart';
import '../../home/domain/rpg_models.dart';
import 'cyclic_sigh_modal.dart';
import 'urge_surfer_modal.dart';

/// Playable Active-Time 16-Bit RPG Urge Boss Battle (Mario & Luigi / Paper Mario feel):
/// - High-contrast white/gold BOSS HP & HERO HP bars on dark backdrop
/// - Hero + Pet on left vs Urge Boss on right with lunge-slash, pet bolt, sparks & shake
/// - Active-Time Moving Crit Timing Bar (tap in the gold center for 1.5x CRIT!)
/// - Real-Time Boss Temptation Counter-Attacks with live PARRY / SHIELD window
/// - Built-in Mood + Urge Intensity (1-10) EMA capture that trains the JITAI Sage
class BossArenaModal extends ConsumerStatefulWidget {
  const BossArenaModal({super.key});

  @override
  ConsumerState<BossArenaModal> createState() => _BossArenaModalState();
}

class _PendingCommand {
  const _PendingCommand({
    required this.label,
    required this.tacticName,
    required this.baseDmg,
    required this.message,
  });

  final String label;
  final String tacticName;
  final int baseDmg;
  final String message;
}

class _BossArenaModalState extends ConsumerState<BossArenaModal>
    with TickerProviderStateMixin {
  int _bossIdx = 0;
  int _bossHp = 100;
  int _arenaHeroHp = 100;
  int _combo = 0;
  int _turnsTaken = 0;
  bool _hitFlash = false;
  bool _shieldFlash = false;
  bool _victory = false;
  String? _dmgPopup;
  bool _popupIsCrit = false;
  String _dialogue = 'An Urge Boss blocks the trail! Pick a command and time your Crit Strike.';
  String? _breathText;
  int _delaySecs = 0;
  Timer? _breathTimer;
  Timer? _delayTimer;

  // EMA Mood & Urge Capture
  String _mood = kUrgeMoods[1];
  int _urgeStart = 7;
  String _lastTactic = JitaiEngine.kTrackedTactics.first;

  // Active-Time Crit Timing Bar state
  _PendingCommand? _pendingCmd;

  // Real-Time Boss Temptation Counter-Attack & Parry state
  bool _bossAttacking = false;
  double _parryTimeLeft = 0.0;
  Timer? _parryTimer;

  late final AnimationController _idleCtrl;
  late final AnimationController _attackCtrl;
  late final AnimationController _shakeCtrl;
  late final AnimationController _critCtrl;

  @override
  void initState() {
    super.initState();
    _idleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();
    _attackCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    _shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    );
    _critCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _breathTimer?.cancel();
    _delayTimer?.cancel();
    _parryTimer?.cancel();
    _idleCtrl.dispose();
    _attackCtrl.dispose();
    _shakeCtrl.dispose();
    _critCtrl.dispose();
    super.dispose();
  }

  UrgeBossDef get _boss => kUrgeBosses[_bossIdx];

  void _armCommand(_PendingCommand cmd) {
    if (_victory || _bossAttacking) return;
    HapticFeedback.selectionClick();
    setState(() {
      _pendingCmd = cmd;
      _dialogue = 'TIMING BAR ACTIVE! Tap STRIKE in the gold center for a 1.5x CRIT!';
    });
  }

  Future<void> _executeTimedStrike() async {
    final cmd = _pendingCmd;
    if (cmd == null || _victory) return;
    final pos = _critCtrl.value;
    final isCrit = pos >= 0.36 && pos <= 0.64;
    setState(() => _pendingCmd = null);
    await _strike(
      baseDmg: isCrit ? (cmd.baseDmg * 1.45).round() : cmd.baseDmg,
      isCrit: isCrit,
      tacticName: cmd.tacticName,
      message: isCrit ? 'PERFECT TIMING CRIT! ${cmd.message}' : cmd.message,
    );
  }

  void _triggerBossCounterAttack() {
    if (_victory || _bossHp <= 0) return;
    _parryTimer?.cancel();
    setState(() {
      _bossAttacking = true;
      _parryTimeLeft = 1.0;
      _dialogue = '${_boss.name} casts TEMPTATION WAVE! Tap PARRY SHIELD now!';
    });
    _parryTimer = Timer.periodic(const Duration(milliseconds: 50), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      final next = _parryTimeLeft - 0.017; // ~3.0 seconds
      if (next <= 0) {
        t.cancel();
        HapticFeedback.heavyImpact();
        _shakeCtrl.forward(from: 0);
        setState(() {
          _bossAttacking = false;
          _parryTimeLeft = 0;
          _arenaHeroHp = (_arenaHeroHp - 12).clamp(20, 100);
          _combo = 0;
          _dialogue = 'Temptation hit (-12 Arena HP)! Take a deep breath and strike back!';
        });
      } else {
        setState(() => _parryTimeLeft = next);
      }
    });
  }

  Future<void> _parryBossAttack() async {
    if (!_bossAttacking) return;
    _parryTimer?.cancel();
    HapticFeedback.mediumImpact();
    ref.read(calmAudioProvider).playSfx(AudioAssets.sfxCrit);
    setState(() {
      _bossAttacking = false;
      _parryTimeLeft = 0;
      _shieldFlash = true;
    });
    Future<void>.delayed(const Duration(milliseconds: 260), () {
      if (mounted) setState(() => _shieldFlash = false);
    });
    await _strike(
      baseDmg: 22,
      isCrit: true,
      tacticName: _lastTactic,
      message: 'PERFECT PARRY! Temptation deflected for a counter-strike!',
      skipCounterTrigger: true,
    );
  }

  Future<void> _strike({
    required int baseDmg,
    required bool isCrit,
    required String tacticName,
    required String message,
    bool skipCounterTrigger = false,
  }) async {
    if (_victory) return;
    final hero = ref.read(rpgControllerProvider).value?.hero;
    final classBonus = hero?.heroClass.bossBonusDmg ?? 0;
    final gearBonus = hero?.equippedGearId == 'gear_dawn_blade' ? 8 : 0;
    final nextCombo = _combo + 1;
    final totalDmg = baseDmg + classBonus + gearBonus + (nextCombo >= 3 ? 6 : 0);

    HapticFeedback.mediumImpact();
    ref.read(calmAudioProvider).playSfx(isCrit ? AudioAssets.sfxCrit : AudioAssets.sfxHit);
    _attackCtrl.forward(from: 0);
    _shakeCtrl.forward(from: 0);

    final nextHp = (_bossHp - totalDmg).clamp(0, 100);
    final popup = isCrit ? '-$totalDmg CRIT!' : '-$totalDmg HP';
    setState(() {
      _combo = nextCombo;
      _turnsTaken += 1;
      _bossHp = nextHp;
      _lastTactic = tacticName;
      _hitFlash = true;
      _dmgPopup = popup;
      _popupIsCrit = isCrit;
      _dialogue = message;
    });
    Future<void>.delayed(const Duration(milliseconds: 160), () {
      if (mounted) setState(() => _hitFlash = false);
    });
    Future<void>.delayed(const Duration(milliseconds: 900), () {
      if (mounted && _dmgPopup == popup) setState(() => _dmgPopup = null);
    });

    if (nextHp == 0) {
      _parryTimer?.cancel();
      setState(() {
        _victory = true;
        _bossAttacking = false;
        _pendingCmd = null;
      });
      final ctrl = ref.read(rpgControllerProvider.notifier);
      await ctrl.recordBossVictory(comboBonus: _combo * 5);
      await ctrl.logUrgeMood(
        mood: _mood,
        intensityBefore: _urgeStart,
        intensityAfter: (_urgeStart - 5).clamp(1, 10),
        tacticUsed: _lastTactic,
        defeated: true,
        note: 'Defeated ${_boss.name} in Active-Time Boss Arena (Combo x$_combo)',
      );
    } else if (!skipCounterTrigger && _turnsTaken % 2 == 0) {
      Future<void>.delayed(const Duration(milliseconds: 450), () {
        if (mounted && !_victory) _triggerBossCounterAttack();
      });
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
            isCrit: true,
            tacticName: JitaiEngine.kTrackedTactics[1],
            message: '4-7-8 calm breath complete! Vagus nerve calmed and craving weakened.',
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
          tacticName: JitaiEngine.kTrackedTactics[0],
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
    final pet = hero.activePet;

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
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // HEADER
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

                      const SizedBox(height: 10),

                      // 16-BIT 2-SIDED ACTIVE-TIME BATTLE STAGE
                      AnimatedBuilder(
                        animation: _shakeCtrl,
                        builder: (context, child) {
                          final dx = math.sin(_shakeCtrl.value * math.pi * 6) *
                              7 *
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
                                child: Container(
                                  color: const Color(0xFF100A1E).withValues(alpha: 0.78),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    // TOP ROW: BOSS NAME + NEXT FOE
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                _boss.name.toUpperCase(),
                                                style: p.pixel(12.5, color: Colors.white),
                                              ),
                                              Text(
                                                _boss.subtitle,
                                                style: p.body(11.5, color: const Color(0xFFD5CBEB)),
                                              ),
                                            ],
                                          ),
                                        ),
                                        GestureDetector(
                                          onTap: () {
                                            _parryTimer?.cancel();
                                            setState(() {
                                              _bossIdx = (_bossIdx + 1) % kUrgeBosses.length;
                                              _bossHp = 100;
                                              _arenaHeroHp = 100;
                                              _combo = 0;
                                              _turnsTaken = 0;
                                              _victory = false;
                                              _bossAttacking = false;
                                              _pendingCmd = null;
                                              _dialogue = '${_boss.name} whispers: ${_boss.whisper}';
                                            });
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 9,
                                              vertical: 6,
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFF2B2042),
                                              border: Border.all(
                                                color: const Color(0xFFF4B942),
                                                width: 1.5,
                                              ),
                                            ),
                                            child: Text(
                                              'NEXT FOE',
                                              style: p.pixel(8.5, color: const Color(0xFFF4B942)),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),

                                    // HIGH-CONTRAST DUAL HP BARS (Fixes Screenshot #1!)
                                    Row(
                                      children: [
                                        Expanded(
                                          child: JrpgBar(
                                            label: 'HERO HP',
                                            valueText: '$_arenaHeroHp/100',
                                            progress: _arenaHeroHp / 100.0,
                                            fillColor: const Color(0xFF2FD694),
                                            onDarkBackdrop: true,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: JrpgBar(
                                            label: 'BOSS HP',
                                            valueText: '$_bossHp/100',
                                            progress: _bossHp / 100.0,
                                            fillColor: const Color(0xFFE54D57),
                                            onDarkBackdrop: true,
                                          ),
                                        ),
                                      ],
                                    ),

                                    const SizedBox(height: 12),

                                    // 2-SIDED ANIMATED ARENA STAGE (HERO + PET vs BOSS)
                                    SizedBox(
                                      height: 146,
                                      child: AnimatedBuilder(
                                        animation: Listenable.merge([_idleCtrl, _attackCtrl]),
                                        builder: (context, _) {
                                          final idleBob =
                                              math.sin(_idleCtrl.value * math.pi * 2) * 3.0;
                                          final lunge = math.sin(_attackCtrl.value * math.pi) * 44.0;
                                          final boltT = _attackCtrl.value;

                                          return Stack(
                                            children: [
                                              // Stone arena floor & combat VFX painter
                                              Positioned.fill(
                                                child: CustomPaint(
                                                  painter: _BattleStageVfxPainter(
                                                    attackT: boltT,
                                                    isCrit: _popupIsCrit,
                                                    shieldFlash: _shieldFlash,
                                                    bossAttacking: _bossAttacking,
                                                  ),
                                                ),
                                              ),

                                              // LEFT: HERO + PET
                                              Positioned(
                                                left: 12 + lunge,
                                                bottom: 14,
                                                child: Row(
                                                  crossAxisAlignment: CrossAxisAlignment.end,
                                                  children: [
                                                    Transform.translate(
                                                      offset: Offset(0, idleBob * 0.6),
                                                      child: Image.asset(
                                                        ThemeAssets.heroAvatar,
                                                        width: 78,
                                                        height: 78,
                                                        filterQuality: FilterQuality.none,
                                                      ),
                                                    ),
                                                    Transform.translate(
                                                      offset: Offset(-6, -idleBob),
                                                      child: Image.asset(
                                                        pet.asset,
                                                        width: 48,
                                                        height: 48,
                                                        filterQuality: FilterQuality.none,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),

                                              // RIGHT: URGE BOSS OR LOOT CHEST
                                              Positioned(
                                                right: 16,
                                                bottom: 16,
                                                child: Transform.translate(
                                                  offset: Offset(
                                                    _bossAttacking ? -14 : 0,
                                                    -idleBob * 1.1,
                                                  ),
                                                  child: AnimatedOpacity(
                                                    duration: const Duration(milliseconds: 110),
                                                    opacity: _hitFlash ? 0.25 : 1.0,
                                                    child: Image.asset(
                                                      _victory ? ThemeAssets.lootChest : _boss.asset,
                                                      width: 102,
                                                      height: 102,
                                                      filterQuality: FilterQuality.none,
                                                    ),
                                                  ),
                                                ),
                                              ),

                                              // FLOATING PIXEL DAMAGE POPUP
                                              if (_dmgPopup != null)
                                                Positioned(
                                                  right: 26,
                                                  top: 6,
                                                  child: Container(
                                                    padding: const EdgeInsets.symmetric(
                                                      horizontal: 10,
                                                      vertical: 4,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: _popupIsCrit
                                                          ? const Color(0xFFF4B942)
                                                          : Colors.white,
                                                      border: Border.all(
                                                        color: const Color(0xFF1A120B),
                                                        width: 2,
                                                      ),
                                                    ),
                                                    child: Text(
                                                      _dmgPopup!,
                                                      style: p.pixel(
                                                        10.5,
                                                        color: const Color(0xFF1A120B),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                            ],
                                          );
                                        },
                                      ),
                                    ),

                                    const SizedBox(height: 10),

                                    // RETRO TYPEWRITER DIALOGUE BOX (DYNAMIC HERO/BOSS PORTRAIT)
                                    TypewriterDialogueBox(
                                      speaker: _victory
                                          ? 'VICTORY LOOT'
                                          : _bossAttacking
                                              ? _boss.name
                                              : hero.heroName,
                                      portraitAsset: _victory
                                          ? ThemeAssets.lootChest
                                          : _bossAttacking
                                              ? _boss.asset
                                              : ThemeAssets.heroAvatar,
                                      onDarkBackdrop: true,
                                      accentColor: _victory
                                          ? const Color(0xFF34E0A1)
                                          : _bossAttacking
                                              ? const Color(0xFFFF5A67)
                                              : const Color(0xFFFFCA4B),
                                      text: _victory
                                          ? 'VICTORY! Loot Chest opened (+${75 + _combo * 5} XP, +40 G, -60 Weekly Raid DMG) & JITAI EMA logged!'
                                          : _dialogue,
                                    ),

                                    // ACTIVE-TIME MOVING CRIT TIMING BAR
                                    if (_pendingCmd != null && !_victory && !_bossAttacking) ...[
                                      const SizedBox(height: 10),
                                      _CritTimingBar(
                                        p: p,
                                        ctrl: _critCtrl,
                                        commandLabel: _pendingCmd!.label,
                                        onStrike: _executeTimedStrike,
                                      ),
                                    ],

                                    // REAL-TIME BOSS COUNTER-ATTACK PARRY WINDOW
                                    if (_bossAttacking && !_victory) ...[
                                      const SizedBox(height: 10),
                                      JrpgBar(
                                        label: 'INCOMING TEMPTATION',
                                        valueText: '${(_parryTimeLeft * 3).toStringAsFixed(1)}s',
                                        progress: _parryTimeLeft,
                                        fillColor: const Color(0xFFF59E2D),
                                        onDarkBackdrop: true,
                                      ),
                                      const SizedBox(height: 8),
                                      JrpgButton(
                                        label: 'TAP TO PARRY & COUNTER-STRIKE!',
                                        color: const Color(0xFF5EA4F5),
                                        textColor: const Color(0xFF0A1014),
                                        icon: const PixelIcon(
                                          PixelIconType.shield,
                                          size: 16,
                                          color: Color(0xFF0A1014),
                                        ),
                                        onTap: _parryBossAttack,
                                      ),
                                    ],

                                    if (_victory) ...[
                                      const SizedBox(height: 12),
                                      JrpgButton(
                                        label: 'RETURN TO CAMP',
                                        color: p.emerald,
                                        onTap: () => Navigator.of(context, rootNavigator: true).pop(),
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

                      // COMPACT PRE-BATTLE MOOD & URGE INTENSITY (FEEDS JITAI)
                      JrpgWindow(
                        color: p.panelInset,
                        padding: const EdgeInsets.all(12),
                        showStuds: false,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'BATTLE CONTEXT (TRAINS JITAI)',
                                    style: p.pixel(8.5, color: p.gold),
                                  ),
                                ),
                                Text(
                                  'URGE $_urgeStart/10',
                                  style: p.mono(10.5, color: p.crimson),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                for (final m in kUrgeMoods.take(5))
                                  GestureDetector(
                                    onTap: () => setState(() => _mood = m),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _mood == m ? p.emerald : p.panel,
                                        border: Border.all(color: p.borderInk, width: 1.5),
                                      ),
                                      child: Text(
                                        m,
                                        style: p.body(
                                          11,
                                          color: _mood == m
                                              ? (p.isNight
                                                  ? const Color(0xFF0A1014)
                                                  : Colors.white)
                                              : p.ink,
                                          weight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                GestureDetector(
                                  onTap: () => setState(
                                    () => _urgeStart = (_urgeStart % 10) + 1,
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: p.crimson.withValues(alpha: 0.18),
                                      border: Border.all(color: p.crimson, width: 1.5),
                                    ),
                                    child: Text(
                                      'INTENSITY: $_urgeStart',
                                      style: p.mono(10.5, color: p.crimson),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),

                      // IDENTITY CREED ("I DO NOT..." - Patrick & Hagtvedt Empowerment)
                      JrpgWindow(
                        color: p.panelInset,
                        padding: const EdgeInsets.all(12),
                        showStuds: false,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('IDENTITY CREED ("I DO NOT...")', style: p.pixel(9, color: p.gold)),
                            const SizedBox(height: 4),
                            Text(hero.identityCreed, style: p.body(12.5, weight: FontWeight.w700)),
                          ],
                        ),
                      ),

                      const SizedBox(height: 10),

                      // EVIDENCE-BASED SPECIALS: VISION CRYSTAL + 90S URGE SURFER + STANFORD VAGAL SIGH
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          JrpgButton(
                            label: 'VISION CRYSTAL',
                            compact: true,
                            color: p.gold,
                            textColor: const Color(0xFF1A120B),
                            icon: const PixelIcon(PixelIconType.crown, size: 15, color: Color(0xFF1A120B)),
                            onTap: () {
                              final visions = hero.futureVisions.isNotEmpty
                                  ? hero.futureVisions
                                  : kDefaultFutureVisions;
                              final scene = visions[_turnsTaken % visions.length];
                              _armCommand(
                                _PendingCommand(
                                  label: 'VISION CRYSTAL (EFT)',
                                  tacticName: 'Vision Crystal',
                                  baseDmg: 32,
                                  message: 'FUTURE VISION: "$scene"',
                                ),
                              );
                            },
                          ),
                          JrpgButton(
                            label: 'SURF 90S WAVE',
                            compact: true,
                            color: p.cobalt,
                            textColor: Colors.white,
                            icon: const PixelIcon(PixelIconType.wind, size: 15, color: Colors.white),
                            onTap: () async {
                              final done = await Navigator.of(context, rootNavigator: true).push<bool>(
                                MaterialPageRoute<bool>(
                                  fullscreenDialog: true,
                                  builder: (_) => const UrgeSurferModal(),
                                ),
                              );
                              if (done == true && mounted) {
                                await _strike(
                                  baseDmg: 45,
                                  isCrit: true,
                                  tacticName: '90s Urge Surf',
                                  message: '90-Second Pixel Wave survived! Cue Extinction Rep crushed the boss!',
                                );
                              }
                            },
                          ),
                          JrpgButton(
                            label: 'VAGAL SIGH',
                            compact: true,
                            color: p.emerald,
                            icon: PixelIcon(
                              PixelIconType.heart,
                              size: 15,
                              color: p.isNight ? const Color(0xFF071018) : Colors.white,
                            ),
                            onTap: () async {
                              final done = await Navigator.of(context, rootNavigator: true).push<bool>(
                                MaterialPageRoute<bool>(
                                  fullscreenDialog: true,
                                  builder: (_) => const CyclicSighModal(),
                                ),
                              );
                              if (done == true && mounted) {
                                await _strike(
                                  baseDmg: 42,
                                  isCrit: true,
                                  tacticName: 'Cyclic Sighing',
                                  message: 'Stanford Cyclic Sigh engaged! Vagus nerve calmed and boss took 42 CRIT!',
                                );
                              }
                            },
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // 2x2 ACTIVE-TIME BATTLE COMMANDS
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
                                _armCommand(
                                  _PendingCommand(
                                    label: 'BREATHE STRIKE',
                                    tacticName: JitaiEngine.kTrackedTactics[1],
                                    baseDmg: 24,
                                    message: '4-7-8 breath wave struck the urge!',
                                  ),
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
                              icon: const PixelIcon(
                                PixelIconType.brain,
                                size: 16,
                                color: Colors.white,
                              ),
                              onTap: () => _armCommand(
                                _PendingCommand(
                                  label: 'PLAY THE TAPE',
                                  tacticName: JitaiEngine.kTrackedTactics[2],
                                  baseDmg: 26,
                                  message:
                                      '15m after caving = fog. 15m after holding = pride. ${_boss.reframe}',
                                ),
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
                              icon: const PixelIcon(
                                PixelIconType.scroll,
                                size: 16,
                                color: Color(0xFF231810),
                              ),
                              onTap: () async {
                                final sp = spells.isNotEmpty ? spells.first : null;
                                if (sp != null) {
                                  await ref.read(rpgControllerProvider.notifier).castSpell(sp.id);
                                }
                                _armCommand(
                                  _PendingCommand(
                                    label: 'IF-THEN SPELL',
                                    tacticName: JitaiEngine.kTrackedTactics[3],
                                    baseDmg: 30,
                                    message: sp != null
                                        ? 'CAST: IF ${sp.triggerCue}, THEN ${sp.actionPlan}'
                                        : 'Put the phone in another room immediately!',
                                  ),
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
                              icon: const PixelIcon(
                                PixelIconType.flame,
                                size: 16,
                                color: Colors.white,
                              ),
                              onTap: () => _armCommand(
                                _PendingCommand(
                                  label: 'COLD / EXERCISE',
                                  tacticName: JitaiEngine.kTrackedTactics[4],
                                  baseDmg: 28,
                                  message:
                                      'Stand up now: 20 pushups, cold water on face, or step outside!',
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      JrpgButton(
                        label: _delaySecs > 0
                            ? '10M DELAY: ${(_delaySecs ~/ 60).toString().padLeft(2, '0')}:${(_delaySecs % 60).toString().padLeft(2, '0')} (TAP TO STOP)'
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

class _CritTimingBar extends StatelessWidget {
  const _CritTimingBar({
    required this.p,
    required this.ctrl,
    required this.commandLabel,
    required this.onStrike,
  });

  final SnesPalette p;
  final AnimationController ctrl;
  final String commandLabel;
  final VoidCallback onStrike;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF19122C),
        border: Border.all(color: const Color(0xFFF4B942), width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'TIME YOUR $commandLabel (HIT GOLD ZONE = 1.5x CRIT)',
            textAlign: TextAlign.center,
            style: p.pixel(8.5, color: const Color(0xFFF4B942)),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 22,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                return AnimatedBuilder(
                  animation: ctrl,
                  builder: (context, _) {
                    final cursorX = (ctrl.value * (w - 10)).clamp(0.0, w - 10);
                    return Stack(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFF0C0818),
                            border: Border.all(color: const Color(0xFF53437A), width: 2),
                          ),
                        ),
                        // Gold Crit Sweet Spot (36% .. 64%)
                        Positioned(
                          left: w * 0.36,
                          width: w * 0.28,
                          top: 2,
                          bottom: 2,
                          child: Container(color: const Color(0xFFF4B942).withValues(alpha: 0.72)),
                        ),
                        // Emerald Bullseye Center
                        Positioned(
                          left: w * 0.46,
                          width: w * 0.08,
                          top: 2,
                          bottom: 2,
                          child: Container(color: const Color(0xFF2FD694)),
                        ),
                        // Moving Pixel Cursor
                        Positioned(
                          left: cursorX,
                          top: 0,
                          bottom: 0,
                          child: Container(
                            width: 10,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(color: const Color(0xFF1A120B), width: 1.5),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          JrpgButton(
            label: 'STRIKE NOW!',
            color: const Color(0xFFF4B942),
            textColor: const Color(0xFF1A120B),
            icon: const PixelIcon(PixelIconType.sword, size: 16, color: Color(0xFF1A120B)),
            onTap: onStrike,
          ),
        ],
      ),
    );
  }
}

class _BattleStageVfxPainter extends CustomPainter {
  const _BattleStageVfxPainter({
    required this.attackT,
    required this.isCrit,
    required this.shieldFlash,
    required this.bossAttacking,
  });

  final double attackT;
  final bool isCrit;
  final bool shieldFlash;
  final bool bossAttacking;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final floorY = h - 24;

    // 16-bit stone dungeon floor
    canvas.drawRect(
      Rect.fromLTWH(0, floorY, w, 24),
      Paint()..color = const Color(0xFF241B38),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, floorY, w, 3),
      Paint()..color = const Color(0xFF473769),
    );
    for (var x = 10.0; x < w; x += 26) {
      canvas.drawRect(
        Rect.fromLTWH(x, floorY + 8, 14, 3),
        Paint()..color = const Color(0xFF34274E),
      );
    }

    // Pet elemental bolt projectile & hit sparks when attackT is active
    if (attackT > 0.02 && attackT < 0.98) {
      final bx = w * 0.25 + (w * 0.55) * attackT;
      final by = h * 0.48 - math.sin(attackT * math.pi) * 24;
      final boltColor = isCrit ? const Color(0xFFF4B942) : const Color(0xFF2FD694);
      canvas.drawCircle(
        Offset(bx, by),
        isCrit ? 11 : 8,
        Paint()..color = boltColor.withValues(alpha: 0.35),
      );
      canvas.drawRect(
        Rect.fromCenter(center: Offset(bx, by), width: 10, height: 10),
        Paint()..color = boltColor,
      );

      // Slash & pixel hit sparks near boss on impact
      if (attackT > 0.55) {
        final impactX = w * 0.80;
        final impactY = h * 0.48;
        final sparkP = Paint()..color = isCrit ? const Color(0xFFFFE066) : Colors.white;
        for (var i = 0; i < 6; i++) {
          final ang = (i * math.pi / 3) + attackT * 2;
          final dist = (attackT - 0.55) * 70;
          canvas.drawRect(
            Rect.fromCenter(
              center: Offset(impactX + math.cos(ang) * dist, impactY + math.sin(ang) * dist),
              width: 5,
              height: 5,
            ),
            sparkP,
          );
        }
      }
    }

    // Blue-gold parry shield barrier flash
    if (shieldFlash) {
      canvas.drawRect(
        Rect.fromLTWH(w * 0.34, 18, 8, h - 42),
        Paint()..color = const Color(0xFF5EA4F5).withValues(alpha: 0.85),
      );
    }

    // Boss incoming crimson warning aura
    if (bossAttacking) {
      canvas.drawCircle(
        Offset(w * 0.80, h * 0.48),
        52,
        Paint()..color = const Color(0xFFE54D57).withValues(alpha: 0.24),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BattleStageVfxPainter old) =>
      old.attackT != attackT ||
      old.isCrit != isCrit ||
      old.shieldFlash != shieldFlash ||
      old.bossAttacking != bossAttacking;
}
