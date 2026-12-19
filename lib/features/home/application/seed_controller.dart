import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

import '../../../core/audio/calm_audio_service.dart';
import '../../../core/platform/platform_bootstrap.dart';
import '../../../core/security/app_lock_service.dart';
import '../../../core/security/crypto_service.dart';
import '../../../core/storage/recovery_storage.dart';
import '../../sync/seed_sync_service.dart';
import '../domain/seed_models.dart';

final clockProvider = Provider<Clock>((ref) => const Clock());
final uuidProvider = Provider<Uuid>((ref) => const Uuid());
final storageProvider = Provider<RecoveryStorage>(
  (ref) => throw UnimplementedError('Override storageProvider in main()'),
);
final vaultProvider = Provider<SecretVault>(
  (ref) => throw UnimplementedError('Override vaultProvider in main()'),
);
final httpClientProvider = Provider<http.Client>((ref) {
  final c = http.Client();
  ref.onDispose(c.close);
  return c;
});
final cryptoServiceProvider = Provider<CryptoService>((ref) => CryptoService());
final appLockServiceProvider = Provider<AppLockService>(
  (ref) => AppLockService(
    vault: ref.watch(vaultProvider),
    crypto: ref.watch(cryptoServiceProvider),
  ),
);
final calmAudioProvider = Provider<CalmAudioService>((ref) {
  final s = CalmAudioService();
  ref.onDispose(s.dispose);
  return s;
});
final syncServiceProvider = Provider<SeedSyncService>(
  (ref) => SeedSyncService(
    vault: ref.watch(vaultProvider),
    crypto: ref.watch(cryptoServiceProvider),
    http: ref.watch(httpClientProvider),
  ),
);
final liveClockProvider = StreamProvider.autoDispose<DateTime>((ref) async* {
  final clock = ref.watch(clockProvider);
  yield clock.now().toUtc();
  yield* Stream<DateTime>.periodic(
    const Duration(seconds: 1),
    (_) => clock.now().toUtc(),
  );
});

enum SyncUiStatus { idle, syncing, synced, error }

class SeedAppState {
  const SeedAppState({
    required this.user,
    required this.discreetMode,
    required this.isLocked,
    required this.hasPin,
    required this.biometricsEnabled,
    required this.syncStatus,
    this.syncNote,
  });

  final SeedUserState user;
  final bool discreetMode;
  final bool isLocked;
  final bool hasPin;
  final bool biometricsEnabled;
  final SyncUiStatus syncStatus;
  final String? syncNote;

  SeedAppState copyWith({
    SeedUserState? user,
    bool? discreetMode,
    bool? isLocked,
    bool? hasPin,
    bool? biometricsEnabled,
    SyncUiStatus? syncStatus,
    String? syncNote,
  }) =>
      SeedAppState(
        user: user ?? this.user,
        discreetMode: discreetMode ?? this.discreetMode,
        isLocked: isLocked ?? this.isLocked,
        hasPin: hasPin ?? this.hasPin,
        biometricsEnabled: biometricsEnabled ?? this.biometricsEnabled,
        syncStatus: syncStatus ?? this.syncStatus,
        syncNote: syncNote ?? this.syncNote,
      );
}

class SeedController extends AsyncNotifier<SeedAppState> {
  static const _discreetKey = 'discreet_mode';

  RecoveryStorage get _storage => ref.read(storageProvider);
  AppLockService get _lock => ref.read(appLockServiceProvider);
  SeedSyncService get _sync => ref.read(syncServiceProvider);

  @override
  Future<SeedAppState> build() async {
    final nowUtc = ref.read(clockProvider).now().toUtc();
    var user = await _storage.loadUserState();
    if (user == null) {
      user = SeedUserState.initial(nowUtc);
      await _storage.saveUserState(user);
    }
    final discreet = (await _storage.getMeta(_discreetKey)) == 'true';
    final hasPin = await _lock.hasPinConfigured();
    final bio = await _lock.isBiometricsEnabled();
    unawaited(PlatformBootstrap.setDiscreetWindowTitle(discreet));

    final initial = SeedAppState(
      user: user,
      discreetMode: discreet,
      isLocked: hasPin,
      hasPin: hasPin,
      biometricsEnabled: bio,
      syncStatus: SyncUiStatus.idle,
    );
    unawaited(_autoSyncIfReady(initial));
    return initial;
  }

  Future<void> _autoSyncIfReady(SeedAppState cur) async {
    if (await _sync.isConfigured()) {
      await syncNow(overrideState: cur);
    }
  }

  Future<void> _commit(SeedUserState nextUser, {bool sync = true}) async {
    final cur = state.value;
    if (cur == null) return;
    await _storage.saveUserState(nextUser);
    if (!ref.mounted) return;
    final updated = cur.copyWith(user: nextUser);
    state = AsyncData(updated);
    if (sync) unawaited(_autoSyncIfReady(updated));
  }

