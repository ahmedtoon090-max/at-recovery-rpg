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
import '../../../core/theme/retro_fx_widgets.dart';
import '../../../core/theme/snes_rpg_theme.dart';
import '../../sync/rpg_sync_service.dart';
import '../domain/rpg_models.dart';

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
final rpgSyncProvider = Provider<RpgSyncService>(
  (ref) => RpgSyncService(crypto: ref.watch(cryptoServiceProvider)),
);

class RpgSessionState {
  const RpgSessionState({
    required this.hero,
    required this.discreetMode,
    required this.isLocked,
    required this.hasPin,
    required this.biometricsEnabled,
    this.lastSyncStatus,
  });

  final RpgHeroState hero;
  final bool discreetMode;
  final bool isLocked;
  final bool hasPin;
  final bool biometricsEnabled;
  final String? lastSyncStatus;

  RpgSessionState copyWith({
    RpgHeroState? hero,
    bool? discreetMode,
    bool? isLocked,
    bool? hasPin,
    bool? biometricsEnabled,
    String? lastSyncStatus,
  }) =>
      RpgSessionState(
        hero: hero ?? this.hero,
        discreetMode: discreetMode ?? this.discreetMode,
        isLocked: isLocked ?? this.isLocked,
        hasPin: hasPin ?? this.hasPin,
        biometricsEnabled: biometricsEnabled ?? this.biometricsEnabled,
        lastSyncStatus: lastSyncStatus ?? this.lastSyncStatus,
      );
}

final rpgControllerProvider =
    AsyncNotifierProvider<RpgController, RpgSessionState>(RpgController.new);

class RpgController extends AsyncNotifier<RpgSessionState> {
  static const _uuid = Uuid();

  RecoveryStorage get _storage => ref.read(recoveryStorageProvider);
  AppLockService get _lock => ref.read(appLockServiceProvider);
  SecretVault get _vault => ref.read(secretVaultProvider);
  RpgSyncService get _sync => ref.read(rpgSyncProvider);
  CalmAudioService get _audio => ref.read(calmAudioProvider);

  @override
  Future<RpgSessionState> build() async {
    await _storage.init();
    final nowUtc = clock.now().toUtc();
    var loaded = await _storage.loadState();
    if (loaded == null) {
      loaded = RpgHeroState.initial(nowUtc);
      await _storage.saveState(loaded);
    }
    ref.read(snesTimeModeProvider.notifier).setMode(SnesTimeMode.fromId(loaded.themeId));
    ref.read(crtScanlinesProvider.notifier).setEnabled(loaded.crtScanlinesEnabled);
    _audio.sfxEnabled = loaded.sfxEnabled;
    final hasPin = await _lock.hasPinConfigured();
    final bio = await _lock.isBiometricsEnabled();
    return RpgSessionState(
      hero: loaded,
      discreetMode: false,
      isLocked: hasPin,
      hasPin: hasPin,
      biometricsEnabled: bio,
    );
  }

  RpgHeroState _applyRaidDamage(RpgHeroState hero, int dmg, DateTime nowUtc) {
    final weekKey = formatWeekKey(nowUtc);
    final sameWeek = hero.weeklyRaidWeekKey == weekKey;
    final baseDmg = sameWeek ? hero.weeklyRaidDamage : 0;
    final claimed = sameWeek ? hero.weeklyRaidClaimed : false;
    return hero.copyWith(
      weeklyRaidWeekKey: weekKey,
      weeklyRaidDamage: (baseDmg + dmg).clamp(0, 300),
      weeklyRaidClaimed: claimed,
    );
  }

  Future<void> _save(
    RpgHeroState next, {
    String? syncStatus,
    bool playLevelUpCheck = false,
    String? rewardPopup,
    String? rewardSubline,
  }) async {
    final cur = state.value;
    if (cur == null) return;
    final oldLevel = cur.hero.level;
    final stamped = next.copyWith(updatedAtUtc: clock.now().toUtc());
    await _storage.saveState(stamped);
    state = AsyncData(cur.copyWith(hero: stamped, lastSyncStatus: syncStatus));
    if (playLevelUpCheck && stamped.level > oldLevel) {
      _audio.playSfx(AudioAssets.sfxLevelup);
      ref.read(floatingRewardProvider.notifier).show(
            headline: 'LEVEL UP! LV ${stamped.level}',
            subline: '${stamped.heroName} grew stronger!',
            isLevelUp: true,
          );
    } else if (rewardPopup != null) {
      ref.read(floatingRewardProvider.notifier).show(
            headline: rewardPopup,
            subline: rewardSubline,
          );
    }
  }

