import 'dart:convert';
import 'dart:math' as math;

import 'package:http/http.dart' as http;

import '../../core/security/crypto_service.dart';
import '../home/domain/rpg_models.dart';

class SyncResult {
  const SyncResult({
    required this.success,
    required this.message,
    this.gistId,
    this.mergedState,
  });

  final bool success;
  final String message;
  final String? gistId;
  final RpgHeroState? mergedState;
}

class RpgSyncService {
  RpgSyncService({required this.crypto, http.Client? client})
      : _client = client ?? http.Client();

  final CryptoService crypto;
  final http.Client _client;
  static const _fileName = 'atp_rpg_v11.enc.json';

  static RpgHeroState mergeStates(RpgHeroState local, RpgHeroState remote) {
    final newer = local.updatedAtUtc.isAfter(remote.updatedAtUtc) ? local : remote;

    Map<String, T> mergeById<T>(
      List<T> a,
      List<T> b,
      String Function(T) idOf,
      DateTime Function(T) updatedOf,
    ) {
      final map = <String, T>{};
      for (final item in [...a, ...b]) {
        final id = idOf(item);
        final prev = map[id];
        if (prev == null || updatedOf(item).isAfter(updatedOf(prev))) {
          map[id] = item;
        }
      }
      return map;
    }

    final relapses = mergeById<RelapseRecord>(
      local.relapses,
      remote.relapses,
      (e) => e.id,
      (e) => e.updatedAtUtc,
    ).values.toList()
      ..sort((a, b) => b.timestampUtc.compareTo(a.timestampUtc));

    final scrolls = mergeById<MilestoneScroll>(
      local.journalScrolls,
      remote.journalScrolls,
      (e) => e.id,
      (e) => e.updatedAtUtc,
    ).values.toList()
      ..sort((a, b) => b.createdAtUtc.compareTo(a.createdAtUtc));

    final spells = mergeById<IfThenSpell>(
      local.ifThenSpells,
      remote.ifThenSpells,
      (e) => e.id,
      (e) => e.updatedAtUtc,
    ).values.toList();

    final rewards = mergeById<CustomReward>(
      local.customRewards,
      remote.customRewards,
      (e) => e.id,
      (e) => e.updatedAtUtc,
    ).values.toList();

    final urgeLogs = mergeById<UrgeMoodLog>(
      local.urgeLogs,
      remote.urgeLogs,
      (e) => e.id,
      (e) => e.updatedAtUtc,
    ).values.toList()
      ..sort((a, b) => b.timestampUtc.compareTo(a.timestampUtc));

    final checkIns = mergeById<ClinicalCheckIn>(
      local.clinicalCheckIns,
      remote.clinicalCheckIns,
      (e) => e.id,
      (e) => e.updatedAtUtc,
    ).values.toList()
      ..sort((a, b) => b.timestampUtc.compareTo(a.timestampUtc));

    final thoughts = mergeById<CbtThoughtRecord>(
      local.thoughtRecords,
      remote.thoughtRecords,
      (e) => e.id,
      (e) => e.updatedAtUtc,
    ).values.toList()
      ..sort((a, b) => b.timestampUtc.compareTo(a.timestampUtc));

    final bps = mergeById<BpsAssessment>(
      local.bpsAssessments,
      remote.bpsAssessments,
      (e) => e.id,
      (e) => e.updatedAtUtc,
    ).values.toList()
      ..sort((a, b) => b.timestampUtc.compareTo(a.timestampUtc));

    final abc = mergeById<AbcTriggerChain>(
      local.abcChains,
      remote.abcChains,
      (e) => e.id,
      (e) => e.updatedAtUtc,
    ).values.toList()
      ..sort((a, b) => b.timestampUtc.compareTo(a.timestampUtc));

    DateTime? latestShield = local.chaserShieldUntilUtc;
    if (remote.chaserShieldUntilUtc != null &&
        (latestShield == null || remote.chaserShieldUntilUtc!.isAfter(latestShield))) {
      latestShield = remote.chaserShieldUntilUtc;
    }

    DateTime? latestInn = local.innRestUntilUtc;
    if (remote.innRestUntilUtc != null &&
        (latestInn == null || remote.innRestUntilUtc!.isAfter(latestInn))) {
      latestInn = remote.innRestUntilUtc;
    }

    return newer.copyWith(
      bestStreakSeconds: math.max(local.bestStreakSeconds, remote.bestStreakSeconds),
      totalCleanDays: math.max(local.totalCleanDays, remote.totalCleanDays),
      xp: math.max(local.xp, remote.xp),
      gold: math.max(local.gold, remote.gold),
      urgesSurvived: math.max(local.urgesSurvived, remote.urgesSurvived),
      bossesDefeated: math.max(local.bossesDefeated, remote.bossesDefeated),
      extinctionReps: math.max(local.extinctionReps, remote.extinctionReps),
      tippResetsCompleted: math.max(local.tippResetsCompleted, remote.tippResetsCompleted),
      vagalSighSessions: math.max(local.vagalSighSessions, remote.vagalSighSessions),
      activationsCompleted: math.max(local.activationsCompleted, remote.activationsCompleted),
      weeklyRaidDamage: local.weeklyRaidWeekKey == remote.weeklyRaidWeekKey
          ? math.max(local.weeklyRaidDamage, remote.weeklyRaidDamage)
          : newer.weeklyRaidDamage,
      weeklyRaidClaimed: local.weeklyRaidWeekKey == remote.weeklyRaidWeekKey
          ? (local.weeklyRaidClaimed || remote.weeklyRaidClaimed)
          : newer.weeklyRaidClaimed,
      innRestUntilUtc: latestInn,
      perimeterDefenses: <String>{...local.perimeterDefenses, ...remote.perimeterDefenses}.toList(),
      ownedPets: <String>{...local.ownedPets, ...remote.ownedPets}.toList(),
      ownedGear: <String>{...local.ownedGear, ...remote.ownedGear}.toList(),
      pledgeDates: (<String>{...local.pledgeDates, ...remote.pledgeDates}.toList()..sort()),
      claimedMilestoneDays: (<int>{...local.claimedMilestoneDays, ...remote.claimedMilestoneDays}.toList()..sort()),
      completedLessonIds: <String>{...local.completedLessonIds, ...remote.completedLessonIds}.toList(),
      chaserShieldUntilUtc: latestShield,
      relapses: relapses,
      journalScrolls: scrolls,
      ifThenSpells: spells,
      customRewards: rewards,
      urgeLogs: urgeLogs,
      clinicalCheckIns: checkIns,
      bpsAssessments: bps,
      abcChains: abc,
      thoughtRecords: thoughts,
      actValues: <String>{...local.actValues, ...remote.actValues}.toList(),
      updatedAtUtc: DateTime.now().toUtc(),
    );
  }

