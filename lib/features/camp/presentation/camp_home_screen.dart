import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/pixel_icons.dart';
import '../../../core/theme/snes_rpg_theme.dart';
import '../../analytics/domain/jitai_engine.dart';
import '../../analytics/presentation/urge_mood_sheet.dart';
import '../../boss/presentation/boss_arena_modal.dart';
import '../../home/application/rpg_controller.dart';
import '../../home/domain/rpg_models.dart';
import '../../map/presentation/relapse_sheet.dart';
import '../../search/presentation/global_search_modal.dart';
import 'living_camp_scene.dart';

/// TAB 1: CAMP - Authentic 16-Bit SNES/GBA RPG Home Screen:
/// Compact RPG Top Strip -> Rich Animated Pixel Camp Diorama ->
/// Live Clean Clock & 2x2 Command Menu -> JITAI Sage Prescription Card ->
/// Next Milestone Countdown Card -> HALT Risk Radar + EMA Logger -> Daily Quests.
class CampHomeScreen extends ConsumerStatefulWidget {
  const CampHomeScreen({super.key});

  @override
  ConsumerState<CampHomeScreen> createState() => _CampHomeScreenState();
}

class _CampHomeScreenState extends ConsumerState<CampHomeScreen> {
  late final Timer _ticker;
  DateTime _nowUtc = clock.now().toUtc();
  String? _dialogueNotice;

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
    super.dispose();
  }

  void _announce(String msg) {
    setState(() => _dialogueNotice = msg);
    Future<void>.delayed(const Duration(seconds: 4), () {
      if (mounted && _dialogueNotice == msg) setState(() => _dialogueNotice = null);
    });
  }

  void _openBossArena() {
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => const BossArenaModal(),
      ),
    );
  }

  Future<void> _openUrgeMoodLogger([String? tactic]) async {
    final msg = await showUrgeMoodSheet(context, initialTactic: tactic);
    if (msg != null && mounted) _announce(msg);
  }

  @override
  Widget build(BuildContext context) {
    final SnesPalette p = ref.watch<SnesPalette>(snesPaletteProvider);
    final session = ref.watch(rpgControllerProvider).value;
    if (session == null) return const SizedBox.shrink();

    final hero = session.hero;
    final streak = hero.currentStreak(_nowUtc);
    final days = streak.inDays;
    final hrs = streak.inHours % 24;
    final mins = streak.inMinutes % 60;
    final secs = streak.inSeconds % 60;
    final rewiredPct = hero.rewiringPercent(_nowUtc);
    final pledgedToday = hero.hasPledgedToday(_nowUtc.toLocal());
    final chaserActive = hero.isChaserShieldActive(_nowUtc);
    final haltFlags = hero.activeHaltFlags(_nowUtc.toLocal());
    final prescription = JitaiEngine.prescribe(hero, _nowUtc);
    final risk = prescription.riskScore;
    final unlockedShields = kMilestoneShields.where((s) => streak.inHours >= s.days * 24).length;
    MilestoneShieldDef? nextShield;
    for (final s in kMilestoneShields) {
      if (streak.inHours < s.days * 24) {
        nextShield = s;
        break;
      }
    }
    final shieldProgress = nextShield == null
        ? 1.0
        : (streak.inHours / (nextShield.days * 24)).clamp(0.0, 1.0);
    final hoursLeft = nextShield == null
        ? 0
        : (nextShield.days * 24 - streak.inHours).clamp(0, 99999);
    final ctrl = ref.read(rpgControllerProvider.notifier);

    final questDone = <String, bool>{
      'q_pledge': pledgedToday,
      'q_halt': hero.haltDateKey == formatDateKey(_nowUtc.toLocal()),
      'q_codex': hero.completedLessonIds.isNotEmpty,
      'q_scroll': hero.activeScrolls.isNotEmpty,
    };

    final riskAccent = risk >= 65
        ? p.crimson
        : risk >= 40
            ? p.amber
            : p.emerald;

    return Scaffold(
      backgroundColor: p.ground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 740),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. COMPACT 16-BIT HUD HEADER BAR
                  Row(
                    children: [
                      Flexible(
                        child: GestureDetector(
                          onTap: () => context.go('/guild'),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                            decoration: BoxDecoration(
                              color: p.panel,
                              border: Border.all(color: p.borderInk, width: 2),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                PixelIcon(PixelIconType.coin, size: 15, color: p.gold),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    'LV ${hero.level} | ${hero.gold} G',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: p.pixel(10, color: p.ink),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _HudSquareBtn(
                        p: p,
                        tooltip: 'Global Search (Ctrl+K)',
                        icon: PixelIconType.search,
                        color: p.emerald,
                        onTap: () => showGlobalRpgSearch(context),
                      ),
                      const SizedBox(width: 6),
                      _HudSquareBtn(
                        p: p,
                        tooltip: p.isNight ? 'Switch to Daylight Woods' : 'Switch to Starlit Camp',
                        icon: p.isNight ? PixelIconType.sun : PixelIconType.moon,
                        color: p.gold,
                        onTap: ctrl.toggleDayNight,
                      ),
                      const SizedBox(width: 6),
                      _HudSquareBtn(
                        p: p,
                        tooltip: 'Discreet Mode (ATP Pomodoro)',
                        icon: PixelIconType.eyeOff,
                        color: p.ink,
                        onTap: ctrl.toggleDiscreetMode,
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // 2. RICH ANIMATED 16-BIT PIXEL CAMP DIORAMA
                  LivingCampScene(hero: hero, nowUtc: _nowUtc),

                  if (_dialogueNotice != null) ...[
                    const SizedBox(height: 10),
                    JrpgWindow(
                      color: p.emerald.withValues(alpha: 0.16),
                      accentBorder: p.emerald,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      showStuds: false,
                      child: Text(
                        _dialogueNotice!,
                        style: p.body(12.5, weight: FontWeight.w700),
                      ),
                    ),
                  ],

                  if (chaserActive && hero.chaserShieldUntilUtc != null) ...[
                    const SizedBox(height: 12),
                    JrpgWindow(
                      color: p.amber.withValues(alpha: 0.18),
                      accentBorder: p.amber,
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          PixelIcon(PixelIconType.shield, size: 22, color: p.amber),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '72H CHASER SHIELD (${hero.chaserShieldUntilUtc!.difference(_nowUtc).inHours.clamp(0, 72)}H LEFT)',
                                  style: p.pixel(9.5),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Urges spike for 72 hours after a slip. Defend tonight with Boss SOS.',
                                  style: p.body(12, color: p.inkMuted),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 14),

                  // 3. CLASSIC JRPG STATUS + LIVE CLEAN CLOCK + 2x2 COMMAND MENU
                  JrpgWindow(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('CLEAN STREAK', style: p.pixel(9.5, color: p.emerald)),
                                  const SizedBox(height: 4),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      '$days ${days == 1 ? 'DAY' : 'DAYS'}',
                                      style: p.pixel(24, color: p.ink),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '${hrs.toString().padLeft(2, '0')}:'
                                  '${mins.toString().padLeft(2, '0')}:'
                                  '${secs.toString().padLeft(2, '0')}',
                                  style: p.mono(18, color: p.emerald),
                                ),
                                Text(
                                  '$rewiredPct% to Day 90',
                                  style: p.body(11.5, color: p.inkMuted, weight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: JrpgBar(
                                label: 'HP',
                                valueText: '${hero.hp}/100',
                                progress: hero.hp / 100.0,
                                fillColor: p.crimson,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: JrpgBar(
                                label: 'XP',
                                valueText: '${hero.xpIntoLevel}/100',
                                progress: hero.xpIntoLevel / 100.0,
                                fillColor: p.gold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: JrpgButton(
                                label: pledgedToday ? 'PLEDGED' : 'PLEDGE',
                                color: pledgedToday ? p.panelInset : p.emerald,
                                textColor: pledgedToday ? p.inkMuted : null,
                                icon: PixelIcon(
                                  PixelIconType.check,
                                  size: 16,
                                  color: pledgedToday
                                      ? p.emerald
                                      : (p.isNight ? const Color(0xFF0A1014) : Colors.white),
                                ),
                                onTap: () async {
                                  final ok = await ctrl.dailyPledge();
                                  _announce(
                                    ok
                                        ? 'Daily Clean Pledge sealed! +${30 + hero.heroClass.pledgeBonusXp} XP, +20 Gold.'
                                        : 'Today\'s pledge is already sealed. Stay sharp!',
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: JrpgButton(
                                label: 'URGE BOSS',
                                color: p.crimson,
                                textColor: Colors.white,
                                icon: const PixelIcon(PixelIconType.sword, size: 16, color: Colors.white),
                                onTap: _openBossArena,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: JrpgButton(
                                label: 'URGE WIN',
                                color: p.gold,
                                textColor: const Color(0xFF231810),
                                icon: const PixelIcon(PixelIconType.shield, size: 16, color: Color(0xFF231810)),
                                onTap: () async {
                                  await ctrl.recordUrgeWin();
                                  _announce('Urge defeated! +25 XP, +15 Gold, +5 HP.');
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: JrpgButton(
                                label: 'LOG SLIP',
                                outlined: true,
                                icon: PixelIcon(PixelIconType.warning, size: 16, color: p.amber),
                                onTap: () async {
                                  final msg = await showRelapseRecorderSheet(context);
                                  if (msg != null && mounted) _announce(msg);
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // 4. JITAI SAGE PRESCRIPTION CARD ("DO THIS RIGHT NOW")
                  JrpgWindow(
                    accentBorder: riskAccent,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            PixelIcon(PixelIconType.flame, size: 18, color: riskAccent),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text('SAGE PRESCRIPTION', style: p.pixel(10.5, color: riskAccent)),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                              color: riskAccent,
                              child: Text(
                                '${prescription.riskLabel} $risk',
                                style: p.pixel(
                                  8.5,
                                  color: riskAccent == p.crimson
                                      ? Colors.white
                                      : const Color(0xFF1A120B),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(prescription.headline, style: p.pixel(11.5, color: p.ink)),
                        const SizedBox(height: 4),
                        Text(
                          prescription.reason,
                          style: p.body(12.5, color: p.inkMuted),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            JrpgButton(
                              label: prescription.actionLabel,
                              compact: true,
                              color: risk >= 65 ? p.crimson : p.emerald,
                              textColor: risk >= 65 ? Colors.white : null,
                              onTap: () {
                                if (prescription.actionKind == 'boss') {
                                  _openBossArena();
                                } else if (prescription.actionKind == 'urge_log') {
                                  _openUrgeMoodLogger();
                                } else {
                                  context.go('/guild');
                                }
                              },
                            ),
                            JrpgButton(
                              label: 'LOG MOOD / URGE',
                              compact: true,
                              outlined: true,
                              onTap: () => _openUrgeMoodLogger(),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // 5. NEXT MILESTONE COUNTDOWN CARD (24h -> 365d)
                  JrpgWindow(
                    onTap: () => context.go('/map'),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            PixelIcon(PixelIconType.trophy, size: 18, color: p.gold),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text('NEXT MILESTONE SHIELD', style: p.pixel(10.5)),
                            ),
                            Text(
                              '$unlockedShields/${kMilestoneShields.length}',
                              style: p.mono(11, color: p.gold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (nextShield != null) ...[
                          JrpgBar(
                            label: '${nextShield.label} ${nextShield.rankName.toUpperCase()}',
                            valueText: hoursLeft >= 48
                                ? '${(hoursLeft / 24).ceil()}d left'
                                : '${hoursLeft}h left',
                            progress: shieldProgress,
                            fillColor: p.gold,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            nextShield.motto,
                            style: p.body(12, color: p.inkMuted),
                          ),
                        ] else ...[
                          Text(
                            'ALL 9 SOVEREIGN SHIELDS UNLOCKED! Tap to inspect your Vault.',
                            style: p.body(12.5, color: p.emerald, weight: FontWeight.w700),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // 6. HALT VULNERABILITY RADAR
                  JrpgWindow(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text('HALT RISK RADAR', style: p.pixel(11)),
                            ),
                            Text(
                              'PEAK: ${hero.mostDangerousHourLabel()}',
                              style: p.pixel(8.5, color: p.inkMuted),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            for (final flag in ['Hungry', 'Angry', 'Lonely', 'Tired'])
                              Expanded(
                                child: GestureDetector(
                                  onTap: () => ctrl.toggleHaltFlag(flag),
                                  child: Container(
                                    margin: const EdgeInsets.symmetric(horizontal: 3),
                                    padding: const EdgeInsets.symmetric(vertical: 10),
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: haltFlags.contains(flag) ? p.amber : p.panelInset,
                                      border: Border.all(color: p.borderInk, width: 1.8),
                                    ),
                                    child: Text(
                                      flag.substring(0, 1),
                                      style: p.pixel(
                                        11,
                                        color: haltFlags.contains(flag)
                                            ? const Color(0xFF231810)
                                            : p.ink,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            for (final flag in ['Hungry', 'Angry', 'Lonely', 'Tired'])
                              Expanded(
                                child: Text(
                                  flag,
                                  textAlign: TextAlign.center,
                                  style: p.body(10.5, color: p.inkMuted, weight: FontWeight.w600),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // 7. DAILY RECOVERY QUESTS
                  JrpgWindow(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(child: Text('RECOVERY QUESTS', style: p.pixel(11))),
                            GestureDetector(
                              onTap: () => context.go('/map'),
                              child: Text(
                                'MAP & VAULT',
                                style: p.pixel(9, color: p.gold),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        for (final q in kDailyRecoveryQuests)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: [
                                Container(
                                  width: 22,
                                  height: 22,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: questDone[q.id] == true ? p.emerald : p.panelInset,
                                    border: Border.all(color: p.borderInk, width: 1.8),
                                  ),
                                  child: questDone[q.id] == true
                                      ? PixelIcon(
                                          PixelIconType.check,
                                          size: 13,
                                          color: p.isNight ? const Color(0xFF0A1014) : Colors.white,
                                        )
                                      : null,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    q.title,
                                    style: p.body(
                                      12.5,
                                      color: questDone[q.id] == true ? p.inkMuted : p.ink,
                                      weight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Text(
                                  '+${q.xp} XP',
                                  style: p.mono(10.5, color: p.gold),
                                ),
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

class _HudSquareBtn extends StatelessWidget {
  const _HudSquareBtn({
    required this.p,
    required this.tooltip,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final SnesPalette p;
  final String tooltip;
  final PixelIconType icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: p.panel,
            border: Border.all(color: p.borderInk, width: 2),
          ),
          child: PixelIcon(icon, size: 18, color: color),
        ),
      ),
    );
  }
}
