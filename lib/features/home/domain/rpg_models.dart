import 'dart:math' as math;

String formatDateKey(DateTime dt) {
  final l = dt.toLocal();
  return '${l.year.toString().padLeft(4, '0')}-'
      '${l.month.toString().padLeft(2, '0')}-'
      '${l.day.toString().padLeft(2, '0')}';
}

String formatWeekKey(DateTime dt) {
  final l = dt.toLocal();
  final jan1 = DateTime(l.year, 1, 1);
  final dayOfYear = l.difference(jan1).inDays + 1;
  final week = ((dayOfYear - l.weekday + 10) ~/ 7).clamp(1, 53);
  return '${l.year}-W${week.toString().padLeft(2, '0')}';
}

/// 6-Piece Stimulus Control Fortress Perimeter Armor (ICD-11 CSBD cue-reactivity barriers).
const List<({String id, String title, String detail, int riskDrop})> kPerimeterDefenses = [
  (id: 'perim_phone', title: 'Phone Outside Bedroom', detail: 'Charge phone in another room after 10 PM so late-night scrolling cannot start.', riskDrop: 4),
  (id: 'perim_dns', title: 'Adult DNS / Blocker Active', detail: 'System-level content filter blocks impulse clicks before prefrontal braking fails.', riskDrop: 4),
  (id: 'perim_feeds', title: 'Trigger Feeds Unfollowed', detail: 'Muted thirst traps, softcore reels, and high-trigger social accounts.', riskDrop: 3),
  (id: 'perim_curfew', title: '11 PM Screen Curfew', detail: 'Screens shut down before prefrontal fatigue peaks late at night.', riskDrop: 3),
  (id: 'perim_shared', title: 'Open-Door / Shared Desk', detail: 'Keep laptop/PC in an open space rather than isolated in bed.', riskDrop: 2),
  (id: 'perim_timers', title: 'High-Risk App Timers', detail: 'Strict daily time caps on browsers and infinite-scroll video apps.', riskDrop: 2),
];

/// DBT TIPP Crisis Survival Rapid-Reset Deck (autonomic nervous system down-regulation).
const List<({String id, String letter, String title, int seconds, String instruction})> kTippSkills = [
  (id: 'tipp_t', letter: 'T', title: 'Temperature Drop', seconds: 30, instruction: 'Splash ice-cold water on your face or hold a cold pack on your cheeks for 30s to trigger the mammalian dive reflex.'),
  (id: 'tipp_i', letter: 'I', title: 'Intense Exercise', seconds: 45, instruction: 'Drop for 20 pushups, 30 jumping jacks, or a brisk 45-second stair climb to burn off acute adrenaline.'),
  (id: 'tipp_p1', letter: 'P', title: 'Paced Breathing', seconds: 60, instruction: 'Inhale 4 seconds, exhale slowly for 6 to 8 seconds. Longer exhales activate the parasympathetic brake.'),
  (id: 'tipp_p2', letter: 'P', title: 'Paired Muscle Release', seconds: 40, instruction: 'Clench shoulders and fists tightly on inhale for 5 seconds, then release completely on exhale. Repeat 4 times.'),
];

const List<String> kDefaultFutureVisions = [
  '30 days from now: waking up clear-headed at 7 AM with zero late-night fog or regret.',
  '90 days from now: deep focus, steady confidence, and genuine presence with people I care about.',
  '1 year from now: proud that I broke the loop and built a life I do not need to escape from.',
];

/// Validated 5-Item Brief Pornography Screen (BPS-5; Kraus, Gola, Potenza et al.).
/// Scored 0 = Never, 1 = Occasionally, 2 = Very Often over the past 2 weeks (0-10; cut-off >= 4).
const List<String> kBpsQuestions = [
  'You find yourself using pornography more than you want to.',
  'You have attempted to "cut back" or stop using pornography, but were unsuccessful.',
  'You find it difficult to resist strong urges to use pornography.',
  'You find yourself using pornography to cope with strong emotions (e.g., sadness, anger, loneliness, nervousness).',
  'You continue to use pornography even though you feel guilty about it.',
];

/// 3 Daily Neurobiological Force-Multipliers (Circadian Phase-Lock + BDNF Synthesis + Melatonin Curfew).
const List<({String id, String shortTitle, String detail})> kBioRhythmPillars = [
  (id: 'bio_sun', shortTitle: 'Morning Sunlight', detail: '10m outdoor daylight + fixed wake time anchors circadian dopamine rhythm.'),
  (id: 'bio_bdnf', shortTitle: 'Exercise BDNF', detail: '20m+ cardio or lifting synthesizes BDNF to upregulate striatal D2 receptors.'),
  (id: 'bio_curfew', shortTitle: '90m Sleep Curfew', detail: 'Zero triggering screens 90m before sleep preserves REM & prefrontal control.'),
];

/// Behavioral Activation (BA) Energy-Matched Natural Dopamine Replacement Menu.
const List<({String energy, String title, String minutes})> kBehavioralActivations = [
  (energy: 'Low', title: 'Step outside for fresh air + slow walk without phone', minutes: '8m'),
  (energy: 'Low', title: 'Brew warm tea/water + stretch shoulders and spine', minutes: '6m'),
  (energy: 'Low', title: 'Listen to 1 album track eyes closed (no scrolling)', minutes: '5m'),
  (energy: 'Medium', title: 'Tidy desk / make bed + cold water face rinse', minutes: '10m'),
  (energy: 'Medium', title: 'Text or call a real friend or family member', minutes: '10m'),
  (energy: 'Medium', title: 'Read 5 pages of a physical book or technical doc', minutes: '12m'),
  (energy: 'High', title: '3 sets of pushups, squats, or kettlebell swings', minutes: '10m'),
  (energy: 'High', title: 'Brisk run, cycling sprint, or jump-rope interval', minutes: '15m'),
  (energy: 'High', title: 'Deep-work sprint on your #1 skill or side project', minutes: '20m'),
];

/// Neurobiological Dopamine D2 & dlPFC Recovery Curve (0-100% across 90 days).
int dopamineD2RecoveryPercent(int cleanDays) {
  if (cleanDays <= 0) return 8;
  final d = cleanDays.clamp(0, 120);
  if (d <= 7) return (8 + d * 2.5).round(); // 8% -> 26% (acute withdrawal break)
  if (d <= 30) return (26 + (d - 7) * 1.45).round(); // 26% -> 59% (Delta-FosB decay)
  if (d <= 60) return (59 + (d - 30) * 0.85).round(); // 59% -> 85% (D2 upregulation)
  if (d <= 90) return (85 + (d - 60) * 0.5).round().clamp(0, 100); // 85% -> 100%
  return 100;
}

String dopamineRecoveryStageLabel(int cleanDays) {
  if (cleanDays < 4) return 'Phase 1: Acute Cue Withdrawal & Sympathetic Surge';
  if (cleanDays < 15) return 'Phase 2: Early Prefrontal Braking & Sleep Reset';
  if (cleanDays < 36) return 'Phase 3: Delta-FosB Decay & Flatline Recalibration';
  if (cleanDays < 61) return 'Phase 4: Striatal Dopamine D2 Receptor Upregulation';
  return 'Phase 5: Consolidated Cortico-Striatal Sovereignty';
}

class BpsAssessment {
  const BpsAssessment({
    required this.id,
    required this.timestampUtc,
    required this.scores,
    required this.updatedAtUtc,
    this.isDeleted = false,
  });

  final String id;
  final DateTime timestampUtc;
  final List<int> scores;
  final DateTime updatedAtUtc;
  final bool isDeleted;

  int get totalScore => scores.fold<int>(0, (a, b) => a + b).clamp(0, 10);

  String get clinicalBand =>
      totalScore < 4 ? 'Below Cut-off (High Control)' : 'Elevated (>=4 Clinical Vigilance)';

  Map<String, dynamic> toJson() => {
        'id': id,
        'timestampUtc': timestampUtc.toUtc().toIso8601String(),
        'scores': scores,
        'updatedAtUtc': updatedAtUtc.toUtc().toIso8601String(),
        'isDeleted': isDeleted,
      };

  factory BpsAssessment.fromJson(Map<String, dynamic> json) => BpsAssessment(
        id: json['id'] as String,
        timestampUtc: DateTime.parse(json['timestampUtc'] as String).toUtc(),
        scores: (json['scores'] as List<dynamic>? ?? const [0, 0, 0, 0, 0])
            .map((e) => (e as num).toInt().clamp(0, 2))
            .toList(),
        updatedAtUtc: DateTime.parse(json['updatedAtUtc'] as String).toUtc(),
        isDeleted: json['isDeleted'] as bool? ?? false,
      );
}

class AbcTriggerChain {
  const AbcTriggerChain({
    required this.id,
    required this.timestampUtc,
    required this.antecedent,
    required this.behaviorImpulse,
    required this.shortTermIllusion,
    required this.longTermReality,
    required this.replacementAction,
    required this.updatedAtUtc,
    this.isDeleted = false,
  });

  final String id;
  final DateTime timestampUtc;
  final String antecedent;
  final String behaviorImpulse;
  final String shortTermIllusion;
  final String longTermReality;
  final String replacementAction;
  final DateTime updatedAtUtc;
  final bool isDeleted;

  AbcTriggerChain copyWith({bool? isDeleted, DateTime? updatedAtUtc}) => AbcTriggerChain(
        id: id,
        timestampUtc: timestampUtc,
        antecedent: antecedent,
        behaviorImpulse: behaviorImpulse,
        shortTermIllusion: shortTermIllusion,
        longTermReality: longTermReality,
        replacementAction: replacementAction,
        updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
        isDeleted: isDeleted ?? this.isDeleted,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'timestampUtc': timestampUtc.toUtc().toIso8601String(),
        'antecedent': antecedent,
        'behaviorImpulse': behaviorImpulse,
        'shortTermIllusion': shortTermIllusion,
        'longTermReality': longTermReality,
        'replacementAction': replacementAction,
        'updatedAtUtc': updatedAtUtc.toUtc().toIso8601String(),
        'isDeleted': isDeleted,
      };

