import 'dart:convert';
import 'dart:math' as math;

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/platform/platform_bootstrap.dart';
import '../../../core/security/app_lock_service.dart';
import '../../../core/security/crypto_service.dart';
import '../../../core/storage/recovery_storage.dart';
import '../../../core/storage/storage_factory.dart';
import '../../../core/theme/retro_theme.dart';
import '../../sync/guild_sync_service.dart';
import '../domain/quit_porn_models.dart';

final recoveryStorageProvider = Provider<RecoveryStorage>((ref) => createPlatformStorage());
final secretVaultProvider = Provider<SecretVault>((ref) => const SecureStorageVault());
final cryptoServiceProvider = Provider<CryptoService>((ref) => CryptoService());
final appLockServiceProvider = Provider<AppLockService>(
  (ref) => AppLockService(
    vault: ref.watch(secretVaultProvider),
    crypto: ref.watch(cryptoServiceProvider),
  ),
);
final guildSyncServiceProvider = Provider<GuildSyncService>(
  (ref) => GuildSyncService(crypto: ref.watch(cryptoServiceProvider)),
);

class GuildSessionState {
  const GuildSessionState({
    required this.hero,
    required this.discreetMode,
    required this.isLocked,
    required this.hasPin,
    required this.biometricsEnabled,
    this.lastSyncStatus,
  });

  final GuildHeroState hero;
  final bool discreetMode;
  final bool isLocked;
  final bool hasPin;
  final bool biometricsEnabled;
  final String? lastSyncStatus;

  GuildSessionState copyWith({
    GuildHeroState? hero,
    bool? discreetMode,
    bool? isLocked,
    bool? hasPin,
    bool? biometricsEnabled,
    String? lastSyncStatus,
  }) =>
      GuildSessionState(
        hero: hero ?? this.hero,
        discreetMode: discreetMode ?? this.discreetMode,
        isLocked: isLocked ?? this.isLocked,
        hasPin: hasPin ?? this.hasPin,
        biometricsEnabled: biometricsEnabled ?? this.biometricsEnabled,
        lastSyncStatus: lastSyncStatus ?? this.lastSyncStatus,
      );
}

final guildControllerProvider =
    AsyncNotifierProvider<GuildController, GuildSessionState>(GuildController.new);

class GuildController extends AsyncNotifier<GuildSessionState> {
  static const _uuid = Uuid();

  RecoveryStorage get _storage => ref.read(recoveryStorageProvider);
  AppLockService get _lock => ref.read(appLockServiceProvider);
  SecretVault get _vault => ref.read(secretVaultProvider);
  GuildSyncService get _sync => ref.read(guildSyncServiceProvider);

  @override
  Future<GuildSessionState> build() async {
    await _storage.init();
    final nowUtc = clock.now().toUtc();
    var loaded = await _storage.loadHeroState();
    if (loaded == null) {
      loaded = GuildHeroState.initial(nowUtc);
      await _storage.saveHeroState(loaded);
    }
    // Sync reactive theme provider with loaded v9 theme (forced retro_rpg_guild on upgrade)
    ref.read(activeThemeModeProvider.notifier).setMode(AppThemeMode.fromId(loaded.themeId));

    final hasPin = await _lock.hasPinConfigured();
    final bio = await _lock.isBiometricsEnabled();
    return GuildSessionState(
      hero: loaded,
      discreetMode: false,
      isLocked: hasPin,
      hasPin: hasPin,
      biometricsEnabled: bio,
    );
  }

  Future<void> _saveHero(GuildHeroState nextHero, {String? syncStatus}) async {
    final cur = state.value;
    if (cur == null) return;
    final stamped = nextHero.copyWith(updatedAtUtc: clock.now().toUtc());
    await _storage.saveHeroState(stamped);
    state = AsyncData(cur.copyWith(hero: stamped, lastSyncStatus: syncStatus));
  }

  Future<void> completeSetup({
    required String heroName,
    required String petId,
    required String whyQuitting,
  }) async {
    final cur = state.value;
    if (cur == null) return;
    final pets = <String>{...cur.hero.ownedPets, petId}.toList();
    await _saveHero(
      cur.hero.copyWith(
        heroName: heroName.trim().isEmpty ? 'Lantern Hero' : heroName.trim(),
        activePetId: petId,
        ownedPets: pets,
        whyQuitting: whyQuitting.trim().isEmpty ? cur.hero.whyQuitting : whyQuitting.trim(),
        setupCompleted: true,
        startTimeUtc: clock.now().toUtc(),
      ),
    );
  }

