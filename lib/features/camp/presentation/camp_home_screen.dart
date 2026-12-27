import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/pixel_icons.dart';
import '../../../core/theme/retro_fx_widgets.dart';
import '../../../core/theme/snes_rpg_theme.dart';
import '../../analytics/domain/jitai_engine.dart';
import '../../analytics/presentation/urge_mood_sheet.dart';
import '../../boss/presentation/boss_arena_modal.dart';
import '../../boss/presentation/cyclic_sigh_modal.dart';
import '../../boss/presentation/urge_surfer_modal.dart';
import '../../home/application/rpg_controller.dart';
import '../../home/domain/rpg_models.dart';
import '../../map/presentation/relapse_sheet.dart';
import '../../search/presentation/global_search_modal.dart';
import 'living_camp_scene.dart';

/// TAB 1: CAMP - Authentic 16-Bit Retro Cartridge Home Screen:
/// Retro Cartridge HUD Strip (LV/G + Palette SNES/GBA/DMG + CRT + Search + Stealth) ->
/// Living 60fps Pixel Camp Diorama -> Hero Status Card (Hearts, 4 Stats, Identity Creed, 2x2 Commands) ->
/// JITAI Sage Typewriter Dialogue Box -> Weekly 300 HP Shadow Titan Raid Boss ->
/// Next Milestone Shield Countdown -> HALT Risk Radar -> Daily Quests.
class CampHomeScreen extends ConsumerStatefulWidget {
  const CampHomeScreen({super.key});

  @override
  ConsumerState<CampHomeScreen> createState() => _CampHomeScreenState();
}

class _CampHomeScreenState extends ConsumerState<CampHomeScreen> {
  late final Timer _ticker;
  DateTime _nowUtc = clock.now().toUtc();
  String? _dialogueNotice;
  String _selectedEnergy = 'Medium';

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

  Future<void> _openUrgeSurfer() async {
    final done = await Navigator.of(context, rootNavigator: true).push<bool>(
      MaterialPageRoute<bool>(
        fullscreenDialog: true,
        builder: (_) => const UrgeSurferModal(),
      ),
    );
    if (done == true && mounted) {
      _announce('90-second wave survived! Cue Extinction Rep logged (+35 XP, +25 G).');
    }
  }

  Future<void> _openCyclicSigh() async {
    final done = await Navigator.of(context, rootNavigator: true).push<bool>(
      MaterialPageRoute<bool>(
        fullscreenDialog: true,
        builder: (_) => const CyclicSighModal(),
      ),
    );
    if (done == true && mounted) {
      _announce('Stanford Cyclic Sigh complete! Vagal HRV reset logged (+30 XP, +20 G).');
    }
  }

  Future<void> _openUrgeMoodLogger([String? tactic]) async {
    final msg = await showUrgeMoodSheet(context, initialTactic: tactic);
    if (msg != null && mounted) _announce(msg);
  }