  factory AbcTriggerChain.fromJson(Map<String, dynamic> json) => AbcTriggerChain(
        id: json['id'] as String,
        timestampUtc: DateTime.parse(json['timestampUtc'] as String).toUtc(),
        antecedent: json['antecedent'] as String? ?? '',
        behaviorImpulse: json['behaviorImpulse'] as String? ?? '',
        shortTermIllusion: json['shortTermIllusion'] as String? ?? '',
        longTermReality: json['longTermReality'] as String? ?? '',
        replacementAction: json['replacementAction'] as String? ?? '',
        updatedAtUtc: DateTime.parse(json['updatedAtUtc'] as String).toUtc(),
        isDeleted: json['isDeleted'] as bool? ?? false,
      );
}

String formatDurationCompact(int seconds) {
  final d = seconds ~/ 86400;
  final h = (seconds % 86400) ~/ 3600;
  final m = (seconds % 3600) ~/ 60;
  if (d > 0) return '${d}d ${h}h clean';
  if (h > 0) return '${h}h ${m}m clean';
  return '${m}m clean';
}

abstract final class ThemeAssets {
  static const heroAvatar = 'assets/theme/hero_avatar.png';
  static const petFox = 'assets/theme/pet_fox.png';
  static const petOwl = 'assets/theme/pet_owl.png';
  static const petDragon = 'assets/theme/pet_dragon.png';
  static const bossMirage = 'assets/theme/boss_mirage.png';
  static const bossSlime = 'assets/theme/boss_slime.png';
  static const lootChest = 'assets/theme/loot_chest.png';
  static const retroBanner = 'assets/theme/retro_banner.png';
}

abstract final class AudioAssets {
  static const softRain = 'audio/soft_rain.wav';
  static const brownNoise = 'audio/brown_noise.wav';
  static const warmNight = 'audio/warm_night.wav';
  static const sfxHit = 'audio/sfx_hit.wav';
  static const sfxCrit = 'audio/sfx_crit.wav';
  static const sfxCoin = 'audio/sfx_coin.wav';
  static const sfxVictory = 'audio/sfx_victory.wav';
  static const sfxLevelup = 'audio/sfx_levelup.wav';
}

const List<({String id, String title, String subtitle, String asset})> kAudioTracks = [
  (id: 'rain', title: 'Soft Woodland Rain', subtitle: 'Steady rainfall to quiet late-night cravings', asset: AudioAssets.softRain),
  (id: 'brown', title: 'Deep Brown Noise', subtitle: 'Low-frequency focus blanket for calm study or sleep', asset: AudioAssets.brownNoise),
  (id: 'night', title: 'Campfire Night Hum', subtitle: 'Warm nocturnal drone for 4-7-8 breathing', asset: AudioAssets.warmNight),
];

const List<String> kRelapseTriggers = [
  'Late Night',
  'Boredom',
  'Stress',
  'Lonely',
  'Social Media / Reels',
  'Tired',
  'Chaser Effect',
  'Peeked First',
];

const List<String> kRelapseContexts = ['Bedroom', 'Phone', 'PC', 'Alone'];

const List<String> kDangerTimes = [
  'Late Night (10 PM - 2 AM)',
  'Afternoon Boredom',
  'Morning in Bed',
  'After Stressful Work',
];

// 4 HERO CLASSES
class HeroClassDef {
  const HeroClassDef({
    required this.id,
    required this.name,
    required this.perk,
    required this.bossBonusDmg,
    required this.pledgeBonusXp,
  });

  final String id;
  final String name;
  final String perk;
  final int bossBonusDmg;
  final int pledgeBonusXp;
}

const List<HeroClassDef> kHeroClasses = [
  HeroClassDef(id: 'paladin', name: 'Paladin', perk: '+10 Daily Pledge XP and strong Chaser defense', bossBonusDmg: 5, pledgeBonusXp: 10),
  HeroClassDef(id: 'ranger', name: 'Ranger', perk: '+10 Boss Strike damage against late-night urges', bossBonusDmg: 10, pledgeBonusXp: 5),
  HeroClassDef(id: 'sage', name: 'Sage', perk: 'Bonus wisdom from Science Codex and Journal scrolls', bossBonusDmg: 5, pledgeBonusXp: 8),
  HeroClassDef(id: 'monk', name: 'Monk', perk: 'Breathing strikes deal extra calm damage in Boss SOS', bossBonusDmg: 8, pledgeBonusXp: 6),
];

HeroClassDef heroClassById(String id) =>
    kHeroClasses.firstWhere((c) => c.id == id, orElse: () => kHeroClasses.first);

// PIXEL PETS + EVOLUTION AT DAYS 7 / 30 / 90
class PixelPetDef {
  const PixelPetDef({
    required this.id,
    required this.name,
    required this.asset,
    required this.costGold,
    required this.tagline,
    required this.stage7Name,
    required this.stage30Name,
    required this.stage90Name,
  });

  final String id;
  final String name;
  final String asset;
  final int costGold;
  final String tagline;
  final String stage7Name;
  final String stage30Name;
  final String stage90Name;

  String evolvedName(int streakDays) {
    if (streakDays >= 90) return stage90Name;
    if (streakDays >= 30) return stage30Name;
    if (streakDays >= 7) return stage7Name;
    return name;
  }

  int evolutionTier(int streakDays) {
    if (streakDays >= 90) return 4;
    if (streakDays >= 30) return 3;
    if (streakDays >= 7) return 2;
    return 1;
  }
}

const List<PixelPetDef> kPixelPets = [
  PixelPetDef(
    id: 'pet_fox',
    name: 'Ember Fox',
    asset: ThemeAssets.petFox,
    costGold: 0,
    tagline: 'Watches over your camp through late nights',
    stage7Name: 'Lantern Fox',
    stage30Name: 'Flame Kitsune',
    stage90Name: 'Solar Sovereign Fox',
  ),
  PixelPetDef(
    id: 'pet_owl',
    name: 'Shield Owl',
    asset: ThemeAssets.petOwl,
    costGold: 80,
    tagline: 'Spots doomscroll traps before they spring',
    stage7Name: 'Vigil Owl',
    stage30Name: 'Runic Great Owl',
    stage90Name: 'Astral Warden Owl',
  ),
  PixelPetDef(
    id: 'pet_dragon',
    name: 'Emerald Drake',
    asset: ThemeAssets.petDragon,
    costGold: 160,
    tagline: 'Grows stronger with every unbroken week',
    stage7Name: 'Jade Wyvern',
    stage30Name: 'Citadel Dragon',
    stage90Name: 'Elder Emerald Dragon',
  ),
];

PixelPetDef petById(String id) =>
    kPixelPets.firstWhere((p) => p.id == id, orElse: () => kPixelPets.first);

// EQUIPPABLE PIXEL GEAR & RELICS
class GearItemDef {
  const GearItemDef({
    required this.id,
    required this.name,
    required this.slot,
    required this.costGold,
    required this.bonus,
  });

  final String id;
  final String name;
  final String slot;
  final int costGold;
  final String bonus;
}

const List<GearItemDef> kGearItems = [
  GearItemDef(id: 'gear_lantern', name: 'Oak Lantern', slot: 'Relic', costGold: 0, bonus: 'Starter sanctuary light'),
  GearItemDef(id: 'gear_iron_shield', name: 'Iron Will Buckler', slot: 'Shield', costGold: 70, bonus: '+5 Boss Defense'),
  GearItemDef(id: 'gear_dawn_blade', name: 'Dawnbreaker Blade', slot: 'Weapon', costGold: 120, bonus: '+8 Boss Attack'),
  GearItemDef(id: 'gear_emerald_cloak', name: 'Emerald Cloak', slot: 'Cloak', costGold: 150, bonus: '+5 HP on Pledge'),
  GearItemDef(id: 'gear_crown_clarity', name: 'Crown of Clarity', slot: 'Helm', costGold: 240, bonus: 'Sovereign camp crest'),
];

GearItemDef gearById(String id) =>
    kGearItems.firstWhere((g) => g.id == id, orElse: () => kGearItems.first);

// 7-REGION OVERWORLD CAMPAIGN MILESTONES (DAY 1 TO DAY 365)
class OverworldMilestoneDef {
  const OverworldMilestoneDef({
    required this.day,
    required this.region,
    required this.shrineName,
    required this.brainChange,
    required this.chestGold,
    required this.chestXp,
    required this.campTierLabel,
  });

  final int day;
  final String region;
  final String shrineName;
  final String brainChange;
  final int chestGold;
  final int chestXp;
  final String campTierLabel;
}

