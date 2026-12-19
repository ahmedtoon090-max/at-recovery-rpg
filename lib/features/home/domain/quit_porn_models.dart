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
  static const heroBannerBg = 'assets/theme/hero_banner_bg.png';
  static const battleArenaBg = 'assets/theme/battle_arena_bg.png';
  static const heroAvatar = 'assets/theme/hero_avatar.png';
  static const petFox = 'assets/theme/pet_fox.png';
  static const petOwl = 'assets/theme/pet_owl.png';
  static const petDragon = 'assets/theme/pet_dragon.png';
  static const bossMirage = 'assets/theme/boss_mirage.png';
  static const bossSlime = 'assets/theme/boss_slime.png';
  static const bossWraith = 'assets/theme/boss_wraith.png';
  static const lootChest = 'assets/theme/loot_chest.png';
}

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
  PixelPetDef(id: 'pet_fox', name: 'Ember Fox', asset: ThemeAssets.petFox, costGold: 0, tagline: 'Guards your focus through late nights'),
  PixelPetDef(id: 'pet_owl', name: 'Shield Owl', asset: ThemeAssets.petOwl, costGold: 80, tagline: 'Watchful sentinel against doomscrolling'),
  PixelPetDef(id: 'pet_dragon', name: 'Emerald Drake', asset: ThemeAssets.petDragon, costGold: 160, tagline: 'Born from unbroken clean streaks'),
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
    reframe: 'A peek is the trapdoor. Close the screen and keep your clarity.',
  ),
  UrgeBossDef(
    id: 'boss_slime',
    name: 'Void Slime King',
    subtitle: 'Boredom & Doomscroll Monarch',
    asset: ThemeAssets.bossSlime,
    whisper: '"Nothing feels exciting right now — scroll for a hit."',
    reframe: 'Boredom is your brain healing its dopamine baseline. Stand up and move.',
  ),
  UrgeBossDef(
    id: 'boss_wraith',
    name: 'Crimson Storm Wraith',
    subtitle: 'Stress & Chaser Specter',
    asset: ThemeAssets.bossWraith,
    whisper: '"Today was brutal — numb out for 5 minutes."',
    reframe: 'Stress needs breath and cold water, never a shame spiral.',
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
    required this.auraColor,
    required this.rings,
  });

  final int stage;
  final int minDays;
  final String name;
  final Color coreColor;
  final Color auraColor;
  final int rings;

  int get minDay => minDays;
  Color get ringColor => auraColor;
  String get subtitle => 'Unlocks at Day $minDays · $rings orbital ring${rings == 1 ? '' : 's'}';
}

const List<OrbStageDef> kOrbStages = [
  OrbStageDef(stage: 1, minDays: 0, name: 'Ember Spark', coreColor: Color(0xFFF5A623), auraColor: Color(0xFF432874), rings: 0),
  OrbStageDef(stage: 2, minDays: 3, name: 'First Light', coreColor: Color(0xFF2DD4BF), auraColor: Color(0xFF06B6D4), rings: 1),
  OrbStageDef(stage: 3, minDays: 7, name: 'Emerald Pulse', coreColor: Color(0xFF22C58B), auraColor: Color(0xFF10B981), rings: 1),
  OrbStageDef(stage: 4, minDays: 14, name: 'Sapphire Sphere', coreColor: Color(0xFF38BDF8), auraColor: Color(0xFF3B82F6), rings: 2),
  OrbStageDef(stage: 5, minDays: 30, name: 'Amethyst Core', coreColor: Color(0xFFC084FC), auraColor: Color(0xFF7C3AED), rings: 2),
  OrbStageDef(stage: 6, minDays: 60, name: 'Solar Halo', coreColor: Color(0xFFFFBE5D), auraColor: Color(0xFFF97316), rings: 3),
  OrbStageDef(stage: 7, minDays: 90, name: 'Celestial Sovereign', coreColor: Color(0xFF2EE59D), auraColor: Color(0xFFFFBE5D), rings: 3),
];

OrbStageDef orbStageForDays(int days) {
  var out = kOrbStages.first;
  for (final s in kOrbStages) {
    if (days >= s.minDays) out = s;
  }
  return out;
}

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

  String get context => contextDevice;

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
      milestoneDay != null ? 'Day $milestoneDay Milestone Scroll' : 'Daily Chronicle';
  String get hardestDifficulties => hardestMoments;
  String get whatWorked => whatHelped;
  String get messageToFutureSelf => futureMessage;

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

  String toMarkdown() => '''
### $title (${formatDateKey(createdAtUtc)}) — $mood
- **How I completed it:** $howCompleted
- **Hardest moments:** $hardestMoments
- **What actually helped:** $whatHelped
- **Message to future self:** $futureMessage
'''.trim();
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

  String get actionResponse => actionPlan;
  int get timesCast => casts;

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
        IfThenSpell(id: 'sp_night', triggerCue: 'Alone late at night', actionPlan: 'Dock phone outside bedroom & splash cold water', updatedAtUtc: nowUtc),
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

  CustomReward copyWith({int? claims, DateTime? updatedAtUtc, bool? isDeleted}) =>
      CustomReward(
        id: id,
        title: title,
        costGold: costGold,
        claims: claims ?? this.claims,
        updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
        isDeleted: isDeleted ?? this.isDeleted,
      );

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
        CustomReward(id: 'rw_coffee', title: 'Treat yourself to a favorite coffee', costGold: 50, updatedAtUtc: nowUtc),
        CustomReward(id: 'rw_game', title: '1 hour guilt-free gaming session', costGold: 90, updatedAtUtc: nowUtc),
      ];
}