  Future<void> completeWelcome({
    required String name,
    required String whyQuitting,
    required String mainTrigger,
  }) async {
    final cur = state.value;
    if (cur == null) return;
    final now = ref.read(clockProvider).now().toUtc();
    await _commit(
      cur.user.copyWith(
        name: name.trim().isEmpty ? 'Friend' : name.trim(),
        whyQuitting: whyQuitting.trim().isEmpty
            ? cur.user.whyQuitting
            : whyQuitting.trim(),
        mainDangerTrigger: mainTrigger,
        welcomeCompleted: true,
        updatedAtUtc: now,
      ),
    );
  }

  Future<bool> pledgeToday() async {
    final cur = state.value;
    if (cur == null) return false;
    final nowUtc = ref.read(clockProvider).now().toUtc();
    final today = formatDateKey(nowUtc);
    if (cur.user.pledgeDates.contains(today)) return false;
    await _commit(
      cur.user.copyWith(
        pledgeDates: [...cur.user.pledgeDates, today],
        bestStreakSeconds: cur.user.effectiveBestSeconds(nowUtc),
        totalCleanDays: math.max(cur.user.totalCleanDays, cur.user.currentDays(nowUtc) + 1),
        updatedAtUtc: nowUtc,
      ),
    );
    return true;
  }

  Future<void> toggleHabit(String habitId) async {
    final cur = state.value;
    if (cur == null) return;
    final nowUtc = ref.read(clockProvider).now().toUtc();
    final today = formatDateKey(nowUtc);
    final next = cur.user.habits.map((h) {
      if (h.id != habitId) return h;
      final done = h.lastCompletedDate == today;
      return h.copyWith(
        lastCompletedDate: done ? null : today,
        clearDate: done,
        updatedAtUtc: nowUtc,
      );
    }).toList();
    await _commit(cur.user.copyWith(habits: next, updatedAtUtc: nowUtc));
  }

  Future<void> addHabit(String title) async {
    final cur = state.value;
    if (cur == null || title.trim().isEmpty) return;
    final nowUtc = ref.read(clockProvider).now().toUtc();
    final item = DailyHabit(
      id: ref.read(uuidProvider).v4(),
      title: title.trim(),
      updatedAtUtc: nowUtc,
    );
    await _commit(
      cur.user.copyWith(habits: [...cur.user.habits, item], updatedAtUtc: nowUtc),
    );
  }

  Future<void> deleteHabit(String habitId) async {
    final cur = state.value;
    if (cur == null) return;
    final nowUtc = ref.read(clockProvider).now().toUtc();
    final next = cur.user.habits
        .map((h) => h.id == habitId ? h.copyWith(isDeleted: true, updatedAtUtc: nowUtc) : h)
        .toList();
    await _commit(cur.user.copyWith(habits: next, updatedAtUtc: nowUtc));
  }

  Future<void> recordUrgePassed({
    String trigger = 'Urge Wave',
    String note = 'Completed 3-step urge crusher.',
  }) async {
    final cur = state.value;
    if (cur == null) return;
    final nowUtc = ref.read(clockProvider).now().toUtc();
    final ev = RecoveryEvent(
      id: ref.read(uuidProvider).v4(),
      type: 'urge_passed',
      trigger: trigger,
      note: note,
      timestampUtc: nowUtc,
      updatedAtUtc: nowUtc,
    );
    await _commit(
      cur.user.copyWith(
        urgesDefeated: cur.user.urgesDefeated + 1,
        events: [ev, ...cur.user.events],
        updatedAtUtc: nowUtc,
      ),
    );
  }

  Future<void> saveJournalEntry({
    int? milestoneDay,
    required String howCompleted,
    required String hardestMoments,
    required String whatWorked,
    required String futureNote,
    required String mood,
  }) async {
    final cur = state.value;
    if (cur == null) return;
    final nowUtc = ref.read(clockProvider).now().toUtc();
    final entry = JournalEntry(
      id: ref.read(uuidProvider).v4(),
      milestoneDay: milestoneDay,
      howCompleted: howCompleted.trim(),
      hardestMoments: hardestMoments.trim(),
      whatWorked: whatWorked.trim(),
      futureNote: futureNote.trim(),
      mood: mood,
      createdAtUtc: nowUtc,
      updatedAtUtc: nowUtc,
    );
    await _commit(
      cur.user.copyWith(
        journalEntries: [entry, ...cur.user.journalEntries],
        updatedAtUtc: nowUtc,
      ),
    );
  }

  Future<void> deleteJournalEntry(String entryId) async {
    final cur = state.value;
    if (cur == null) return;
    final nowUtc = ref.read(clockProvider).now().toUtc();
    final next = cur.user.journalEntries
        .map((j) => j.id == entryId ? j.copyWith(isDeleted: true, updatedAtUtc: nowUtc) : j)
        .toList();
    await _commit(cur.user.copyWith(journalEntries: next, updatedAtUtc: nowUtc));
  }