  Future<void> completeOnboarding({
    required String heroName,
    required String heroClassId,
    required String petId,
    required String whyQuitting,
    required String dangerTime,
    required SnesTimeMode mode,
  }) async {
    final cur = state.value;
    if (cur == null) return;
    ref.read(snesTimeModeProvider.notifier).setMode(mode);
    await _save(
      cur.hero.copyWith(
        heroName: heroName.trim().isEmpty ? 'Lantern Hero' : heroName.trim(),
        heroClassId: heroClassId,
        activePetId: petId,
        ownedPets: <String>{...cur.hero.ownedPets, petId}.toList(),
        whyQuitting: whyQuitting.trim().isEmpty ? cur.hero.whyQuitting : whyQuitting.trim(),
        dangerTime: dangerTime,
        themeId: mode.id,
        setupCompleted: true,
        startTimeUtc: clock.now().toUtc(),
      ),
    );
  }

  Future<void> toggleDayNight() => cycleRetroTheme();

  Future<void> cycleRetroTheme() async {
    final cur = state.value;
    if (cur == null) return;
    final next = ref.read(snesTimeModeProvider).next;
    ref.read(snesTimeModeProvider.notifier).setMode(next);
    await _save(cur.hero.copyWith(themeId: next.id));
  }

  Future<void> setRetroTheme(SnesTimeMode mode) async {
    final cur = state.value;
    if (cur == null) return;
    ref.read(snesTimeModeProvider.notifier).setMode(mode);
    await _save(cur.hero.copyWith(themeId: mode.id));
  }

  Future<void> toggleCrtScanlines() async {
    final cur = state.value;
    if (cur == null) return;
    final next = !ref.read(crtScanlinesProvider);
    ref.read(crtScanlinesProvider.notifier).setEnabled(next);
    await _save(cur.hero.copyWith(crtScanlinesEnabled: next));
  }

  Future<String> claimWeeklyRaidChest() async {
    final cur = state.value;
    if (cur == null) return 'Not ready.';
    final nowUtc = clock.now().toUtc();
    if (cur.hero.currentWeeklyRaidDamage(nowUtc) < 300) {
      return 'Deal 300 weekly raid damage first!';
    }
    if (cur.hero.isWeeklyRaidClaimed(nowUtc)) {
      return 'This week\'s Raid Chest is already opened.';
    }
    _audio.playSfx(AudioAssets.sfxVictory);
    await _save(
      cur.hero.copyWith(
        weeklyRaidWeekKey: formatWeekKey(nowUtc),
        weeklyRaidClaimed: true,
        xp: cur.hero.xp + 150,
        gold: cur.hero.gold + 100,
      ),
      playLevelUpCheck: true,
      rewardPopup: 'RAID CHEST! +150 XP  +100 G',
      rewardSubline: 'Weekly Shadow Titan defeated!',
    );
    return 'Opened Weekly Raid Chest! +150 XP, +100 Gold.';
  }

  Future<void> toggleInnRest() async {
    final cur = state.value;
    if (cur == null) return;
    final nowUtc = clock.now().toUtc();
    if (cur.hero.isInnResting(nowUtc)) {
      await _save(cur.hero.copyWith(clearInnRest: true));
    } else {
      await _save(
        cur.hero.copyWith(innRestUntilUtc: nowUtc.add(const Duration(hours: 24))),
        rewardPopup: 'SANCTUARY INN REST (24H)',
        rewardSubline: 'Pet cozy. Clean streak protected!',
      );
    }
  }

