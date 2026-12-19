import 'dart:math' as math;

import 'package:flutter/material.dart';

String formatDateKey(DateTime dt) {
  final l = dt.toLocal();
  return '${l.year.toString().padLeft(4, '0')}-'
      '${l.month.toString().padLeft(2, '0')}-'
      '${l.day.toString().padLeft(2, '0')}';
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
}

const List<({String id, String title, String subtitle, String asset})> kAudioTracks = [
  (id: 'rain', title: 'Soft Rain', subtitle: 'Steady rainfall to quiet restless thoughts', asset: AudioAssets.softRain),
  (id: 'brown', title: 'Brown Noise', subtitle: 'Deep low-frequency focus blanket for late nights', asset: AudioAssets.brownNoise),
  (id: 'night', title: 'Warm Night Hum', subtitle: 'Calm nocturnal drone for breathing & sleep', asset: AudioAssets.warmNight),
];

const List<int> kMilestoneScrollDays = [7, 14, 21, 30, 45, 60, 90, 180, 365];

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

const List<String> kDangerTimes = ['Late Night (10 PM–2 AM)', 'Afternoon Boredom', 'Morning in Bed', 'After Stressful Work'];

class PixelPetDef {
  const PixelPetDef({
    required this.id,
    required this.name,
    required this.asset,
    required this.costGold,
    required this.tagline,
  });

  final String id;
  final String name;
  final String asset;
  final int costGold;
  final String tagline;
}

const List<PixelPetDef> kPixelPets = [
  PixelPetDef(id: 'pet_fox', name: 'Ember Fox', asset: ThemeAssets.petFox, costGold: 0, tagline: 'Guards your clarity through late nights'),
  PixelPetDef(id: 'pet_owl', name: 'Shield Owl', asset: ThemeAssets.petOwl, costGold: 80, tagline: 'Watchful sentinel against doomscrolling'),
  PixelPetDef(id: 'pet_dragon', name: 'Emerald Drake', asset: ThemeAssets.petDragon, costGold: 160, tagline: 'Forged from unbroken clean streaks'),
];

PixelPetDef petById(String id) =>
    kPixelPets.firstWhere((p) => p.id == id, orElse: () => kPixelPets.first);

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
    whisper: '"Just one quick peek — nobody will ever know."',
    reframe: 'A peek is the trapdoor. Close the screen and protect your peace.',
  ),
  UrgeBossDef(
    id: 'boss_slime',
    name: 'Void Slime King',
    subtitle: 'Boredom & Doomscroll Monarch',
    asset: ThemeAssets.bossSlime,
    whisper: '"Everything feels dull — scroll for a quick hit."',
    reframe: 'Boredom is your dopamine baseline healing. Stand up and move.',
  ),
];

class HeroTitleDef {
  const HeroTitleDef({required this.id, required this.title, required this.costGold});
  final String id;
  final String title;
  final int costGold;
}

const List<HeroTitleDef> kHeroTitles = [
  HeroTitleDef(id: 'title_novice', title: 'Lantern Novice', costGold: 0),
  HeroTitleDef(id: 'title_sentinel', title: 'Night Sentinel', costGold: 60),
  HeroTitleDef(id: 'title_vanguard', title: 'Iron Vanguard', costGold: 120),
  HeroTitleDef(id: 'title_sovereign', title: 'Clean Sovereign', costGold: 220),
];

class OrbStageDef {
  const OrbStageDef({
    required this.stage,
    required this.minDays,
    required this.name,
    required this.coreColor,
    required this.ringColor,
    required this.rings,
  });

  final int stage;
  final int minDays;
  final String name;
  final Color coreColor;
  final Color ringColor;
  final int rings;

  String get subtitle => 'Unlocks at Day $minDays · $rings orbital ring${rings == 1 ? '' : 's'}';
}

