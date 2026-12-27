import 'dart:math' as math;

import '../../home/domain/rpg_models.dart';

class TacticEffectiveness {
  const TacticEffectiveness({
    required this.tactic,
    required this.uses,
    required this.avgDrop,
    required this.winRatePct,
  });

  final String tactic;
  final int uses;
  final double avgDrop;
  final int winRatePct;
}

class MoodUrgeStat {
  const MoodUrgeStat({
    required this.mood,
    required this.count,
    required this.avgIntensity,
  });

  final String mood;
  final int count;
  final double avgIntensity;
}

class JitaiPrescription {
  const JitaiPrescription({
    required this.riskScore,
    required this.riskLabel,
    required this.headline,
    required this.reason,
    required this.recommendedTactic,
    required this.actionLabel,
    required this.actionKind,
  });

  final int riskScore;
  final String riskLabel;
  final String headline;
  final String reason;
  final String recommendedTactic;
  final String actionLabel;
  /// 'boss' | 'cbt' | 'audio' | 'pledge' | 'checkin' | 'urge_log'
  final String actionKind;
}

/// Peer-reviewed JITAI (Just-In-Time Adaptive Intervention) Engine.
/// Combines Nahum-Shani decision rules (hour, weekday, HALT, 72h Chaser Shield,
/// recent mood/urge intensity) with an adaptive per-tactic effectiveness
/// learner (bandit-style weighting from user's own before/after urge drops).
abstract final class JitaiEngine {
  static const List<String> kTrackedTactics = [
    'Boss Battle',
    'Cyclic Sighing',
    '90s Urge Surf',
    'DBT TIPP Reset',
    'Vision Crystal',
    'Behavioral Activation',
    '4-7-8 Breathing',
    'Play the Tape',
    'IF-THEN Spell',
    'Physical Reset',
    'CBT Reframe',
    'Calm Audio',
  ];

  static List<TacticEffectiveness> computeTacticEffectiveness(RpgHeroState hero) {
    final logs = hero.activeUrgeLogs;
    final byTactic = <String, List<UrgeMoodLog>>{};
    for (final l in logs) {
      byTactic.putIfAbsent(l.tacticUsed, () => []).add(l);
    }
    final out = <TacticEffectiveness>[];
    for (final entry in byTactic.entries) {
      final list = entry.value;
      final drops = list.map((e) => (e.intensityBefore - e.intensityAfter).toDouble());
      final avgDrop = drops.reduce((a, b) => a + b) / list.length;
      final wins = list.where((e) => e.defeated).length;
      out.add(TacticEffectiveness(
        tactic: entry.key,
        uses: list.length,
        avgDrop: avgDrop,
        winRatePct: ((wins / list.length) * 100).round(),
      ));
    }
    out.sort((a, b) {
      final scoreA = a.avgDrop * 10 + a.winRatePct * 0.2;
      final scoreB = b.avgDrop * 10 + b.winRatePct * 0.2;
      return scoreB.compareTo(scoreA);
    });
    return out;
  }

  static List<MoodUrgeStat> computeMoodStats(RpgHeroState hero) {
    final logs = hero.activeUrgeLogs;
    final byMood = <String, List<UrgeMoodLog>>{};
    for (final l in logs) {
      byMood.putIfAbsent(l.mood, () => []).add(l);
    }
    final out = byMood.entries.map((e) {
      final avg = e.value.map((x) => x.intensityBefore).reduce((a, b) => a + b) /
          e.value.length;
      return MoodUrgeStat(mood: e.key, count: e.value.length, avgIntensity: avg);
    }).toList()
      ..sort((a, b) => b.avgIntensity.compareTo(a.avgIntensity));
    return out;
  }

  /// Returns counts of urges + relapses bucketed into 4 time-of-day windows.
  static Map<String, int> timeWindowCounts(RpgHeroState hero) {
    final map = <String, int>{
      'Morning (5-11)': 0,
      'Afternoon (12-17)': 0,
      'Evening (18-21)': 0,
      'Late Night (22-4)': 0,
    };
    void addDt(DateTime utc) {
      final h = utc.toLocal().hour;
      if (h >= 5 && h <= 11) {
        map['Morning (5-11)'] = map['Morning (5-11)']! + 1;
      } else if (h >= 12 && h <= 17) {
        map['Afternoon (12-17)'] = map['Afternoon (12-17)']! + 1;
      } else if (h >= 18 && h <= 21) {
        map['Evening (18-21)'] = map['Evening (18-21)']! + 1;
      } else {
        map['Late Night (22-4)'] = map['Late Night (22-4)']! + 1;
      }
    }

    for (final u in hero.activeUrgeLogs) {
      addDt(u.timestampUtc);
    }
    for (final r in hero.activeRelapses) {
      addDt(r.timestampUtc);
    }
    return map;
  }

  static int computeAdaptiveRisk(RpgHeroState hero, DateTime nowUtc) {
    final local = nowUtc.toLocal();
    var score = hero.riskScore(nowUtc);

    // Recent urge intensity spike (within last 6 hours)
    final recentUrges = hero.activeUrgeLogs
        .where((u) => nowUtc.difference(u.timestampUtc).inHours.abs() <= 6)
        .toList();
    if (recentUrges.isNotEmpty) {
      final maxRecent = recentUrges.map((u) => u.intensityBefore).reduce(math.max);
      if (maxRecent >= 7) score += 16;
    }

    // Historical same-weekday pattern
    final sameWeekdayHits = hero.activeRelapses
        .where((r) => r.timestampUtc.toLocal().weekday == local.weekday)
        .length;
    if (sameWeekdayHits >= 2) score += 10;

    // Stimulus Control Fortress Perimeter Armor actively lowers baseline cue risk
    var armorDrop = 0;
    for (final def in kPerimeterDefenses) {
      if (hero.perimeterDefenses.contains(def.id)) armorDrop += def.riskDrop;
    }
    score -= armorDrop.clamp(0, 18);

    // Circadian + BDNF Bio-Rhythm Shield lowers physiological craving vulnerability
    score -= (hero.activeBioShieldToday(local).length * 4).clamp(0, 12);

    return score.clamp(5, 100);
  }