class GuildHeroState {
  const GuildHeroState({
    this.schemaVersion = 9,
    this.themeId = 'retro_rpg_guild',
    required this.heroName,
    required this.whyQuitting,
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
    required this.urgesSurvived,
    required this.bossesDefeated,
    required this.chaserShieldUntilUtc,
    required this.relapses,
    required this.journalScrolls,
    required this.ifThenSpells,
    required this.customRewards,
    required this.updatedAtUtc,
  });

  factory GuildHeroState.initial(DateTime nowUtc) => GuildHeroState(
        schemaVersion: 9,
        themeId: 'retro_rpg_guild',
        heroName: 'Lantern Hero',
        whyQuitting: 'Reclaim my focus, self-respect, and clear mind every day.',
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
      if (l >= 12) return 'S-Rank Hunter';
      if (l >= 8) return 'A-Rank Hunter';
      if (l >= 5) return 'B-Rank Hunter';
      if (l >= 3) return 'C-Rank Hunter';
      if (l >= 2) return 'D-Rank Hunter';
      return 'E-Rank Hunter';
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
    if (activeRelapses.isEmpty) return 'No data yet';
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

  GuildHeroState copyWith({
    String? themeId,
    String? heroName,
    String? whyQuitting,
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
    int? urgesSurvived,
    int? bossesDefeated,
    DateTime? chaserShieldUntilUtc,
    List<RelapseRecord>? relapses,
    List<MilestoneScroll>? journalScrolls,
    List<IfThenSpell>? ifThenSpells,
    List<CustomReward>? customRewards,
    DateTime? updatedAtUtc,
  }) =>
      GuildHeroState(
        schemaVersion: 9,
        themeId: themeId ?? this.themeId,
        heroName: heroName ?? this.heroName,
        whyQuitting: whyQuitting ?? this.whyQuitting,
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
        'schemaVersion': 9,
        'themeId': themeId,
        'heroName': heroName,
        'whyQuitting': whyQuitting,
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
        'urgesSurvived': urgesSurvived,
        'bossesDefeated': bossesDefeated,
        'chaserShieldUntilUtc': chaserShieldUntilUtc?.toUtc().toIso8601String(),
        'relapses': relapses.map((e) => e.toJson()).toList(),
        'journalScrolls': journalScrolls.map((e) => e.toJson()).toList(),
        'ifThenSpells': ifThenSpells.map((e) => e.toJson()).toList(),
        'customRewards': customRewards.map((e) => e.toJson()).toList(),
        'updatedAtUtc': updatedAtUtc.toUtc().toIso8601String(),
      };

  factory GuildHeroState.fromJson(Map<String, dynamic> json) {
    final nowUtc = DateTime.now().toUtc();
    final updated = DateTime.tryParse(json['updatedAtUtc'] as String? ?? '')?.toUtc() ?? nowUtc;
    final srcVer = (json['schemaVersion'] as num?)?.toInt() ?? 1;
    // Hard wipe of any legacy pre-v9 theme preference -> force 'retro_rpg_guild' on upgrade
    final rawTheme = srcVer < 9 ? 'retro_rpg_guild' : (json['themeId'] as String? ?? 'retro_rpg_guild');
    final rawSpells = json['ifThenSpells'] as List<dynamic>?;
    final rawRewards = json['customRewards'] as List<dynamic>?;

    return GuildHeroState(
      schemaVersion: 9,
      themeId: rawTheme,
      heroName: (json['heroName'] ?? json['name'] ?? 'Lantern Hero').toString(),
      whyQuitting: (json['whyQuitting'] ?? 'Reclaim my focus, self-respect, and clear mind every day.').toString(),
      setupCompleted: (json['setupCompleted'] ?? json['welcomeCompleted'] ?? false) == true,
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

const List<({int day, String title, String detail})> kRewiringMilestones = [
  (day: 1, title: 'Decision Sealed', detail: 'Breaking the autopilot loop and choosing clarity.'),
  (day: 3, title: '72h Static Clears', detail: 'Acute dopamine restlessness peaks and begins to drop.'),
  (day: 7, title: 'Sharper Focus', detail: 'Brain fog lifts and everyday motivation returns.'),
  (day: 14, title: 'Energy Rising', detail: 'Sleep quality and prefrontal braking strengthen.'),
  (day: 30, title: 'Cue Loop Weakening', detail: 'Triggers fire less often and subside much faster.'),
  (day: 60, title: 'Emotional Calm', detail: 'Stress and boredom no longer demand cheap escape.'),
  (day: 90, title: 'Deep Rewiring', detail: 'New clean neural pathways consolidated into identity.'),
];