const List<OrbStageDef> kOrbStages = [
  OrbStageDef(stage: 1, minDays: 0, name: 'Spark', coreColor: Color(0xFFF5A623), ringColor: Color(0xFF8B5CF6), rings: 1),
  OrbStageDef(stage: 2, minDays: 3, name: 'First Light', coreColor: Color(0xFF2DD4BF), ringColor: Color(0xFF06B6D4), rings: 1),
  OrbStageDef(stage: 3, minDays: 7, name: 'Emerald Pulse', coreColor: Color(0xFF22C58B), ringColor: Color(0xFF34D399), rings: 2),
  OrbStageDef(stage: 4, minDays: 14, name: 'Sapphire Core', coreColor: Color(0xFF38BDF8), ringColor: Color(0xFF60A5FA), rings: 2),
  OrbStageDef(stage: 5, minDays: 30, name: 'Amethyst Nebula', coreColor: Color(0xFFC084FC), ringColor: Color(0xFF8B5CF6), rings: 2),
  OrbStageDef(stage: 6, minDays: 60, name: 'Solar Halo', coreColor: Color(0xFFFFBE5D), ringColor: Color(0xFFF97316), rings: 3),
  OrbStageDef(stage: 7, minDays: 90, name: 'Celestial Sovereign', coreColor: Color(0xFF10E8A0), ringColor: Color(0xFFFFBE5D), rings: 3),
];

OrbStageDef orbStageForDays(int days) {
  var out = kOrbStages.first;
  for (final s in kOrbStages) {
    if (days >= s.minDays) out = s;
  }
  return out;
}

