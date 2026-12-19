import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_icons.dart';
import '../../../core/theme/v10_theme.dart';
import '../../orb/seed_orb_3d.dart';
import '../../panic/presentation/panic_modal.dart';
import '../../progress/presentation/relapse_sheet.dart';
import '../application/recovery_controller.dart';
import '../domain/recovery_models.dart';

/// TAB 1: HOME — Clean QUITTR x Seed Hero Hub:
/// Minimal Top Bar -> Unobstructed 3D Orb -> Big Streak & % Rewired Bar ->
/// 4 Circular Quick Actions (Pledge, Breathe, Relapse, Urge Win) ->
/// Anchored Red Panic Button -> Below-the-Fold Chaser Shield & Companion Card.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late final Timer _ticker;
  DateTime _nowUtc = clock.now().toUtc();
  String? _toast;
  bool _quickBreathe = false;
  double _breathScale = 1.0;
  Timer? _breathTimer;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _nowUtc = clock.now().toUtc());
    });
  }

  @override
  void dispose() {
    _ticker.cancel();
    _breathTimer?.cancel();
    super.dispose();
  }

  void _showToast(String msg) {
    setState(() => _toast = msg);
    Future<void>.delayed(const Duration(seconds: 3), () {
      if (mounted && _toast == msg) setState(() => _toast = null);
    });
  }

  void _cycleTheme(AppThemeMode cur) {
    const all = AppThemeMode.values;
    final next = all[(all.indexOf(cur) + 1) % all.length];
    ref.read(recoveryControllerProvider.notifier).setTheme(next);
    _showToast('Theme: ${next.label}');
  }

  void _toggleQuickBreathe() {
    if (_quickBreathe) {
      _breathTimer?.cancel();
      setState(() {
        _quickBreathe = false;
        _breathScale = 1.0;
      });
      return;
    }
    setState(() {
      _quickBreathe = true;
      _breathScale = 1.18;
    });
    _showToast('60s Calm Breath synced to your 3D Orb (tap Breathe again to stop).');
    var tick = 0;
    _breathTimer?.cancel();
    _breathTimer = Timer.periodic(const Duration(seconds: 4), (t) {
      tick += 1;
      if (!mounted || tick >= 15) {
        t.cancel();
        if (mounted) {
          setState(() {
            _quickBreathe = false;
            _breathScale = 1.0;
          });
        }
        return;
      }
      setState(() => _breathScale = tick.isOdd ? 0.90 : 1.18);
    });
  }

  void _openPanic({bool calm = false}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => PanicModalScreen(initialCalmMode: calm),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette p = ref.watch<AppPalette>(appPaletteProvider);
    final session = ref.watch(recoveryControllerProvider).value;
    if (session == null) return const SizedBox.shrink();

    final data = session.data;
    final streak = data.currentStreak(_nowUtc);
    final days = streak.inDays;
    final hrs = streak.inHours % 24;
    final mins = streak.inMinutes % 60;
    final secs = streak.inSeconds % 60;
    final rewiredPct = data.rewiringPercent(_nowUtc);
    final stage = orbStageForDays(days);
    final pledgedToday = data.hasPledgedToday(_nowUtc.toLocal());
    final chaserActive = data.isChaserShieldActive(_nowUtc);
    final pet = petById(data.activePetId);
    final nextMile = data.nextMilestoneDay(_nowUtc);
    final daysToMile = (nextMile - days).clamp(0, 365);

    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. MINIMAL TOP BAR
                  Row(
                    children: [
                      Flexible(
                        child: GestureDetector(
                          onTap: () => context.go('/toolkit'),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                            decoration: BoxDecoration(
                              color: p.surface,
                              borderRadius: BorderRadius.circular(p.isRetro ? 6 : 99),
                              border: Border.all(color: p.border, width: p.borderWidth),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                AppIcon(AppIconType.coin, size: 14, color: p.gold),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    'Lvl ${data.level} · ${data.rankTitle(soloSystem: p.isSystem)} · ${data.gold} G',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: p.mono(11, color: p.textPrimary),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      _TopIconBtn(
                        p: p,
                        tooltip: 'Switch Theme (${p.mode.shortLabel})',
                        icon: AppIconType.palette,
                        color: p.gold,
                        onTap: () => _cycleTheme(p.mode),
                      ),
                      const SizedBox(width: 8),
                      _TopIconBtn(
                        p: p,
                        tooltip: 'Discreet Mode (ATP Pomodoro)',
                        icon: AppIconType.eyeOff,
                        color: p.textPrimary,
                        onTap: () => ref.read(recoveryControllerProvider.notifier).toggleDiscreetMode(),
                      ),
                    ],
                  ),

                  if (_toast != null) ...[
                    const SizedBox(height: 12),
                    AppCard(
                      color: p.emerald.withValues(alpha: 0.14),
                      borderColor: p.emerald,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      child: Text(_toast!, style: p.body(12.5, weight: FontWeight.w600)),
                    ),
                  ],

                  const SizedBox(height: 18),

                  // 2. SINGLE FOCAL CENTERPIECE: INTERACTIVE 3D EVOLVING ORB
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: stage.coreColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(p.isRetro ? 6 : 99),
                        border: Border.all(color: stage.coreColor.withValues(alpha: 0.65)),
                      ),
                      child: Text(
                        'Stage ${stage.stage} · ${stage.name}',
                        style: p.body(11.5, color: p.textPrimary, weight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Safe3DOrbViewport(
                    stage: stage,
                    height: 215,
                    breathScale: _breathScale,
                    onTapOrb: () {
                      HapticFeedback.selectionClick();
                      _showToast('Stage ${stage.stage}: ${stage.name} — Stay calm, stay free.');
                    },
                  ),

                  const SizedBox(height: 6),

                  // 3. HERO STREAK DISPLAY + QUITTR BRAIN REWIRING BAR
                  Center(
                    child: Column(
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '$days ${days == 1 ? 'DAY' : 'DAYS'}',
                            style: p.mono(38, color: p.textPrimary),
                          ),
                        ),
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '${hrs.toString().padLeft(2, '0')} : '
                            '${mins.toString().padLeft(2, '0')} : '
                            '${secs.toString().padLeft(2, '0')}',
                            style: p.mono(16, color: p.textSecondary, weight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  AppStatBar(
                    label: 'BRAIN REWIRING (DAY 90)',
                    valueText: '$rewiredPct% Rewired',
                    progress: rewiredPct / 100.0,
                    fillColor: p.emerald,
                  ),

                  const SizedBox(height: 22),

                  // 4. FOUR CIRCULAR QUICK-ACTION BUTTONS (QUITTR x SEED ROW)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _QuickCircleAction(
                        p: p,
                        label: pledgedToday ? 'Pledged' : 'Pledge',
                        icon: AppIconType.check,
                        active: pledgedToday,
                        activeColor: p.emerald,
                        onTap: () async {
                          final ok = await ref.read(recoveryControllerProvider.notifier).dailyPledge();
                          _showToast(
                            ok
                                ? 'Daily Pledge sealed! +30 XP · +20 Gold'
                                : 'Already pledged today — keep going!',
                          );
                        },
                      ),
                      _QuickCircleAction(
                        p: p,
                        label: _quickBreathe ? 'Stop' : 'Breathe',
                        icon: AppIconType.wind,
                        active: _quickBreathe,
                        activeColor: p.accent,
                        onTap: _toggleQuickBreathe,
                      ),
                      _QuickCircleAction(
                        p: p,
                        label: 'Relapse',
                        icon: AppIconType.warning,
                        active: false,
                        activeColor: p.amber,
                        onTap: () async {
                          final msg = await showRelapseRecorderSheet(context);
                          if (msg != null && mounted) _showToast(msg);
                        },
                      ),
                      _QuickCircleAction(
                        p: p,
                        label: 'Urge Win',
                        icon: AppIconType.shield,
                        active: false,
                        activeColor: p.gold,
                        onTap: () async {
                          await ref.read(recoveryControllerProvider.notifier).recordUrgeWin();
                          _showToast('Urge survived! +25 XP · +15 Gold');
                        },
                      ),
                    ],
                  ),

                  const SizedBox(height: 22),

                  // 5. PRIMARY ANCHORED RED PANIC BUTTON
                  AppButton(
                    label: 'PANIC BUTTON — BEAT THIS URGE',
                    color: p.panicCoral,
                    textColor: Colors.white,
                    icon: AppIcon(AppIconType.sword, size: 18, color: Colors.white),
                    onTap: () => _openPanic(calm: p.mode == AppThemeMode.seedObsidian),
                  ),

                  const SizedBox(height: 22),

                  // 6. BELOW-THE-FOLD CLEAN CARDS
                  if (chaserActive && data.chaserShieldUntilUtc != null) ...[
                    AppCard(
                      color: p.amber.withValues(alpha: 0.14),
                      borderColor: p.amber,
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          AppIcon(AppIconType.shield, size: 22, color: p.amber),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '72H CHASER SHIELD (${data.chaserShieldUntilUtc!.difference(_nowUtc).inHours.clamp(0, 72)}h LEFT)',
                                  style: p.heading(12),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'Urges spike for 72h after a slip. Protect tonight fiercely.',
                                  style: p.body(12, color: p.textSecondary),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Companion & Next Milestone Card
                  AppCard(
                    padding: const EdgeInsets.all(16),
                    onTap: () => context.go('/journal'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Image.asset(
                              ThemeAssets.heroAvatar,
                              width: 48,
                              height: 48,
                              filterQuality: FilterQuality.none,
                            ),
                            const SizedBox(width: 8),
                            Image.asset(
                              pet.asset,
                              width: 40,
                              height: 40,
                              filterQuality: FilterQuality.none,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(data.heroName, style: p.heading(14)),
                                  Text(
                                    daysToMile == 0
                                        ? 'Day $nextMile Scroll unlocked! Tap to write (+100 XP)'
                                        : '$daysToMile days to Day $nextMile Scroll (+100 XP)',
                                    style: p.body(12, color: p.textSecondary),
                                  ),
                                ],
                              ),
                            ),
                            AppIcon(AppIconType.chevronRight, size: 16, color: p.textSecondary),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: AppStatBar(
                                label: 'HP',
                                valueText: '${data.hp}/100',
                                progress: data.hp / 100.0,
                                fillColor: p.ruby,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: AppStatBar(
                                label: 'XP',
                                valueText: '${data.xpIntoLevel}/100',
                                progress: data.xpIntoLevel / 100.0,
                                fillColor: p.gold,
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

class _TopIconBtn extends StatelessWidget {
  const _TopIconBtn({
    required this.p,
    required this.tooltip,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final AppPalette p;
  final String tooltip;
  final AppIconType icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 38,
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(p.isRetro ? 6 : 99),
            border: Border.all(color: p.border, width: p.borderWidth),
          ),
          child: AppIcon(icon, size: 18, color: color),
        ),
      ),
    );
  }
}

class _QuickCircleAction extends StatelessWidget {
  const _QuickCircleAction({
    required this.p,
    required this.label,
    required this.icon,
    required this.active,
    required this.activeColor,
    required this.onTap,
  });

  final AppPalette p;
  final String label;
  final AppIconType icon;
  final bool active;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 54,
              height: 54,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: p.isRetro ? BoxShape.rectangle : BoxShape.circle,
                borderRadius: p.isRetro ? BorderRadius.circular(8) : null,
                color: active ? activeColor : p.surface,
                border: Border.all(
                  color: active ? activeColor : p.border,
                  width: p.borderWidth,
                ),
              ),
              child: AppIcon(
                icon,
                size: 22,
                color: active ? Colors.white : activeColor,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: p.body(11.5, color: p.textSecondary, weight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
