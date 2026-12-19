import 'dart:convert';
import 'dart:math' as math;

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/audio/calm_audio_service.dart';
import '../../../core/platform/platform_bootstrap.dart';
import '../../../core/security/app_lock_service.dart';
import '../../../core/security/crypto_service.dart';
import '../../../core/storage/recovery_storage.dart';
import '../../../core/storage/storage_factory.dart';
import '../../../core/theme/v10_theme.dart';
import '../../sync/recovery_sync_service.dart';
import '../domain/recovery_models.dart';

final recoveryStorageProvider = Provider<RecoveryStorage>((ref) => createPlatformStorage());
final secretVaultProvider = Provider<SecretVault>((ref) => const SecureStorageVault());
final cryptoServiceProvider = Provider<CryptoService>((ref) => CryptoService());
final calmAudioProvider = Provider<CalmAudioService>((ref) {
  final svc = CalmAudioService();
  ref.onDispose(svc.dispose);
  return svc;
});
final appLockServiceProvider = Provider<AppLockService>(
  (ref) => AppLockService(
    vault: ref.watch(secretVaultProvider),
    crypto: ref.watch(cryptoServiceProvider),
  ),
);
final recoverySyncProvider = Provider<RecoverySyncService>(
  (ref) => RecoverySyncService(crypto: ref.watch(cryptoServiceProvider)),
);

class AppSessionState {
  const AppSessionState({
    required this.data,
    required this.discreetMode,
    required this.isLocked,
    required this.hasPin,
    required this.biometricsEnabled,
    this.lastSyncStatus,
  });

  final RecoveryState data;
  final bool discreetMode;
  final bool isLocked;
  final bool hasPin;
  final bool biometricsEnabled;
  final String? lastSyncStatus;

  AppSessionState copyWith({
    RecoveryState? data,
    bool? discreetMode,
    bool? isLocked,
    bool? hasPin,
    bool? biometricsEnabled,
    String? lastSyncStatus,
  }) =>
      AppSessionState(
        data: data ?? this.data,
        discreetMode: discreetMode ?? this.discreetMode,
        isLocked: isLocked ?? this.isLocked,
        hasPin: hasPin ?? this.hasPin,
        biometricsEnabled: biometricsEnabled ?? this.biometricsEnabled,
        lastSyncStatus: lastSyncStatus ?? this.lastSyncStatus,
      );
}

final recoveryControllerProvider =
    AsyncNotifierProvider<RecoveryController, AppSessionState>(RecoveryController.new);

class RecoveryController extends AsyncNotifier<AppSessionState> {
  static const _uuid = Uuid();

  RecoveryStorage get _storage => ref.read(recoveryStorageProvider);
  AppLockService get _lock => ref.read(appLockServiceProvider);
  SecretVault get _vault => ref.read(secretVaultProvider);
  RecoverySyncService get _sync => ref.read(recoverySyncProvider);

  @override
  Future<AppSessionState> build() async {
    await _storage.init();
    final nowUtc = clock.now().toUtc();
    var loaded = await _storage.loadState();
    if (loaded == null) {
      loaded = RecoveryState.initial(nowUtc);
      await _storage.saveState(loaded);
    }
    ref.read(activeThemeProvider.notifier).setMode(AppThemeMode.fromId(loaded.themeId));
    final hasPin = await _lock.hasPinConfigured();
    final bio = await _lock.isBiometricsEnabled();
    return AppSessionState(
      data: loaded,
      discreetMode: false,
      isLocked: hasPin,
      hasPin: hasPin,
      biometricsEnabled: bio,
    );
  }

  Future<void> _save(RecoveryState next, {String? syncStatus}) async {
    final cur = state.value;
    if (cur == null) return;
    final stamped = next.copyWith(updatedAtUtc: clock.now().toUtc());
    await _storage.saveState(stamped);
    state = AsyncData(cur.copyWith(data: stamped, lastSyncStatus: syncStatus));
  }