const List<({int day, String title, String detail})> kRewiringMilestones = [
  (day: 1, title: 'Decision', detail: 'Interrupting the autopilot loop and choosing clarity.'),
  (day: 3, title: 'First Surge', detail: 'Acute craving spikes peak — surfing them weakens the cue.'),
  (day: 7, title: 'Mental Clarity', detail: 'Brain fog begins lifting and morning focus returns.'),
  (day: 14, title: 'Energy Shift', detail: 'Sleep quality improves and prefrontal braking strengthens.'),
  (day: 30, title: 'Habit Loop Fading', detail: 'Triggers fire less often and subside much faster.'),
  (day: 60, title: 'Emotional Balance', detail: 'Stress and boredom no longer demand compulsive escape.'),
  (day: 90, title: 'Deep Rewiring', detail: 'Clean neural pathways consolidated into lasting identity.'),
];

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
  ScienceLesson(id: 'sci_1', title: 'Supernormal Stimuli', tag: 'Dopamine', summary: 'Infinite novel digital novelty hijacks ancient reward circuits far beyond natural baseline.', actionTip: 'Keep high-novelty feeds off your home screen.'),
  ScienceLesson(id: 'sci_2', title: 'Delta-FosB & Cue Memory', tag: 'Neuroplasticity', summary: 'Repeated bingeing builds Delta-FosB, making triggers feel urgent for weeks — then it gradually degrades with abstinence.', actionTip: 'Every urge you surf without caving accelerates decay.'),
  ScienceLesson(id: 'sci_3', title: 'The 90-Second Urge Wave', tag: 'Emotion', summary: 'A chemical craving surge crests and recedes within 90 seconds unless you feed it with peeking or fantasy.', actionTip: 'Use 4-7-8 breathing and watch the wave pass.'),
  ScienceLesson(id: 'sci_4', title: 'The Chaser Effect', tag: 'Relapse Prevention', summary: 'For 72 hours after a slip, sensitized dopamine receptors push hard for a binge.', actionTip: 'Treat the 72h Chaser Shield as high-alert defense.'),
  ScienceLesson(id: 'sci_5', title: 'Understanding the Flatline', tag: 'Healing', summary: 'Temporary low motivation or low mood in weeks 2–4 is your brain recalibrating receptors, not failure.', actionTip: 'Do not test yourself with porn during a flatline.'),
  ScienceLesson(id: 'sci_6', title: 'Cue → Routine → Reward', tag: 'Habits', summary: 'Urges almost always start with a cue (late night, boredom, stress) rather than true desire.', actionTip: 'Log every trigger in Relapse & Close-Call Recorder.'),
  ScienceLesson(id: 'sci_7', title: 'Why "Just One Peek" Fails', tag: 'Cognition', summary: 'Peeking floods the brain with anticipatory dopamine, collapsing prefrontal willpower within seconds.', actionTip: 'Zero-peek boundary: close the app on the first flash.'),
  ScienceLesson(id: 'sci_8', title: 'Implementation Intentions', tag: 'Psychology', summary: 'Pre-written IF → THEN plans double self-control under stress by removing in-the-moment debate.', actionTip: 'Keep 3 concrete IF → THEN spells ready in Toolkit.'),
  ScienceLesson(id: 'sci_9', title: 'Sleep & Prefrontal Braking', tag: 'Biology', summary: 'After 10:30 PM, fatigue weakens impulse inhibition while emotional reactivity rises.', actionTip: 'Charge your phone outside the bedroom overnight.'),
  ScienceLesson(id: 'sci_10', title: 'ACT Cognitive Defusion', tag: 'ACT Therapy', summary: 'Notice "I am having the thought that I need relief" instead of obeying the thought as a command.', actionTip: 'Name the urge aloud during Panic Mode.'),
  ScienceLesson(id: 'sci_11', title: 'Play the Tape Forward', tag: 'CBT', summary: 'Cravings only show the first 10 seconds of relief and hide the 2 hours of regret afterward.', actionTip: 'Compare 15 mins after caving vs. 15 mins after holding.'),
  ScienceLesson(id: 'sci_12', title: 'Abstinence Violation Effect', tag: 'Zero-Shame', summary: 'Shame after a slip fuels more slips. Compassionate forensic review cuts repeat relapses sharply.', actionTip: 'Review what happened calmly and keep your RPG progress.'),
  ScienceLesson(id: 'sci_13', title: 'Somatic State Shifts', tag: 'Body', summary: 'Cold water, pushups, or walking outside shifts autonomic arousal faster than debating in bed.', actionTip: 'Stand up within 5 seconds when an urge hits.'),
  ScienceLesson(id: 'sci_14', title: 'Healthy Dopamine Baseline', tag: 'Lifestyle', summary: 'Sunlight, movement, real conversation, and deep work rebuild natural reward sensitivity.', actionTip: 'Spend Gold on healthy real-life rewards.'),
  ScienceLesson(id: 'sci_15', title: 'Identity-Based Freedom', tag: 'Mastery', summary: 'Long-term recovery sticks when you stop white-knuckling and become someone who protects their clarity.', actionTip: 'Seal Milestone Scrolls at Days 7, 30, and 90.'),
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
      milestoneDay != null ? 'Day $milestoneDay Milestone Scroll' : 'Daily Entry';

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
        IfThenSpell(id: 'sp_night', triggerCue: 'Alone late at night', actionPlan: 'Charge phone outside bedroom & splash cold water', updatedAtUtc: nowUtc),
        IfThenSpell(id: 'sp_bored', triggerCue: 'Bored scrolling feeds', actionPlan: 'Close app immediately & do 20 pushups', updatedAtUtc: nowUtc),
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

class RecoveryState {
  const RecoveryState({
    this.schemaVersion = 10,
    this.themeId = 'retro_rpg',
    required this.heroName,
    required this.whyQuitting,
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
    required this.equippedTitle,
    required this.ownedTitles,
    required this.pledgeDates,
    required this.completedLessonIds,
    required this.urgesSurvived,
    required this.bossesDefeated,
    required this.chaserShieldUntilUtc,
    required this.relapses,
    required this.journalScrolls,
    required this.ifThenSpells,
    required this.customRewards,
    required this.updatedAtUtc,
  });

