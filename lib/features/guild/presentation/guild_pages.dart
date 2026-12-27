import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/theme/pixel_icons.dart';
import '../../../core/theme/snes_rpg_theme.dart';
import '../../home/application/rpg_controller.dart';
import '../../home/domain/rpg_models.dart';
import '../../sync/rpg_sync_service.dart';

class _GuildSubScaffold extends ConsumerWidget {
  const _GuildSubScaffold({
    required this.title,
    required this.child,
    this.trailing,
  });

  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final SnesPalette p = ref.watch<SnesPalette>(snesPaletteProvider);
    return Scaffold(
      backgroundColor: p.ground,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: p.panel,
                        border: Border.all(color: p.borderInk, width: 2),
                      ),
                      child: Text('BACK', style: p.pixel(9.5)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: p.pixel(13),
                    ),
                  ),
                  ?trailing,
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 700),
                    child: child,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 1. HERO ARMORY, CLASSES, PIXEL PETS & GEAR
class ArmoryPage extends ConsumerStatefulWidget {
  const ArmoryPage({super.key});
  @override
  ConsumerState<ArmoryPage> createState() => _ArmoryPageState();
}

class _ArmoryPageState extends ConsumerState<ArmoryPage> {
  final _rwTitle = TextEditingController();
  final _rwCost = TextEditingController(text: '60');
  String _selectedGearId = 'gear_lantern';
  String? _msg;