const List<OverworldMilestoneDef> kOverworldMilestones = [
  OverworldMilestoneDef(day: 1, region: 'Region 1: Ember Meadow', shrineName: 'First Spark Shrine', brainChange: 'Autopilot loop broken and intention sealed.', chestGold: 25, chestXp: 40, campTierLabel: 'Campfire'),
  OverworldMilestoneDef(day: 3, region: 'Region 1: Ember Meadow', shrineName: '72-Hour Gate', brainChange: 'First acute craving surge weathered.', chestGold: 35, chestXp: 60, campTierLabel: 'Timber Watchpost'),
  OverworldMilestoneDef(day: 7, region: 'Region 2: Whispering Woods', shrineName: 'Week One Sanctuary', brainChange: 'Brain fog lifts, morning energy rises, Pet evolves to Tier 2.', chestGold: 60, chestXp: 100, campTierLabel: 'Stone Keep'),
  OverworldMilestoneDef(day: 14, region: 'Region 2: Whispering Woods', shrineName: 'Fortnight Bridge', brainChange: 'Sleep quality deepens and prefrontal braking strengthens.', chestGold: 80, chestXp: 120, campTierLabel: 'Stone Keep'),
  OverworldMilestoneDef(day: 21, region: 'Region 3: Iron Ridge', shrineName: 'Habit Breaker Outpost', brainChange: 'New daily routines begin replacing old cue chains.', chestGold: 90, chestXp: 140, campTierLabel: 'Twin-Tower Citadel'),
  OverworldMilestoneDef(day: 30, region: 'Region 3: Iron Ridge', shrineName: 'One-Month Bastion', brainChange: 'Delta-FosB cue intensity drops sharply, Pet evolves to Tier 3.', chestGold: 130, chestXp: 200, campTierLabel: 'Twin-Tower Citadel'),
  OverworldMilestoneDef(day: 45, region: 'Region 4: Crystal Valley', shrineName: 'Flatline Crossing', brainChange: 'Dopamine baseline stabilizes through low-energy waves.', chestGold: 150, chestXp: 220, campTierLabel: 'Twin-Tower Citadel'),
  OverworldMilestoneDef(day: 60, region: 'Region 5: Lantern Spire', shrineName: 'Two-Month Summit', brainChange: 'Stress and boredom no longer trigger automatic escape.', chestGold: 180, chestXp: 260, campTierLabel: 'Sovereign Castle'),
  OverworldMilestoneDef(day: 90, region: 'Region 6: Sovereign Highlands', shrineName: '90-Day Rewiring Crown', brainChange: 'Deep neural rewiring consolidated, Pet reaches Final Evolution.', chestGold: 300, chestXp: 400, campTierLabel: 'Sovereign Castle'),
  OverworldMilestoneDef(day: 120, region: 'Region 6: Sovereign Highlands', shrineName: 'Four-Month Keep', brainChange: 'Clean identity feels natural and low-effort.', chestGold: 320, chestXp: 420, campTierLabel: 'Sovereign Castle'),
  OverworldMilestoneDef(day: 180, region: 'Region 7: Starlit Peak', shrineName: 'Half-Year Monument', brainChange: 'Six months of reclaimed focus, confidence, and peace.', chestGold: 450, chestXp: 550, campTierLabel: 'Sovereign Castle'),
  OverworldMilestoneDef(day: 365, region: 'Region 7: Starlit Peak', shrineName: 'Year One Legend Altar', brainChange: 'A full year free. Master of your own mind.', chestGold: 900, chestXp: 1000, campTierLabel: 'Sovereign Castle'),
];

const List<int> kMilestoneScrollDays = [7, 14, 21, 30, 45, 60, 90, 120, 180, 365];

// URGE BOSSES
class UrgeBossDef {
  const UrgeBossDef({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.asset,
    required this.whisper,
    required this.reframe,
  });

  final String id;
  final String name;
  final String subtitle;
  final String asset;
  final String whisper;
  final String reframe;
}

const List<UrgeBossDef> kUrgeBosses = [
  UrgeBossDef(
    id: 'boss_mirage',
    name: 'Shadow Mirage',
    subtitle: 'Late-Night Impulse Wraith',
    asset: ThemeAssets.bossMirage,
    whisper: '"Just one quick peek. Nobody will ever know."',
    reframe: 'A peek is the trapdoor. Close the screen and protect your peace.',
  ),
  UrgeBossDef(
    id: 'boss_slime',
    name: 'Void Slime King',
    subtitle: 'Boredom and Doomscroll Monarch',
    asset: ThemeAssets.bossSlime,
    whisper: '"Everything feels dull right now. Scroll for a hit."',
    reframe: 'Boredom means your dopamine baseline is healing. Stand up and move.',
  ),
];

// 20-LESSON NEUROSCIENCE CODEX
class ScienceLesson {
  const ScienceLesson({
    required this.id,
    required this.title,
    required this.tag,
    required this.summary,
    required this.actionTip,
  });

  final String id;
  final String title;
  final String tag;
  final String summary;
  final String actionTip;
}

const List<ScienceLesson> kScienceLessons = [
  ScienceLesson(id: 'sci_1', title: 'Supernormal Stimuli', tag: 'Dopamine', summary: 'Infinite novel digital novelty hijacks reward pathways far past natural baseline.', actionTip: 'Keep high-novelty feeds off your home screen.'),
  ScienceLesson(id: 'sci_2', title: 'Delta-FosB Cue Memory', tag: 'Neuroplasticity', summary: 'Repeated bingeing builds Delta-FosB, making triggers feel urgent until abstinence degrades it.', actionTip: 'Every urge you surf without caving speeds decay.'),
  ScienceLesson(id: 'sci_3', title: 'The 90-Second Urge Wave', tag: 'Emotion', summary: 'A chemical craving surge crests and fades in about 90 seconds unless fed by peeking.', actionTip: 'Run one 4-7-8 breath cycle and watch the wave drop.'),
  ScienceLesson(id: 'sci_4', title: 'The 72-Hour Chaser Effect', tag: 'Relapse Prevention', summary: 'For 72 hours after a slip, sensitized receptors push hard for a repeat binge.', actionTip: 'Treat the 72h Chaser Shield as high-alert defense.'),
  ScienceLesson(id: 'sci_5', title: 'Navigating the Flatline', tag: 'Healing', summary: 'Low mood or low drive in weeks 2 to 4 is receptor recalibration, not regression.', actionTip: 'Never test yourself with porn during a flatline.'),
  ScienceLesson(id: 'sci_6', title: 'Cue Routine Reward Loop', tag: 'Habits', summary: 'Cravings almost always begin with a trigger cue like fatigue, loneliness, or boredom.', actionTip: 'Log every slip or close call to expose your #1 cue.'),
  ScienceLesson(id: 'sci_7', title: 'The Zero-Peek Boundary', tag: 'Cognition', summary: 'Peeking floods anticipatory dopamine and collapses prefrontal braking in seconds.', actionTip: 'Close the tab on the first flash without negotiating.'),
  ScienceLesson(id: 'sci_8', title: 'IF-THEN Counter-Spells', tag: 'Psychology', summary: 'Pre-decided implementation intentions double follow-through under stress.', actionTip: 'Keep 3 concrete IF-THEN plans ready for Boss SOS.'),
  ScienceLesson(id: 'sci_9', title: 'Late-Night Prefrontal Fatigue', tag: 'Biology', summary: 'After 10:30 PM, tired willpower drops while emotional impulsivity spikes.', actionTip: 'Charge your phone outside the bedroom overnight.'),
  ScienceLesson(id: 'sci_10', title: 'ACT Cognitive Defusion', tag: 'ACT Therapy', summary: 'Say "I notice the thought that I need relief" instead of obeying it as a command.', actionTip: 'Label the urge calmly during Panic Mode.'),
  ScienceLesson(id: 'sci_11', title: 'Play the Tape Forward', tag: 'CBT', summary: 'Cravings only advertise the first 10 seconds and hide the hours of fog afterward.', actionTip: 'Compare 15 minutes after caving vs 15 minutes after holding.'),
  ScienceLesson(id: 'sci_12', title: 'Zero-Shame Forensic Reset', tag: 'Resilience', summary: 'Shame triggers the Abstinence Violation Effect and fuels binges. Calm review stops them.', actionTip: 'Inspect the trigger like a scientist, then resume your quest.'),
  ScienceLesson(id: 'sci_13', title: 'Somatic State Shifts', tag: 'Body', summary: 'Cold water, pushups, or stepping outside resets your nervous system faster than debating.', actionTip: 'Stand up within 5 seconds when an urge hits.'),
  ScienceLesson(id: 'sci_14', title: 'HALT Vulnerability Radar', tag: 'Self-Care', summary: 'Hungry, Angry, Lonely, and Tired states account for the vast majority of relapses.', actionTip: 'Run the daily HALT check on Home whenever risk feels high.'),
  ScienceLesson(id: 'sci_15', title: 'Doomscroll Funnel Trap', tag: 'Environment', summary: 'Algorithmic short-form feeds act as low-grade arousal ramps straight into urges.', actionTip: 'Replace late-night scrolling with Calm Audio or a book.'),
  ScienceLesson(id: 'sci_16', title: 'Natural Dopamine Rebuilding', tag: 'Lifestyle', summary: 'Morning sunlight, exercise, and deep work restore everyday enjoyment and drive.', actionTip: 'Spend earned Gold on real-life healthy rewards.'),
  ScienceLesson(id: 'sci_17', title: 'Urge Surfing Mindfulness', tag: 'Mindfulness', summary: 'Observe where the craving sits in your chest or stomach without fighting or obeying it.', actionTip: 'Breathe through the physical sensation for 60 seconds.'),
  ScienceLesson(id: 'sci_18', title: 'Friction Engineering', tag: 'Environment', summary: 'Adding even 20 seconds of friction between cue and access prevents impulsive slips.', actionTip: 'Keep devices in shared rooms during peak risk hours.'),
  ScienceLesson(id: 'sci_19', title: 'Milestone Reflection Power', tag: 'Memory', summary: 'Writing what worked at Day 7, 30, and 90 turns temporary streaks into repeatable skill.', actionTip: 'Seal every unlocked Milestone Scroll in Journal.'),
  ScienceLesson(id: 'sci_20', title: 'Identity Over Willpower', tag: 'Mastery', summary: 'Lasting freedom happens when you shift from "resisting" to "this is simply not who I am."', actionTip: 'Read your personal vow each morning with your pledge.'),
];

// 20 ACHIEVEMENT TROPHIES
class TrophyDef {
  const TrophyDef({
    required this.id,
    required this.title,
    required this.desc,
    required this.isUnlocked,
  });

  final String id;
  final String title;
  final String desc;
  final bool Function(RpgHeroState s, DateTime nowUtc) isUnlocked;
}

