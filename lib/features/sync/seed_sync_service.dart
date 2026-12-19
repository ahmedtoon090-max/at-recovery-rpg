import 'dart:convert';
import 'dart:math' as math;

import 'package:http/http.dart' as http;

import '../../core/security/app_lock_service.dart';
import '../../core/security/crypto_service.dart';
import '../home/domain/seed_models.dart';

/// Deterministic UUID entity-level merger & PBKDF2 + AES-256-GCM Encrypted
/// GitHub Private Gist Sync with 1-tap QR Device Pairing.
class SeedSyncService {
  const SeedSyncService({
    required this._vault,
    required this._crypto,
    required this._http,
  });

  static const _gistFilename = 'atp_seed_sync.enc.json';

  final SecretVault _vault;
  final CryptoService _crypto;
  final http.Client _http;

  /// Safe UUID entity-level merge combining Android, Windows & Web edits without loss.
  static SeedUserState mergeStates(SeedUserState local, SeedUserState remote) {
    final primary = remote.updatedAtUtc.isAfter(local.updatedAtUtc) ? remote : local;

    final habitMap = <String, DailyHabit>{for (final h in local.habits) h.id: h};
    for (final h in remote.habits) {
      final prev = habitMap[h.id];
      if (prev == null || h.updatedAtUtc.isAfter(prev.updatedAtUtc)) {
        habitMap[h.id] = h;
      }
    }

    final journalMap = <String, JournalEntry>{
      for (final j in local.journalEntries) j.id: j,
    };
    for (final j in remote.journalEntries) {
      final prev = journalMap[j.id];
      if (prev == null || j.updatedAtUtc.isAfter(prev.updatedAtUtc)) {
        journalMap[j.id] = j;
      }
    }
    final mergedJournal = journalMap.values.toList()
      ..sort((a, b) => b.createdAtUtc.compareTo(a.createdAtUtc));

    final eventMap = <String, RecoveryEvent>{for (final e in local.events) e.id: e};
    for (final e in remote.events) {
      final prev = eventMap[e.id];
      if (prev == null || e.updatedAtUtc.isAfter(prev.updatedAtUtc)) {
        eventMap[e.id] = e;
      }
    }
    final mergedEvents = eventMap.values.toList()
      ..sort((a, b) => b.timestampUtc.compareTo(a.timestampUtc));

    return SeedUserState(
      schemaVersion: 7,
      name: primary.name,
      whyQuitting: primary.whyQuitting,
      mainDangerTrigger: primary.mainDangerTrigger,
      welcomeCompleted: local.welcomeCompleted || remote.welcomeCompleted,
      startTimeUtc: primary.startTimeUtc,
      bestStreakSeconds: math.max(local.bestStreakSeconds, remote.bestStreakSeconds),
      totalCleanDays: math.max(local.totalCleanDays, remote.totalCleanDays),
      pledgeDates: {...local.pledgeDates, ...remote.pledgeDates}.toList()..sort(),
      slipDates: {...local.slipDates, ...remote.slipDates}.toList()..sort(),
      habits: habitMap.values.toList(),
      journalEntries: mergedJournal,
      events: mergedEvents,
      urgesDefeated: math.max(local.urgesDefeated, remote.urgesDefeated),
      extraGuardUntilUtc: primary.extraGuardUntilUtc,
      updatedAtUtc: primary.updatedAtUtc,
    );
  }

  Future<bool> isConfigured() async {
    final pat = await _vault.read(SecretKeys.githubPat);
    final pass = await _vault.read(SecretKeys.syncPassphrase);
    return (pat ?? '').isNotEmpty && (pass ?? '').isNotEmpty;
  }