  Future<void> setTheme(AppThemeMode mode) async {
    final cur = state.value;
    if (cur == null) return;
    ref.read(activeThemeModeProvider.notifier).setMode(mode);
    await _saveHero(cur.hero.copyWith(themeId: mode.id));
  }

  Future<bool> dailyCleanPledge() async {
    final cur = state.value;
    if (cur == null) return false;
    final today = formatDateKey(clock.now());
    if (cur.hero.pledgeDates.contains(today)) return false;
    final nextPledges = [...cur.hero.pledgeDates, today];
    await _saveHero(
      cur.hero.copyWith(
        pledgeDates: nextPledges,
        xp: cur.hero.xp + 30,
        gold: cur.hero.gold + 20,
        hp: (cur.hero.hp + 5).clamp(0, 100),
        totalCleanDays: math.max(cur.hero.totalCleanDays + 1, cur.hero.currentDays(clock.now().toUtc())),
      ),
    );
    return true;
  }

  Future<void> recordUrgeSurvived() async {
    final cur = state.value;
    if (cur == null) return;
    await _saveHero(
      cur.hero.copyWith(
        urgesSurvived: cur.hero.urgesSurvived + 1,
        xp: cur.hero.xp + 25,
        gold: cur.hero.gold + 15,
        hp: (cur.hero.hp + 5).clamp(0, 100),
      ),
    );
  }

  Future<void> recordBossDefeated() async {
    final cur = state.value;
    if (cur == null) return;
    await _saveHero(
      cur.hero.copyWith(
        bossesDefeated: cur.hero.bossesDefeated + 1,
        urgesSurvived: cur.hero.urgesSurvived + 1,
        xp: cur.hero.xp + 75,
        gold: cur.hero.gold + 40,
        hp: (cur.hero.hp + 10).clamp(0, 100),
      ),
    );
  }

  /// Dedicated Relapse / Close-Call Recorder.
  /// Full Relapse: resets clean timer, -25 HP, activates 72h Chaser Shield,
  /// preserves Level, XP, Gold, Pets, Titles, Best Streak, and Journal!
  /// Close Call: keeps clean timer intact, -10 HP, +15 XP wisdom bonus.
  Future<void> recordRelapse({
    required bool isFullRelapse,
    required DateTime timestampLocal,
    required List<String> triggers,
    required String context,
    required String note,
  }) async {
    final cur = state.value;
    if (cur == null) return;
    final nowUtc = clock.now().toUtc();
    final eventUtc = timestampLocal.toUtc();
    final streakBefore = cur.hero.currentStreak(nowUtc).inSeconds;
    final newBest = math.max(cur.hero.bestStreakSeconds, streakBefore);
    final newCleanDays = math.max(cur.hero.totalCleanDays, streakBefore ~/ 86400);

    final record = RelapseRecord(
      id: _uuid.v4(),
      timestampUtc: eventUtc,
      isFullRelapse: isFullRelapse,
      triggers: triggers.isEmpty ? const ['Late Night'] : List<String>.from(triggers),
      contextDevice: context,
      note: note.trim().isEmpty ? 'Logged honestly to learn the trigger.' : note.trim(),
      streakSecondsBeforeRelapse: streakBefore,
      updatedAtUtc: nowUtc,
    );

    final nextRelapses = [record, ...cur.hero.relapses]
      ..sort((a, b) => b.timestampUtc.compareTo(a.timestampUtc));

    if (isFullRelapse) {
      await _saveHero(
        cur.hero.copyWith(
          startTimeUtc: eventUtc.isAfter(nowUtc) ? nowUtc : eventUtc,
          bestStreakSeconds: newBest,
          totalCleanDays: newCleanDays,
          hp: math.max(10, cur.hero.hp - 25),
          xp: cur.hero.xp + 10, // Zero-shame honesty wisdom XP
          chaserShieldUntilUtc: nowUtc.add(const Duration(hours: 72)),
          relapses: nextRelapses,
        ),
      );
    } else {
      await _saveHero(
        cur.hero.copyWith(
          hp: math.max(15, cur.hero.hp - 10),
          xp: cur.hero.xp + 15,
          urgesSurvived: cur.hero.urgesSurvived + 1,
          relapses: nextRelapses,
        ),
      );
    }
  }