List<TrophyDef> get kTrophies => [
      TrophyDef(id: 'tr_1', title: 'First Oath', desc: 'Seal your first Daily Clean Pledge', isUnlocked: (s, _) => s.pledgeDates.isNotEmpty),
      TrophyDef(id: 'tr_2', title: 'Three-Day Watch', desc: 'Reach 3 clean days', isUnlocked: (s, n) => s.effectiveBestDays(n) >= 3),
      TrophyDef(id: 'tr_3', title: 'Week Warrior', desc: 'Reach 7 clean days', isUnlocked: (s, n) => s.effectiveBestDays(n) >= 7),
      TrophyDef(id: 'tr_4', title: 'Fortnight Guard', desc: 'Reach 14 clean days', isUnlocked: (s, n) => s.effectiveBestDays(n) >= 14),
      TrophyDef(id: 'tr_5', title: 'Monthly Bastion', desc: 'Reach 30 clean days', isUnlocked: (s, n) => s.effectiveBestDays(n) >= 30),
      TrophyDef(id: 'tr_6', title: 'Sixty-Day Sage', desc: 'Reach 60 clean days', isUnlocked: (s, n) => s.effectiveBestDays(n) >= 60),
      TrophyDef(id: 'tr_7', title: 'Ninety-Day Sovereign', desc: 'Reach 90 clean days', isUnlocked: (s, n) => s.effectiveBestDays(n) >= 90),
      TrophyDef(id: 'tr_8', title: 'First Urge Crushed', desc: 'Survive 1 urge', isUnlocked: (s, _) => s.urgesSurvived >= 1),
      TrophyDef(id: 'tr_9', title: 'Urge Slayer', desc: 'Survive 10 urges', isUnlocked: (s, _) => s.urgesSurvived >= 10),
      TrophyDef(id: 'tr_10', title: 'Boss Vanquisher', desc: 'Defeat 1 Urge Boss in Panic Arena', isUnlocked: (s, _) => s.bossesDefeated >= 1),
      TrophyDef(id: 'tr_11', title: 'Arena Champion', desc: 'Defeat 5 Urge Bosses', isUnlocked: (s, _) => s.bossesDefeated >= 5),
      TrophyDef(id: 'tr_12', title: 'Scroll Scribe', desc: 'Write your first Journal entry', isUnlocked: (s, _) => s.activeScrolls.isNotEmpty),
      TrophyDef(id: 'tr_13', title: 'Milestone Chronicler', desc: 'Seal a Milestone Scroll', isUnlocked: (s, _) => s.activeScrolls.any((e) => e.milestoneDay != null)),
      TrophyDef(id: 'tr_14', title: 'Codex Apprentice', desc: 'Complete 3 Science Codex lessons', isUnlocked: (s, _) => s.completedLessonIds.length >= 3),
      TrophyDef(id: 'tr_15', title: 'Neuroscience Master', desc: 'Complete 10 Science Codex lessons', isUnlocked: (s, _) => s.completedLessonIds.length >= 10),
      TrophyDef(id: 'tr_16', title: 'Spellcrafter', desc: 'Cast an IF-THEN Counter-Spell', isUnlocked: (s, _) => s.activeSpells.any((sp) => sp.casts > 0)),
      TrophyDef(id: 'tr_17', title: 'Treasure Hunter', desc: 'Claim an Overworld Milestone Chest', isUnlocked: (s, _) => s.claimedMilestoneDays.isNotEmpty),
      TrophyDef(id: 'tr_18', title: 'Gear Collector', desc: 'Own 2 or more RPG gear items', isUnlocked: (s, _) => s.ownedGear.length >= 2),
      TrophyDef(id: 'tr_19', title: 'Companion Bond', desc: 'Unlock a second Pixel Pet', isUnlocked: (s, _) => s.ownedPets.length >= 2),
      TrophyDef(id: 'tr_20', title: 'Level 5 Hero', desc: 'Reach Hero Level 5', isUnlocked: (s, _) => s.level >= 5),
    ];

// DAILY RECOVERY QUESTS (STRICTLY RECOVERY-FOCUSED)
class DailyRecoveryQuestDef {
  const DailyRecoveryQuestDef({
    required this.id,
    required this.title,
    required this.xp,
    required this.gold,
  });

  final String id;
  final String title;
  final int xp;
  final int gold;
}

const List<DailyRecoveryQuestDef> kDailyRecoveryQuests = [
  DailyRecoveryQuestDef(id: 'q_pledge', title: 'Seal today\'s Clean Pledge', xp: 30, gold: 20),
  DailyRecoveryQuestDef(id: 'q_halt', title: 'Run a HALT Vulnerability Check', xp: 15, gold: 10),
  DailyRecoveryQuestDef(id: 'q_codex', title: 'Read 1 Science Codex Lesson', xp: 15, gold: 10),
  DailyRecoveryQuestDef(id: 'q_scroll', title: 'Write a reflection or check a Milestone', xp: 20, gold: 15),
];

class RelapseRecord {
  const RelapseRecord({
    required this.id,
    required this.isFullRelapse,
    required this.timestampUtc,
    required this.streakSecondsBeforeRelapse,
    required this.triggers,
    required this.contextDevice,
    required this.note,
    required this.updatedAtUtc,
    this.isDeleted = false,
  });

  final String id;
  final bool isFullRelapse;
  final DateTime timestampUtc;
  final int streakSecondsBeforeRelapse;
  final List<String> triggers;
  final String contextDevice;
  final String note;
  final DateTime updatedAtUtc;
  final bool isDeleted;

  RelapseRecord copyWith({
    bool? isFullRelapse,
    DateTime? timestampUtc,
    int? streakSecondsBeforeRelapse,
    List<String>? triggers,
    String? contextDevice,
    String? note,
    DateTime? updatedAtUtc,
    bool? isDeleted,
  }) =>
      RelapseRecord(
        id: id,
        isFullRelapse: isFullRelapse ?? this.isFullRelapse,
        timestampUtc: timestampUtc ?? this.timestampUtc,
        streakSecondsBeforeRelapse:
            streakSecondsBeforeRelapse ?? this.streakSecondsBeforeRelapse,
        triggers: triggers ?? this.triggers,
        contextDevice: contextDevice ?? this.contextDevice,
        note: note ?? this.note,
        updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
        isDeleted: isDeleted ?? this.isDeleted,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'isFullRelapse': isFullRelapse,
        'timestampUtc': timestampUtc.toUtc().toIso8601String(),
        'streakSecondsBeforeRelapse': streakSecondsBeforeRelapse,
        'triggers': triggers,
        'contextDevice': contextDevice,
        'note': note,
        'updatedAtUtc': updatedAtUtc.toUtc().toIso8601String(),
        'isDeleted': isDeleted,
      };

  factory RelapseRecord.fromJson(Map<String, dynamic> json) => RelapseRecord(
        id: json['id'] as String,
        isFullRelapse: json['isFullRelapse'] != false,
        timestampUtc: DateTime.parse(json['timestampUtc'] as String).toUtc(),
        streakSecondsBeforeRelapse: (json['streakSecondsBeforeRelapse'] as num?)?.toInt() ?? 0,
        triggers: (json['triggers'] as List<dynamic>? ?? const []).map((e) => e.toString()).toList(),
        contextDevice: json['contextDevice'] as String? ?? 'Phone',
        note: json['note'] as String? ?? '',
        updatedAtUtc: DateTime.parse(json['updatedAtUtc'] as String).toUtc(),
        isDeleted: json['isDeleted'] as bool? ?? false,
      );
}

class MilestoneScroll {
  const MilestoneScroll({
    required this.id,
    this.milestoneDay,
    required this.howCompleted,
    required this.hardestMoments,
    required this.whatHelped,
    required this.futureMessage,
    required this.mood,
    required this.createdAtUtc,
    required this.updatedAtUtc,
    this.isDeleted = false,
  });

  final String id;
  final int? milestoneDay;
  final String howCompleted;
  final String hardestMoments;
  final String whatHelped;
  final String futureMessage;
  final String mood;
  final DateTime createdAtUtc;
  final DateTime updatedAtUtc;
  final bool isDeleted;

  String get title =>
      milestoneDay != null ? 'Day $milestoneDay Milestone Scroll' : 'Daily Camp Entry';

  MilestoneScroll copyWith({
    int? milestoneDay,
    String? howCompleted,
    String? hardestMoments,
    String? whatHelped,
    String? futureMessage,
    String? mood,
    DateTime? updatedAtUtc,
    bool? isDeleted,
  }) =>
      MilestoneScroll(
        id: id,
        milestoneDay: milestoneDay ?? this.milestoneDay,
        howCompleted: howCompleted ?? this.howCompleted,
        hardestMoments: hardestMoments ?? this.hardestMoments,
        whatHelped: whatHelped ?? this.whatHelped,
        futureMessage: futureMessage ?? this.futureMessage,
        mood: mood ?? this.mood,
        createdAtUtc: createdAtUtc,
        updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
        isDeleted: isDeleted ?? this.isDeleted,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'milestoneDay': milestoneDay,
        'howCompleted': howCompleted,
        'hardestMoments': hardestMoments,
        'whatHelped': whatHelped,
        'futureMessage': futureMessage,
        'mood': mood,
        'createdAtUtc': createdAtUtc.toUtc().toIso8601String(),
        'updatedAtUtc': updatedAtUtc.toUtc().toIso8601String(),
        'isDeleted': isDeleted,
      };

  factory MilestoneScroll.fromJson(Map<String, dynamic> json) => MilestoneScroll(
        id: json['id'] as String,
        milestoneDay: (json['milestoneDay'] as num?)?.toInt(),
        howCompleted: json['howCompleted'] as String? ?? '',
        hardestMoments: json['hardestMoments'] as String? ?? '',
        whatHelped: json['whatHelped'] as String? ?? '',
        futureMessage: json['futureMessage'] as String? ?? '',
        mood: json['mood'] as String? ?? 'Steady',
        createdAtUtc: DateTime.parse(json['createdAtUtc'] as String).toUtc(),
        updatedAtUtc: DateTime.parse(json['updatedAtUtc'] as String).toUtc(),
        isDeleted: json['isDeleted'] as bool? ?? false,
      );
}

class IfThenSpell {
  const IfThenSpell({
    required this.id,
    required this.triggerCue,
    required this.actionPlan,
    this.casts = 0,
    required this.updatedAtUtc,
    this.isDeleted = false,
  });