  Future<void> completeOnboarding({
    required String heroName,
    required String petId,
    required String whyQuitting,
    required String dangerTime,
    required AppThemeMode theme,
  }) async {
    final cur = state.value;
    if (cur == null) return;
    ref.read(activeThemeProvider.notifier).setMode(theme);
    await _save(
      cur.data.copyWith(
        heroName: heroName.trim().isEmpty ? 'Lantern Hero' : heroName.trim(),
        activePetId: petId,
        ownedPets: <String>{...cur.data.ownedPets, petId}.toList(),
        whyQuitting: whyQuitting.trim().isEmpty ? cur.data.whyQuitting : whyQuitting.trim(),
        dangerTime: dangerTime,
        themeId: theme.id,
        setupCompleted: true,
        startTimeUtc: clock.now().toUtc(),
      ),
    );
  }

  Future<void> setTheme(AppThemeMode mode) async {
    final cur = state.value;
    if (cur == null) return;
    ref.read(activeThemeProvider.notifier).setMode(mode);
    await _save(cur.data.copyWith(themeId: mode.id));
  }

  Future<bool> dailyPledge() async {
    final cur = state.value;
    if (cur == null) return false;
    final today = formatDateKey(clock.now());
    if (cur.data.pledgeDates.contains(today)) return false;
    await _save(
      cur.data.copyWith(
        pledgeDates: [...cur.data.pledgeDates, today],
        xp: cur.data.xp + 30,
        gold: cur.data.gold + 20,
        hp: (cur.data.hp + 5).clamp(0, 100),
        totalCleanDays: math.max(cur.data.totalCleanDays + 1, cur.data.currentDays(clock.now().toUtc())),
      ),
    );
    return true;
  }

  Future<void> recordUrgeWin() async {
    final cur = state.value;
    if (cur == null) return;
    await _save(
      cur.data.copyWith(
        urgesSurvived: cur.data.urgesSurvived + 1,
        xp: cur.data.xp + 25,
        gold: cur.data.gold + 15,
        hp: (cur.data.hp + 5).clamp(0, 100),
      ),
    );
  }

  Future<void> recordPanicVictory() async {
    final cur = state.value;
    if (cur == null) return;
    await _save(
      cur.data.copyWith(
        bossesDefeated: cur.data.bossesDefeated + 1,
        urgesSurvived: cur.data.urgesSurvived + 1,
        xp: cur.data.xp + 75,
        gold: cur.data.gold + 40,
        hp: (cur.data.hp + 10).clamp(0, 100),
      ),
    );
  }

  Future<bool> completeScienceLesson(String lessonId) async {
    final cur = state.value;
    if (cur == null) return false;
    if (cur.data.completedLessonIds.contains(lessonId)) return false;
    await _save(
      cur.data.copyWith(
        completedLessonIds: [...cur.data.completedLessonIds, lessonId],
        xp: cur.data.xp + 15,
        gold: cur.data.gold + 5,
      ),
    );
    return true;
  }