  Future<void> completeUrgeSurf({
    required int urgeBefore,
    required int urgeAfter,
    String mood = 'Stressed',
  }) async {
    final cur = state.value;
    if (cur == null) return;
    final nowUtc = clock.now().toUtc();
    final entry = UrgeMoodLog(
      id: _uuid.v4(),
      timestampUtc: nowUtc,
      mood: mood,
      intensityBefore: urgeBefore.clamp(1, 10),
      intensityAfter: urgeAfter.clamp(1, 10),
      tacticUsed: '90s Urge Surf',
      defeated: true,
      note: 'Completed 90-second MBRP Pixel Wave Urge Surf (Cue Extinction Rep)',
      updatedAtUtc: nowUtc,
    );
    _audio.playSfx(AudioAssets.sfxVictory);
    final withRaid = _applyRaidDamage(cur.hero, 35, nowUtc);
    await _save(
      withRaid.copyWith(
        extinctionReps: cur.hero.extinctionReps + 1,
        urgesSurvived: cur.hero.urgesSurvived + 1,
        urgeLogs: [entry, ...cur.hero.urgeLogs],
        xp: cur.hero.xp + 35,
        gold: cur.hero.gold + 25,
        hp: (cur.hero.hp + 8).clamp(0, 100),
      ),
      playLevelUpCheck: true,
      rewardPopup: 'EXTINCTION REP #${cur.hero.extinctionReps + 1}!',
      rewardSubline: '+35 XP  +25 G  -35 RAID DMG',
    );
  }

  Future<void> completeTippSkill(String skillTitle) async {
    final cur = state.value;
    if (cur == null) return;
    final nowUtc = clock.now().toUtc();
    final entry = UrgeMoodLog(
      id: _uuid.v4(),
      timestampUtc: nowUtc,
      mood: 'Stressed',
      intensityBefore: 8,
      intensityAfter: 3,
      tacticUsed: 'DBT TIPP Reset',
      defeated: true,
      note: 'Completed DBT TIPP: $skillTitle',
      updatedAtUtc: nowUtc,
    );
    _audio.playSfx(AudioAssets.sfxCoin);
    final withRaid = _applyRaidDamage(cur.hero, 30, nowUtc);
    await _save(
      withRaid.copyWith(
        tippResetsCompleted: cur.hero.tippResetsCompleted + 1,
        urgesSurvived: cur.hero.urgesSurvived + 1,
        urgeLogs: [entry, ...cur.hero.urgeLogs],
        xp: cur.hero.xp + 25,
        gold: cur.hero.gold + 15,
        hp: (cur.hero.hp + 6).clamp(0, 100),
      ),
      playLevelUpCheck: true,
      rewardPopup: 'TIPP RESET! +25 XP  +15 G',
      rewardSubline: '$skillTitle (-30 RAID DMG)',
    );
  }

  Future<void> togglePerimeterDefense(String defenseId) async {
    final cur = state.value;
    if (cur == null) return;
    final next = List<String>.from(cur.hero.perimeterDefenses);
    final adding = !next.contains(defenseId);
    if (adding) {
      next.add(defenseId);
      _audio.playSfx(AudioAssets.sfxCoin);
    } else {
      next.remove(defenseId);
    }
    await _save(
      cur.hero.copyWith(perimeterDefenses: next),
      rewardPopup: adding ? 'PERIMETER ARMOR UP!' : null,
      rewardSubline: adding ? 'JITAI cue risk lowered.' : null,
    );
  }

  Future<void> updateIdentityCreed(String creed) async {
    final cur = state.value;
    if (cur == null || creed.trim().isEmpty) return;
    await _save(
      cur.hero.copyWith(identityCreed: creed.trim()),
      rewardPopup: 'IDENTITY CREED FORGED!',
    );
  }

  Future<void> saveFutureVisions(List<String> visions) async {
    final cur = state.value;
    if (cur == null) return;
    final cleaned = visions.map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    if (cleaned.isEmpty) return;
    await _save(
      cur.hero.copyWith(futureVisions: cleaned),
      rewardPopup: 'VISION CRYSTAL CHARGED!',
      rewardSubline: '${cleaned.length} Future-Self scenes saved.',
    );
  }