  final String id;
  final String triggerCue;
  final String actionPlan;
  final int casts;
  final DateTime updatedAtUtc;
  final bool isDeleted;

  IfThenSpell copyWith({int? casts, DateTime? updatedAtUtc, bool? isDeleted}) =>
      IfThenSpell(
        id: id,
        triggerCue: triggerCue,
        actionPlan: actionPlan,
        casts: casts ?? this.casts,
        updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
        isDeleted: isDeleted ?? this.isDeleted,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'triggerCue': triggerCue,
        'actionPlan': actionPlan,
        'casts': casts,
        'updatedAtUtc': updatedAtUtc.toUtc().toIso8601String(),
        'isDeleted': isDeleted,
      };

  factory IfThenSpell.fromJson(Map<String, dynamic> json) => IfThenSpell(
        id: json['id'] as String,
        triggerCue: json['triggerCue'] as String? ?? '',
        actionPlan: json['actionPlan'] as String? ?? '',
        casts: (json['casts'] as num?)?.toInt() ?? 0,
        updatedAtUtc: DateTime.parse(json['updatedAtUtc'] as String).toUtc(),
        isDeleted: json['isDeleted'] as bool? ?? false,
      );

  static List<IfThenSpell> defaults(DateTime nowUtc) => [
        IfThenSpell(id: 'sp_night', triggerCue: 'Alone late at night', actionPlan: 'Charge phone outside bedroom and splash cold water', updatedAtUtc: nowUtc),
        IfThenSpell(id: 'sp_bored', triggerCue: 'Bored scrolling feeds', actionPlan: 'Close app immediately and do 20 pushups', updatedAtUtc: nowUtc),
        IfThenSpell(id: 'sp_stress', triggerCue: 'Stressed after work', actionPlan: 'Step outside for a 3-minute walk without phone', updatedAtUtc: nowUtc),
      ];
}

class CustomReward {
  const CustomReward({
    required this.id,
    required this.title,
    required this.costGold,
    this.claims = 0,
    required this.updatedAtUtc,
    this.isDeleted = false,
  });

  final String id;
  final String title;
  final int costGold;
  final int claims;
  final DateTime updatedAtUtc;
  final bool isDeleted;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'costGold': costGold,
        'claims': claims,
        'updatedAtUtc': updatedAtUtc.toUtc().toIso8601String(),
        'isDeleted': isDeleted,
      };

  factory CustomReward.fromJson(Map<String, dynamic> json) => CustomReward(
        id: json['id'] as String,
        title: json['title'] as String? ?? '',
        costGold: (json['costGold'] as num?)?.toInt() ?? 50,
        claims: (json['claims'] as num?)?.toInt() ?? 0,
        updatedAtUtc: DateTime.parse(json['updatedAtUtc'] as String).toUtc(),
        isDeleted: json['isDeleted'] as bool? ?? false,
      );

  static List<CustomReward> defaults(DateTime nowUtc) => [
        CustomReward(id: 'rw_coffee', title: 'Favorite specialty coffee', costGold: 50, updatedAtUtc: nowUtc),
        CustomReward(id: 'rw_game', title: '1 hour guilt-free gaming', costGold: 90, updatedAtUtc: nowUtc),
      ];
}

const List<String> kUrgeMoods = [
  'Stressed',
  'Bored',
  'Lonely',
  'Anxious',
  'Tired',
  'Restless',
  'Calm',
  'Strong',
];

const List<String> kActValueDomains = [
  'Focus & Mastery',
  'Self-Respect',
  'Relationships',
  'Mental Peace',
  'Physical Energy',
  'Faith & Integrity',
];

const List<({String name, String trap, String reframeHint})> kCbtDistortions = [
  (name: 'Just One Peek', trap: 'I will just look for 10 seconds and stop.', reframeHint: 'Peeking spikes anticipatory dopamine and hijacks my willpower. Closing now keeps my peace.'),
  (name: 'I Deserve Relief', trap: 'Today was brutal, I earned a quick escape.', reframeHint: 'I deserve real rest, not a 2-hour brain fog and shame loop.'),
  (name: 'All-or-Nothing', trap: 'I already slipped once, so today is ruined.', reframeHint: 'One slip is data. Stopping right now protects the next 72 hours.'),
  (name: 'Flatline Doubt', trap: 'I feel numb, maybe quitting is not working.', reframeHint: 'Numbness in weeks 2 to 4 means my dopamine receptors are recalibrating.'),
];

/// Adapted 6-question ICD-11 / CSBD weekly clinical severity check-in (0-4 each, max 24).
const List<String> kClinicalQuestions = [
  'How strong were your porn urges this week?',
  'How often did urges interrupt your work, study, or sleep?',
  'How hard was it to stop thinking about triggers once they appeared?',
  'How often did you turn to screens to numb stress, boredom, or loneliness?',
  'How much guilt or loss of control did you feel around urges?',
  'How close did you feel to peeking or slipping during late-night hours?',
];

class MilestoneShieldDef {
  const MilestoneShieldDef({
    required this.days,
    required this.label,
    required this.rankName,
    required this.motto,
  });

  final int days;
  final String label;
  final String rankName;
  final String motto;
}

const List<MilestoneShieldDef> kMilestoneShields = [
  MilestoneShieldDef(days: 1, label: '24H', rankName: 'Ember Shield', motto: 'First 24 hours reclaimed'),
  MilestoneShieldDef(days: 3, label: '3D', rankName: 'Iron Watch', motto: '72-hour static survived'),
  MilestoneShieldDef(days: 7, label: '7D', rankName: 'Woodland Crest', motto: 'One unbroken week'),
  MilestoneShieldDef(days: 14, label: '14D', rankName: 'Vanguard Seal', motto: 'Two weeks of clarity'),
  MilestoneShieldDef(days: 30, label: '30D', rankName: 'Bastion Aegis', motto: 'One full month free'),
  MilestoneShieldDef(days: 60, label: '60D', rankName: 'Lantern Crown', motto: 'Sixty days of balance'),
  MilestoneShieldDef(days: 90, label: '90D', rankName: 'Sovereign Shield', motto: '90-day neural rewiring'),
  MilestoneShieldDef(days: 180, label: '180D', rankName: 'Astral Emblem', motto: 'Half a year unbroken'),
  MilestoneShieldDef(days: 365, label: '365D', rankName: 'Immortal Crest', motto: 'One full year sovereign'),
];

class UrgeMoodLog {
  const UrgeMoodLog({
    required this.id,
    required this.timestampUtc,
    required this.mood,
    required this.intensityBefore,
    required this.intensityAfter,
    required this.tacticUsed,
    required this.defeated,
    required this.note,
    required this.updatedAtUtc,
    this.isDeleted = false,
  });

  final String id;
  final DateTime timestampUtc;
  final String mood;
  final int intensityBefore;
  final int intensityAfter;
  final String tacticUsed;
  final bool defeated;
  final String note;
  final DateTime updatedAtUtc;
  final bool isDeleted;

  Map<String, dynamic> toJson() => {
        'id': id,
        'timestampUtc': timestampUtc.toUtc().toIso8601String(),
        'mood': mood,
        'intensityBefore': intensityBefore,
        'intensityAfter': intensityAfter,
        'tacticUsed': tacticUsed,
        'defeated': defeated,
        'note': note,
        'updatedAtUtc': updatedAtUtc.toUtc().toIso8601String(),
        'isDeleted': isDeleted,
      };

  factory UrgeMoodLog.fromJson(Map<String, dynamic> json) => UrgeMoodLog(
        id: json['id'] as String,
        timestampUtc: DateTime.parse(json['timestampUtc'] as String).toUtc(),
        mood: json['mood'] as String? ?? 'Stressed',
        intensityBefore: ((json['intensityBefore'] as num?)?.toInt() ?? 6).clamp(1, 10),
        intensityAfter: ((json['intensityAfter'] as num?)?.toInt() ?? 2).clamp(1, 10),
        tacticUsed: json['tacticUsed'] as String? ?? 'Boss Battle',
        defeated: json['defeated'] != false,
        note: json['note'] as String? ?? '',
        updatedAtUtc: DateTime.parse(json['updatedAtUtc'] as String).toUtc(),
        isDeleted: json['isDeleted'] as bool? ?? false,
      );
}

class ClinicalCheckIn {
  const ClinicalCheckIn({
    required this.id,
    required this.timestampUtc,
    required this.answers,
    required this.updatedAtUtc,
    this.isDeleted = false,
  });

  final String id;
  final DateTime timestampUtc;
  final List<int> answers;
  final DateTime updatedAtUtc;
  final bool isDeleted;

  int get totalScore => answers.fold<int>(0, (a, b) => a + b).clamp(0, 24);

  String get severityBand {
    final s = totalScore;
    if (s <= 6) return 'Low / Stabilized';
    if (s <= 13) return 'Moderate';
    return 'High Vigilance';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'timestampUtc': timestampUtc.toUtc().toIso8601String(),
        'answers': answers,
        'updatedAtUtc': updatedAtUtc.toUtc().toIso8601String(),
        'isDeleted': isDeleted,
      };

  factory ClinicalCheckIn.fromJson(Map<String, dynamic> json) => ClinicalCheckIn(
        id: json['id'] as String,
        timestampUtc: DateTime.parse(json['timestampUtc'] as String).toUtc(),
        answers: (json['answers'] as List<dynamic>? ?? const [1, 1, 1, 1, 1, 1])
            .map((e) => (e as num).toInt().clamp(0, 4))
            .toList(),
        updatedAtUtc: DateTime.parse(json['updatedAtUtc'] as String).toUtc(),
        isDeleted: json['isDeleted'] as bool? ?? false,
      );
}

class CbtThoughtRecord {
  const CbtThoughtRecord({
    required this.id,
    required this.timestampUtc,
    required this.distortion,
    required this.automaticThought,
    required this.reframe,
    required this.updatedAtUtc,
    this.isDeleted = false,
  });

