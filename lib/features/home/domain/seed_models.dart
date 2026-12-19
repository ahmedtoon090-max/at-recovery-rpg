import 'dart:math' as math;

import '../../orb/orb_stages.dart';

String formatDateKey(DateTime dt) {
  final l = dt.toLocal();
  return '${l.year.toString().padLeft(4, '0')}-'
      '${l.month.toString().padLeft(2, '0')}-'
      '${l.day.toString().padLeft(2, '0')}';
}

const List<int> kMilestoneDays = [7, 14, 21, 30, 60, 90, 180, 365];

const List<String> kCommonTriggers = [
  'Late Night',
  'Boredom',
  'Stress',
  'Social Media',
  'Lonely',
  'Other',
];

class DailyHabit {
  const DailyHabit({
    required this.id,
    required this.title,
    this.lastCompletedDate,
    required this.updatedAtUtc,
    this.isDeleted = false,
  });

  final String id;
  final String title;
  final String? lastCompletedDate;
  final DateTime updatedAtUtc;
  final bool isDeleted;

  bool isDoneOn(DateTime nowLocal) => lastCompletedDate == formatDateKey(nowLocal);

  DailyHabit copyWith({
    String? title,
    String? lastCompletedDate,
    bool clearDate = false,
    DateTime? updatedAtUtc,
    bool? isDeleted,
  }) =>
      DailyHabit(
        id: id,
        title: title ?? this.title,
        lastCompletedDate: clearDate ? null : (lastCompletedDate ?? this.lastCompletedDate),
        updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
        isDeleted: isDeleted ?? this.isDeleted,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'lastCompletedDate': lastCompletedDate,
        'updatedAtUtc': updatedAtUtc.toUtc().toIso8601String(),
        'isDeleted': isDeleted,
      };

  factory DailyHabit.fromJson(Map<String, dynamic> json) => DailyHabit(
        id: json['id'] as String,
        title: json['title'] as String? ?? 'Daily Check-In',
        lastCompletedDate: json['lastCompletedDate'] as String?,
        updatedAtUtc: DateTime.parse(json['updatedAtUtc'] as String).toUtc(),
        isDeleted: json['isDeleted'] as bool? ?? false,
      );

  static List<DailyHabit> defaults(DateTime nowUtc) => [
        DailyHabit(id: 'h_bedroom', title: 'Keep phone out of bedroom', updatedAtUtc: nowUtc),
        DailyHabit(id: 'h_triggers', title: 'Avoid trigger apps & feeds', updatedAtUtc: nowUtc),
        DailyHabit(id: 'h_move', title: 'Move body or walk outside', updatedAtUtc: nowUtc),
        DailyHabit(id: 'h_evening', title: 'Calm evening check-in', updatedAtUtc: nowUtc),
      ];
}

class JournalEntry {
  const JournalEntry({
    required this.id,
    this.milestoneDay,
    required this.howCompleted,
    required this.hardestMoments,
    required this.whatWorked,
    required this.futureNote,
    required this.mood,
    required this.createdAtUtc,
    required this.updatedAtUtc,
    this.isDeleted = false,
  });

  final String id;
  final int? milestoneDay;
  final String howCompleted;
  final String hardestMoments;
  final String whatWorked;
  final String futureNote;
  /// 'Strong' | 'Steady' | 'Struggling'
  final String mood;
  final DateTime createdAtUtc;
  final DateTime updatedAtUtc;
  final bool isDeleted;

  String get title =>
      milestoneDay != null ? 'Day $milestoneDay Milestone' : 'Daily Note';

  JournalEntry copyWith({
    int? milestoneDay,
    String? howCompleted,
    String? hardestMoments,
    String? whatWorked,
    String? futureNote,
    String? mood,
    DateTime? updatedAtUtc,
    bool? isDeleted,
  }) =>
      JournalEntry(
        id: id,
        milestoneDay: milestoneDay ?? this.milestoneDay,
        howCompleted: howCompleted ?? this.howCompleted,
        hardestMoments: hardestMoments ?? this.hardestMoments,
        whatWorked: whatWorked ?? this.whatWorked,
        futureNote: futureNote ?? this.futureNote,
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
        'whatWorked': whatWorked,
        'futureNote': futureNote,
        'mood': mood,
        'createdAtUtc': createdAtUtc.toUtc().toIso8601String(),
        'updatedAtUtc': updatedAtUtc.toUtc().toIso8601String(),
        'isDeleted': isDeleted,
      };

