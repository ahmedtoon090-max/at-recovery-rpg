import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/retro_icons.dart';
import '../../../core/theme/retro_theme.dart';
import '../application/guild_controller.dart';
import '../domain/quit_porn_models.dart';

/// TAB 1: HOME — Pure Gamified Quit-Porn Dashboard (Hero Banner, Live Clean
/// Timer, Panic Boss SOS, Record Relapse, Daily Clean Pledge & Urge Survived).
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final Timer _ticker;
  late final AnimationController _petBounce;
  DateTime _nowUtc = clock.now().toUtc();
  String? _toast;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _nowUtc = clock.now().toUtc());
    });
    _petBounce = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ticker.cancel();
    _petBounce.dispose();
    super.dispose();
  }

  void _flash(String msg) {
    setState(() => _toast = msg);
    Future<void>.delayed(const Duration(seconds: 3), () {
      if (mounted && _toast == msg) setState(() => _toast = null);
    });
  }

  void _cycleTheme(AppThemeMode current) {
    const order = AppThemeMode.values;
    final next = order[(order.indexOf(current) + 1) % order.length];
    ref.read(guildControllerProvider.notifier).setTheme(next);
    _flash('Theme: ${next.label}');
  }

  @override
  Widget build(BuildContext context) {
    final p = ref.watch(paletteProvider);
    final session = ref.watch(guildControllerProvider).value;
    if (session == null) return const SizedBox.shrink();

    final hero = session.hero;
    final streak = hero.currentStreak(_nowUtc);
    final days = streak.inDays;
    final hrs = streak.inHours % 24;
    final mins = streak.inMinutes % 60;
    final secs = streak.inSeconds % 60;
    final pet = petById(hero.activePetId);
    final pledgedToday = hero.hasPledgedToday(_nowUtc.toLocal());
    final chaserActive = hero.isChaserShieldActive(_nowUtc);
    final nextMile = hero.nextMilestoneDay(_nowUtc);
    final stage = orbStageForDays(days);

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
                  // 1. RETRO RPG HERO BANNER
                  _HeroBannerCard(
                    palette: p,
                    hero: hero,
                    pet: pet,
                    petBounce: _petBounce,
                    onCycleTheme: () => _cycleTheme(p.mode),
                    onToggleStealth: () =>
                        ref.read(guildControllerProvider.notifier).toggleDiscreetMode(),
                  ),

                  if (_toast != null) ...[
                    const SizedBox(height: 10),
                    RetroCard(
                      color: p.cleanEmerald.withValues(alpha: 0.16),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      child: Row(
                        children: [
                          RetroIcon(RetroIconType.sparkle, size: 16, color: p.cleanEmerald),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _toast!,
                              style: p.body(13, weight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // 2. 72H CHASER SHIELD BANNER (when active after relapse)
                  if (chaserActive && hero.chaserShieldUntilUtc != null) ...[
                    const SizedBox(height: 12),
                    _ChaserShieldBanner(
                      palette: p,
                      remaining: hero.chaserShieldUntilUtc!.difference(_nowUtc),
                      onOpenSos: () => context.go('/boss'),
                    ),
                  ],

                  const SizedBox(height: 14),

                  // 3. BIG LIVE CLEAN STREAK CARD
                  RetroCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                RetroIcon(RetroIconType.flame, size: 18, color: p.cleanEmerald),
                                const SizedBox(width: 6),
                                Text(
                                  p.isSystem ? '[CLEAN STREAK ACTIVE]' : 'CLEAN STREAK',
                                  style: p.heading(13, color: p.cleanEmerald),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: stage.coreColor.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(p.radius),
                                border: Border.all(color: stage.coreColor, width: 1.5),
                              ),
                              child: Text(
                                'Stage ${stage.stage}: ${stage.name}',
                                style: p.body(11, color: p.textPrimary, weight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Center(
                          child: Column(
                            children: [
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  '$days ${days == 1 ? 'DAY' : 'DAYS'} CLEAN',
                                  style: p.heading(28, color: p.textPrimary),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              const SizedBox(height: 6),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  '${hrs.toString().padLeft(2, '0')}h : '
                                  '${mins.toString().padLeft(2, '0')}m : '
                                  '${secs.toString().padLeft(2, '0')}s',
                                  style: p.mono(22, color: p.cleanEmerald),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        RetroStatBar(
                          label: 'NEXT MILESTONE SCROLL (DAY $nextMile)',
                          valueText: '$days / $nextMile d',
                          progress: (days / nextMile).clamp(0.0, 1.0),
                          fillColor: p.cleanEmerald,
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment: WrapAlignment.spaceEvenly,
                          children: [
                            _StatPill(p: p, label: 'BEST', value: '${hero.effectiveBestDays(_nowUtc)}d'),
                            _StatPill(p: p, label: 'CLEAN %', value: '${hero.cleanPercent(_nowUtc)}%'),
                            _StatPill(p: p, label: 'URGES WON', value: '${hero.urgesSurvived}'),
                            _StatPill(p: p, label: 'BOSSES', value: '${hero.bossesDefeated}'),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // 4. TWO BOLD SIDE-BY-SIDE CRISIS BUTTONS
                  Row(
                    children: [
                      Expanded(
                        child: RetroButton(
                          label: 'PANIC BOSS SOS',
                          color: p.danger,
                          icon: RetroIcon(RetroIconType.sword, size: 17, color: Colors.white),
                          onTap: () => context.go('/boss'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: RetroButton(
                          label: 'RECORD RELAPSE',
                          color: p.amber,
                          textColor: const Color(0xFF1F1633),
                          icon: RetroIcon(RetroIconType.warning, size: 17, color: const Color(0xFF1F1633)),
                          onTap: () => context.go('/relapse'),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // 5. SIMPLE CLEAN-DAY ACTIONS (NO HABITS/DAILIES/TODOS!)
                  RetroCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('RECOVERY ACTIONS', style: p.heading(13)),
                        const SizedBox(height: 10),
                        RetroButton(
                          label: pledgedToday
                              ? 'TODAY\'S CLEAN PLEDGE SEALED'
                              : 'DAILY CLEAN PLEDGE  (+30 XP · +20 G)',
                          color: pledgedToday ? p.cardSubBg : p.cleanEmerald,
                          textColor: pledgedToday ? p.textSecondary : Colors.white,
                          icon: RetroIcon(
                            RetroIconType.check,
                            size: 16,
                            color: pledgedToday ? p.cleanEmerald : Colors.white,
                          ),
                          onTap: () async {
                            final ok = await ref
                                .read(guildControllerProvider.notifier)
                                .dailyCleanPledge();
                            _flash(
                              ok
                                  ? 'Clean Pledge sealed! +30 XP, +20 Gold, +5 HP.'
                                  : 'You already pledged today — stay strong!',
                            );
                          },
                        ),
                        const SizedBox(height: 10),
                        RetroButton(
                          label: '+ SURVIVED AN URGE  (+25 XP · +15 G)',
                          color: p.accent,
                          icon: RetroIcon(RetroIconType.shield, size: 16, color: Colors.white),
                          onTap: () async {
                            await ref
                                .read(guildControllerProvider.notifier)
                                .recordUrgeSurvived();
                            _flash('Urge defeated! +25 XP, +15 Gold, +5 HP.');
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // 6. PERSONAL VOW CARD
                  RetroCard(
                    color: p.cardSubBg,
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RetroIcon(RetroIconType.scroll, size: 20, color: p.xpGold),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('WHY I AM QUITTING', style: p.heading(11, color: p.textSecondary)),
                              const SizedBox(height: 4),
                              Text(hero.whyQuitting, style: p.body(14, weight: FontWeight.w500)),
                            ],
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

class _HeroBannerCard extends StatelessWidget {
  const _HeroBannerCard({
    required this.palette,
    required this.hero,
    required this.pet,
    required this.petBounce,
    required this.onCycleTheme,
    required this.onToggleStealth,
  });

  final RetroPalette palette;
  final GuildHeroState hero;
  final PixelPetDef pet;
  final AnimationController petBounce;
  final VoidCallback onCycleTheme;
  final VoidCallback onToggleStealth;

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final rank = hero.rankTitle(soloSystem: p.isSystem);
    return Container(
      decoration: BoxDecoration(
        color: p.bannerPlum,
        borderRadius: BorderRadius.circular(p.radius),
        border: Border.all(color: p.border, width: 2),
        boxShadow: [
          BoxShadow(
            color: p.shadowColor,
            offset: p.isHardShadow ? const Offset(0, 3) : const Offset(0, 4),
            blurRadius: p.isHardShadow ? 0 : 10,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular((p.radius - 2).clamp(0, 20)),
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(ThemeAssets.heroBannerBg, fit: BoxFit.cover),
            ),
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      p.bannerPlum.withValues(alpha: 0.62),
                      const Color(0xFF140D24).withValues(alpha: 0.88),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      // Hero Avatar + Pet
                      Container(
                        width: 60,
                        height: 60,
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1C1333),
                          borderRadius: BorderRadius.circular(p.radius),
                          border: Border.all(color: p.coinGold, width: 2),
                        ),
                        child: Image.asset(
                          ThemeAssets.heroAvatar,
                          filterQuality: FilterQuality.none,
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(width: 8),
                      AnimatedBuilder(
                        animation: petBounce,
                        builder: (context, child) => Transform.translate(
                          offset: Offset(0, -3 * petBounce.value),
                          child: child,
                        ),
                        child: Container(
                          width: 44,
                          height: 44,
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1C1333).withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(p.radius),
                            border: Border.all(color: p.cleanEmerald, width: 1.5),
                          ),
                          child: Image.asset(
                            pet.asset,
                            filterQuality: FilterQuality.none,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              hero.heroName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: p.heading(15, color: Colors.white),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Lvl ${hero.level} $rank · ${hero.equippedTitle}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: p.body(11, color: const Color(0xFFE2DAF7), weight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                      // Theme toggle + Discreet Pomodoro toggle
                      _BannerIconButton(
                        tooltip: 'Switch Theme',
                        icon: RetroIconType.palette,
                        color: p.coinGold,
                        onTap: onCycleTheme,
                      ),
                      const SizedBox(width: 6),
                      _BannerIconButton(
                        tooltip: 'Discreet Mode (ATP Pomodoro)',
                        icon: RetroIconType.eyeOff,
                        color: Colors.white,
                        onTap: onToggleStealth,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: RetroStatBar(
                          label: 'HP',
                          valueText: '${hero.hp}/100',
                          progress: hero.hp / 100.0,
                          fillColor: p.hpRuby,
                          textColor: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: RetroStatBar(
                          label: 'XP',
                          valueText: '${hero.xpIntoLevel}/100',
                          progress: hero.xpIntoLevel / 100.0,
                          fillColor: p.xpGold,
                          textColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          RetroIcon(RetroIconType.coin, size: 15, color: p.coinGold),
                          const SizedBox(width: 5),
                          Text(
                            '${hero.gold} GOLD',
                            style: p.mono(12, color: p.coinGold),
                          ),
                        ],
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Companion: ${pet.name}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: p.body(11, color: const Color(0xFFD5CBEF)),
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
    );
  }
}

class _BannerIconButton extends StatelessWidget {
  const _BannerIconButton({
    required this.tooltip,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String tooltip;
  final RetroIconType icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 34,
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFF1A1130).withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: Colors.white.withValues(alpha: 0.28), width: 1.4),
          ),
          child: RetroIcon(icon, size: 17, color: color),
        ),
      ),
    );
  }
}

class _ChaserShieldBanner extends StatelessWidget {
  const _ChaserShieldBanner({
    required this.palette,
    required this.remaining,
    required this.onOpenSos,
  });

  final RetroPalette palette;
  final Duration remaining;
  final VoidCallback onOpenSos;

  @override
  Widget build(BuildContext context) {
    final hrs = remaining.inHours.clamp(0, 72);
    return RetroCard(
      color: palette.amber.withValues(alpha: 0.16),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          RetroIcon(RetroIconType.shield, size: 22, color: palette.amber),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '72H CHASER SHIELD ACTIVE (${hrs}h LEFT)',
                  style: palette.heading(11, color: palette.textPrimary),
                ),
                const SizedBox(height: 2),
                Text(
                  'Urges spike for 72h after a slip. Stay guarded & use Boss SOS early.',
                  style: palette.body(12, color: palette.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          RetroButton(
            label: 'SOS',
            compact: true,
            color: palette.danger,
            onTap: onOpenSos,
          ),
        ],
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({required this.p, required this.label, required this.value});
  final RetroPalette p;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: p.cardSubBg,
        borderRadius: BorderRadius.circular(p.radius),
        border: Border.all(color: p.borderSoft, width: 1.5),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value, style: p.mono(15, color: p.textPrimary)),
          const SizedBox(height: 2),
          Text(label, style: p.body(10, color: p.textSecondary, weight: FontWeight.w700)),
        ],
      ),
    );
  }
}