  final String id;
  final DateTime timestampUtc;
  final String distortion;
  final String automaticThought;
  final String reframe;
  final DateTime updatedAtUtc;
  final bool isDeleted;

  Map<String, dynamic> toJson() => {
        'id': id,
        'timestampUtc': timestampUtc.toUtc().toIso8601String(),
        'distortion': distortion,
        'automaticThought': automaticThought,
        'reframe': reframe,
        'updatedAtUtc': updatedAtUtc.toUtc().toIso8601String(),
        'isDeleted': isDeleted,
      };

  factory CbtThoughtRecord.fromJson(Map<String, dynamic> json) => CbtThoughtRecord(
        id: json['id'] as String,
        timestampUtc: DateTime.parse(json['timestampUtc'] as String).toUtc(),
        distortion: json['distortion'] as String? ?? 'Just One Peek',
        automaticThought: json['automaticThought'] as String? ?? '',
        reframe: json['reframe'] as String? ?? '',
        updatedAtUtc: DateTime.parse(json['updatedAtUtc'] as String).toUtc(),
        isDeleted: json['isDeleted'] as bool? ?? false,
      );
}

class RpgHeroState {
  const RpgHeroState({
    this.schemaVersion = 14,
    this.themeId = 'snes_royal',
    this.crtScanlinesEnabled = true,
    this.sfxEnabled = true,
    required this.heroName,
    required this.heroClassId,
    required this.whyQuitting,
    this.identityCreed = 'I do not trade my clarity and self-respect for pixels.',
    required this.dangerTime,
    required this.setupCompleted,
    required this.startTimeUtc,
    required this.bestStreakSeconds,
    required this.totalCleanDays,
    required this.xp,
    required this.gold,
    required this.hp,
    required this.activePetId,
    required this.ownedPets,
    required this.equippedGearId,
    required this.ownedGear,
    required this.pledgeDates,
    required this.haltFlagsToday,
    required this.haltDateKey,
    this.bioShieldToday = const [],
    this.bioShieldDateKey = '',
    required this.claimedMilestoneDays,
    required this.completedLessonIds,
    required this.urgesSurvived,
    required this.bossesDefeated,
    this.extinctionReps = 0,
    this.tippResetsCompleted = 0,
    this.vagalSighSessions = 0,
    this.activationsCompleted = 0,
    this.weeklyRaidWeekKey = '',
    this.weeklyRaidDamage = 0,
    this.weeklyRaidClaimed = false,
    this.innRestUntilUtc,
    this.futureVisions = kDefaultFutureVisions,
    this.perimeterDefenses = const ['perim_phone'],
    required this.chaserShieldUntilUtc,
    required this.relapses,
    required this.journalScrolls,
    required this.ifThenSpells,
    required this.customRewards,
    this.urgeLogs = const [],
    this.clinicalCheckIns = const [],
    this.bpsAssessments = const [],
    this.abcChains = const [],
    this.thoughtRecords = const [],
    this.actValues = const ['Focus & Mastery', 'Self-Respect', 'Mental Peace'],
    required this.updatedAtUtc,
  });

  factory RpgHeroState.initial(DateTime nowUtc) => RpgHeroState(
        schemaVersion: 14,
        themeId: 'snes_royal',
        crtScanlinesEnabled: true,
        sfxEnabled: true,
        heroName: 'Lantern Hero',
        heroClassId: 'paladin',
        whyQuitting: 'Reclaim my focus, self-respect, and clear mind every day.',
        identityCreed: 'I do not trade my clarity and self-respect for pixels.',
        dangerTime: kDangerTimes.first,
        setupCompleted: false,
        startTimeUtc: nowUtc.toUtc(),
        bestStreakSeconds: 0,
        totalCleanDays: 0,
        xp: 0,
        gold: 50,
        hp: 100,
        activePetId: 'pet_fox',
        ownedPets: const ['pet_fox'],
        equippedGearId: 'gear_lantern',
        ownedGear: const ['gear_lantern'],
        pledgeDates: const [],
        haltFlagsToday: const [],
        haltDateKey: '',
        bioShieldToday: const [],
        bioShieldDateKey: '',
        claimedMilestoneDays: const [],
        completedLessonIds: const [],
        urgesSurvived: 0,
        bossesDefeated: 0,
        extinctionReps: 0,
        tippResetsCompleted: 0,
        vagalSighSessions: 0,
        activationsCompleted: 0,
        weeklyRaidWeekKey: formatWeekKey(nowUtc),
        weeklyRaidDamage: 0,
        weeklyRaidClaimed: false,
        innRestUntilUtc: null,
        futureVisions: kDefaultFutureVisions,
        perimeterDefenses: const ['perim_phone'],
        chaserShieldUntilUtc: null,
        relapses: const [],
        journalScrolls: const [],
        ifThenSpells: IfThenSpell.defaults(nowUtc.toUtc()),
        customRewards: CustomReward.defaults(nowUtc.toUtc()),
        urgeLogs: const [],
        clinicalCheckIns: const [],
        bpsAssessments: const [],
        abcChains: const [],
        thoughtRecords: const [],
        actValues: const ['Focus & Mastery', 'Self-Respect', 'Mental Peace'],
        updatedAtUtc: nowUtc.toUtc(),
      );

  final int schemaVersion;
  final String themeId;
  final bool crtScanlinesEnabled;
  final bool sfxEnabled;
  final String heroName;
  final String heroClassId;
  final String whyQuitting;
  final String identityCreed;
  final String dangerTime;
  final bool setupCompleted;
  final DateTime startTimeUtc;
  final int bestStreakSeconds;
  final int totalCleanDays;
  final int xp;
  final int gold;
  final int hp;
  final String activePetId;
  final List<String> ownedPets;
  final String equippedGearId;
  final List<String> ownedGear;
  final List<String> pledgeDates;
  final List<String> haltFlagsToday;
  final String haltDateKey;
  final List<String> bioShieldToday;
  final String bioShieldDateKey;
  final List<int> claimedMilestoneDays;
  final List<String> completedLessonIds;
  final int urgesSurvived;
  final int bossesDefeated;
  final int extinctionReps;
  final int tippResetsCompleted;
  final int vagalSighSessions;
  final int activationsCompleted;
  final String weeklyRaidWeekKey;
  final int weeklyRaidDamage;
  final bool weeklyRaidClaimed;
  final DateTime? innRestUntilUtc;
  final List<String> futureVisions;
  final List<String> perimeterDefenses;
  final DateTime? chaserShieldUntilUtc;
  final List<RelapseRecord> relapses;
  final List<MilestoneScroll> journalScrolls;
  final List<IfThenSpell> ifThenSpells;
  final List<CustomReward> customRewards;
  final List<UrgeMoodLog> urgeLogs;
  final List<ClinicalCheckIn> clinicalCheckIns;
  final List<BpsAssessment> bpsAssessments;
  final List<AbcTriggerChain> abcChains;
  final List<CbtThoughtRecord> thoughtRecords;
  final List<String> actValues;
  final DateTime updatedAtUtc;

  int get level => 1 + (xp ~/ 100);
  int get xpIntoLevel => xp % 100;
  HeroClassDef get heroClass => heroClassById(heroClassId);
  PixelPetDef get activePet => petById(activePetId);
  GearItemDef get equippedGear => gearById(equippedGearId);

  /// 4 Gamified RPG Hero Attributes transparently derived from real recovery actions.
  int willStat(DateTime nowUtc) =>
      (10 + currentDays(nowUtc) * 2 + pledgeDates.length * 3 + extinctionReps * 4 + vagalSighSessions * 3)
          .clamp(10, 99);
  int get courageStat =>
      (10 + bossesDefeated * 6 + urgesSurvived * 3 + tippResetsCompleted * 4 + activationsCompleted * 2)
          .clamp(10, 99);
  int get focusStat =>
      (10 + completedLessonIds.length * 4 + activeThoughtRecords.length * 5 + perimeterDefenses.length * 4)
          .clamp(10, 99);
  int get wisdomStat =>
      (10 + activeScrolls.length * 6 + activeUrgeLogs.length * 3 + activeClinicalCheckIns.length * 6 + activeAbcChains.length * 4)
          .clamp(10, 99);

  int get perimeterArmorPercent =>
      ((perimeterDefenses.length / kPerimeterDefenses.length) * 100).round().clamp(0, 100);

  bool isInnResting(DateTime nowUtc) =>
      innRestUntilUtc != null && nowUtc.toUtc().isBefore(innRestUntilUtc!);

  int currentWeeklyRaidDamage(DateTime nowUtc) =>
      weeklyRaidWeekKey == formatWeekKey(nowUtc) ? weeklyRaidDamage.clamp(0, 300) : 0;

  bool isWeeklyRaidClaimed(DateTime nowUtc) =>
      weeklyRaidWeekKey == formatWeekKey(nowUtc) && weeklyRaidClaimed;

  Duration currentStreak(DateTime nowUtc) {
    final diff = nowUtc.toUtc().difference(startTimeUtc);
    return diff.isNegative ? Duration.zero : diff;
  }

  int currentDays(DateTime nowUtc) => currentStreak(nowUtc).inDays;

  int campTier(DateTime nowUtc) {
    final d = currentDays(nowUtc);
    if (d >= 60) return 4; // Sovereign Castle
    if (d >= 21) return 3; // Twin-Tower Citadel
    if (d >= 7) return 2; // Stone Keep
    if (d >= 3) return 1; // Timber Watchpost
    return 0; // Campfire
  }

  String campTierName(DateTime nowUtc) => switch (campTier(nowUtc)) {
        4 => 'Sovereign Castle',
        3 => 'Twin-Tower Citadel',
        2 => 'Stone Keep',
        1 => 'Timber Watchpost',
        _ => 'Sanctuary Campfire',
      };

  int rewiringPercent(DateTime nowUtc) =>
      ((currentStreak(nowUtc).inSeconds / (90 * 86400)) * 100).clamp(0, 100).round();