  Future<void> recordRelapse({
    required bool isFullRelapse,
    required DateTime timestampLocal,
    required List<String> triggers,
    required String contextDevice,
    required String note,
  }) async {
    final cur = state.value;
    if (cur == null) return;
    final nowUtc = clock.now().toUtc();
    final eventUtc = timestampLocal.toUtc();
    final streakBefore = cur.data.currentStreak(nowUtc).inSeconds;
    final newBest = math.max(cur.data.bestStreakSeconds, streakBefore);
    final newCleanDays = math.max(cur.data.totalCleanDays, streakBefore ~/ 86400);

    final rec = RelapseRecord(
      id: _uuid.v4(),
      isFullRelapse: isFullRelapse,
      timestampUtc: eventUtc,
      streakSecondsBeforeRelapse: streakBefore,
      triggers: triggers.isEmpty ? const ['Late Night'] : List<String>.from(triggers),
      contextDevice: contextDevice,
      note: note.trim().isEmpty ? 'Logged honestly to spot the pattern.' : note.trim(),
      updatedAtUtc: nowUtc,
    );

    final nextList = [rec, ...cur.data.relapses]
      ..sort((a, b) => b.timestampUtc.compareTo(a.timestampUtc));

    if (isFullRelapse) {
      await _save(
        cur.data.copyWith(
          startTimeUtc: eventUtc.isAfter(nowUtc) ? nowUtc : eventUtc,
          bestStreakSeconds: newBest,
          totalCleanDays: newCleanDays,
          hp: math.max(10, cur.data.hp - 25),
          xp: cur.data.xp + 10,
          chaserShieldUntilUtc: nowUtc.add(const Duration(hours: 72)),
          relapses: nextList,
        ),
      );
    } else {
      await _save(
        cur.data.copyWith(
          hp: math.max(15, cur.data.hp - 10),
          xp: cur.data.xp + 15,
          urgesSurvived: cur.data.urgesSurvived + 1,
          relapses: nextList,
        ),
      );
    }
  }

  Future<void> updateRelapse(RelapseRecord updated) async {
    final cur = state.value;
    if (cur == null) return;
    final nowUtc = clock.now().toUtc();
    final next = cur.data.relapses
        .map((r) => r.id == updated.id ? updated.copyWith(updatedAtUtc: nowUtc) : r)
        .toList()
      ..sort((a, b) => b.timestampUtc.compareTo(a.timestampUtc));
    await _save(cur.data.copyWith(relapses: next));
  }

  Future<void> deleteRelapse(String id) async {
    final cur = state.value;
    if (cur == null) return;
    final nowUtc = clock.now().toUtc();
    final next = cur.data.relapses
        .map((r) => r.id == id ? r.copyWith(isDeleted: true, updatedAtUtc: nowUtc) : r)
        .toList();
    await _save(cur.data.copyWith(relapses: next));
  }

  Future<void> saveScroll({
    int? milestoneDay,
    required String mood,
    required String howCompleted,
    required String hardestMoments,
    required String whatHelped,
    required String futureMessage,
  }) async {
    final cur = state.value;
    if (cur == null) return;
    final nowUtc = clock.now().toUtc();
    final exists = milestoneDay != null &&
        cur.data.activeScrolls.any((s) => s.milestoneDay == milestoneDay);
    final scroll = MilestoneScroll(
      id: _uuid.v4(),
      milestoneDay: milestoneDay,
      howCompleted: howCompleted.trim(),
      hardestMoments: hardestMoments.trim(),
      whatHelped: whatHelped.trim(),
      futureMessage: futureMessage.trim(),
      mood: mood,
      createdAtUtc: nowUtc,
      updatedAtUtc: nowUtc,
    );
    final xpGain = milestoneDay != null && !exists ? 100 : 20;
    final goldGain = milestoneDay != null && !exists ? 50 : 10;
    await _save(
      cur.data.copyWith(
        journalScrolls: [scroll, ...cur.data.journalScrolls],
        xp: cur.data.xp + xpGain,
        gold: cur.data.gold + goldGain,
      ),
    );
  }

  Future<void> deleteScroll(String id) async {
    final cur = state.value;
    if (cur == null) return;
    final nowUtc = clock.now().toUtc();
    await _save(
      cur.data.copyWith(
        journalScrolls: cur.data.journalScrolls
            .map((s) => s.id == id ? s.copyWith(isDeleted: true, updatedAtUtc: nowUtc) : s)
            .toList(),
      ),
    );
  }

  Future<void> addSpell(String cue, String plan) async {
    final cur = state.value;
    if (cur == null || cue.trim().isEmpty || plan.trim().isEmpty) return;
    final spell = IfThenSpell(
      id: _uuid.v4(),
      triggerCue: cue.trim(),
      actionPlan: plan.trim(),
      updatedAtUtc: clock.now().toUtc(),
    );
    await _save(cur.data.copyWith(ifThenSpells: [...cur.data.ifThenSpells, spell]));
  }