  Future<String> encodeQrPairing({
    required String gistId,
    required String pat,
    required String passphrase,
  }) async {
    final inner = jsonEncode({'gistId': gistId, 'pat': pat});
    final enc = await crypto.encryptString(inner, passphrase);
    return 'ATP_V11:${base64UrlEncode(utf8.encode(enc))}';
  }

  Future<({String gistId, String pat})> decodeQrPairing({
    required String payload,
    required String passphrase,
  }) async {
    final trimmed = payload.trim();
    if (!trimmed.startsWith('ATP_V11:')) {
      throw const CryptoException('Invalid pairing payload.');
    }
    final b64 = trimmed.substring('ATP_V11:'.length);
    final enc = utf8.decode(base64Url.decode(b64));
    final clear = await crypto.decryptString(enc, passphrase);
    final map = jsonDecode(clear) as Map<String, dynamic>;
    return (
      gistId: (map['gistId'] ?? '').toString(),
      pat: (map['pat'] ?? '').toString(),
    );
  }

  Future<SyncResult> syncWithGitHubGist({
    required RpgHeroState localState,
    required String pat,
    required String passphrase,
    String? existingGistId,
  }) async {
    if (pat.trim().isEmpty || passphrase.trim().isEmpty) {
      return const SyncResult(
        success: false,
        message: 'Enter both your GitHub token and encryption passphrase.',
      );
    }

    final headers = {
      'Authorization': 'Bearer ${pat.trim()}',
      'Accept': 'application/vnd.github+json',
      'Content-Type': 'application/json',
      'User-Agent': 'ATP-Pomodoro-v11',
    };

    try {
      var merged = localState;
      var gistId = existingGistId?.trim();

      if (gistId != null && gistId.isNotEmpty) {
        final getRes = await _client.get(
          Uri.parse('https://api.github.com/gists/$gistId'),
          headers: headers,
        );
        if (getRes.statusCode == 200) {
          final body = jsonDecode(getRes.body) as Map<String, dynamic>;
          final files = body['files'] as Map<String, dynamic>? ?? {};
          final fileObj = files[_fileName] as Map<String, dynamic>?;
          final content = fileObj?['content'] as String?;
          if (content != null && content.isNotEmpty) {
            final clear = await crypto.decryptString(content, passphrase);
            final remote = RpgHeroState.fromJson(
              jsonDecode(clear) as Map<String, dynamic>,
            );
            merged = mergeStates(localState, remote);
          }
        } else if (getRes.statusCode == 404) {
          gistId = null;
        } else {
          return SyncResult(success: false, message: 'GitHub sync failed (${getRes.statusCode}).');
        }
      }

      final encrypted = await crypto.encryptString(
        jsonEncode(merged.toJson()),
        passphrase,
      );

      final payload = jsonEncode({
        'description': 'ATP Pomodoro Encrypted Backup (v11)',
        'public': false,
        'files': {
          _fileName: {'content': encrypted},
        },
      });

      final res = (gistId == null || gistId.isEmpty)
          ? await _client.post(Uri.parse('https://api.github.com/gists'), headers: headers, body: payload)
          : await _client.patch(Uri.parse('https://api.github.com/gists/$gistId'), headers: headers, body: payload);

      if (res.statusCode == 200 || res.statusCode == 201) {
        final decoded = jsonDecode(res.body) as Map<String, dynamic>;
        return SyncResult(
          success: true,
          message: 'Encrypted sync complete.',
          gistId: decoded['id'] as String? ?? gistId,
          mergedState: merged,
        );
      }
      return SyncResult(success: false, message: 'GitHub upload failed (${res.statusCode}).');
    } on CryptoException catch (e) {
      return SyncResult(success: false, message: e.message);
    } catch (e) {
      return SyncResult(success: false, message: 'Sync error: $e');
    }
  }