  /// Generates a personalized, actionable JITAI prescription right now.
  static JitaiPrescription prescribe(RpgHeroState hero, DateTime nowUtc) {
    final local = nowUtc.toLocal();
    final risk = computeAdaptiveRisk(hero, nowUtc);
    final riskLabel = risk >= 70
        ? 'HIGH ALERT'
        : risk >= 45
            ? 'ELEVATED'
            : 'STEADY';

    final tactics = computeTacticEffectiveness(hero);
    final bestTactic = tactics.isNotEmpty ? tactics.first : null;
    final halts = hero.activeHaltFlags(local);
    final chaser = hero.isChaserShieldActive(nowUtc);
    final pledged = hero.hasPledgedToday(local);
    final lateNight = local.hour >= 22 || local.hour <= 3;

    // 1. High-risk or Chaser Shield emergency
    if (risk >= 70 || chaser) {
      final chosen = bestTactic != null
          ? '${bestTactic.tactic} (avg -${bestTactic.avgDrop.toStringAsFixed(1)} urge drop)'
          : 'Active-Time Boss Battle + Physical Reset';
      return JitaiPrescription(
        riskScore: risk,
        riskLabel: riskLabel,
        headline: chaser ? 'Defend Your 72h Chaser Window' : 'Interrupt the High-Risk Window Now',
        reason: bestTactic != null
            ? 'Your data shows ${bestTactic.tactic} works best for you (${bestTactic.winRatePct}% win rate). Act before an urge peaks.'
            : 'Risk is $risk/100${halts.isNotEmpty ? ' (${halts.join(', ')})' : ''}. Stand up, put phone out of reach, or launch Boss Battle.',
        recommendedTactic: chosen,
        actionLabel: 'LAUNCH BOSS ARENA',
        actionKind: 'boss',
      );
    }

    // 2. Late-night fatigue + Tired HALT
    if (lateNight || halts.contains('Tired')) {
      return JitaiPrescription(
        riskScore: risk,
        riskLabel: riskLabel,
        headline: 'Prefrontal Fatigue Detected',
        reason: 'Willpower drops sharply when tired or late at night. Switch on Calm Audio and dock your phone outside the bedroom.',
        recommendedTactic: 'Calm Audio + Phone Out of Bedroom',
        actionLabel: 'OPEN CALM AUDIO',
        actionKind: 'audio',
      );
    }

    // 3. Stressed / Angry / Lonely HALT -> CBT Reframe & 5-4-3-2-1 Grounding
    if (halts.contains('Angry') || halts.contains('Lonely')) {
      return JitaiPrescription(
        riskScore: risk,
        riskLabel: riskLabel,
        headline: 'Defuse Emotional Trigger Early',
        reason: 'You flagged ${halts.join(' & ')}. Clinical ACT/CBT research shows reframing thoughts before cravings spike cuts relapse risk sharply.',
        recommendedTactic: 'CBT Thought Reframer + 5-4-3-2-1 Grounding',
        actionLabel: 'OPEN CBT & ACT FORGE',
        actionKind: 'cbt',
      );
    }

    // 4. Morning/Daytime Pledge not yet sealed
    if (!pledged) {
      return JitaiPrescription(
        riskScore: risk,
        riskLabel: riskLabel,
        headline: 'Seal Today\'s Clean Pledge',
        reason: 'Locking in your intention early drops daily urge risk by 10 points and builds your camp XP.',
        recommendedTactic: 'Daily Clean Pledge',
        actionLabel: 'SEAL PLEDGE NOW',
        actionKind: 'pledge',
      );
    }

    // 5. Weekly Clinical Check-in due (none in last 7 days)
    final recentCheck = hero.activeClinicalCheckIns
        .any((c) => nowUtc.difference(c.timestampUtc).inDays < 7);
    if (!recentCheck) {
      return JitaiPrescription(
        riskScore: risk,
        riskLabel: riskLabel,
        headline: 'Run Your Weekly Clinical Check-In',
        reason: 'Track your 6-question ICD-11 compulsion severity score weekly so the algorithm can measure real neural healing beyond day counts.',
        recommendedTactic: 'Weekly Clinical Severity Check-In',
        actionLabel: 'START CHECK-IN',
        actionKind: 'checkin',
      );
    }

    // 6. Steady state with learned tactic reinforcement
    return JitaiPrescription(
      riskScore: risk,
      riskLabel: riskLabel,
      headline: bestTactic != null
          ? 'Keep Your Top Tactic Ready: ${bestTactic.tactic}'
          : 'Camp Perimeter Steady',
      reason: bestTactic != null
          ? 'Based on ${hero.activeUrgeLogs.length} urge logs, ${bestTactic.tactic} drops your cravings by ${bestTactic.avgDrop.toStringAsFixed(1)} pts on average.'
          : 'Log any mild urge or mood shift so the JITAI algorithm learns which tactics work best for your brain.',
      recommendedTactic: bestTactic?.tactic ?? 'Log Mood & Urge Check-In',
      actionLabel: 'LOG MOOD / URGE',
      actionKind: 'urge_log',
    );
  }
}