  Future<void> castSpell(String id) async {
    final cur = state.value;
    if (cur == null) return;
    final nowUtc = clock.now().toUtc();
    await _save(
      cur.data.copyWith(
        ifThenSpells: cur.data.ifThenSpells
            .map((s) => s.id == id ? s.copyWith(casts: s.casts + 1, updatedAtUtc: nowUtc) : s)
            .toList(),
      ),
    );
  }

  Future<void> deleteSpell(String id) async {
    final cur = state.value;
    if (cur == null) return;
    final nowUtc = clock.now().toUtc();
    await _save(
      cur.data.copyWith(
        ifThenSpells: cur.data.ifThenSpells
            .map((s) => s.id == id ? s.copyWith(isDeleted: true, updatedAtUtc: nowUtc) : s)
            .toList(),
      ),
    );
  }

  Future<String> buyOrEquipPet(PixelPetDef pet) async {
    final cur = state.value;
    if (cur == null) return 'Not ready';
    if (cur.data.ownedPets.contains(pet.id)) {
      await _save(cur.data.copyWith(activePetId: pet.id));
      return 'Equipped ${pet.name}!';
    }
    if (cur.data.gold < pet.costGold) return 'Need ${pet.costGold - cur.data.gold} more Gold.';
    await _save(
      cur.data.copyWith(
        gold: cur.data.gold - pet.costGold,
        ownedPets: [...cur.data.ownedPets, pet.id],
        activePetId: pet.id,
      ),
    );
    return 'Unlocked & equipped ${pet.name}!';
  }

  Future<String> buyOrEquipTitle(HeroTitleDef def) async {
    final cur = state.value;
    if (cur == null) return 'Not ready';
    if (cur.data.ownedTitles.contains(def.id)) {
      await _save(cur.data.copyWith(equippedTitle: def.title));
      return 'Equipped "${def.title}"!';
    }
    if (cur.data.gold < def.costGold) return 'Need ${def.costGold - cur.data.gold} more Gold.';
    await _save(
      cur.data.copyWith(
        gold: cur.data.gold - def.costGold,
        ownedTitles: [...cur.data.ownedTitles, def.id],
        equippedTitle: def.title,
      ),
    );
    return 'Unlocked "${def.title}"!';
  }

  Future<String> buyHealthPotion() async {
    final cur = state.value;
    if (cur == null) return 'Not ready';
    if (cur.data.hp >= 100) return 'HP is already full (100/100).';
    if (cur.data.gold < 25) return 'Need 25 Gold for a Health Potion.';
    await _save(cur.data.copyWith(gold: cur.data.gold - 25, hp: (cur.data.hp + 15).clamp(0, 100)));
    return 'Health Potion restored +15 HP!';
  }

  Future<void> addCustomReward(String title, int costGold) async {
    final cur = state.value;
    if (cur == null || title.trim().isEmpty) return;
    final rw = CustomReward(
      id: _uuid.v4(),
      title: title.trim(),
      costGold: costGold.clamp(5, 5000),
      updatedAtUtc: clock.now().toUtc(),
    );
    await _save(cur.data.copyWith(customRewards: [...cur.data.customRewards, rw]));
  }

  Future<String> claimCustomReward(CustomReward rw) async {
    final cur = state.value;
    if (cur == null) return 'Not ready';
    if (cur.data.gold < rw.costGold) return 'Need ${rw.costGold - cur.data.gold} more Gold.';
    await _save(cur.data.copyWith(gold: cur.data.gold - rw.costGold));
    return 'Claimed "${rw.title}" (-${rw.costGold} G)! Enjoy guilt-free.';
  }