  Future<({SeedUserState merged, String gistId})> syncWithGist(SeedUserState local) async {
    final pat = (await _vault.read(SecretKeys.githubPat) ?? '').trim();
    final pass = (await _vault.read(SecretKeys.syncPassphrase) ?? '').trim();
    if (pat.isEmpty || pass.isEmpty) {
      throw const FormatException('Configure a GitHub PAT and sync passphrase first.');
    }
    var gistId = (await _vault.read(SecretKeys.githubGistId) ?? '').trim();
    final headers = {
      'Authorization': 'Bearer $pat',
      'Accept': 'application/vnd.github+json',
      'Content-Type': 'application/json',
    };

    var merged = local;
    if (gistId.isEmpty) {
      final listRes = await _http.get(Uri.parse('https://api.github.com/gists'), headers: headers);
      if (listRes.statusCode == 200) {
        final list = jsonDecode(listRes.body) as List<dynamic>;
        for (final item in list) {
          final files = (item as Map)['files'] as Map<String, dynamic>?;
          if (files != null && files.containsKey(_gistFilename)) {
            gistId = item['id'] as String;
            break;
          }
        }
      }
    }

    if (gistId.isNotEmpty) {
      final getRes = await _http.get(
        Uri.parse('https://api.github.com/gists/$gistId'),
        headers: headers,
      );
      if (getRes.statusCode == 200) {
        final body = jsonDecode(getRes.body) as Map<String, dynamic>;
        final files = body['files'] as Map<String, dynamic>?;
        final content = (files?[_gistFilename] as Map<String, dynamic>?)?['content'] as String?;
        if (content != null && content.trim().isNotEmpty) {
          final plain = await _crypto.decryptString(content.trim(), pass);
          final remote = SeedUserState.fromJson(jsonDecode(plain) as Map<String, dynamic>);
          merged = mergeStates(local, remote);
        }
      }
    }

    final encrypted = await _crypto.encryptString(jsonEncode(merged.toJson()), pass);
    if (gistId.isEmpty) {
      final createRes = await _http.post(
        Uri.parse('https://api.github.com/gists'),
        headers: headers,
        body: jsonEncode({
          'description': 'ATP Pomodoro encrypted sync',
          'public': false,
          'files': {_gistFilename: {'content': encrypted}},
        }),
      );
      if (createRes.statusCode < 200 || createRes.statusCode >= 300) {
        throw Exception('GitHub Gist create failed (${createRes.statusCode})');
      }
      gistId = (jsonDecode(createRes.body) as Map<String, dynamic>)['id'] as String;
    } else {
      final patchRes = await _http.patch(
        Uri.parse('https://api.github.com/gists/$gistId'),
        headers: headers,
        body: jsonEncode({
          'files': {_gistFilename: {'content': encrypted}},
        }),
      );
      if (patchRes.statusCode < 200 || patchRes.statusCode >= 300) {
        throw Exception('GitHub Gist update failed (${patchRes.statusCode})');
      }
    }

    await _vault.write(SecretKeys.githubGistId, gistId);
    return (merged: merged, gistId: gistId);
  }

  Future<String> createQrPairingPayload() async {
    final pat = (await _vault.read(SecretKeys.githubPat) ?? '').trim();
    final pass = (await _vault.read(SecretKeys.syncPassphrase) ?? '').trim();
    final gistId = (await _vault.read(SecretKeys.githubGistId) ?? '').trim();
    if (pat.isEmpty || pass.isEmpty) {
      throw const FormatException('Save your GitHub PAT and passphrase first.');
    }
    final inner = jsonEncode({'pat': pat, 'gistId': gistId});
    final enc = await _crypto.encryptString(inner, pass);
    return 'ATP_SEED_PAIR:${base64UrlEncode(utf8.encode(enc))}';
  }

  Future<void> applyQrPairingPayload(String raw, String passphrase) async {
    final trimmed = raw.trim();
    if (!trimmed.startsWith('ATP_SEED_PAIR:')) {
      throw const FormatException('Invalid ATP Pomodoro pairing code.');
    }
    final decoded = utf8.decode(base64Url.decode(trimmed.substring('ATP_SEED_PAIR:'.length)));
    final plain = await _crypto.decryptString(decoded, passphrase.trim());
    final map = jsonDecode(plain) as Map<String, dynamic>;
    final pat = (map['pat'] as String? ?? '').trim();
    final gistId = (map['gistId'] as String? ?? '').trim();
    if (pat.isEmpty) throw const FormatException('Pairing payload missing token.');
    await _vault.write(SecretKeys.githubPat, pat);
    await _vault.write(SecretKeys.syncPassphrase, passphrase.trim());
    if (gistId.isNotEmpty) await _vault.write(SecretKeys.githubGistId, gistId);
  }

  static String buildAiSummaryMarkdown(SeedUserState s, DateTime nowUtc) {
    final triggerCounts = <String, int>{};
    for (final e in s.activeEvents) {
      triggerCounts[e.trigger] = (triggerCounts[e.trigger] ?? 0) + 1;
    }
    final top = triggerCounts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final stage = s.stageAt(nowUtc);
    final entries = s.activeJournal.take(5).map((e) => e.toMarkdown()).join('\n\n');
    return '''# ATP Recovery Summary (${formatDateKey(nowUtc)})
- **Name:** ${s.name}
- **Current Streak:** ${s.currentDays(nowUtc)} days (Stage ${stage.stageNumber}: ${stage.name})
- **Best Streak:** ${s.effectiveBestDays(nowUtc)} days | **Clean %:** ${s.cleanPercent(nowUtc)}% | **Hours Saved:** ${s.hoursSaved(nowUtc).toStringAsFixed(1)}h
- **Urges Passed:** ${s.urgesDefeated} | **72h Extra Guard:** ${s.isExtraGuardActive(nowUtc) ? 'Active' : 'Off'}
- **Top Triggers:** ${top.isEmpty ? s.mainDangerTrigger : top.take(4).map((e) => '${e.key} (${e.value})').join(', ')}
- **Why I'm Quitting:** ${s.whyQuitting}

## Recent Journal Entries
${entries.isEmpty ? '_No journal entries yet._' : entries}
''';
  }
}