  factory JournalEntry.fromJson(Map<String, dynamic> json) => JournalEntry(
        id: json['id'] as String,
        milestoneDay: (json['milestoneDay'] as num?)?.toInt(),
        howCompleted: json['howCompleted'] as String? ?? '',
        hardestMoments: json['hardestMoments'] as String? ?? '',
        whatWorked: json['whatWorked'] as String? ?? '',
        futureNote: json['futureNote'] as String? ?? '',
        mood: json['mood'] as String? ?? 'Steady',
        createdAtUtc: DateTime.parse(json['createdAtUtc'] as String).toUtc(),
        updatedAtUtc: DateTime.parse(json['updatedAtUtc'] as String).toUtc(),
        isDeleted: json['isDeleted'] as bool? ?? false,
      );

  String toMarkdown() => '''
### $title (${formatDateKey(createdAtUtc)}) — $mood
- **How I did it:** $howCompleted
- **Hardest moments:** $hardestMoments
- **What worked:** $whatWorked
${futureNote.isEmpty ? '' : '- **Note to future self:** $futureNote'}
'''.trim();
}

class RecoveryEvent {
  const RecoveryEvent({
    required this.id,
    required this.type,
    required this.trigger,
    required this.note,
    required this.timestampUtc,
    required this.updatedAtUtc,
    this.isDeleted = false,
  });

  final String id;
  /// 'urge_passed' | 'slip'
  final String type;
  final String trigger;
  final String note;
  final DateTime timestampUtc;
  final DateTime updatedAtUtc;
  final bool isDeleted;

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'trigger': trigger,
        'note': note,
        'timestampUtc': timestampUtc.toUtc().toIso8601String(),
        'updatedAtUtc': updatedAtUtc.toUtc().toIso8601String(),
        'isDeleted': isDeleted,
      };

  factory RecoveryEvent.fromJson(Map<String, dynamic> json) => RecoveryEvent(
        id: json['id'] as String,
        type: json['type'] as String? ?? 'urge_passed',
        trigger: json['trigger'] as String? ?? 'Other',
        note: json['note'] as String? ?? '',
        timestampUtc: DateTime.parse(json['timestampUtc'] as String).toUtc(),
        updatedAtUtc: DateTime.parse(json['updatedAtUtc'] as String).toUtc(),
        isDeleted: json['isDeleted'] as bool? ?? false,
      );
}

class SeedUserState {
  const SeedUserState({
    this.schemaVersion = 7,
    required this.name,
    required this.whyQuitting,
    required this.mainDangerTrigger,
    required this.welcomeCompleted,
    required this.startTimeUtc,
    required this.bestStreakSeconds,
    required this.totalCleanDays,
    required this.pledgeDates,
    required this.slipDates,
    required this.habits,
    required this.journalEntries,
    required this.events,
    required this.urgesDefeated,
    required this.extraGuardUntilUtc,
    required this.updatedAtUtc,
  });

  factory SeedUserState.initial(DateTime nowUtc) => SeedUserState(
        name: 'Friend',
        whyQuitting: 'Reclaim my focus, peace of mind, and self-respect.',
        mainDangerTrigger: 'Late Night',
        welcomeCompleted: false,
        startTimeUtc: nowUtc.toUtc(),
        bestStreakSeconds: 0,
        totalCleanDays: 0,
        pledgeDates: const [],
        slipDates: const [],
        habits: DailyHabit.defaults(nowUtc.toUtc()),
        journalEntries: const [],
        events: const [],
        urgesDefeated: 0,
        extraGuardUntilUtc: null,
        updatedAtUtc: nowUtc.toUtc(),
      );

