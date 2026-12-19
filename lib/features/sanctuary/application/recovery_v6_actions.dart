part of 'recovery_controller.dart';

/// v6.0 Actions: 5-Theme Engine, Milestone Chronicle Journal, 30-Lesson Neuro
/// Codex, Dopamine Menu, Perimeter Fortifications, Dusk Debrief, Curfew Shield,
/// AI Context Snapshot, and Opt-In Desktop Local AI Bridge.
mixin _RecoveryV6Mixin on AsyncNotifier<AppViewState> {
  RecoveryStorage get _storage;
  RpgSfxService get _sfx;
  RewardPopupEvent _nextPopup(AppViewState cur, String msg, {int xp = 0, int gold = 0});
  Future<void> _autoSyncIfConfigured(AppViewState current);

  Future<void> setTheme(RpgThemeId themeId) async {
    ref.read(activeThemeProvider.notifier).setTheme(themeId);
    final cur = state.value;
    if (cur == null) return;
    final nowUtc = ref.read(clockProvider).now().toUtc();
    final nextState = cur.streakState.copyWith(
      selectedThemeId: themeId.id,
      updatedAtUtc: nowUtc,
    );
    await _storage.saveStreakState(nextState);
    if (!ref.mounted) return;
    unawaited(_sfx.play(
      RpgSfx.tapGlass,
      enabled: cur.sfxEnabled,
      retroMode: AppThemeEngine.specFor(themeId).useRetroAudio,
    ));
    final updated = cur.copyWith(streakState: nextState);
    state = AsyncData(updated);
    unawaited(_syncAiBridgeIfEnabled(updated));
  }

  Future<void> saveMilestoneJournalEntry({
    required String entryType,
    int? milestoneDay,
    required String howCompleted,
    required String hardestMoments,
    required String whatWorked,
    required String futureMessage,
    required String mood,
    required int energyLevel,
    required int urgePeak,
  }) async {
    final cur = state.value;
    if (cur == null) return;
    final nowUtc = ref.read(clockProvider).now().toUtc();
    final entry = MilestoneJournalEntry(
      id: ref.read(uuidProvider).v4(),
      entryType: entryType,
      milestoneDay: milestoneDay,
      howCompleted: howCompleted.trim(),
      hardestMoments: hardestMoments.trim(),
      whatWorked: whatWorked.trim(),
      futureMessage: futureMessage.trim(),
      mood: mood,
      energyLevel: energyLevel.clamp(1, 5),
      urgePeak: urgePeak.clamp(1, 10),
      createdAtUtc: nowUtc,
      updatedAtUtc: nowUtc,
    );
    final xpGain = milestoneDay != null ? 55 : 25;
    final goldGain = milestoneDay != null ? 25 : 10;
    final nextState = cur.streakState.copyWith(
      xp: cur.streakState.xp + xpGain,
      gold: cur.streakState.gold + goldGain,
      wisXp: cur.streakState.wisXp + xpGain,
      milestoneEntries: [entry, ...cur.streakState.milestoneEntries],
      updatedAtUtc: nowUtc,
    );
    await _storage.saveStreakState(nextState);
    if (!ref.mounted) return;
    unawaited(_sfx.play(RpgSfx.chest, enabled: cur.sfxEnabled));
    final updated = cur.copyWith(
      streakState: nextState,
      lastReward: _nextPopup(cur, '${entry.displayTitle} Sealed', xp: xpGain, gold: goldGain),
    );
    state = AsyncData(updated);
    unawaited(_syncAiBridgeIfEnabled(updated));
    unawaited(_autoSyncIfConfigured(updated));
  }

  Future<void> softDeleteMilestoneEntry(String entryId) async {
    final cur = state.value;
    if (cur == null) return;
    final nowUtc = ref.read(clockProvider).now().toUtc();
    final nextEntries = cur.streakState.milestoneEntries
        .map((e) => e.id == entryId ? e.copyWith(isDeleted: true, updatedAtUtc: nowUtc) : e)
        .toList();
    final nextState = cur.streakState.copyWith(
      milestoneEntries: nextEntries,
      updatedAtUtc: nowUtc,
    );
    await _storage.saveStreakState(nextState);
    if (!ref.mounted) return;
    final updated = cur.copyWith(streakState: nextState);
    state = AsyncData(updated);
    unawaited(_syncAiBridgeIfEnabled(updated));
    unawaited(_autoSyncIfConfigured(updated));
  }

  Future<bool> completeCodexLesson(String lessonId) async {
    final cur = state.value;
    if (cur == null) return false;
    if (cur.streakState.completedCodexLessons.contains(lessonId)) return false;
    final nowUtc = ref.read(clockProvider).now().toUtc();
    final nextState = cur.streakState.copyWith(
      xp: cur.streakState.xp + 25,
      gold: cur.streakState.gold + 10,
      wisXp: cur.streakState.wisXp + 30,
      completedCodexLessons: [...cur.streakState.completedCodexLessons, lessonId],
      updatedAtUtc: nowUtc,
    );
    await _storage.saveStreakState(nextState);
    if (!ref.mounted) return true;
    unawaited(_sfx.play(RpgSfx.spellCast, enabled: cur.sfxEnabled));
    final updated = cur.copyWith(
      streakState: nextState,
      lastReward: _nextPopup(cur, 'Codex Mastery Unlocked', xp: 25, gold: 10),
    );
    state = AsyncData(updated);
    unawaited(_syncAiBridgeIfEnabled(updated));
    unawaited(_autoSyncIfConfigured(updated));
    return true;
  }

  Future<void> togglePerimeterFortification(String id) async {
    final cur = state.value;
    if (cur == null) return;
    final nowUtc = ref.read(clockProvider).now().toUtc();
    final current = List<String>.from(cur.streakState.perimeterFortifications);
    final adding = !current.contains(id);
    if (adding) {
      current.add(id);
    } else {
      current.remove(id);
    }
    final nextState = cur.streakState.copyWith(
      perimeterFortifications: current,
      xp: cur.streakState.xp + (adding ? 15 : 0),
      wilXp: cur.streakState.wilXp + (adding ? 15 : 0),
      updatedAtUtc: nowUtc,
    );
    await _storage.saveStreakState(nextState);
    if (!ref.mounted) return;
    final updated = cur.copyWith(
      streakState: nextState,
      lastReward: adding ? _nextPopup(cur, 'Perimeter Fortified', xp: 15) : cur.lastReward,
    );
    state = AsyncData(updated);
    unawaited(_syncAiBridgeIfEnabled(updated));
  }

  Future<void> completeDopamineItem(DopamineMenuItem item) async {
    final cur = state.value;
    if (cur == null) return;
    final nowUtc = ref.read(clockProvider).now().toUtc();
    final nextState = cur.streakState.copyWith(
      xp: cur.streakState.xp + item.xp,
      gold: cur.streakState.gold + 8,
      vitXp: cur.streakState.vitXp + 15,
      dopamineCompletions: cur.streakState.dopamineCompletions + 1,
      updatedAtUtc: nowUtc,
    );
    await _storage.saveStreakState(nextState);
    if (!ref.mounted) return;
    unawaited(_sfx.play(RpgSfx.chest, enabled: cur.sfxEnabled));
    final updated = cur.copyWith(
      streakState: nextState,
      lastReward: _nextPopup(cur, 'Dopamine Shift: ${item.title}', xp: item.xp, gold: 8),
    );
    state = AsyncData(updated);
    unawaited(_syncAiBridgeIfEnabled(updated));
  }

  Future<bool> completeDuskDebrief({String note = ''}) async {
    final cur = state.value;
    if (cur == null) return false;
    final nowUtc = ref.read(clockProvider).now().toUtc();
    final today = formatUtcDateKey(nowUtc);
    if (cur.streakState.duskDebriefDates.contains(today)) return false;
    final nextState = cur.streakState.copyWith(
      xp: cur.streakState.xp + 20,
      gold: cur.streakState.gold + 10,
      wisXp: cur.streakState.wisXp + 20,
      duskDebriefDates: [...cur.streakState.duskDebriefDates, today],
      updatedAtUtc: nowUtc,
    );
    await _storage.saveStreakState(nextState);
    if (!ref.mounted) return true;
    unawaited(_sfx.play(RpgSfx.spellCast, enabled: cur.sfxEnabled));
    final updated = cur.copyWith(
      streakState: nextState,
      lastReward: _nextPopup(cur, 'Dusk Debrief Sealed', xp: 20, gold: 10),
    );
    state = AsyncData(updated);
    unawaited(_syncAiBridgeIfEnabled(updated));
    unawaited(_autoSyncIfConfigured(updated));
    return true;
  }

  Future<void> setCurfewConfig({required bool enabled, required int hour}) async {
    final cur = state.value;
    if (cur == null) return;
    final nowUtc = ref.read(clockProvider).now().toUtc();
    final nextState = cur.streakState.copyWith(
      curfewEnabled: enabled,
      curfewHour: hour.clamp(20, 23),
      updatedAtUtc: nowUtc,
    );
    await _storage.saveStreakState(nextState);
    if (!ref.mounted) return;
    state = AsyncData(cur.copyWith(streakState: nextState));
  }

  Future<String?> setLocalAiBridgeEnabled(bool enabled) async {
    final cur = state.value;
    if (cur == null) return null;
    final nowUtc = ref.read(clockProvider).now().toUtc();
    final nextState = cur.streakState.copyWith(
      localAiBridgeEnabled: enabled,
      updatedAtUtc: nowUtc,
    );
    await _storage.saveStreakState(nextState);
    if (!ref.mounted) return null;
    final updated = cur.copyWith(streakState: nextState);
    state = AsyncData(updated);
    if (enabled) {
      return _syncAiBridgeIfEnabled(updated);
    }
    return null;
  }

  String buildAiContextSnapshot(AppViewState cur) {
    final nowUtc = ref.read(clockProvider).now().toUtc();
    final s = cur.streakState;
    final risk = PersonalRecoveryAlgorithm.assessRisk(
      state: s,
      logs: cur.urgeLogs,
      nowUtc: nowUtc,
    );
    final triggerCounts = <String, int>{};
    for (final l in cur.urgeLogs) {
      for (final t in l.triggers) {
        triggerCounts[t] = (triggerCounts[t] ?? 0) + 1;
      }
    }
    final topTriggers = triggerCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final activeHalt = s.haltFlags.entries
        .where((e) => e.value)
        .map((e) => e.key)
        .join(', ');
    final journals = s.activeMilestoneEntries.take(5).map((e) => e.toMarkdown()).join('\n');

    return '''# AT Recovery RPG ("The Eclipse Chronicle") — AI Coach Context Snapshot
- **Lampbearer:** ${s.lampbearerName} | **Guiding Vow:** ${s.guidingVow.title}
- **Current Streak:** ${s.currentDays(nowUtc)} days (Best: ${s.effectiveBestDays(nowUtc)} days)
- **Sovereignty Ratio:** ${s.sovereigntyRatioPercent(nowUtc)}% | **Hours Reclaimed:** ${s.hoursReclaimed(nowUtc).toStringAsFixed(1)}h
- **Level:** ${s.level} (${s.xp} XP, ${s.gold} Gold) | **Bosses Defeated:** ${s.bossKills}
- **Live Risk Score:** ${risk.score}/100 (${risk.isHighAlert ? 'HIGH ALERT' : 'STEADY'}) — ${risk.drivers.join('; ')}
- **72h Chaser Shield Active:** ${s.isChaserShieldActive(nowUtc) ? 'YES' : 'No'}
- **Active HALT-B Flags:** ${activeHalt.isEmpty ? 'None' : activeHalt}
- **Top Triggers:** ${topTriggers.take(4).map((e) => '${e.key} (${e.value})').join(', ')}
- **Why I Started:** ${s.whyIStarted}
- **Codex Mastery:** ${s.completedCodexLessons.length}/30 lessons | **Perimeter Defense:** ${s.perimeterDefenseScore()}%

## Latest Milestone Chronicle Entries
${journals.isEmpty ? '_No chronicle entries recorded yet._' : journals}
''';
  }

  Future<String?> _syncAiBridgeIfEnabled(AppViewState cur) async {
    if (!cur.streakState.localAiBridgeEnabled || !AiBridgePlatform.supportsLocalFolder) {
      return null;
    }
    final nowUtc = ref.read(clockProvider).now().toUtc();
    final stateJson = const JsonEncoder.withIndent('  ').convert(cur.toSnapshot(nowUtc).toJson());
    final journalMd = cur.streakState.activeMilestoneEntries
        .map((e) => e.toMarkdown())
        .join('\n---\n');
    final briefing = buildAiContextSnapshot(cur);
    return AiBridgePlatform.syncLocalBridge(
      stateJson: stateJson,
      journalMarkdown: journalMd.isEmpty ? '# Milestone Chronicle Journal\n\nNo entries yet.\n' : journalMd,
      coachBriefingMarkdown: briefing,
    );
  }
}