  static String buildAiContextMarkdown(RpgHeroState state, DateTime nowUtc) {
    final days = state.currentDays(nowUtc);
    final buf = StringBuffer()
      ..writeln('# ATP Pomodoro Recovery Context')
      ..writeln('- Hero: ${state.heroName} (Lvl ${state.level} ${state.heroClass.name})')
      ..writeln('- Camp Tier: ${state.campTierName(nowUtc)} | Pet: ${state.activePet.evolvedName(days)}')
      ..writeln('- Current Streak: $days days (${state.rewiringPercent(nowUtc)}% to Day 90), Best: ${state.effectiveBestDays(nowUtc)} days')
      ..writeln('- Clean Rate: ${state.cleanPercent(nowUtc)}%, Hours Saved: ${state.hoursReclaimed(nowUtc).toStringAsFixed(1)}h')
      ..writeln('- Risk Score: ${state.riskScore(nowUtc)}/100, Top Trigger: ${state.topRelapseTrigger()}, Danger Window: ${state.mostDangerousHourLabel()}')
      ..writeln('- Personal Vow: ${state.whyQuitting}')
      ..writeln()
      ..writeln('## Recent Relapses & Close Calls (${state.activeRelapses.length})');
    for (final r in state.activeRelapses.take(8)) {
      buf.writeln('- [${formatDateKey(r.timestampUtc)}] ${r.isFullRelapse ? 'Relapse' : 'Close Call'} (${r.contextDevice}), Triggers: ${r.triggers.join(", ")}, Note: ${r.note}');
    }
    buf
      ..writeln()
      ..writeln('## Milestone Journal Scrolls (${state.activeScrolls.length})');
    for (final s in state.activeScrolls.take(6)) {
      buf.writeln('- [${s.title}, ${s.mood}] Worked: ${s.whatHelped} | Lesson: ${s.howCompleted}');
    }
    return buf.toString();
  }