  Future<void> completeCyclicSigh({
    required int urgeBefore,
    required int urgeAfter,
  }) async {
    final cur = state.value;
    if (cur == null) return;
    final nowUtc = clock.now().toUtc();
    final entry = UrgeMoodLog(
      id: _uuid.v4(),
      timestampUtc: nowUtc,
      mood: 'Anxious',
      intensityBefore: urgeBefore.clamp(1, 10),
      intensityAfter: urgeAfter.clamp(1, 10),
      tacticUsed: 'Cyclic Sighing',
      defeated: true,
      note: 'Stanford Cyclic Physiological Sigh (5 vagal resonance cycles)',
      updatedAtUtc: nowUtc,
    );
    _audio.playSfx(AudioAssets.sfxVictory);
    final withRaid = _applyRaidDamage(cur.hero, 35, nowUtc);
    await _save(
      withRaid.copyWith(
        vagalSighSessions: cur.hero.vagalSighSessions + 1,
        urgesSurvived: cur.hero.urgesSurvived + 1,
        urgeLogs: [entry, ...cur.hero.urgeLogs],
        xp: cur.hero.xp + 30,
        gold: cur.hero.gold + 20,
        hp: (cur.hero.hp + 10).clamp(0, 100),
      ),
      playLevelUpCheck: true,
      rewardPopup: 'VAGAL SIGH! +30 XP  +20 G',
      rewardSubline: 'HRV boosted & -35 RAID DMG',
    );
  }

  Future<void> toggleBioShieldPillar(String pillarId) async {
    final cur = state.value;
    if (cur == null) return;
    final today = formatDateKey(clock.now());
    final isNewDay = cur.hero.bioShieldDateKey != today;
    final list = isNewDay ? <String>[] : List<String>.from(cur.hero.bioShieldToday);
    final adding = !list.contains(pillarId);
    if (adding) {
      list.add(pillarId);
      _audio.playSfx(AudioAssets.sfxCoin);
    } else {
      list.remove(pillarId);
    }
    final nowUtc = clock.now().toUtc();
    final base = adding ? _applyRaidDamage(cur.hero, 20, nowUtc) : cur.hero;
    await _save(
      base.copyWith(
        bioShieldDateKey: today,
        bioShieldToday: list,
        xp: cur.hero.xp + (adding ? 20 : 0),
        gold: cur.hero.gold + (adding ? 10 : 0),
      ),
      playLevelUpCheck: adding,
      rewardPopup: adding ? 'BIO-SHIELD +20 XP!' : null,
      rewardSubline: adding ? 'D2 & circadian protection raised.' : null,
    );
  }

  Future<void> completeBehavioralActivation(String title) async {
    final cur = state.value;
    if (cur == null) return;
    final nowUtc = clock.now().toUtc();
    final entry = UrgeMoodLog(
      id: _uuid.v4(),
      timestampUtc: nowUtc,
      mood: 'Bored',
      intensityBefore: 6,
      intensityAfter: 2,
      tacticUsed: 'Behavioral Activation',
      defeated: true,
      note: 'Behavioral Activation: $title',
      updatedAtUtc: nowUtc,
    );
    _audio.playSfx(AudioAssets.sfxCoin);
    final withRaid = _applyRaidDamage(cur.hero, 25, nowUtc);
    await _save(
      withRaid.copyWith(
        activationsCompleted: cur.hero.activationsCompleted + 1,
        urgesSurvived: cur.hero.urgesSurvived + 1,
        urgeLogs: [entry, ...cur.hero.urgeLogs],
        xp: cur.hero.xp + 20,
        gold: cur.hero.gold + 15,
      ),
      playLevelUpCheck: true,
      rewardPopup: 'REAL REWARD! +20 XP  +15 G',
      rewardSubline: title,
    );
  }

  Future<void> saveBpsAssessment(List<int> scores) async {
    final cur = state.value;
    if (cur == null) return;
    final nowUtc = clock.now().toUtc();
    final entry = BpsAssessment(
      id: _uuid.v4(),
      timestampUtc: nowUtc,
      scores: scores.map((e) => e.clamp(0, 2)).toList(),
      updatedAtUtc: nowUtc,
    );
    _audio.playSfx(AudioAssets.sfxCoin);
    await _save(
      cur.hero.copyWith(
        bpsAssessments: [entry, ...cur.hero.bpsAssessments],
        xp: cur.hero.xp + 30,
        gold: cur.hero.gold + 20,
      ),
      playLevelUpCheck: true,
      rewardPopup: 'BPS-5 LOGGED! +30 XP  +20 G',
      rewardSubline: 'Score ${entry.totalScore}/10 (${entry.clinicalBand})',
    );
  }