  final int schemaVersion;
  final String name;
  final String whyQuitting;
  final String mainDangerTrigger;
  final bool welcomeCompleted;
  final DateTime startTimeUtc;
  final int bestStreakSeconds;
  final int totalCleanDays;
  final List<String> pledgeDates;
  final List<String> slipDates;
  final List<DailyHabit> habits;
  final List<JournalEntry> journalEntries;
  final List<RecoveryEvent> events;
  final int urgesDefeated;
  final DateTime? extraGuardUntilUtc;
  final DateTime updatedAtUtc;

  Duration currentStreak(DateTime nowUtc) {
    final diff = nowUtc.toUtc().difference(startTimeUtc);
    return diff.isNegative ? Duration.zero : diff;
  }

  int currentDays(DateTime nowUtc) => currentStreak(nowUtc).inDays;
  int effectiveBestSeconds(DateTime nowUtc) =>
      math.max(bestStreakSeconds, currentStreak(nowUtc).inSeconds);
  int effectiveBestDays(DateTime nowUtc) => effectiveBestSeconds(nowUtc) ~/ 86400;

  SeedOrbStage stageAt(DateTime nowUtc) => orbStageForDays(currentDays(nowUtc));

  int cleanPercent(DateTime nowUtc) {
    final clean = math.max(totalCleanDays, currentDays(nowUtc));
    final total = clean + slipDates.length;
    if (total == 0) return 100;
    return ((clean / total) * 100).round().clamp(0, 100);
  }

  /// Assumes ~45 minutes/day reclaimed from compulsive scrolling & recovery fog.
  double hoursSaved(DateTime nowUtc) {
    final clean = math.max(totalCleanDays, currentDays(nowUtc));
    return (clean * 45) / 60.0;
  }

  bool hasPledgedToday(DateTime nowLocal) =>
      pledgeDates.contains(formatDateKey(nowLocal));

  bool isExtraGuardActive(DateTime nowUtc) =>
      extraGuardUntilUtc != null && nowUtc.toUtc().isBefore(extraGuardUntilUtc!);

  List<DailyHabit> get activeHabits =>
      habits.where((h) => !h.isDeleted).toList(growable: false);

  List<JournalEntry> get activeJournal =>
      journalEntries.where((j) => !j.isDeleted).toList(growable: false);

  List<RecoveryEvent> get activeEvents =>
      events.where((e) => !e.isDeleted).toList(growable: false);

  SeedUserState copyWith({
    String? name,
    String? whyQuitting,
    String? mainDangerTrigger,
    bool? welcomeCompleted,
    DateTime? startTimeUtc,
    int? bestStreakSeconds,
    int? totalCleanDays,
    List<String>? pledgeDates,
    List<String>? slipDates,
    List<DailyHabit>? habits,
    List<JournalEntry>? journalEntries,
    List<RecoveryEvent>? events,
    int? urgesDefeated,
    DateTime? extraGuardUntilUtc,
    bool clearExtraGuard = false,
    DateTime? updatedAtUtc,
  }) =>
      SeedUserState(
        schemaVersion: 7,
        name: name ?? this.name,
        whyQuitting: whyQuitting ?? this.whyQuitting,
        mainDangerTrigger: mainDangerTrigger ?? this.mainDangerTrigger,
        welcomeCompleted: welcomeCompleted ?? this.welcomeCompleted,
        startTimeUtc: startTimeUtc ?? this.startTimeUtc,
        bestStreakSeconds: bestStreakSeconds ?? this.bestStreakSeconds,
        totalCleanDays: totalCleanDays ?? this.totalCleanDays,
        pledgeDates: pledgeDates ?? this.pledgeDates,
        slipDates: slipDates ?? this.slipDates,
        habits: habits ?? this.habits,
        journalEntries: journalEntries ?? this.journalEntries,
        events: events ?? this.events,
        urgesDefeated: urgesDefeated ?? this.urgesDefeated,
        extraGuardUntilUtc: clearExtraGuard
            ? null
            : (extraGuardUntilUtc ?? this.extraGuardUntilUtc),
        updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      );

