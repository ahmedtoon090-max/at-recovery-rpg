import 'dart:convert';
import 'dart:math' as math;

import 'package:http/http.dart' as http;

import '../../core/security/crypto_service.dart';
import '../home/domain/quit_porn_models.dart';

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
  final GuildHeroState? mergedState;
}

/// Encrypted GitHub Private Gist sync + 1-Tap QR Pairing + UUID entity merge.
class GuildSyncService {
  GuildSyncService({required this.crypto, http.Client? client})
      : _client = client ?? http.Client();

  final CryptoService crypto;
  final http.Client _client;
  static const _fileName = 'atp_guild_v9.enc.json';

  static GuildHeroState mergeStates(GuildHeroState local, GuildHeroState remote) {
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

    final pledges = <String>{...local.pledgeDates, ...remote.pledgeDates}.toList()..sort();
    final pets = <String>{...local.ownedPets, ...remote.ownedPets}.toList();
    final titles = <String>{...local.ownedTitles, ...remote.ownedTitles}.toList();

    DateTime? latestShield = local.chaserShieldUntilUtc;
    if (remote.chaserShieldUntilUtc != null &&
        (latestShield == null || remote.chaserShieldUntilUtc!.isAfter(latestShield))) {
      latestShield = remote.chaserShieldUntilUtc;
    }

    return newer.copyWith(
      bestStreakSeconds: math.max(local.bestStreakSeconds, remote.bestStreakSeconds),
      totalCleanDays: math.max(local.totalCleanDays, remote.totalCleanDays),
      xp: math.max(local.xp, remote.xp),
      gold: math.max(local.gold, remote.gold),
      urgesSurvived: math.max(local.urgesSurvived, remote.urgesSurvived),
      bossesDefeated: math.max(local.bossesDefeated, remote.bossesDefeated),
      ownedPets: pets,
      ownedTitles: titles,
      pledgeDates: pledges,
      chaserShieldUntilUtc: latestShield,
      relapses: relapses,
      journalScrolls: scrolls,
      ifThenSpells: spells,
      customRewards: rewards,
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
    return 'ATP_GUILD_V9:${base64UrlEncode(utf8.encode(enc))}';
  }

  Future<({String gistId, String pat})> decodeQrPairing({
    required String payload,
    required String passphrase,
  }) async {
    final trimmed = payload.trim();
    if (!trimmed.startsWith('ATP_GUILD_V9:')) {
      throw const CryptoException('Invalid pairing payload.');
    }
    final b64 = trimmed.substring('ATP_GUILD_V9:'.length);
    final enc = utf8.decode(base64Url.decode(b64));
    final clear = await crypto.decryptString(enc, passphrase);
    final map = jsonDecode(clear) as Map<String, dynamic>;
    return (
      gistId: (map['gistId'] ?? '').toString(),
      pat: (map['pat'] ?? '').toString(),
    );
  }

  Future<SyncResult> syncWithGitHubGist({
    required GuildHeroState localState,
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
      'User-Agent': 'ATP-Pomodoro-v9',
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
            final remote = GuildHeroState.fromJson(
              jsonDecode(clear) as Map<String, dynamic>,
            );
            merged = mergeStates(localState, remote);
          }
        } else if (getRes.statusCode == 404) {
          gistId = null;
        } else {
          return SyncResult(
            success: false,
            message: 'GitHub sync failed (${getRes.statusCode}).',
          );
        }
      }

      final encrypted = await crypto.encryptString(
        jsonEncode(merged.toJson()),
        passphrase,
      );

      final payload = jsonEncode({
        'description': 'ATP Pomodoro Encrypted Backup (v9)',
        'public': false,
        'files': {
          _fileName: {'content': encrypted},
        },
      });

      final res = (gistId == null || gistId.isEmpty)
          ? await _client.post(
              Uri.parse('https://api.github.com/gists'),
              headers: headers,
              body: payload,
            )
          : await _client.patch(
              Uri.parse('https://api.github.com/gists/$gistId'),
              headers: headers,
              body: payload,
            );

      if (res.statusCode == 200 || res.statusCode == 201) {
        final decoded = jsonDecode(res.body) as Map<String, dynamic>;
        final savedId = decoded['id'] as String? ?? gistId;
        return SyncResult(
          success: true,
          message: 'Encrypted sync complete.',
          gistId: savedId,
          mergedState: merged,
        );
      }
      return SyncResult(
        success: false,
        message: 'GitHub upload failed (${res.statusCode}).',
      );
    } on CryptoException catch (e) {
      return SyncResult(success: false, message: e.message);
    } catch (e) {
      return SyncResult(success: false, message: 'Sync error: $e');
    }
  }

  static String buildAiSummaryMarkdown(GuildHeroState state, DateTime nowUtc) {
    final days = state.currentDays(nowUtc);
    final buf = StringBuffer()
      ..writeln('# Recovery RPG Progress Summary (ATP Pomodoro)')
      ..writeln('- **Hero:** ${state.heroName} (Lvl ${state.level} ${state.rankTitle()})')
      ..writeln('- **Current Clean Streak:** $days days (Best: ${state.effectiveBestDays(nowUtc)} days)')
      ..writeln('- **Clean Rate:** ${state.cleanPercent(nowUtc)}% · **Hours Saved:** ${state.hoursReclaimed(nowUtc).toStringAsFixed(1)}h')
      ..writeln('- **Urges Survived:** ${state.urgesSurvived} · **Bosses Defeated:** ${state.bossesDefeated}')
      ..writeln('- **Top Trigger:** ${state.topRelapseTrigger()} · **Peak Risk Hour:** ${state.mostDangerousHourLabel()}')
      ..writeln('- **Why I Am Quitting:** ${state.whyQuitting}')
      ..writeln()
      ..writeln('## Recent Relapses & Close Calls (${state.activeRelapses.length})');
    for (final r in state.activeRelapses.take(8)) {
      final kind = r.isFullRelapse ? 'Relapse' : 'Close Call';
      buf.writeln('- [${formatDateKey(r.timestampUtc)}] **$kind** (${r.context}) · Triggers: ${r.triggers.join(", ")} · Note: ${r.note}');
    }
    buf
      ..writeln()
      ..writeln('## Milestone Journal Scrolls (${state.activeScrolls.length})');
    for (final s in state.activeScrolls.take(6)) {
      final tag = s.milestoneDay != null ? 'Day ${s.milestoneDay} Scroll' : 'Daily Scroll';
      buf.writeln('- [$tag · ${s.mood}] ${s.whatWorked.isNotEmpty ? s.whatWorked : s.howCompleted}');
    }
    return buf.toString();
  }
}