  Future<void> updateRelapse(RelapseRecord updated) async {
    final cur = state.value;
    if (cur == null) return;
    final nowUtc = clock.now().toUtc();
    final next = cur.hero.relapses
        .map((r) => r.id == updated.id ? updated.copyWith(updatedAtUtc: nowUtc) : r)
        .toList()
      ..sort((a, b) => b.timestampUtc.compareTo(a.timestampUtc));
    await _saveHero(cur.hero.copyWith(relapses: next));
  }

  Future<void> deleteRelapse(String id) async {
    final cur = state.value;
    if (cur == null) return;
    final nowUtc = clock.now().toUtc();
    final next = cur.hero.relapses
        .map((r) => r.id == id ? r.copyWith(isDeleted: true, updatedAtUtc: nowUtc) : r)
        .toList();
    await _saveHero(cur.hero.copyWith(relapses: next));
  }

  Future<void> saveMilestoneScroll({
    int? milestoneDay,
    required String mood,
    required String howCompleted,
    required String hardestDifficulties,
    required String whatWorked,
    required String messageToFutureSelf,
  }) async {
    final cur = state.value;
    if (cur == null) return;
    final nowUtc = clock.now().toUtc();
    final alreadyHasMilestone = milestoneDay != null &&
        cur.hero.activeScrolls.any((s) => s.milestoneDay == milestoneDay);
    final scroll = MilestoneScroll(
      id: _uuid.v4(),
      createdAtUtc: nowUtc,
      milestoneDay: milestoneDay,
      mood: mood,
      howCompleted: howCompleted.trim(),
      hardestMoments: hardestDifficulties.trim(),
      whatHelped: whatWorked.trim(),
      futureMessage: messageToFutureSelf.trim(),
      updatedAtUtc: nowUtc,
    );
    final bonusXp = milestoneDay != null && !alreadyHasMilestone ? 100 : 20;
    final bonusGold = milestoneDay != null && !alreadyHasMilestone ? 50 : 10;
    await _saveHero(
      cur.hero.copyWith(
        journalScrolls: [scroll, ...cur.hero.journalScrolls],
        xp: cur.hero.xp + bonusXp,
        gold: cur.hero.gold + bonusGold,
      ),
    );
  }

  Future<void> deleteMilestoneScroll(String id) async {
    final cur = state.value;
    if (cur == null) return;
    final nowUtc = clock.now().toUtc();
    final next = cur.hero.journalScrolls
        .map((s) => s.id == id ? s.copyWith(isDeleted: true, updatedAtUtc: nowUtc) : s)
        .toList();
    await _saveHero(cur.hero.copyWith(journalScrolls: next));
  }

  Future<void> addIfThenSpell(String triggerCue, String actionResponse) async {
    final cur = state.value;
    if (cur == null) return;
    if (triggerCue.trim().isEmpty || actionResponse.trim().isEmpty) return;
    final nowUtc = clock.now().toUtc();
    final spell = IfThenSpell(
      id: _uuid.v4(),
      triggerCue: triggerCue.trim(),
      actionPlan: actionResponse.trim(),
      casts: 0,
      updatedAtUtc: nowUtc,
    );
    await _saveHero(cur.hero.copyWith(ifThenSpells: [...cur.hero.ifThenSpells, spell]));
  }

  Future<void> castIfThenSpell(String id) async {
    final cur = state.value;
    if (cur == null) return;
    final nowUtc = clock.now().toUtc();
    final next = cur.hero.ifThenSpells
        .map((s) => s.id == id ? s.copyWith(casts: s.casts + 1, updatedAtUtc: nowUtc) : s)
        .toList();
    await _saveHero(cur.hero.copyWith(ifThenSpells: next));
  }

  Future<void> deleteIfThenSpell(String id) async {
    final cur = state.value;
    if (cur == null) return;
    final nowUtc = clock.now().toUtc();
    final next = cur.hero.ifThenSpells
        .map((s) => s.id == id ? s.copyWith(isDeleted: true, updatedAtUtc: nowUtc) : s)
        .toList();
    await _saveHero(cur.hero.copyWith(ifThenSpells: next));
  }

  Future<String> buyOrEquipPet(PixelPetDef pet) async {
    final cur = state.value;
    if (cur == null) return 'Not ready';
    if (cur.hero.ownedPets.contains(pet.id)) {
      await _saveHero(cur.hero.copyWith(activePetId: pet.id));
      return 'Equipped ${pet.name}!';
    }
    if (cur.hero.gold < pet.costGold) {
      return 'Need ${pet.costGold - cur.hero.gold} more Gold.';
    }
    await _saveHero(
      cur.hero.copyWith(
        gold: cur.hero.gold - pet.costGold,
        ownedPets: [...cur.hero.ownedPets, pet.id],
        activePetId: pet.id,
      ),
    );
    return 'Unlocked & equipped ${pet.name}!';
  }