  Future<void> saveAbcChain({
    required String antecedent,
    required String behaviorImpulse,
    required String shortTermIllusion,
    required String longTermReality,
    required String replacementAction,
  }) async {
    final cur = state.value;
    if (cur == null) return;
    if (antecedent.trim().isEmpty || replacementAction.trim().isEmpty) return;
    final nowUtc = clock.now().toUtc();
    final chain = AbcTriggerChain(
      id: _uuid.v4(),
      timestampUtc: nowUtc,
      antecedent: antecedent.trim(),
      behaviorImpulse: behaviorImpulse.trim(),
      shortTermIllusion: shortTermIllusion.trim(),
      longTermReality: longTermReality.trim(),
      replacementAction: replacementAction.trim(),
      updatedAtUtc: nowUtc,
    );
    _audio.playSfx(AudioAssets.sfxCoin);
    final withRaid = _applyRaidDamage(cur.hero, 30, nowUtc);
    await _save(
      withRaid.copyWith(
        abcChains: [chain, ...cur.hero.abcChains],
        xp: cur.hero.xp + 30,
        gold: cur.hero.gold + 20,
      ),
      playLevelUpCheck: true,
      rewardPopup: 'ABC CHAIN SEALED! +30 XP',
      rewardSubline: 'Trigger loop dissected (-30 RAID DMG)',
    );
  }

  Future<void> deleteAbcChain(String id) async {
    final cur = state.value;
    if (cur == null) return;
    final nowUtc = clock.now().toUtc();
    await _save(
      cur.hero.copyWith(
        abcChains: cur.hero.abcChains
            .map((c) => c.id == id ? c.copyWith(isDeleted: true, updatedAtUtc: nowUtc) : c)
            .toList(),
      ),
    );
  }

  Future<void> setSfxEnabled(bool enabled) async {
    final cur = state.value;
    if (cur == null) return;
    _audio.sfxEnabled = enabled;
    await _save(cur.hero.copyWith(sfxEnabled: enabled));
  }

  Future<void> setHeroClass(String classId) async {
    final cur = state.value;
    if (cur == null) return;
    await _save(cur.hero.copyWith(heroClassId: classId));
  }

  Future<bool> dailyPledge() async {
    final cur = state.value;
    if (cur == null) return false;
    final today = formatDateKey(clock.now());
    if (cur.hero.pledgeDates.contains(today)) return false;
    final xpBonus = 30 + cur.hero.heroClass.pledgeBonusXp;
    final hpBonus = cur.hero.equippedGearId == 'gear_emerald_cloak' ? 10 : 5;
    final nowUtc = clock.now().toUtc();
    final withRaid = _applyRaidDamage(cur.hero, 40, nowUtc);
    _audio.playSfx(AudioAssets.sfxCoin);
    await _save(
      withRaid.copyWith(
        pledgeDates: [...cur.hero.pledgeDates, today],
        xp: cur.hero.xp + xpBonus,
        gold: cur.hero.gold + 20,
        hp: (cur.hero.hp + hpBonus).clamp(0, 100),
        totalCleanDays: math.max(cur.hero.totalCleanDays + 1, cur.hero.currentDays(nowUtc)),
      ),
      playLevelUpCheck: true,
      rewardPopup: 'PLEDGE SEALED! +$xpBonus XP  +20 G',
      rewardSubline: 'Weekly Raid Boss took -40 DMG!',
    );
    return true;
  }

  Future<void> toggleHaltFlag(String flag) async {
    final cur = state.value;
    if (cur == null) return;
    final today = formatDateKey(clock.now());
    final firstCheckToday = cur.hero.haltDateKey != today;
    final existing = firstCheckToday ? <String>[] : List<String>.from(cur.hero.haltFlagsToday);
    if (existing.contains(flag)) {
      existing.remove(flag);
    } else {
      existing.add(flag);
    }
    await _save(
      cur.hero.copyWith(
        haltDateKey: today,
        haltFlagsToday: existing,
        xp: cur.hero.xp + (firstCheckToday ? 15 : 0),
        gold: cur.hero.gold + (firstCheckToday ? 10 : 0),
      ),
      playLevelUpCheck: true,
    );
  }