  /// Zero-Shame Relapse Reset: resets ONLY the active streak timer & orb to Stage 1,
  /// permanently preserving Best Streak, Clean %, Hours Saved, and all Journal entries,
  /// while enabling a calm 72-Hour Extra Guard pill.
  Future<void> resetStreakZeroShame({
    required String trigger,
    String note = '',
  }) async {
    final cur = state.value;
    if (cur == null) return;
    final nowUtc = ref.read(clockProvider).now().toUtc();
    final today = formatDateKey(nowUtc);
    final elapsedSecs = cur.user.currentStreak(nowUtc).inSeconds;
    final nextBest = math.max(cur.user.bestStreakSeconds, elapsedSecs);
    final nextCleanTotal = math.max(cur.user.totalCleanDays, cur.user.totalCleanDays + cur.user.currentDays(nowUtc));
    final ev = RecoveryEvent(
      id: ref.read(uuidProvider).v4(),
      type: 'slip',
      trigger: trigger,
      note: note.trim(),
      timestampUtc: nowUtc,
      updatedAtUtc: nowUtc,
    );
    final slips = cur.user.slipDates.contains(today)
        ? cur.user.slipDates
        : [...cur.user.slipDates, today];

    await _commit(
      cur.user.copyWith(
        startTimeUtc: nowUtc,
        bestStreakSeconds: nextBest,
        totalCleanDays: nextCleanTotal,
        slipDates: slips,
        events: [ev, ...cur.user.events],
        extraGuardUntilUtc: nowUtc.add(const Duration(hours: 72)),
        updatedAtUtc: nowUtc,
      ),
    );
  }

  Future<void> updateWhyQuitting(String why) async {
    final cur = state.value;
    if (cur == null || why.trim().isEmpty) return;
    final nowUtc = ref.read(clockProvider).now().toUtc();
    await _commit(cur.user.copyWith(whyQuitting: why.trim(), updatedAtUtc: nowUtc));
  }

  Future<void> toggleDiscreetMode() async {
    final cur = state.value;
    if (cur == null) return;
    final next = !cur.discreetMode;
    await _storage.setMeta(_discreetKey, next ? 'true' : 'false');
    await PlatformBootstrap.setDiscreetWindowTitle(next);
    if (!ref.mounted) return;
    state = AsyncData(cur.copyWith(discreetMode: next));
  }

  Future<void> configurePin(String pin) async {
    await _lock.setPin(pin);
    final cur = state.value;
    if (cur != null && ref.mounted) {
      state = AsyncData(cur.copyWith(hasPin: true));
    }
  }

  Future<void> disablePin() async {
    await _lock.clearPin();
    final cur = state.value;
    if (cur != null && ref.mounted) {
      state = AsyncData(cur.copyWith(hasPin: false, isLocked: false));
    }
  }

  Future<bool> unlockWithPin(String pin) async {
    final ok = await _lock.verifyPin(pin);
    final cur = state.value;
    if (ok && cur != null && ref.mounted) {
      state = AsyncData(cur.copyWith(isLocked: false));
    }
    return ok;
  }

  Future<bool> unlockWithBiometrics() async {
    final ok = await _lock.authenticateWithBiometrics();
    final cur = state.value;
    if (ok && cur != null && ref.mounted) {
      state = AsyncData(cur.copyWith(isLocked: false));
    }
    return ok;
  }

  Future<void> setBiometrics(bool enabled) async {
    await _lock.setBiometricsEnabled(enabled);
    final cur = state.value;
    if (cur != null && ref.mounted) {
      state = AsyncData(cur.copyWith(biometricsEnabled: enabled));
    }
  }

  Future<void> syncNow({SeedAppState? overrideState}) async {
    final cur = overrideState ?? state.value;
    if (cur == null) return;
    state = AsyncData(cur.copyWith(syncStatus: SyncUiStatus.syncing, syncNote: 'Syncing...'));
    try {
      final res = await _sync.syncWithGist(cur.user);
      await _storage.saveUserState(res.merged);
      if (!ref.mounted) return;
      state = AsyncData(
        cur.copyWith(
          user: res.merged,
          syncStatus: SyncUiStatus.synced,
          syncNote: 'Synced via Encrypted Gist',
        ),
      );
    } catch (e) {
      if (!ref.mounted) return;
      state = AsyncData(
        cur.copyWith(syncStatus: SyncUiStatus.error, syncNote: e.toString()),
      );
    }
  }

  String exportBackupJson() {
    final cur = state.value;
    if (cur == null) return '{}';
    return const JsonEncoder.withIndent('  ').convert(cur.user.toJson());
  }

  Future<void> importBackupJson(String rawJson) async {
    final cur = state.value;
    if (cur == null) return;
    final parsed = SeedUserState.fromJson(jsonDecode(rawJson) as Map<String, dynamic>);
    final merged = SeedSyncService.mergeStates(cur.user, parsed);
    await _commit(merged, sync: false);
  }
}

final seedControllerProvider =
    AsyncNotifierProvider<SeedController, SeedAppState>(SeedController.new);