  @override
  void dispose() {
    _rwTitle.dispose();
    _rwCost.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final SnesPalette p = ref.watch<SnesPalette>(snesPaletteProvider);
    final hero = ref.watch(rpgControllerProvider).value?.hero;
    if (hero == null) return const SizedBox.shrink();
    final ctrl = ref.read(rpgControllerProvider.notifier);
    final days = hero.currentDays(clock.now().toUtc());

    return _GuildSubScaffold(
      title: 'HERO ARMORY',
      trailing: Text('${hero.gold} G', style: p.mono(13, color: p.gold)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_msg != null) ...[
            JrpgWindow(
              color: p.emerald.withValues(alpha: 0.16),
              accentBorder: p.emerald,
              padding: const EdgeInsets.all(12),
              showStuds: false,
              child: Text(_msg!, style: p.body(12.5, weight: FontWeight.w700)),
            ),
            const SizedBox(height: 12),
          ],
          // 4-ATTRIBUTE HERO STATUS SHEET + SANCTUARY INN REST
          JrpgWindow(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Image.asset(ThemeAssets.heroAvatar, width: 48, height: 48, filterQuality: FilterQuality.none),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${hero.heroName.toUpperCase()} (LV ${hero.level})', style: p.pixel(10.5, color: p.gold)),
                          Text('${hero.heroClass.name} | Extinction Reps: ${hero.extinctionReps}', style: p.body(12, color: p.inkMuted)),
                        ],
                      ),
                    ),
                    JrpgButton(
                      label: hero.isInnResting(clock.now().toUtc()) ? 'INN: ON' : 'INN REST',
                      compact: true,
                      color: hero.isInnResting(clock.now().toUtc()) ? p.cobalt : p.panelInset,
                      textColor: hero.isInnResting(clock.now().toUtc()) ? Colors.white : p.ink,
                      onTap: () async {
                        await ctrl.toggleInnRest();
                        if (mounted) setState(() => _msg = 'Sanctuary Inn rest mode toggled.');
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                JrpgBar(label: 'WILLPOWER', valueText: '${hero.willStat(clock.now().toUtc())}/99', progress: hero.willStat(clock.now().toUtc()) / 99.0, fillColor: p.emerald, segments: 12),
                const SizedBox(height: 6),
                JrpgBar(label: 'COURAGE', valueText: '${hero.courageStat}/99', progress: hero.courageStat / 99.0, fillColor: p.crimson, segments: 12),
                const SizedBox(height: 6),
                JrpgBar(label: 'FOCUS', valueText: '${hero.focusStat}/99', progress: hero.focusStat / 99.0, fillColor: p.cobalt, segments: 12),
                const SizedBox(height: 6),
                JrpgBar(label: 'WISDOM', valueText: '${hero.wisdomStat}/99', progress: hero.wisdomStat / 99.0, fillColor: p.gold, segments: 12),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 4 HERO CLASSES
          JrpgWindow(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('HERO CLASS', style: p.pixel(11)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final c in kHeroClasses)
                      JrpgButton(
                        label: hero.heroClassId == c.id ? '${c.name} *' : c.name,
                        compact: true,
                        color: hero.heroClassId == c.id ? p.emerald : p.panelInset,
                        textColor: hero.heroClassId == c.id
                            ? (p.isNight ? const Color(0xFF0A1014) : Colors.white)
                            : p.ink,
                        onTap: () async {
                          await ctrl.setHeroClass(c.id);
                          setState(() => _msg = 'Class switched to ${c.name}: ${c.perk}');
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(hero.heroClass.perk, style: p.body(12, color: p.inkMuted)),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // PIXEL PETS WITH EVOLUTION TIER
          JrpgWindow(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('PIXEL PETS (EVOLVE AT DAYS 7, 30, 90)', style: p.pixel(10.5)),
                const SizedBox(height: 10),
                for (final pet in kPixelPets)
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: p.panelInset,
                      border: Border.all(
                        color: hero.activePetId == pet.id ? p.emerald : p.borderMuted,
                        width: 2,
                      ),
                    ),
                    child: Row(
                      children: [
                        Image.asset(pet.asset, width: 46, height: 46, filterQuality: FilterQuality.none),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${pet.evolvedName(days)} (Tier ${pet.evolutionTier(days)})', style: p.pixel(10)),
                              Text(pet.tagline, style: p.body(11.5, color: p.inkMuted)),
                            ],
                          ),
                        ),
                        JrpgButton(
                          label: hero.activePetId == pet.id
                              ? 'ACTIVE'
                              : hero.ownedPets.contains(pet.id)
                                  ? 'EQUIP'
                                  : '${pet.costGold} G',
                          compact: true,
                          color: hero.activePetId == pet.id ? p.emerald : p.gold,
                          textColor: hero.activePetId == pet.id
                              ? (p.isNight ? const Color(0xFF0A1014) : Colors.white)
                              : const Color(0xFF231810),
                          onTap: () async {
                            final r = await ctrl.buyOrEquipPet(pet);
                            if (mounted) setState(() => _msg = r);
                          },
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 2-PANEL JRPG INVENTORY & EQUIPMENT GRID (BLINKING ► CURSOR + INSPECTOR)
          JrpgWindow(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('JRPG EQUIPMENT INVENTORY', style: p.pixel(11)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final g in kGearItems)
                      GestureDetector(
                        onTap: () => setState(() => _selectedGearId = g.id),
                        child: Container(
                          width: 118,
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: _selectedGearId == g.id
                                ? p.gold.withValues(alpha: 0.22)
                                : p.panelInset,
                            border: Border.all(
                              color: _selectedGearId == g.id
                                  ? p.gold
                                  : hero.equippedGearId == g.id
                                      ? p.emerald
                                      : p.borderMuted,
                              width: 2,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                children: [
                                  if (_selectedGearId == g.id) ...[
                                    BlinkingPixelCursor(color: p.gold, size: 8.5),
                                    const SizedBox(width: 4),
                                  ],
                                  Expanded(
                                    child: Text(
                                      g.slot.toUpperCase(),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: p.pixel(7.5, color: p.gold),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                g.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: p.body(11.5, weight: FontWeight.w700),
                              ),
                              Text(
                                hero.equippedGearId == g.id
                                    ? 'EQUIPPED'
                                    : hero.ownedGear.contains(g.id)
                                        ? 'OWNED'
                                        : '${g.costGold} G',
                                style: p.mono(9.5, color: p.emerald),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Builder(
                  builder: (context) {
                    final sel = gearById(_selectedGearId);
                    final eq = hero.equippedGearId == sel.id;
                    final owned = hero.ownedGear.contains(sel.id);
                    return Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: p.panelInset,
                        border: Border.all(color: p.borderOuter, width: 2),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('${sel.name} (${sel.slot})', style: p.pixel(10, color: p.gold)),
                                const SizedBox(height: 3),
                                Text(sel.bonus, style: p.body(12, color: p.inkMuted)),
                              ],
                            ),
                          ),
                          JrpgButton(
                            label: eq ? 'EQUIPPED' : owned ? 'EQUIP' : 'BUY ${sel.costGold}G',
                            compact: true,
                            color: eq ? p.emerald : p.gold,
                            textColor: eq ? null : const Color(0xFF1A120B),
                            onTap: () async {
                              final r = await ctrl.buyOrEquipGear(sel);
                              if (mounted) setState(() => _msg = r);
                            },
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // HEALTH POTION + CUSTOM REAL-LIFE REWARDS
          JrpgWindow(
            child: Row(
              children: [
                PixelIcon(PixelIconType.potion, size: 26, color: p.crimson),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('HEALTH POTION (+15 HP)', style: p.pixel(10.5)),
                      Text('Current HP: ${hero.hp}/100', style: p.body(12, color: p.inkMuted)),
                    ],
                  ),
                ),
                JrpgButton(
                  label: '25 G',
                  compact: true,
                  color: p.crimson,
                  textColor: Colors.white,
                  onTap: () async {
                    final r = await ctrl.buyHealthPotion();
                    if (mounted) setState(() => _msg = r);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          JrpgWindow(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('CUSTOM REAL-LIFE REWARDS', style: p.pixel(11)),
                const SizedBox(height: 10),
                for (final rw in hero.activeRewards)
                  Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: p.panelInset,
                      border: Border.all(color: p.borderMuted, width: 1.6),
                    ),
                    child: Row(
                      children: [
                        Expanded(child: Text(rw.title, style: p.body(13, weight: FontWeight.w600))),
                        JrpgButton(
                          label: 'CLAIM ${rw.costGold}G',
                          compact: true,
                          color: p.gold,
                          textColor: const Color(0xFF231810),
                          onTap: () async {
                            final r = await ctrl.claimCustomReward(rw);
                            if (mounted) setState(() => _msg = r);
                          },
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: TextField(controller: _rwTitle, decoration: const InputDecoration(labelText: 'New reward', isDense: true)),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(controller: _rwCost, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Gold', isDense: true)),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                JrpgButton(
                  label: 'ADD CUSTOM REWARD',
                  onTap: () async {
                    await ctrl.addCustomReward(_rwTitle.text, int.tryParse(_rwCost.text) ?? 50);
                    _rwTitle.clear();
                    if (mounted) setState(() => _msg = 'Custom reward added!');
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 2. 20 ACHIEVEMENT TROPHIES
class TrophiesPage extends ConsumerWidget {
  const TrophiesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final SnesPalette p = ref.watch<SnesPalette>(snesPaletteProvider);
    final hero = ref.watch(rpgControllerProvider).value?.hero;
    if (hero == null) return const SizedBox.shrink();
    final nowUtc = clock.now().toUtc();
    final list = kTrophies;
    final unlockedCount = list.where((t) => t.isUnlocked(hero, nowUtc)).length;

    return _GuildSubScaffold(
      title: 'TROPHY HALL',
      trailing: Text('$unlockedCount/${list.length}', style: p.mono(12.5, color: p.gold)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final t in list) ...[
            Builder(builder: (context) {
              final ok = t.isUnlocked(hero, nowUtc);
              return JrpgWindow(
                color: ok ? p.gold.withValues(alpha: 0.14) : p.panel,
                accentBorder: ok ? p.gold : p.borderMuted,
                padding: const EdgeInsets.all(14),
                showStuds: false,
                child: Row(
                  children: [
                    PixelIcon(
                      PixelIconType.trophy,
                      size: 22,
                      color: ok ? p.gold : p.inkMuted,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(t.title, style: p.pixel(10.5, color: ok ? p.ink : p.inkMuted)),
                          const SizedBox(height: 2),
                          Text(t.desc, style: p.body(12, color: p.inkMuted)),
                        ],
                      ),
                    ),
                    Text(
                      ok ? 'EARNED' : 'LOCKED',
                      style: p.pixel(8.5, color: ok ? p.emerald : p.inkMuted),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

/// 3. IF-THEN COUNTER-SPELLS
class SpellsPage extends ConsumerStatefulWidget {
  const SpellsPage({super.key});
  @override
  ConsumerState<SpellsPage> createState() => _SpellsPageState();
}

class _SpellsPageState extends ConsumerState<SpellsPage> {
  final _ifCtrl = TextEditingController();
  final _thenCtrl = TextEditingController();

  @override
  void dispose() {
    _ifCtrl.dispose();
    _thenCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final SnesPalette p = ref.watch<SnesPalette>(snesPaletteProvider);
    final hero = ref.watch(rpgControllerProvider).value?.hero;
    if (hero == null) return const SizedBox.shrink();
    final ctrl = ref.read(rpgControllerProvider.notifier);

    return _GuildSubScaffold(
      title: 'IF-THEN SPELLBOOK',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final s in hero.activeSpells) ...[
            JrpgWindow(
              padding: const EdgeInsets.all(14),
              showStuds: false,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('IF ${s.triggerCue}', style: p.body(13, weight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text('THEN ${s.actionPlan}', style: p.body(12, color: p.inkMuted)),
                      ],
                    ),
                  ),
                  Text('x${s.casts}', style: p.mono(11, color: p.gold)),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: () => ctrl.deleteSpell(s.id),
                    child: PixelIcon(PixelIconType.trash, size: 16, color: p.crimson),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
          JrpgWindow(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('FORGE NEW COUNTER-SPELL', style: p.pixel(11)),
                const SizedBox(height: 10),
                TextField(controller: _ifCtrl, decoration: const InputDecoration(labelText: 'IF (trigger)...')),
                const SizedBox(height: 10),
                TextField(controller: _thenCtrl, decoration: const InputDecoration(labelText: 'THEN (instant action)...')),
                const SizedBox(height: 12),
                JrpgButton(
                  label: 'SAVE COUNTER-SPELL',
                  color: p.emerald,
                  onTap: () async {
                    await ctrl.addSpell(_ifCtrl.text, _thenCtrl.text);
                    _ifCtrl.clear();
                    _thenCtrl.clear();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 4. 20-LESSON NEUROSCIENCE CODEX
class ScienceCodexPage extends ConsumerWidget {
  const ScienceCodexPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final SnesPalette p = ref.watch<SnesPalette>(snesPaletteProvider);
    final hero = ref.watch(rpgControllerProvider).value?.hero;
    if (hero == null) return const SizedBox.shrink();
    final done = hero.completedLessonIds.toSet();

    return _GuildSubScaffold(
      title: 'NEUROSCIENCE CODEX',
      trailing: Text('${done.length}/${kScienceLessons.length}', style: p.mono(12, color: p.emerald)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final l in kScienceLessons) ...[
            JrpgWindow(
              padding: const EdgeInsets.all(14),
              showStuds: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(l.title, style: p.pixel(10.5))),
                      Text(
                        done.contains(l.id) ? 'READ' : '+15 XP',
                        style: p.pixel(8.5, color: done.contains(l.id) ? p.emerald : p.gold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(l.tag.toUpperCase(), style: p.mono(10, color: p.cobalt)),
                  const SizedBox(height: 6),
                  Text(l.summary, style: p.body(12.5)),
                  const SizedBox(height: 5),
                  Text('Action: ${l.actionTip}', style: p.body(12, color: p.emerald, weight: FontWeight.w700)),
                  if (!done.contains(l.id)) ...[
                    const SizedBox(height: 10),
                    JrpgButton(
                      label: 'COMPLETE LESSON (+15 XP)',
                      compact: true,
                      onTap: () => ref
                          .read(rpgControllerProvider.notifier)
                          .completeScienceLesson(l.id),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

/// 5. CALM AUDIO & 16-BIT SFX
class CalmAudioPage extends ConsumerStatefulWidget {
  const CalmAudioPage({super.key});
  @override
  ConsumerState<CalmAudioPage> createState() => _CalmAudioPageState();
}

class _CalmAudioPageState extends ConsumerState<CalmAudioPage> {
  int _sleepMins = 20;

  @override
  Widget build(BuildContext context) {
    final SnesPalette p = ref.watch<SnesPalette>(snesPaletteProvider);
    final audio = ref.watch(calmAudioProvider);
    final hero = ref.watch(rpgControllerProvider).value?.hero;

    return _GuildSubScaffold(
      title: 'AUDIO & RETRO SFX',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (hero != null)
            JrpgWindow(
              padding: const EdgeInsets.all(14),
              showStuds: false,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('16-BIT RETRO SFX', style: p.pixel(10.5)),
                        Text('Chimes for boss hits, chests, coins, and level-up', style: p.body(12, color: p.inkMuted)),
                      ],
                    ),
                  ),
                  JrpgButton(
                    label: hero.sfxEnabled ? 'ON' : 'OFF',
                    compact: true,
                    color: hero.sfxEnabled ? p.emerald : p.panelInset,
                    textColor: hero.sfxEnabled
                        ? (p.isNight ? const Color(0xFF0A1014) : Colors.white)
                        : p.inkMuted,
                    onTap: () => ref
                        .read(rpgControllerProvider.notifier)
                        .setSfxEnabled(!hero.sfxEnabled),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 12),
          JrpgWindow(
            padding: const EdgeInsets.all(14),
            showStuds: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('SLEEP TIMER', style: p.pixel(10, color: p.inkMuted)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final m in [10, 20, 30])
                      JrpgButton(
                        label: '$m MIN',
                        compact: true,
                        color: _sleepMins == m ? p.gold : p.panelInset,
                        textColor: _sleepMins == m ? const Color(0xFF231810) : p.ink,
                        onTap: () => setState(() => _sleepMins = m),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          for (final t in kAudioTracks) ...[
            JrpgWindow(
              padding: const EdgeInsets.all(14),
              showStuds: false,
              child: Row(
                children: [
                  PixelIcon(PixelIconType.audio, size: 22, color: p.emerald),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(t.title, style: p.pixel(10.5)),
                        Text(t.subtitle, style: p.body(12, color: p.inkMuted)),
                      ],
                    ),
                  ),
                  JrpgButton(
                    label: audio.isPlaying && audio.activeTrackId == t.id ? 'STOP' : 'PLAY',
                    compact: true,
                    color: audio.isPlaying && audio.activeTrackId == t.id ? p.crimson : p.emerald,
                    textColor: audio.isPlaying && audio.activeTrackId == t.id ? Colors.white : null,
                    onTap: () async {
                      if (audio.isPlaying && audio.activeTrackId == t.id) {
                        await audio.stop();
                      } else {
                        await audio.playTrack(t.id, t.asset, sleepMinutes: _sleepMins);
                      }
                      if (mounted) setState(() {});
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

/// 6. AI RECOVERY COACH & BRIDGE
class AiCoachPage extends ConsumerStatefulWidget {
  const AiCoachPage({super.key});
  @override
  ConsumerState<AiCoachPage> createState() => _AiCoachPageState();
}

class _AiCoachPageState extends ConsumerState<AiCoachPage> {
  final _promptCtrl = TextEditingController();
  final _urlCtrl = TextEditingController();
  final _keyCtrl = TextEditingController();
  final _modelCtrl = TextEditingController();
  final List<({bool isUser, String text})> _messages = [];
  bool _loading = false;
  bool _loaded = false;
  String? _status;

  @override
  void dispose() {
    _promptCtrl.dispose();
    _urlCtrl.dispose();
    _keyCtrl.dispose();
    _modelCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadVault() async {
    if (_loaded) return;
    _loaded = true;
    final cfg = await ref.read(rpgControllerProvider.notifier).loadVaultConfig();
    if (!mounted) return;
    _urlCtrl.text = cfg.llmUrl;
    _keyCtrl.text = cfg.llmKey;
    _modelCtrl.text = cfg.llmModel;
  }

  Future<void> _send(RpgHeroState hero) async {
    final text = _promptCtrl.text.trim();
    if (text.isEmpty) return;
    _promptCtrl.clear();
    setState(() {
      _messages.add((isUser: true, text: text));
      _loading = true;
    });
    final nowUtc = clock.now().toUtc();
    String reply;
    if (_urlCtrl.text.trim().isNotEmpty && _keyCtrl.text.trim().isNotEmpty) {
      try {
        reply = await ref.read(rpgSyncProvider).askByokLlm(
              baseUrl: _urlCtrl.text,
              apiKey: _keyCtrl.text,
              model: _modelCtrl.text,
              state: hero,
              userMessage: text,
              nowUtc: nowUtc,
            );
      } catch (_) {
        reply = RpgSyncService.offlineCoachReply(hero, text, nowUtc);
      }
    } else {
      reply = RpgSyncService.offlineCoachReply(hero, text, nowUtc);
    }
    if (!mounted) return;
    setState(() {
      _messages.add((isUser: false, text: reply));
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final SnesPalette p = ref.watch<SnesPalette>(snesPaletteProvider);
    final hero = ref.watch(rpgControllerProvider).value?.hero;
    if (hero == null) return const SizedBox.shrink();
    _loadVault();

    return _GuildSubScaffold(
      title: 'AI COACH & BRIDGE',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          JrpgButton(
            label: 'COPY AI CONTEXT (MARKDOWN)',
            outlined: true,
            icon: PixelIcon(PixelIconType.copy, size: 15, color: p.ink),
            onTap: () async {
              final md = RpgSyncService.buildAiContextMarkdown(hero, clock.now().toUtc());
              await Clipboard.setData(ClipboardData(text: md));
              setState(() => _status = 'Copied full RPG recovery summary for external AI!');
            },
          ),
          if (_status != null) ...[
            const SizedBox(height: 8),
            Text(_status!, style: p.body(12, color: p.emerald, weight: FontWeight.w700)),
          ],
          const SizedBox(height: 12),
          JrpgWindow(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('OFFLINE CBT/ACT SAGE', style: p.pixel(11)),
                const SizedBox(height: 8),
                if (_messages.isEmpty)
                  Text(
                    'Ask about an urge, flatline, late-night routine, or relapse recovery.',
                    style: p.body(12.5, color: p.inkMuted),
                  )
                else
                  for (final m in _messages)
                    Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: m.isUser ? p.emerald.withValues(alpha: 0.16) : p.panelInset,
                        border: Border.all(color: p.borderMuted),
                      ),
                      child: Text(m.text, style: p.body(12.5)),
                    ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(controller: _promptCtrl, decoration: const InputDecoration(labelText: 'Ask your sage...', isDense: true)),
                    ),
                    const SizedBox(width: 8),
                    JrpgButton(
                      label: _loading ? '...' : 'SEND',
                      compact: true,
                      onTap: _loading ? null : () => _send(hero),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          JrpgWindow(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('OPTIONAL BYOK LLM VAULT', style: p.pixel(10.5)),
                const SizedBox(height: 10),
                TextField(controller: _urlCtrl, decoration: const InputDecoration(labelText: 'Base URL', isDense: true)),
                const SizedBox(height: 8),
                TextField(controller: _keyCtrl, obscureText: true, decoration: const InputDecoration(labelText: 'API Key', isDense: true)),
                const SizedBox(height: 8),
                TextField(controller: _modelCtrl, decoration: const InputDecoration(labelText: 'Model (optional)', isDense: true)),
                const SizedBox(height: 10),
                JrpgButton(
                  label: 'SAVE BYOK CONFIG',
                  compact: true,
                  onTap: () async {
                    await ref.read(rpgControllerProvider.notifier).saveLlmConfig(
                          baseUrl: _urlCtrl.text,
                          apiKey: _keyCtrl.text,
                          model: _modelCtrl.text,
                        );
                    setState(() => _status = 'BYOK LLM settings saved securely.');
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 7. CROSS-DEVICE SYNC & BACKUP
class SyncBackupPage extends ConsumerStatefulWidget {
  const SyncBackupPage({super.key});
  @override
  ConsumerState<SyncBackupPage> createState() => _SyncBackupPageState();
}

class _SyncBackupPageState extends ConsumerState<SyncBackupPage> {
  final _patCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _gistCtrl = TextEditingController();
  final _pairCtrl = TextEditingController();
  final _jsonCtrl = TextEditingController();
  String? _qrData;
  String? _msg;
  bool _loaded = false;

  @override
  void dispose() {
    _patCtrl.dispose();
    _passCtrl.dispose();
    _gistCtrl.dispose();
    _pairCtrl.dispose();
    _jsonCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (_loaded) return;
    _loaded = true;
    final cfg = await ref.read(rpgControllerProvider.notifier).loadVaultConfig();
    if (!mounted) return;
    _patCtrl.text = cfg.pat;
    _passCtrl.text = cfg.passphrase;
    _gistCtrl.text = cfg.gistId;
  }

  @override
  Widget build(BuildContext context) {
    final SnesPalette p = ref.watch<SnesPalette>(snesPaletteProvider);
    final ctrl = ref.read(rpgControllerProvider.notifier);
    _load();

    return _GuildSubScaffold(
      title: 'SYNC & BACKUP',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_msg != null) ...[
            JrpgWindow(
              color: p.emerald.withValues(alpha: 0.16),
              accentBorder: p.emerald,
              padding: const EdgeInsets.all(12),
              showStuds: false,
              child: Text(_msg!, style: p.body(12.5, weight: FontWeight.w700)),
            ),
            const SizedBox(height: 12),
          ],
          JrpgWindow(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('ENCRYPTED GITHUB PRIVATE GIST', style: p.pixel(10.5)),
                const SizedBox(height: 6),
                Text('PBKDF2 + AES-256-GCM sync with UUID merge across Android, Windows, and Web.', style: p.body(12, color: p.inkMuted)),
                const SizedBox(height: 10),
                TextField(controller: _patCtrl, obscureText: true, decoration: const InputDecoration(labelText: 'GitHub PAT (gist scope)', isDense: true)),
                const SizedBox(height: 8),
                TextField(controller: _passCtrl, obscureText: true, decoration: const InputDecoration(labelText: 'Encryption Passphrase', isDense: true)),
                const SizedBox(height: 8),
                TextField(controller: _gistCtrl, decoration: const InputDecoration(labelText: 'Gist ID (auto-created if blank)', isDense: true)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: JrpgButton(
                        label: 'SYNC NOW',
                        color: p.emerald,
                        onTap: () async {
                          final res = await ctrl.syncNow(
                            pat: _patCtrl.text,
                            passphrase: _passCtrl.text,
                            gistId: _gistCtrl.text,
                          );
                          if (res.gistId != null) _gistCtrl.text = res.gistId!;
                          setState(() => _msg = res.message);
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: JrpgButton(
                        label: 'QR PAIR',
                        color: p.gold,
                        textColor: const Color(0xFF231810),
                        onTap: () async {
                          if (_gistCtrl.text.isEmpty || _patCtrl.text.isEmpty || _passCtrl.text.isEmpty) {
                            setState(() => _msg = 'Sync once first to generate a QR code.');
                            return;
                          }
                          final code = await ref.read(rpgSyncProvider).encodeQrPairing(
                                gistId: _gistCtrl.text,
                                pat: _patCtrl.text,
                                passphrase: _passCtrl.text,
                              );
                          setState(() => _qrData = code);
                        },
                      ),
                    ),
                  ],
                ),
                if (_qrData != null) ...[
                  const SizedBox(height: 12),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      color: Colors.white,
                      child: QrImageView(data: _qrData!, size: 160),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(controller: _pairCtrl, decoration: const InputDecoration(labelText: 'Paste QR Pairing Code', isDense: true)),
                    ),
                    const SizedBox(width: 8),
                    JrpgButton(
                      label: 'PAIR',
                      compact: true,
                      onTap: () async {
                        try {
                          final d = await ref.read(rpgSyncProvider).decodeQrPairing(
                                payload: _pairCtrl.text,
                                passphrase: _passCtrl.text,
                              );
                          _gistCtrl.text = d.gistId;
                          _patCtrl.text = d.pat;
                          setState(() => _msg = 'Paired! Tap SYNC NOW to merge.');
                        } catch (e) {
                          setState(() => _msg = 'Pairing failed: $e');
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          JrpgWindow(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('LOCAL JSON BACKUP', style: p.pixel(11)),
                const SizedBox(height: 10),
                JrpgButton(
                  label: 'COPY JSON BACKUP',
                  outlined: true,
                  onTap: () async {
                    await Clipboard.setData(ClipboardData(text: ctrl.exportBackupJson()));
                    setState(() => _msg = 'JSON backup copied to clipboard.');
                  },
                ),
                const SizedBox(height: 10),
                TextField(controller: _jsonCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Paste JSON to restore and merge', isDense: true)),
                const SizedBox(height: 10),
                JrpgButton(
                  label: 'RESTORE JSON',
                  color: p.emerald,
                  onTap: () async {
                    if (_jsonCtrl.text.trim().isEmpty) return;
                    final r = await ctrl.importBackupJson(_jsonCtrl.text);
                    _jsonCtrl.clear();
                    setState(() => _msg = r);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 8. CAMP SETTINGS, PROFILE, PIN & STEALTH
class CampSettingsPage extends ConsumerStatefulWidget {
  const CampSettingsPage({super.key});
  @override
  ConsumerState<CampSettingsPage> createState() => _CampSettingsPageState();
}

class _CampSettingsPageState extends ConsumerState<CampSettingsPage> {
  final _nameCtrl = TextEditingController();
  final _whyCtrl = TextEditingController();
  final _pinCtrl = TextEditingController();
  bool _init = false;
  String? _msg;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _whyCtrl.dispose();
    _pinCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final SnesPalette p = ref.watch<SnesPalette>(snesPaletteProvider);
    final session = ref.watch(rpgControllerProvider).value;
    if (session == null) return const SizedBox.shrink();
    final ctrl = ref.read(rpgControllerProvider.notifier);

    if (!_init) {
      _init = true;
      _nameCtrl.text = session.hero.heroName;
      _whyCtrl.text = session.hero.whyQuitting;
    }

    return _GuildSubScaffold(
      title: 'CAMP SETTINGS',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_msg != null) ...[
            JrpgWindow(
              color: p.emerald.withValues(alpha: 0.16),
              accentBorder: p.emerald,
              padding: const EdgeInsets.all(12),
              showStuds: false,
              child: Text(_msg!, style: p.body(12.5, weight: FontWeight.w700)),
            ),
            const SizedBox(height: 12),
          ],
          JrpgWindow(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('CONSOLE PALETTE (4 CARTRIDGE MODES)', style: p.pixel(11)),
                const SizedBox(height: 10),
                for (final mode in SnesTimeMode.values)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: GestureDetector(
                      onTap: () async {
                        await ctrl.setRetroTheme(mode);
                        setState(() => _msg = 'Switched to ${mode.label}.');
                      },
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: p.mode == mode
                              ? p.emerald.withValues(alpha: 0.18)
                              : p.panelInset,
                          border: Border.all(
                            color: p.mode == mode ? p.emerald : p.borderOuter,
                            width: 1.8,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(mode.label.toUpperCase(), style: p.pixel(9.5)),
                                  Text(mode.subtitle, style: p.body(11.5, color: p.inkMuted)),
                                ],
                              ),
                            ),
                            if (p.mode == mode)
                              Text('ACTIVE', style: p.pixel(8.5, color: p.emerald)),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          JrpgWindow(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('HERO PROFILE & VOW', style: p.pixel(11)),
                const SizedBox(height: 10),
                TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Hero Name', isDense: true)),
                const SizedBox(height: 8),
                TextField(controller: _whyCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Why I Am Quitting', isDense: true)),
                const SizedBox(height: 10),
                JrpgButton(
                  label: 'SAVE PROFILE',
                  compact: true,
                  onTap: () async {
                    await ctrl.updateProfile(heroName: _nameCtrl.text, whyQuitting: _whyCtrl.text);
                    setState(() => _msg = 'Profile saved!');
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          JrpgWindow(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('PIN LOCK & DISCREET MODE', style: p.pixel(11)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _pinCtrl,
                        maxLength: 4,
                        obscureText: true,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: '4-Digit PIN', counterText: '', isDense: true),
                      ),
                    ),
                    const SizedBox(width: 8),
                    JrpgButton(
                      label: session.hasPin ? 'UPDATE' : 'SET PIN',
                      compact: true,
                      onTap: () async {
                        if (_pinCtrl.text.length != 4) {
                          setState(() => _msg = 'Enter 4 digits.');
                          return;
                        }
                        await ctrl.setPin(_pinCtrl.text);
                        _pinCtrl.clear();
                        setState(() => _msg = '4-digit PIN enabled.');
                      },
                    ),
                    if (session.hasPin) ...[
                      const SizedBox(width: 6),
                      JrpgButton(
                        label: 'CLEAR',
                        compact: true,
                        color: p.crimson,
                        textColor: Colors.white,
                        onTap: () async {
                          await ctrl.clearPin();
                          setState(() => _msg = 'PIN lock removed.');
                        },
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 12),
                JrpgButton(
                  label: 'ACTIVATE ATP POMODORO STEALTH',
                  color: p.cobalt,
                  textColor: Colors.white,
                  icon: const PixelIcon(PixelIconType.eyeOff, size: 16, color: Colors.white),
                  onTap: () {
                    Navigator.of(context).pop();
                    ctrl.toggleDiscreetMode();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