  factory RecoveryState.initial(DateTime nowUtc) => RecoveryState(
        schemaVersion: 10,
        themeId: 'retro_rpg',
        heroName: 'Lantern Hero',
        whyQuitting: 'Reclaim my focus, self-respect, and clear mind every day.',
        dangerTime: kDangerTimes.first,
        setupCompleted: false,
        startTimeUtc: nowUtc.toUtc(),
        bestStreakSeconds: 0,
        totalCleanDays: 0,
        xp: 0,
        gold: 40,
        hp: 100,
        activePetId: 'pet_fox',
        ownedPets: const ['pet_fox'],
        equippedTitle: 'Lantern Novice',
        ownedTitles: const ['title_novice'],
        pledgeDates: const [],
        completedLessonIds: const [],
        urgesSurvived: 0,
        bossesDefeated: 0,
        chaserShieldUntilUtc: null,
        relapses: const [],
        journalScrolls: const [],
        ifThenSpells: IfThenSpell.defaults(nowUtc.toUtc()),
        customRewards: CustomReward.defaults(nowUtc.toUtc()),
        updatedAtUtc: nowUtc.toUtc(),
      );

  final int schemaVersion;
  final String themeId;
  final String heroName;
  final String whyQuitting;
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
  final String equippedTitle;
  final List<String> ownedTitles;
  final List<String> pledgeDates;
  final List<String> completedLessonIds;
  final int urgesSurvived;
  final int bossesDefeated;
  final DateTime? chaserShieldUntilUtc;
  final List<RelapseRecord> relapses;
  final List<MilestoneScroll> journalScrolls;
  final List<IfThenSpell> ifThenSpells;
  final List<CustomReward> customRewards;
  final DateTime updatedAtUtc;

  int get level => 1 + (xp ~/ 100);
  int get xpIntoLevel => xp % 100;

  String rankTitle({bool soloSystem = false}) {
    final l = level;
    if (soloSystem) {
      if (l >= 20) return 'Shadow Monarch';
      if (l >= 12) return 'S-Rank';
      if (l >= 8) return 'A-Rank';
      if (l >= 5) return 'B-Rank';
      if (l >= 3) return 'C-Rank';
      if (l >= 2) return 'D-Rank';
      return 'E-Rank';
    }
    if (l >= 20) return 'Sovereign';
    if (l >= 12) return 'Warden';
    if (l >= 8) return 'Vanguard';
    if (l >= 5) return 'Sentinel';
    if (l >= 2) return 'Seeker';
    return 'Novice';
  }

  Duration currentStreak(DateTime nowUtc) {
    final diff = nowUtc.toUtc().difference(startTimeUtc);
    return diff.isNegative ? Duration.zero : diff;
  }

  int currentDays(DateTime nowUtc) => currentStreak(nowUtc).inDays;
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
    if (activeRelapses.isEmpty) return dangerTime.split(' ').first;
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

  int nextMilestoneDay(DateTime nowUtc) {
    final d = currentDays(nowUtc);
    for (final m in kMilestoneScrollDays) {
      if (d < m) return m;
    }
    return 365;
  }

  bool hasPledgedToday(DateTime nowLocal) =>
      pledgeDates.contains(formatDateKey(nowLocal));

  bool isChaserShieldActive(DateTime nowUtc) =>
      chaserShieldUntilUtc != null && nowUtc.toUtc().isBefore(chaserShieldUntilUtc!);

  RecoveryState copyWith({
    String? themeId,
    String? heroName,
    String? whyQuitting,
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
    String? equippedTitle,
    List<String>? ownedTitles,
    List<String>? pledgeDates,
    List<String>? completedLessonIds,
    int? urgesSurvived,
    int? bossesDefeated,
    DateTime? chaserShieldUntilUtc,
    List<RelapseRecord>? relapses,
    List<MilestoneScroll>? journalScrolls,
    List<IfThenSpell>? ifThenSpells,
    List<CustomReward>? customRewards,
    DateTime? updatedAtUtc,
  }) =>
      RecoveryState(
        schemaVersion: 10,
        themeId: themeId ?? this.themeId,
        heroName: heroName ?? this.heroName,
        whyQuitting: whyQuitting ?? this.whyQuitting,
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
        equippedTitle: equippedTitle ?? this.equippedTitle,
        ownedTitles: ownedTitles ?? this.ownedTitles,
        pledgeDates: pledgeDates ?? this.pledgeDates,
        completedLessonIds: completedLessonIds ?? this.completedLessonIds,
        urgesSurvived: urgesSurvived ?? this.urgesSurvived,
        bossesDefeated: bossesDefeated ?? this.bossesDefeated,
        chaserShieldUntilUtc: chaserShieldUntilUtc ?? this.chaserShieldUntilUtc,
        relapses: relapses ?? this.relapses,
        journalScrolls: journalScrolls ?? this.journalScrolls,
        ifThenSpells: ifThenSpells ?? this.ifThenSpells,
        customRewards: customRewards ?? this.customRewards,
        updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      );