  Future<String> claimOverworldChest(OverworldMilestoneDef m) async {
    final cur = state.value;
    if (cur == null) return 'Not ready.';
    final days = cur.hero.currentDays(clock.now().toUtc());
    if (days < m.day) return 'Reach Day ${m.day} to open ${m.shrineName} Chest.';
    if (cur.hero.claimedMilestoneDays.contains(m.day)) {
      return 'Already claimed ${m.shrineName} Chest.';
    }
    _audio.playSfx(AudioAssets.sfxVictory);
    await _save(
      cur.hero.copyWith(
        claimedMilestoneDays: [...cur.hero.claimedMilestoneDays, m.day],
        xp: cur.hero.xp + m.chestXp,
        gold: cur.hero.gold + m.chestGold,
      ),
      playLevelUpCheck: true,
    );
    return 'Opened ${m.shrineName} Chest! +${m.chestXp} XP, +${m.chestGold} Gold.';
  }

  Future<void> recordUrgeWin() async {
    final cur = state.value;
    if (cur == null) return;
    _audio.playSfx(AudioAssets.sfxCoin);
    await _save(
      cur.hero.copyWith(
        urgesSurvived: cur.hero.urgesSurvived + 1,
        xp: cur.hero.xp + 25,
        gold: cur.hero.gold + 15,
        hp: (cur.hero.hp + 5).clamp(0, 100),
      ),
      playLevelUpCheck: true,
    );
  }

  Future<void> logUrgeMood({
    required String mood,
    required int intensityBefore,
    required int intensityAfter,
    required String tacticUsed,
    required bool defeated,
    String note = '',
  }) async {
    final cur = state.value;
    if (cur == null) return;
    final nowUtc = clock.now().toUtc();
    final entry = UrgeMoodLog(
      id: _uuid.v4(),
      timestampUtc: nowUtc,
      mood: mood,
      intensityBefore: intensityBefore.clamp(1, 10),
      intensityAfter: intensityAfter.clamp(1, 10),
      tacticUsed: tacticUsed,
      defeated: defeated,
      note: note.trim(),
      updatedAtUtc: nowUtc,
    );
    _audio.playSfx(AudioAssets.sfxCoin);
    await _save(
      cur.hero.copyWith(
        urgeLogs: [entry, ...cur.hero.urgeLogs],
        urgesSurvived: cur.hero.urgesSurvived + (defeated ? 1 : 0),
        xp: cur.hero.xp + (defeated ? 25 : 10),
        gold: cur.hero.gold + (defeated ? 15 : 5),
      ),
      playLevelUpCheck: true,
    );
  }

  Future<void> saveClinicalCheckIn(List<int> answers) async {
    final cur = state.value;
    if (cur == null) return;
    final nowUtc = clock.now().toUtc();
    final entry = ClinicalCheckIn(
      id: _uuid.v4(),
      timestampUtc: nowUtc,
      answers: answers.map((e) => e.clamp(0, 4)).toList(),
      updatedAtUtc: nowUtc,
    );
    _audio.playSfx(AudioAssets.sfxCoin);
    await _save(
      cur.hero.copyWith(
        clinicalCheckIns: [entry, ...cur.hero.clinicalCheckIns],
        xp: cur.hero.xp + 30,
        gold: cur.hero.gold + 20,
      ),
      playLevelUpCheck: true,
    );
  }

  Future<void> saveThoughtRecord({
    required String distortion,
    required String automaticThought,
    required String reframe,
  }) async {
    final cur = state.value;
    if (cur == null) return;
    if (automaticThought.trim().isEmpty || reframe.trim().isEmpty) return;
    final nowUtc = clock.now().toUtc();
    final entry = CbtThoughtRecord(
      id: _uuid.v4(),
      timestampUtc: nowUtc,
      distortion: distortion,
      automaticThought: automaticThought.trim(),
      reframe: reframe.trim(),
      updatedAtUtc: nowUtc,
    );
    _audio.playSfx(AudioAssets.sfxCoin);
    await _save(
      cur.hero.copyWith(
        thoughtRecords: [entry, ...cur.hero.thoughtRecords],
        xp: cur.hero.xp + 25,
        gold: cur.hero.gold + 15,
      ),
      playLevelUpCheck: true,
    );
  }