  static String offlineCoachReply(RpgHeroState state, String userMessage, DateTime nowUtc) {
    final q = userMessage.toLowerCase();
    final days = state.currentDays(nowUtc);
    final top = state.topRelapseTrigger();
    final spell = state.activeSpells.isNotEmpty
        ? 'IF ${state.activeSpells.first.triggerCue}, THEN ${state.activeSpells.first.actionPlan}'
        : 'Close the app, stand up, and splash cold water.';

    if (q.contains('urge') || q.contains('peek') || q.contains('tempt')) {
      return 'ACT Defusion Check (Day $days): Notice "I am having an urge." It is a 90-second brain wave, not an order. '
          'Your top pattern is "$top". Cast your counter-spell now: $spell. '
          'Remember your vow: "${state.whyQuitting}".';
    }
    if (q.contains('relapse') || q.contains('slip') || q.contains('shame')) {
      return 'Zero-Shame Camp Reset: Shame feeds the Chaser Effect. A slip is data, not defeat. You kept Level ${state.level}, your Gold, Pets, Gear, and Journal. '
          'Log the exact trigger in Relapse Recorder and defend the next 72 hours.';
    }
    if (q.contains('flatline') || q.contains('bored') || q.contains('tired')) {
      return 'Dopamine Recalibration (Day $days): Feeling flat or bored means receptors are healing from supernormal stimuli. '
          'Never test yourself with a peek. Take a 5-minute walk or play Deep Brown Noise in Calm Audio.';
    }
    return 'Steady Progress (Day $days, Risk ${state.riskScore(nowUtc)}/100): '
        'Guard against "$top" around ${state.mostDangerousHourLabel()}. '
        'Lock in tonight\'s plan: $spell. What moment feels trickiest today?';
  }

  Future<String> askByokLlm({
    required String baseUrl,
    required String apiKey,
    required String model,
    required RpgHeroState state,
    required String userMessage,
    required DateTime nowUtc,
  }) async {
    final uri = Uri.parse('${baseUrl.trim().replaceAll(RegExp(r'/$'), '')}/chat/completions');
    final res = await _client.post(
      uri,
      headers: {
        'Authorization': 'Bearer ${apiKey.trim()}',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'model': model.trim().isEmpty ? 'gpt-4o-mini' : model.trim(),
        'messages': [
          {
            'role': 'system',
            'content': 'You are a calm, evidence-based CBT/ACT porn-recovery coach. Be concise, zero-shame, and actionable.\n\n${buildAiContextMarkdown(state, nowUtc)}',
          },
          {'role': 'user', 'content': userMessage},
        ],
      }),
    );
    if (res.statusCode == 200) {
      final decoded = jsonDecode(res.body) as Map<String, dynamic>;
      final choices = decoded['choices'] as List<dynamic>? ?? const [];
      if (choices.isNotEmpty) {
        final msg = (choices.first as Map<String, dynamic>)['message'] as Map<String, dynamic>?;
        final content = msg?['content']?.toString().trim();
        if (content != null && content.isNotEmpty) return content;
      }
    }
    throw Exception('LLM returned ${res.statusCode}');
  }
}