  Future<void> updateProfile({String? heroName, String? whyQuitting}) async {
    final cur = state.value;
    if (cur == null) return;
    await _save(
      cur.data.copyWith(
        heroName: heroName?.trim().isNotEmpty == true ? heroName!.trim() : cur.data.heroName,
        whyQuitting: whyQuitting?.trim().isNotEmpty == true ? whyQuitting!.trim() : cur.data.whyQuitting,
      ),
    );
  }

  void toggleDiscreetMode() {
    final cur = state.value;
    if (cur == null) return;
    final next = !cur.discreetMode;
    PlatformBootstrap.setDiscreetWindowTitle(next);
    state = AsyncData(cur.copyWith(discreetMode: next));
  }

  Future<bool> unlockWithPin(String pin) async {
    final ok = await _lock.verifyPin(pin);
    if (ok && state.value != null) {
      state = AsyncData(state.value!.copyWith(isLocked: false));
    }
    return ok;
  }

  Future<bool> unlockWithBiometrics() async {
    final ok = await _lock.authenticateWithBiometrics();
    if (ok && state.value != null) {
      state = AsyncData(state.value!.copyWith(isLocked: false));
    }
    return ok;
  }

  Future<void> setPin(String pin) async {
    await _lock.setPin(pin);
    if (state.value != null) state = AsyncData(state.value!.copyWith(hasPin: true));
  }

  Future<void> clearPin() async {
    await _lock.clearPin();
    if (state.value != null) {
      state = AsyncData(state.value!.copyWith(hasPin: false, biometricsEnabled: false, isLocked: false));
    }
  }

  Future<({String pat, String gistId, String passphrase, String llmUrl, String llmKey, String llmModel})>
      loadVaultConfig() async => (
            pat: await _vault.read(SecretKeys.githubPat) ?? '',
            gistId: await _vault.read(SecretKeys.githubGistId) ?? '',
            passphrase: await _vault.read(SecretKeys.syncPassphrase) ?? '',
            llmUrl: await _vault.read(SecretKeys.llmBaseUrl) ?? '',
            llmKey: await _vault.read(SecretKeys.llmApiKey) ?? '',
            llmModel: await _vault.read(SecretKeys.llmModel) ?? '',
          );

  Future<void> saveLlmConfig({required String baseUrl, required String apiKey, required String model}) async {
    await _vault.write(SecretKeys.llmBaseUrl, baseUrl.trim());
    await _vault.write(SecretKeys.llmApiKey, apiKey.trim());
    await _vault.write(SecretKeys.llmModel, model.trim());
  }

  Future<SyncResult> syncNow({
    required String pat,
    required String passphrase,
    String? gistId,
  }) async {
    final cur = state.value;
    if (cur == null) return const SyncResult(success: false, message: 'Not loaded.');
    await _vault.write(SecretKeys.githubPat, pat.trim());
    await _vault.write(SecretKeys.syncPassphrase, passphrase.trim());
    if (gistId != null && gistId.trim().isNotEmpty) {
      await _vault.write(SecretKeys.githubGistId, gistId.trim());
    }
    final res = await _sync.syncWithGitHubGist(
      localState: cur.data,
      pat: pat,
      passphrase: passphrase,
      existingGistId: gistId,
    );
    if (res.success && res.mergedState != null) {
      if (res.gistId != null) await _vault.write(SecretKeys.githubGistId, res.gistId);
      await _save(res.mergedState!, syncStatus: res.message);
    } else {
      state = AsyncData(cur.copyWith(lastSyncStatus: res.message));
    }
    return res;
  }

  String exportBackupJson() {
    final cur = state.value;
    if (cur == null) return '{}';
    return const JsonEncoder.withIndent('  ').convert(cur.data.toJson());
  }

  Future<String> importBackupJson(String raw) async {
    try {
      final imported = RecoveryState.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      final cur = state.value;
      if (cur == null) return 'Not ready.';
      await _save(RecoverySyncService.mergeStates(cur.data, imported));
      return 'Backup imported & merged cleanly.';
    } catch (e) {
      return 'Invalid JSON backup: $e';
    }
  }
}