  Future<String> buyOrEquipTitle(HeroTitleDef def) async {
    final cur = state.value;
    if (cur == null) return 'Not ready';
    if (cur.hero.ownedTitles.contains(def.id)) {
      await _saveHero(cur.hero.copyWith(equippedTitle: def.title));
      return 'Equipped "${def.title}"!';
    }
    if (cur.hero.gold < def.costGold) {
      return 'Need ${def.costGold - cur.hero.gold} more Gold.';
    }
    await _saveHero(
      cur.hero.copyWith(
        gold: cur.hero.gold - def.costGold,
        ownedTitles: [...cur.hero.ownedTitles, def.id],
        equippedTitle: def.title,
      ),
    );
    return 'Unlocked "${def.title}"!';
  }

  Future<String> buyHealthPotion() async {
    final cur = state.value;
    if (cur == null) return 'Not ready';
    if (cur.hero.hp >= 100) return 'HP is already full (100/100)!';
    if (cur.hero.gold < 25) return 'Need 25 Gold for a Health Potion.';
    await _saveHero(
      cur.hero.copyWith(
        gold: cur.hero.gold - 25,
        hp: (cur.hero.hp + 15).clamp(0, 100),
      ),
    );
    return 'Drank Health Potion! +15 HP restored.';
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
    await _saveHero(cur.hero.copyWith(customRewards: [...cur.hero.customRewards, rw]));
  }

  Future<String> claimCustomReward(CustomReward rw) async {
    final cur = state.value;
    if (cur == null) return 'Not ready';
    if (cur.hero.gold < rw.costGold) {
      return 'Need ${rw.costGold - cur.hero.gold} more Gold.';
    }
    await _saveHero(cur.hero.copyWith(gold: cur.hero.gold - rw.costGold));
    return 'Claimed "${rw.title}" (-${rw.costGold} G)! Enjoy it guilt-free.';
  }

  Future<void> updateProfile({String? heroName, String? whyQuitting}) async {
    final cur = state.value;
    if (cur == null) return;
    await _saveHero(
      cur.hero.copyWith(
        heroName: heroName?.trim().isNotEmpty == true ? heroName!.trim() : cur.hero.heroName,
        whyQuitting: whyQuitting?.trim().isNotEmpty == true ? whyQuitting!.trim() : cur.hero.whyQuitting,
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
    if (state.value != null) {
      state = AsyncData(state.value!.copyWith(hasPin: true));
    }
  }

  Future<void> clearPin() async {
    await _lock.clearPin();
    if (state.value != null) {
      state = AsyncData(state.value!.copyWith(hasPin: false, biometricsEnabled: false, isLocked: false));
    }
  }

  Future<void> setBiometrics(bool enabled) async {
    await _lock.setBiometricsEnabled(enabled);
    if (state.value != null) {
      state = AsyncData(state.value!.copyWith(biometricsEnabled: enabled));
    }
  }

  Future<({String pat, String gistId, String passphrase})> loadSyncConfig() async => (
        pat: await _vault.read(SecretKeys.githubPat) ?? '',
        gistId: await _vault.read(SecretKeys.githubGistId) ?? '',
        passphrase: await _vault.read(SecretKeys.syncPassphrase) ?? '',
      );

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
      localState: cur.hero,
      pat: pat,
      passphrase: passphrase,
      existingGistId: gistId,
    );
    if (res.success && res.mergedState != null) {
      if (res.gistId != null) {
        await _vault.write(SecretKeys.githubGistId, res.gistId);
      }
      await _saveHero(res.mergedState!, syncStatus: res.message);
    } else {
      state = AsyncData(cur.copyWith(lastSyncStatus: res.message));
    }
    return res;
  }

  String exportBackupJson() {
    final cur = state.value;
    if (cur == null) return '{}';
    return const JsonEncoder.withIndent('  ').convert(cur.hero.toJson());
  }

  Future<String> importBackupJson(String raw) async {
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final imported = GuildHeroState.fromJson(map);
      final cur = state.value;
      if (cur == null) return 'Not ready.';
      final merged = GuildSyncService.mergeStates(cur.hero, imported);
      await _saveHero(merged);
      return 'Backup imported & merged cleanly.';
    } catch (e) {
      return 'Invalid JSON backup: $e';
    }
  }
}