  Map<String, dynamic> toJson() => {
        'schemaVersion': schemaVersion,
        'name': name,
        'whyQuitting': whyQuitting,
        'mainDangerTrigger': mainDangerTrigger,
        'welcomeCompleted': welcomeCompleted,
        'startTimeUtc': startTimeUtc.toUtc().toIso8601String(),
        'bestStreakSeconds': bestStreakSeconds,
        'totalCleanDays': totalCleanDays,
        'pledgeDates': pledgeDates,
        'slipDates': slipDates,
        'habits': habits.map((e) => e.toJson()).toList(),
        'journalEntries': journalEntries.map((e) => e.toJson()).toList(),
        'events': events.map((e) => e.toJson()).toList(),
        'urgesDefeated': urgesDefeated,
        'extraGuardUntilUtc': extraGuardUntilUtc?.toUtc().toIso8601String(),
        'updatedAtUtc': updatedAtUtc.toUtc().toIso8601String(),
      };

  factory SeedUserState.fromJson(Map<String, dynamic> json) {
    final nowUtc = DateTime.now().toUtc();
    final updated = DateTime.tryParse(json['updatedAtUtc'] as String? ?? '')?.toUtc() ?? nowUtc;
    final rawHabits = json['habits'] as List<dynamic>?;
    return SeedUserState(
      schemaVersion: (json['schemaVersion'] as num?)?.toInt() ?? 7,
      name: (json['name'] ?? json['lampbearerName'] ?? 'Friend').toString(),
      whyQuitting: (json['whyQuitting'] ??
              json['whyIStarted'] ??
              'Reclaim my focus, peace of mind, and self-respect.')
          .toString(),
      mainDangerTrigger: (json['mainDangerTrigger'] ?? 'Late Night').toString(),
      welcomeCompleted: (json['welcomeCompleted'] ?? json['prologueCompleted'] ?? false) == true,
      startTimeUtc: DateTime.tryParse(json['startTimeUtc'] as String? ?? '')?.toUtc() ?? nowUtc,
      bestStreakSeconds: (json['bestStreakSeconds'] as num?)?.toInt() ?? 0,
      totalCleanDays: (json['totalCleanDays'] as num?)?.toInt() ?? 0,
      pledgeDates: (json['pledgeDates'] as List<dynamic>? ?? const []).map((e) => e.toString()).toList(),
      slipDates: (json['slipDates'] as List<dynamic>? ?? const []).map((e) => e.toString()).toList(),
      habits: rawHabits == null || rawHabits.isEmpty
          ? DailyHabit.defaults(updated)
          : rawHabits.map((e) => DailyHabit.fromJson(Map<String, dynamic>.from(e as Map))).toList(),
      journalEntries: (json['journalEntries'] as List<dynamic>? ?? const [])
          .map((e) => JournalEntry.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      events: (json['events'] as List<dynamic>? ?? const [])
          .map((e) => RecoveryEvent.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      urgesDefeated: (json['urgesDefeated'] as num?)?.toInt() ?? 0,
      extraGuardUntilUtc: json['extraGuardUntilUtc'] == null
          ? null
          : DateTime.tryParse(json['extraGuardUntilUtc'] as String)?.toUtc(),
      updatedAtUtc: updated,
    );
  }
}

class RewiringMilestone {
  const RewiringMilestone({
    required this.day,
    required this.title,
    required this.detail,
  });

  final int day;
  final String title;
  final String detail;
}

const List<RewiringMilestone> kRewiringTimeline = [
  RewiringMilestone(day: 1, title: 'The Decision', detail: 'Interrupting the automatic loop and choosing clarity.'),
  RewiringMilestone(day: 3, title: 'Dopamine Spike Passes', detail: 'Acute 72-hour restlessness peaks and begins to settle.'),
  RewiringMilestone(day: 7, title: 'Clearer Focus', detail: 'Mental fog lifts; attention holds longer without chasing novelty.'),
  RewiringMilestone(day: 14, title: 'Energy Returning', detail: 'Sleep quality and natural daily drive steadily recover.'),
  RewiringMilestone(day: 30, title: 'Habit Loop Weakening', detail: 'Old cue-response triggers fire less often and fade faster.'),
  RewiringMilestone(day: 60, title: 'Emotional Stability', detail: 'Stress and boredom no longer automatically demand numbness.'),
  RewiringMilestone(day: 90, title: 'Deep Rewiring', detail: 'New neural pathways consolidated into calm everyday identity.'),
];