  Future<void> toggleActValue(String value) async {
    final cur = state.value;
    if (cur == null) return;
    final next = List<String>.from(cur.hero.actValues);
    if (next.contains(value)) {
      if (next.length > 1) next.remove(value);
    } else {
      next.add(value);
    }
    await _save(cur.hero.copyWith(actValues: next));
  }

  Future<void> recordBossVictory({int comboBonus = 0}) async {
    final cur = state.value;
    if (cur == null) return;
    final nowUtc = clock.now().toUtc();
    final withRaid = _applyRaidDamage(cur.hero, 60, nowUtc);
    _audio.playSfx(AudioAssets.sfxVictory);
    await _save(
      withRaid.copyWith(
        bossesDefeated: cur.hero.bossesDefeated + 1,
        urgesSurvived: cur.hero.urgesSurvived + 1,
        xp: cur.hero.xp + 75 + comboBonus,
        gold: cur.hero.gold + 40,
        hp: (cur.hero.hp + 10).clamp(0, 100),
      ),
      playLevelUpCheck: true,
      rewardPopup: 'BOSS SLAIN! +${75 + comboBonus} XP  +40 G',
      rewardSubline: 'Weekly Raid Boss took -60 DMG!',
    );
  }

  Future<bool> completeScienceLesson(String lessonId) async {
    final cur = state.value;
    if (cur == null) return false;
    if (cur.hero.completedLessonIds.contains(lessonId)) return false;
    final bonus = cur.hero.heroClassId == 'sage' ? 25 : 15;
    _audio.playSfx(AudioAssets.sfxCoin);
    await _save(
      cur.hero.copyWith(
        completedLessonIds: [...cur.hero.completedLessonIds, lessonId],
        xp: cur.hero.xp + bonus,
        gold: cur.hero.gold + 10,
      ),
      playLevelUpCheck: true,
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
    final streakBefore = cur.hero.currentStreak(nowUtc).inSeconds;
    final newBest = math.max(cur.hero.bestStreakSeconds, streakBefore);
    final newCleanDays = math.max(cur.hero.totalCleanDays, streakBefore ~/ 86400);

    final rec = RelapseRecord(
      id: _uuid.v4(),
      isFullRelapse: isFullRelapse,
      timestampUtc: eventUtc,
      streakSecondsBeforeRelapse: streakBefore,
      triggers: triggers.isEmpty ? const ['Late Night'] : List<String>.from(triggers),
      contextDevice: contextDevice,
      note: note.trim().isEmpty ? 'Logged honestly to spot the trigger.' : note.trim(),
      updatedAtUtc: nowUtc,
    );

    final nextList = [rec, ...cur.hero.relapses]
      ..sort((a, b) => b.timestampUtc.compareTo(a.timestampUtc));

    if (isFullRelapse) {
      await _save(
        cur.hero.copyWith(
          startTimeUtc: eventUtc.isAfter(nowUtc) ? nowUtc : eventUtc,
          bestStreakSeconds: newBest,
          totalCleanDays: newCleanDays,
          hp: math.max(10, cur.hero.hp - 25),
          xp: cur.hero.xp + 10,
          chaserShieldUntilUtc: nowUtc.add(const Duration(hours: 72)),
          relapses: nextList,
        ),
      );
    } else {
      await _save(
        cur.hero.copyWith(
          hp: math.max(15, cur.hero.hp - 10),
          xp: cur.hero.xp + 15,
          urgesSurvived: cur.hero.urgesSurvived + 1,
          relapses: nextList,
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
    await _save(cur.hero.copyWith(relapses: next));
  }

  Future<void> deleteRelapse(String id) async {
    final cur = state.value;
    if (cur == null) return;
    final nowUtc = clock.now().toUtc();
    final next = cur.hero.relapses
        .map((r) => r.id == id ? r.copyWith(isDeleted: true, updatedAtUtc: nowUtc) : r)
        .toList();
    await _save(cur.hero.copyWith(relapses: next));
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
        cur.hero.activeScrolls.any((s) => s.milestoneDay == milestoneDay);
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
    _audio.playSfx(AudioAssets.sfxCoin);
    await _save(
      cur.hero.copyWith(
        journalScrolls: [scroll, ...cur.hero.journalScrolls],
        xp: cur.hero.xp + xpGain,
        gold: cur.hero.gold + goldGain,
      ),
      playLevelUpCheck: true,
    );
  }

  Future<void> deleteScroll(String id) async {
    final cur = state.value;
    if (cur == null) return;
    final nowUtc = clock.now().toUtc();
    await _save(
      cur.hero.copyWith(
        journalScrolls: cur.hero.journalScrolls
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
    await _save(cur.hero.copyWith(ifThenSpells: [...cur.hero.ifThenSpells, spell]));
  }

  Future<void> castSpell(String id) async {
    final cur = state.value;
    if (cur == null) return;
    final nowUtc = clock.now().toUtc();
    await _save(
      cur.hero.copyWith(
        ifThenSpells: cur.hero.ifThenSpells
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
      cur.hero.copyWith(
        ifThenSpells: cur.hero.ifThenSpells
            .map((s) => s.id == id ? s.copyWith(isDeleted: true, updatedAtUtc: nowUtc) : s)
            .toList(),
      ),
    );
  }

  Future<String> buyOrEquipPet(PixelPetDef pet) async {
    final cur = state.value;
    if (cur == null) return 'Not ready.';
    if (cur.hero.ownedPets.contains(pet.id)) {
      await _save(cur.hero.copyWith(activePetId: pet.id));
      return 'Equipped ${pet.name}!';
    }
    if (cur.hero.gold < pet.costGold) return 'Need ${pet.costGold - cur.hero.gold} more Gold.';
    _audio.playSfx(AudioAssets.sfxCoin);
    await _save(
      cur.hero.copyWith(
        gold: cur.hero.gold - pet.costGold,
        ownedPets: [...cur.hero.ownedPets, pet.id],
        activePetId: pet.id,
      ),
    );
    return 'Unlocked and equipped ${pet.name}!';
  }

  Future<String> buyOrEquipGear(GearItemDef item) async {
    final cur = state.value;
    if (cur == null) return 'Not ready.';
    if (cur.hero.ownedGear.contains(item.id)) {
      await _save(cur.hero.copyWith(equippedGearId: item.id));
      return 'Equipped ${item.name}!';
    }
    if (cur.hero.gold < item.costGold) return 'Need ${item.costGold - cur.hero.gold} more Gold.';
    _audio.playSfx(AudioAssets.sfxCoin);
    await _save(
      cur.hero.copyWith(
        gold: cur.hero.gold - item.costGold,
        ownedGear: [...cur.hero.ownedGear, item.id],
        equippedGearId: item.id,
      ),
    );
    return 'Forged and equipped ${item.name}!';
  }

  Future<String> buyHealthPotion() async {
    final cur = state.value;
    if (cur == null) return 'Not ready.';
    if (cur.hero.hp >= 100) return 'HP is already full (100/100).';
    if (cur.hero.gold < 25) return 'Need 25 Gold for a Health Potion.';
    _audio.playSfx(AudioAssets.sfxCoin);
    await _save(cur.hero.copyWith(gold: cur.hero.gold - 25, hp: (cur.hero.hp + 15).clamp(0, 100)));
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
    await _save(cur.hero.copyWith(customRewards: [...cur.hero.customRewards, rw]));
  }

  Future<String> claimCustomReward(CustomReward rw) async {
    final cur = state.value;
    if (cur == null) return 'Not ready.';
    if (cur.hero.gold < rw.costGold) return 'Need ${rw.costGold - cur.hero.gold} more Gold.';
    _audio.playSfx(AudioAssets.sfxCoin);
    await _save(cur.hero.copyWith(gold: cur.hero.gold - rw.costGold));
    return 'Claimed "${rw.title}" (-${rw.costGold} G). Enjoy guilt-free!';
  }

  Future<void> updateProfile({String? heroName, String? whyQuitting}) async {
    final cur = state.value;
    if (cur == null) return;
    await _save(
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
      localState: cur.hero,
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
    return const JsonEncoder.withIndent('  ').convert(cur.hero.toJson());
  }

  Future<String> importBackupJson(String raw) async {
    try {
      final imported = RpgHeroState.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      final cur = state.value;
      if (cur == null) return 'Not ready.';
      await _save(RpgSyncService.mergeStates(cur.hero, imported));
      return 'Backup imported and merged cleanly.';
    } catch (e) {
      return 'Invalid JSON backup: $e';
    }
  }
}