  @override
  Widget build(BuildContext context) {
    final SnesPalette p = ref.watch<SnesPalette>(snesPaletteProvider);
    final crtOn = ref.watch(crtScanlinesProvider);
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
    final innActive = hero.isInnResting(_nowUtc);
    final haltFlags = hero.activeHaltFlags(_nowUtc.toLocal());
    final prescription = JitaiEngine.prescribe(hero, _nowUtc);
    final risk = prescription.riskScore;
    final raidDmg = hero.currentWeeklyRaidDamage(_nowUtc);
    final raidClaimed = hero.isWeeklyRaidClaimed(_nowUtc);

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
                  // 1. RETRO CARTRIDGE TOP HUD BAR
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => context.go('/guild'),
                          child: Container(
                            height: 44,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            decoration: BoxDecoration(
                              color: p.panel,
                              border: Border.all(color: p.borderOuter, width: 2),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                PixelIcon(PixelIconType.coin, size: 14, color: p.gold),
                                const SizedBox(width: 5),
                                Flexible(
                                  child: Text(
                                    'LV ${hero.level} | ${hero.gold}G',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: p.pixel(9, color: p.ink),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      _HudTextBtn(
                        p: p,
                        tooltip: 'Switch Retro Palette (SNES / GBA / DMG / AMB)',
                        label: p.mode.shortTag,
                        accent: p.gold,
                        onTap: ctrl.cycleRetroTheme,
                      ),
                      const SizedBox(width: 4),
                      _HudTextBtn(
                        p: p,
                        tooltip: 'Toggle Retro CRT Scanlines',
                        label: crtOn ? 'CRT' : 'RAW',
                        accent: crtOn ? p.emerald : p.inkMuted,
                        onTap: ctrl.toggleCrtScanlines,
                      ),
                      const SizedBox(width: 4),
                      _HudSquareBtn(
                        p: p,
                        tooltip: 'Global Search (Ctrl+K)',
                        icon: PixelIconType.search,
                        color: p.emerald,
                        onTap: () => showGlobalRpgSearch(context),
                      ),
                      const SizedBox(width: 4),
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

                  if (innActive) ...[
                    const SizedBox(height: 10),
                    JrpgWindow(
                      accentBorder: p.cobalt,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      showStuds: false,
                      child: Text(
                        'SANCTUARY INN REST ACTIVE: Your Pet is cozy and daily quest guilt is paused while your clean streak stays protected.',
                        style: p.body(12, color: p.cobalt, weight: FontWeight.w700),
                      ),
                    ),
                  ],

                  if (_dialogueNotice != null) ...[
                    const SizedBox(height: 10),
                    JrpgWindow(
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
                                  style: p.pixel(9.5, color: p.amber),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Urges spike for 72h after a slip. Use Boss Arena or 90s Urge Surfer tonight.',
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

                  // 3. CLASSIC JRPG STATUS SHEET + EXPRESSIVE BIO-MOOD PORTRAIT + 2x2 COMMANDS
                  JrpgWindow(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Expressive Hero Portrait & Bio-Mood Status Strip
                        Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                color: p.panelInset,
                                border: Border.all(color: p.borderOuter, width: 2),
                              ),
                              child: Image.asset(
                                ThemeAssets.heroAvatar,
                                filterQuality: FilterQuality.none,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${hero.heroName.toUpperCase()} (${hero.heroClass.name.toUpperCase()})',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: p.pixel(9.5, color: p.gold),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'D2 RECOVERY ${dopamineD2RecoveryPercent(days)}% | BIO-SHIELD ${hero.activeBioShieldToday(_nowUtc.toLocal()).length}/3',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: p.mono(10, color: p.inkMuted),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                              decoration: BoxDecoration(
                                color: p.panelInset,
                                border: Border.all(color: p.emerald, width: 1.6),
                              ),
                              child: Text(
                                hero.heroBioMoodState(_nowUtc),
                                style: p.pixel(7.5, color: p.emerald),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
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
                            Flexible(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '${hrs.toString().padLeft(2, '0')}:'
                                    '${mins.toString().padLeft(2, '0')}:'
                                    '${secs.toString().padLeft(2, '0')}',
                                    style: p.mono(17, color: p.emerald),
                                  ),
                                  Text(
                                    '$rewiredPct% D90 | ARMOR ${hero.perimeterArmorPercent}%',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: p.body(10.5, color: p.inkMuted, weight: FontWeight.w700),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        // Pixel Heart Row + Segmented XP Gauge
                        Row(
                          children: [
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: PixelHeartRow(hp: hero.hp),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: JrpgBar(
                                label: 'XP',
                                valueText: '${hero.xpIntoLevel}/100',
                                progress: hero.xpIntoLevel / 100.0,
                                fillColor: p.gold,
                                segments: 12,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        // 4-Attribute Retro Hero Stat Strip + Extinction Reps
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _MiniStatTag(p: p, label: 'WIL', value: '${hero.willStat(_nowUtc)}', color: p.emerald),
                            _MiniStatTag(p: p, label: 'CRG', value: '${hero.courageStat}', color: p.crimson),
                            _MiniStatTag(p: p, label: 'FOC', value: '${hero.focusStat}', color: p.cobalt),
                            _MiniStatTag(p: p, label: 'WIS', value: '${hero.wisdomStat}', color: p.gold),
                            _MiniStatTag(p: p, label: 'EXT', value: '${hero.extinctionReps}', color: p.amber),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '"${hero.identityCreed}"',
                          style: p.body(12, color: p.inkMuted, weight: FontWeight.w700),
                        ),
                        const SizedBox(height: 12),
                        // 2x2 JRPG Command Box
                        Row(
                          children: [
                            Expanded(
                              child: JrpgButton(
                                label: pledgedToday ? 'PLEDGED' : 'PLEDGE',
                                showCursor: !pledgedToday,
                                color: pledgedToday ? p.panelInset : p.emerald,
                                textColor: pledgedToday ? p.inkMuted : null,
                                icon: PixelIcon(
                                  PixelIconType.check,
                                  size: 16,
                                  color: pledgedToday
                                      ? p.emerald
                                      : (p.isNight ? const Color(0xFF071018) : Colors.white),
                                ),
                                onTap: () async {
                                  final ok = await ctrl.dailyPledge();
                                  _announce(
                                    ok
                                        ? 'Identity Creed & Pledge sealed! +${30 + hero.heroClass.pledgeBonusXp} XP, +20 G, -40 Raid DMG.'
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
                                textColor: p.isDmg ? const Color(0xFF9BBC0F) : Colors.white,
                                icon: PixelIcon(
                                  PixelIconType.sword,
                                  size: 16,
                                  color: p.isDmg ? const Color(0xFF9BBC0F) : Colors.white,
                                ),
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
                                label: 'SURF 90S',
                                color: p.cobalt,
                                textColor: p.isDmg ? const Color(0xFF9BBC0F) : Colors.white,
                                icon: PixelIcon(
                                  PixelIconType.wind,
                                  size: 16,
                                  color: p.isDmg ? const Color(0xFF9BBC0F) : Colors.white,
                                ),
                                onTap: _openUrgeSurfer,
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
                        const SizedBox(height: 10),
                        JrpgButton(
                          label: 'STANFORD VAGAL SIGH (50S CALM RESET)',
                          compact: true,
                          outlined: true,
                          icon: PixelIcon(PixelIconType.heart, size: 15, color: p.emerald),
                          onTap: _openCyclicSigh,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // 4. JITAI SAGE PORTRAIT TYPEWRITER DIALOGUE BOX
                  TypewriterDialogueBox(
                    speaker: 'JITAI SAGE (${prescription.riskLabel} $risk)',
                    portraitAsset: hero.activePet.asset,
                    accentColor: riskAccent,
                    text: '${prescription.headline}. ${prescription.reason}',
                    trailingAction: Wrap(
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
                  ),

                  const SizedBox(height: 14),

                  // 5. WEEKLY SHADOW TITAN RAID BOSS (300 HP)
                  JrpgWindow(
                    accentBorder: raidDmg >= 300 ? p.gold : null,
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Image.asset(
                              raidDmg >= 300 ? ThemeAssets.lootChest : ThemeAssets.bossSlime,
                              width: 44,
                              height: 44,
                              filterQuality: FilterQuality.none,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('WEEKLY RAID: SHADOW TITAN', style: p.pixel(10, color: p.gold)),
                                  const SizedBox(height: 3),
                                  Text(
                                    'Pledges, Boss Wins, Urge Surfs & TIPP Resets deal weekly raid damage.',
                                    style: p.body(11.5, color: p.inkMuted),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        JrpgBar(
                          label: 'RAID DAMAGE',
                          valueText: '$raidDmg/300',
                          progress: raidDmg / 300.0,
                          fillColor: raidDmg >= 300 ? p.gold : p.crimson,
                        ),
                        if (raidDmg >= 300 && !raidClaimed) ...[
                          const SizedBox(height: 10),
                          JrpgButton(
                            label: 'OPEN WEEKLY RAID CHEST (+150 XP, +100 G)',
                            compact: true,
                            color: p.gold,
                            textColor: const Color(0xFF1A120B),
                            onTap: () async {
                              final msg = await ctrl.claimWeeklyRaidChest();
                              _announce(msg);
                            },
                          ),
                        ] else if (raidClaimed) ...[
                          const SizedBox(height: 6),
                          Text(
                            'WEEKLY RAID CHEST CLAIMED! Next Titan spawns Monday.',
                            style: p.pixel(8.5, color: p.emerald),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // 6. NEXT MILESTONE SHIELD COUNTDOWN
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
                          Text(nextShield.motto, style: p.body(12, color: p.inkMuted)),
                        ] else
                          Text(
                            'ALL 9 SOVEREIGN SHIELDS UNLOCKED! Tap to inspect your Vault.',
                            style: p.body(12.5, color: p.emerald, weight: FontWeight.w700),
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // 7. HALT VULNERABILITY RADAR
                  JrpgWindow(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(child: Text('HALT RISK RADAR', style: p.pixel(11))),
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
                                      border: Border.all(color: p.borderOuter, width: 1.8),
                                    ),
                                    child: Text(
                                      flag.substring(0, 1),
                                      style: p.pixel(
                                        11,
                                        color: haltFlags.contains(flag)
                                            ? const Color(0xFF1A120B)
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

                  // 7A. CIRCADIAN & BDNF BIO-RHYTHM SHIELD (3 NEUROBIOLOGICAL PILLARS)
                  JrpgWindow(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            PixelIcon(PixelIconType.sun, size: 18, color: p.gold),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text('CIRCADIAN & BDNF SHIELD', style: p.pixel(10.5)),
                            ),
                            Text(
                              '-${hero.activeBioShieldToday(_nowUtc.toLocal()).length * 4} RISK',
                              style: p.mono(11, color: p.emerald),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Morning daylight, exercise BDNF, and sleep curfew accelerate striatal D2 receptor recovery.',
                          style: p.body(12, color: p.inkMuted),
                        ),
                        const SizedBox(height: 10),
                        for (final pillar in kBioRhythmPillars)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Builder(
                              builder: (context) {
                                final active = hero
                                    .activeBioShieldToday(_nowUtc.toLocal())
                                    .contains(pillar.id);
                                return GestureDetector(
                                  onTap: () => ctrl.toggleBioShieldPillar(pillar.id),
                                  child: Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: active
                                          ? p.emerald.withValues(alpha: 0.16)
                                          : p.panelInset,
                                      border: Border.all(
                                        color: active ? p.emerald : p.borderOuter,
                                        width: 1.8,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 22,
                                          height: 22,
                                          alignment: Alignment.center,
                                          color: active ? p.emerald : p.panel,
                                          child: active
                                              ? PixelIcon(
                                                  PixelIconType.check,
                                                  size: 13,
                                                  color: p.isNight
                                                      ? const Color(0xFF071018)
                                                      : Colors.white,
                                                )
                                              : null,
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                pillar.shortTitle,
                                                style: p.body(12.5, weight: FontWeight.w700),
                                              ),
                                              Text(
                                                pillar.detail,
                                                style: p.body(11, color: p.inkMuted),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // 7B. BEHAVIORAL ACTIVATION NATURAL DOPAMINE MENU (ENERGY-MATCHED)
                  JrpgWindow(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            PixelIcon(PixelIconType.flame, size: 18, color: p.emerald),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text('NATURAL DOPAMINE QUESTS', style: p.pixel(10.5)),
                            ),
                            Text(
                              '${hero.activationsCompleted} DONE',
                              style: p.mono(10.5, color: p.gold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Behavioral Activation: pick your current energy level and swap flat screen cravings for a real reward.',
                          style: p.body(12, color: p.inkMuted),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final lvl in ['Low', 'Medium', 'High'])
                              GestureDetector(
                                onTap: () => setState(() => _selectedEnergy = lvl),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: _selectedEnergy == lvl ? p.gold : p.panelInset,
                                    border: Border.all(color: p.borderOuter, width: 1.6),
                                  ),
                                  child: Text(
                                    '${lvl.toUpperCase()} ENERGY',
                                    style: p.pixel(
                                      8.5,
                                      color: _selectedEnergy == lvl
                                          ? const Color(0xFF1A120B)
                                          : p.ink,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        for (final act in kBehavioralActivations.where(
                          (a) => a.energy == _selectedEnergy,
                        ))
                          Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: p.panelInset,
                              border: Border.all(color: p.borderMuted, width: 1.5),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${act.title} (${act.minutes})',
                                    style: p.body(12, weight: FontWeight.w600),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                JrpgButton(
                                  label: '+20 XP',
                                  compact: true,
                                  color: p.emerald,
                                  onTap: () async {
                                    await ctrl.completeBehavioralActivation(act.title);
                                    if (mounted) {
                                      _announce('Behavioral Activation logged: ${act.title} (+20 XP, +15 G).');
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // 8. DAILY RECOVERY QUESTS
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
                              child: Text('OVERWORLD ->', style: p.pixel(9, color: p.gold)),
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
                                    border: Border.all(color: p.borderOuter, width: 1.8),
                                  ),
                                  child: questDone[q.id] == true
                                      ? PixelIcon(
                                          PixelIconType.check,
                                          size: 13,
                                          color: p.isNight ? const Color(0xFF071018) : Colors.white,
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
                                Text('+${q.xp} XP', style: p.mono(10.5, color: p.gold)),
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

class _MiniStatTag extends StatelessWidget {
  const _MiniStatTag({
    required this.p,
    required this.label,
    required this.value,
    required this.color,
  });

  final SnesPalette p;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: p.panelInset,
        border: Border.all(color: color.withValues(alpha: 0.8), width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: p.pixel(8, color: color)),
          const SizedBox(width: 4),
          Text(value, style: p.mono(10.5, color: p.ink)),
        ],
      ),
    );
  }
}

class _HudTextBtn extends StatelessWidget {
  const _HudTextBtn({
    required this.p,
    required this.tooltip,
    required this.label,
    required this.accent,
    required this.onTap,
  });

  final SnesPalette p;
  final String tooltip;
  final String label;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: p.panel,
            border: Border.all(color: accent, width: 2),
          ),
          child: Text(label, style: p.pixel(8.5, color: accent)),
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
            border: Border.all(color: p.borderOuter, width: 2),
          ),
          child: PixelIcon(icon, size: 18, color: color),
        ),
      ),
    );
  }
}