  int effectiveBestSeconds(DateTime nowUtc) =>
      math.max(bestStreakSeconds, currentStreak(nowUtc).inSeconds);

  int effectiveBestDays(DateTime nowUtc) => effectiveBestSeconds(nowUtc) ~/ 86400;

  List<RelapseRecord> get activeRelapses =>
      relapses.where((r) => !r.isDeleted).toList(growable: false);
  List<RelapseRecord> get fullRelapses =>
      activeRelapses.where((r) => r.isFullRelapse).toList(growable: false);
  List<MilestoneScroll> get activeScrolls =>
      journalScrolls.where((s) => !s.isDeleted).toList(growable: false);
  List<IfThenSpell> get activeSpells =>
      ifThenSpells.where((s) => !s.isDeleted).toList(growable: false);
  List<CustomReward> get activeRewards =>
      customRewards.where((r) => !r.isDeleted).toList(growable: false);
  List<UrgeMoodLog> get activeUrgeLogs =>
      urgeLogs.where((u) => !u.isDeleted).toList(growable: false);
  List<ClinicalCheckIn> get activeClinicalCheckIns =>
      clinicalCheckIns.where((c) => !c.isDeleted).toList(growable: false);
  List<BpsAssessment> get activeBpsAssessments =>
      bpsAssessments.where((b) => !b.isDeleted).toList(growable: false);
  List<AbcTriggerChain> get activeAbcChains =>
      abcChains.where((a) => !a.isDeleted).toList(growable: false);
  List<CbtThoughtRecord> get activeThoughtRecords =>
      thoughtRecords.where((t) => !t.isDeleted).toList(growable: false);

  List<String> activeHaltFlags(DateTime nowLocal) =>
      haltDateKey == formatDateKey(nowLocal) ? haltFlagsToday : const [];

  List<String> activeBioShieldToday(DateTime nowLocal) =>
      bioShieldDateKey == formatDateKey(nowLocal) ? bioShieldToday : const [];

  /// Expressive Pixel Hero Portrait State Badge (Sea of Stars / Octopath status polish).
  String heroBioMoodState(DateTime nowUtc) {
    if (isInnResting(nowUtc)) return 'INN COZY';
    if (activeBioShieldToday(nowUtc.toLocal()).length >= 2) return 'BDNF CHARGED';
    if (isChaserShieldActive(nowUtc) || activeHaltFlags(nowUtc.toLocal()).length >= 2) {
      return 'ON GUARD';
    }
    return 'STEADY';
  }

  /// Dynamic 0-100 Urge Risk Forecast combining HALT flags, Chaser Shield, and Peak Hour.
  int riskScore(DateTime nowUtc) {
    final local = nowUtc.toLocal();
    var score = 15;
    score += activeHaltFlags(local).length * 16;
    if (isChaserShieldActive(nowUtc)) score += 24;
    if (local.hour >= 22 || local.hour <= 2) score += 18;
    if (hasPledgedToday(local)) score -= 10;
    return score.clamp(5, 100);
  }

  int cleanPercent(DateTime nowUtc) {
    final clean = math.max(totalCleanDays, currentDays(nowUtc));
    final total = clean + fullRelapses.length;
    if (total == 0) return 100;
    return ((clean / total) * 100).round().clamp(0, 100);
  }

  double hoursReclaimed(DateTime nowUtc) =>
      (math.max(totalCleanDays, currentDays(nowUtc)) * 45) / 60.0;

  double averageStreakDays(DateTime nowUtc) {
    final streaks = <double>[
      currentStreak(nowUtc).inSeconds / 86400.0,
      ...fullRelapses.map((r) => r.streakSecondsBeforeRelapse / 86400.0),
    ];
    if (streaks.isEmpty) return 0;
    return streaks.reduce((a, b) => a + b) / streaks.length;
  }

  String topRelapseTrigger() {
    final counts = <String, int>{};
    for (final r in activeRelapses) {
      for (final t in r.triggers) {
        counts[t] = (counts[t] ?? 0) + 1;
      }
    }
    if (counts.isEmpty) return 'None logged yet';
    final sorted = counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return '${sorted.first.key} (${sorted.first.value}x)';
  }

  String mostDangerousHourLabel() {
    if (activeRelapses.isEmpty) {
      final idx = dangerTime.indexOf(' (');
      return idx > 0 ? dangerTime.substring(0, idx) : dangerTime;
    }
    final hours = <int, int>{};
    for (final r in activeRelapses) {
      final h = r.timestampUtc.toLocal().hour;
      hours[h] = (hours[h] ?? 0) + 1;
    }
    final top = hours.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final h = top.first.key;
    final suffix = h >= 12 ? 'PM' : 'AM';
    final hr12 = h % 12 == 0 ? 12 : h % 12;
    return '$hr12:00 $suffix';
  }

  OverworldMilestoneDef nextMilestone(DateTime nowUtc) {
    final d = currentDays(nowUtc);
    for (final m in kOverworldMilestones) {
      if (d < m.day) return m;
    }
    return kOverworldMilestones.last;
  }

  bool hasPledgedToday(DateTime nowLocal) =>
      pledgeDates.contains(formatDateKey(nowLocal));

  bool isChaserShieldActive(DateTime nowUtc) =>
      chaserShieldUntilUtc != null && nowUtc.toUtc().isBefore(chaserShieldUntilUtc!);

  RpgHeroState copyWith({
    String? themeId,
    bool? crtScanlinesEnabled,
    bool? sfxEnabled,
    String? heroName,
    String? heroClassId,
    String? whyQuitting,
    String? identityCreed,
    String? dangerTime,
    bool? setupCompleted,
    DateTime? startTimeUtc,
    int? bestStreakSeconds,
    int? totalCleanDays,
    int? xp,
    int? gold,
    int? hp,
    String? activePetId,
    List<String>? ownedPets,
    String? equippedGearId,
    List<String>? ownedGear,
    List<String>? pledgeDates,
    List<String>? haltFlagsToday,
    String? haltDateKey,
    List<String>? bioShieldToday,
    String? bioShieldDateKey,
    List<int>? claimedMilestoneDays,
    List<String>? completedLessonIds,
    int? urgesSurvived,
    int? bossesDefeated,
    int? extinctionReps,
    int? tippResetsCompleted,
    int? vagalSighSessions,
    int? activationsCompleted,
    String? weeklyRaidWeekKey,
    int? weeklyRaidDamage,
    bool? weeklyRaidClaimed,
    DateTime? innRestUntilUtc,
    bool clearInnRest = false,
    List<String>? futureVisions,
    List<String>? perimeterDefenses,
    DateTime? chaserShieldUntilUtc,
    List<RelapseRecord>? relapses,
    List<MilestoneScroll>? journalScrolls,
    List<IfThenSpell>? ifThenSpells,
    List<CustomReward>? customRewards,
    List<UrgeMoodLog>? urgeLogs,
    List<ClinicalCheckIn>? clinicalCheckIns,
    List<BpsAssessment>? bpsAssessments,
    List<AbcTriggerChain>? abcChains,
    List<CbtThoughtRecord>? thoughtRecords,
    List<String>? actValues,
    DateTime? updatedAtUtc,
  }) =>
      RpgHeroState(
        schemaVersion: 14,
        themeId: themeId ?? this.themeId,
        crtScanlinesEnabled: crtScanlinesEnabled ?? this.crtScanlinesEnabled,
        sfxEnabled: sfxEnabled ?? this.sfxEnabled,
        heroName: heroName ?? this.heroName,
        heroClassId: heroClassId ?? this.heroClassId,
        whyQuitting: whyQuitting ?? this.whyQuitting,
        identityCreed: identityCreed ?? this.identityCreed,
        dangerTime: dangerTime ?? this.dangerTime,
        setupCompleted: setupCompleted ?? this.setupCompleted,
        startTimeUtc: startTimeUtc ?? this.startTimeUtc,
        bestStreakSeconds: bestStreakSeconds ?? this.bestStreakSeconds,
        totalCleanDays: totalCleanDays ?? this.totalCleanDays,
        xp: xp ?? this.xp,
        gold: gold ?? this.gold,
        hp: (hp ?? this.hp).clamp(0, 100),
        activePetId: activePetId ?? this.activePetId,
        ownedPets: ownedPets ?? this.ownedPets,
        equippedGearId: equippedGearId ?? this.equippedGearId,
        ownedGear: ownedGear ?? this.ownedGear,
        pledgeDates: pledgeDates ?? this.pledgeDates,
        haltFlagsToday: haltFlagsToday ?? this.haltFlagsToday,
        haltDateKey: haltDateKey ?? this.haltDateKey,
        bioShieldToday: bioShieldToday ?? this.bioShieldToday,
        bioShieldDateKey: bioShieldDateKey ?? this.bioShieldDateKey,
        claimedMilestoneDays: claimedMilestoneDays ?? this.claimedMilestoneDays,
        completedLessonIds: completedLessonIds ?? this.completedLessonIds,
        urgesSurvived: urgesSurvived ?? this.urgesSurvived,
        bossesDefeated: bossesDefeated ?? this.bossesDefeated,
        extinctionReps: extinctionReps ?? this.extinctionReps,
        tippResetsCompleted: tippResetsCompleted ?? this.tippResetsCompleted,
        vagalSighSessions: vagalSighSessions ?? this.vagalSighSessions,
        activationsCompleted: activationsCompleted ?? this.activationsCompleted,
        weeklyRaidWeekKey: weeklyRaidWeekKey ?? this.weeklyRaidWeekKey,
        weeklyRaidDamage: weeklyRaidDamage ?? this.weeklyRaidDamage,
        weeklyRaidClaimed: weeklyRaidClaimed ?? this.weeklyRaidClaimed,
        innRestUntilUtc: clearInnRest ? null : (innRestUntilUtc ?? this.innRestUntilUtc),
        futureVisions: futureVisions ?? this.futureVisions,
        perimeterDefenses: perimeterDefenses ?? this.perimeterDefenses,
        chaserShieldUntilUtc: chaserShieldUntilUtc ?? this.chaserShieldUntilUtc,
        relapses: relapses ?? this.relapses,
        journalScrolls: journalScrolls ?? this.journalScrolls,
        ifThenSpells: ifThenSpells ?? this.ifThenSpells,
        customRewards: customRewards ?? this.customRewards,
        urgeLogs: urgeLogs ?? this.urgeLogs,
        clinicalCheckIns: clinicalCheckIns ?? this.clinicalCheckIns,
        bpsAssessments: bpsAssessments ?? this.bpsAssessments,
        abcChains: abcChains ?? this.abcChains,
        thoughtRecords: thoughtRecords ?? this.thoughtRecords,
        actValues: actValues ?? this.actValues,
        updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      );