  Map<String, dynamic> toJson() => {
        'schemaVersion': 10,
        'themeId': themeId,
        'heroName': heroName,
        'whyQuitting': whyQuitting,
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
        'equippedTitle': equippedTitle,
        'ownedTitles': ownedTitles,
        'pledgeDates': pledgeDates,
        'completedLessonIds': completedLessonIds,
        'urgesSurvived': urgesSurvived,
        'bossesDefeated': bossesDefeated,
        'chaserShieldUntilUtc': chaserShieldUntilUtc?.toUtc().toIso8601String(),
        'relapses': relapses.map((e) => e.toJson()).toList(),
        'journalScrolls': journalScrolls.map((e) => e.toJson()).toList(),
        'ifThenSpells': ifThenSpells.map((e) => e.toJson()).toList(),
        'customRewards': customRewards.map((e) => e.toJson()).toList(),
        'updatedAtUtc': updatedAtUtc.toUtc().toIso8601String(),
      };

  factory RecoveryState.fromJson(Map<String, dynamic> json) {
    final nowUtc = DateTime.now().toUtc();
    final updated = DateTime.tryParse(json['updatedAtUtc'] as String? ?? '')?.toUtc() ?? nowUtc;
    final srcVer = (json['schemaVersion'] as num?)?.toInt() ?? 1;
    // Hard wipe of any legacy pre-v10 theme preference -> force 'retro_rpg'
    final rawTheme = srcVer < 10 ? 'retro_rpg' : (json['themeId'] as String? ?? 'retro_rpg');
    final rawSpells = json['ifThenSpells'] as List<dynamic>?;
    final rawRewards = json['customRewards'] as List<dynamic>?;

    return RecoveryState(
      schemaVersion: 10,
      themeId: rawTheme,
      heroName: (json['heroName'] ?? 'Lantern Hero').toString(),
      whyQuitting: (json['whyQuitting'] ?? 'Reclaim my focus, self-respect, and clear mind every day.').toString(),
      dangerTime: (json['dangerTime'] ?? kDangerTimes.first).toString(),
      setupCompleted: (json['setupCompleted'] ?? false) == true,
      startTimeUtc: DateTime.tryParse(json['startTimeUtc'] as String? ?? '')?.toUtc() ?? nowUtc,
      bestStreakSeconds: (json['bestStreakSeconds'] as num?)?.toInt() ?? 0,
      totalCleanDays: (json['totalCleanDays'] as num?)?.toInt() ?? 0,
      xp: (json['xp'] as num?)?.toInt() ?? 0,
      gold: (json['gold'] as num?)?.toInt() ?? 40,
      hp: ((json['hp'] as num?)?.toInt() ?? 100).clamp(0, 100),
      activePetId: json['activePetId'] as String? ?? 'pet_fox',
      ownedPets: (json['ownedPets'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const ['pet_fox'],
      equippedTitle: json['equippedTitle'] as String? ?? 'Lantern Novice',
      ownedTitles: (json['ownedTitles'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const ['title_novice'],
      pledgeDates: (json['pledgeDates'] as List<dynamic>? ?? const []).map((e) => e.toString()).toList(),
      completedLessonIds: (json['completedLessonIds'] as List<dynamic>? ?? const []).map((e) => e.toString()).toList(),
      urgesSurvived: (json['urgesSurvived'] as num?)?.toInt() ?? 0,
      bossesDefeated: (json['bossesDefeated'] as num?)?.toInt() ?? 0,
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
      updatedAtUtc: updated,
    );
  }
}