  Map<String, dynamic> toJson() => {
        'schemaVersion': 14,
        'themeId': themeId,
        'crtScanlinesEnabled': crtScanlinesEnabled,
        'sfxEnabled': sfxEnabled,
        'heroName': heroName,
        'heroClassId': heroClassId,
        'whyQuitting': whyQuitting,
        'identityCreed': identityCreed,
        'dangerTime': dangerTime,
        'setupCompleted': setupCompleted,
        'startTimeUtc': startTimeUtc.toUtc().toIso8601String(),
        'bestStreakSeconds': bestStreakSeconds,
        'totalCleanDays': totalCleanDays,
        'xp': xp,
        'gold': gold,
        'hp': hp,
        'activePetId': activePetId,
        'ownedPets': ownedPets,
        'equippedGearId': equippedGearId,
        'ownedGear': ownedGear,
        'pledgeDates': pledgeDates,
        'haltFlagsToday': haltFlagsToday,
        'haltDateKey': haltDateKey,
        'bioShieldToday': bioShieldToday,
        'bioShieldDateKey': bioShieldDateKey,
        'claimedMilestoneDays': claimedMilestoneDays,
        'completedLessonIds': completedLessonIds,
        'urgesSurvived': urgesSurvived,
        'bossesDefeated': bossesDefeated,
        'extinctionReps': extinctionReps,
        'tippResetsCompleted': tippResetsCompleted,
        'vagalSighSessions': vagalSighSessions,
        'activationsCompleted': activationsCompleted,
        'weeklyRaidWeekKey': weeklyRaidWeekKey,
        'weeklyRaidDamage': weeklyRaidDamage,
        'weeklyRaidClaimed': weeklyRaidClaimed,
        'innRestUntilUtc': innRestUntilUtc?.toUtc().toIso8601String(),
        'futureVisions': futureVisions,
        'perimeterDefenses': perimeterDefenses,
        'chaserShieldUntilUtc': chaserShieldUntilUtc?.toUtc().toIso8601String(),
        'relapses': relapses.map((e) => e.toJson()).toList(),
        'journalScrolls': journalScrolls.map((e) => e.toJson()).toList(),
        'ifThenSpells': ifThenSpells.map((e) => e.toJson()).toList(),
        'customRewards': customRewards.map((e) => e.toJson()).toList(),
        'urgeLogs': urgeLogs.map((e) => e.toJson()).toList(),
        'clinicalCheckIns': clinicalCheckIns.map((e) => e.toJson()).toList(),
        'bpsAssessments': bpsAssessments.map((e) => e.toJson()).toList(),
        'abcChains': abcChains.map((e) => e.toJson()).toList(),
        'thoughtRecords': thoughtRecords.map((e) => e.toJson()).toList(),
        'actValues': actValues,
        'updatedAtUtc': updatedAtUtc.toUtc().toIso8601String(),
      };

  factory RpgHeroState.fromJson(Map<String, dynamic> json) {
    final nowUtc = DateTime.now().toUtc();
    final updated = DateTime.tryParse(json['updatedAtUtc'] as String? ?? '')?.toUtc() ?? nowUtc;
    final srcVer = (json['schemaVersion'] as num?)?.toInt() ?? 1;
    // Upgrade legacy pre-v13 themes cleanly to SNES Royal Blue default
    final rawTheme = srcVer < 13 ? 'snes_royal' : (json['themeId'] as String? ?? 'snes_royal');
    final rawSpells = json['ifThenSpells'] as List<dynamic>?;
    final rawRewards = json['customRewards'] as List<dynamic>?;
    final rawVisions = json['futureVisions'] as List<dynamic>?;

    return RpgHeroState(
      schemaVersion: 14,
      themeId: rawTheme,
      crtScanlinesEnabled: json['crtScanlinesEnabled'] != false,
      sfxEnabled: json['sfxEnabled'] != false,
      heroName: (json['heroName'] ?? 'Lantern Hero').toString(),
      heroClassId: (json['heroClassId'] ?? 'paladin').toString(),
      whyQuitting: (json['whyQuitting'] ?? 'Reclaim my focus, self-respect, and clear mind every day.').toString(),
      identityCreed: (json['identityCreed'] ?? 'I do not trade my clarity and self-respect for pixels.').toString(),
      dangerTime: (json['dangerTime'] ?? kDangerTimes.first).toString(),
      setupCompleted: (json['setupCompleted'] ?? false) == true,
      startTimeUtc: DateTime.tryParse(json['startTimeUtc'] as String? ?? '')?.toUtc() ?? nowUtc,
      bestStreakSeconds: (json['bestStreakSeconds'] as num?)?.toInt() ?? 0,
      totalCleanDays: (json['totalCleanDays'] as num?)?.toInt() ?? 0,
      xp: (json['xp'] as num?)?.toInt() ?? 0,
      gold: (json['gold'] as num?)?.toInt() ?? 50,
      hp: ((json['hp'] as num?)?.toInt() ?? 100).clamp(0, 100),
      activePetId: json['activePetId'] as String? ?? 'pet_fox',
      ownedPets: (json['ownedPets'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const ['pet_fox'],
      equippedGearId: json['equippedGearId'] as String? ?? 'gear_lantern',
      ownedGear: (json['ownedGear'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const ['gear_lantern'],
      pledgeDates: (json['pledgeDates'] as List<dynamic>? ?? const []).map((e) => e.toString()).toList(),
      haltFlagsToday: (json['haltFlagsToday'] as List<dynamic>? ?? const []).map((e) => e.toString()).toList(),
      haltDateKey: json['haltDateKey'] as String? ?? '',
      bioShieldToday: (json['bioShieldToday'] as List<dynamic>? ?? const []).map((e) => e.toString()).toList(),
      bioShieldDateKey: json['bioShieldDateKey'] as String? ?? '',
      claimedMilestoneDays: (json['claimedMilestoneDays'] as List<dynamic>? ?? const [])
          .map((e) => (e as num).toInt())
          .toList(),
      completedLessonIds: (json['completedLessonIds'] as List<dynamic>? ?? const []).map((e) => e.toString()).toList(),
      urgesSurvived: (json['urgesSurvived'] as num?)?.toInt() ?? 0,
      bossesDefeated: (json['bossesDefeated'] as num?)?.toInt() ?? 0,
      extinctionReps: (json['extinctionReps'] as num?)?.toInt() ?? 0,
      tippResetsCompleted: (json['tippResetsCompleted'] as num?)?.toInt() ?? 0,
      vagalSighSessions: (json['vagalSighSessions'] as num?)?.toInt() ?? 0,
      activationsCompleted: (json['activationsCompleted'] as num?)?.toInt() ?? 0,
      weeklyRaidWeekKey: json['weeklyRaidWeekKey'] as String? ?? formatWeekKey(nowUtc),
      weeklyRaidDamage: (json['weeklyRaidDamage'] as num?)?.toInt() ?? 0,
      weeklyRaidClaimed: (json['weeklyRaidClaimed'] ?? false) == true,
      innRestUntilUtc: json['innRestUntilUtc'] == null
          ? null
          : DateTime.tryParse(json['innRestUntilUtc'] as String)?.toUtc(),
      futureVisions: rawVisions == null || rawVisions.isEmpty
          ? kDefaultFutureVisions
          : rawVisions.map((e) => e.toString()).toList(),
      perimeterDefenses: (json['perimeterDefenses'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const ['perim_phone'],
      chaserShieldUntilUtc: json['chaserShieldUntilUtc'] == null
          ? null
          : DateTime.tryParse(json['chaserShieldUntilUtc'] as String)?.toUtc(),
      relapses: (json['relapses'] as List<dynamic>? ?? const [])
          .map((e) => RelapseRecord.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      journalScrolls: (json['journalScrolls'] as List<dynamic>? ?? const [])
          .map((e) => MilestoneScroll.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      ifThenSpells: rawSpells == null || rawSpells.isEmpty
          ? IfThenSpell.defaults(updated)
          : rawSpells.map((e) => IfThenSpell.fromJson(Map<String, dynamic>.from(e as Map))).toList(),
      customRewards: rawRewards == null || rawRewards.isEmpty
          ? CustomReward.defaults(updated)
          : rawRewards.map((e) => CustomReward.fromJson(Map<String, dynamic>.from(e as Map))).toList(),
      urgeLogs: (json['urgeLogs'] as List<dynamic>? ?? const [])
          .map((e) => UrgeMoodLog.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      clinicalCheckIns: (json['clinicalCheckIns'] as List<dynamic>? ?? const [])
          .map((e) => ClinicalCheckIn.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      bpsAssessments: (json['bpsAssessments'] as List<dynamic>? ?? const [])
          .map((e) => BpsAssessment.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      abcChains: (json['abcChains'] as List<dynamic>? ?? const [])
          .map((e) => AbcTriggerChain.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      thoughtRecords: (json['thoughtRecords'] as List<dynamic>? ?? const [])
          .map((e) => CbtThoughtRecord.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      actValues: (json['actValues'] as List<dynamic>?)?.map((e) => e.toString()).toList() ??
          const ['Focus & Mastery', 'Self-Respect', 'Mental Peace'],
      updatedAtUtc: updated,
    );
  }
}
