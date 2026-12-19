import 'package:at_recovery_rpg/core/engine/rpg_sfx_service.dart';
import 'package:at_recovery_rpg/core/security/app_lock_service.dart';
import 'package:at_recovery_rpg/core/storage/recovery_storage.dart';
import 'package:at_recovery_rpg/core/theme/app_theme_engine.dart';
import 'package:at_recovery_rpg/features/ai_coach/presentation/ai_coach_card.dart';
import 'package:at_recovery_rpg/features/journal/presentation/milestone_chronicle_section.dart';
import 'package:at_recovery_rpg/features/orb3d/eclipse_3d_orb.dart';
import 'package:at_recovery_rpg/features/orb3d/safe_3d_viewport.dart';
import 'package:at_recovery_rpg/features/sanctuary/application/app_providers.dart';
import 'package:at_recovery_rpg/features/sanctuary/application/recovery_controller.dart';
import 'package:at_recovery_rpg/features/sanctuary/domain/recovery_models.dart';
import 'package:at_recovery_rpg/features/sync_profile/domain/sync_engine.dart';
import 'package:at_recovery_rpg/features/sync_profile/presentation/theme_switcher_card.dart';
import 'package:at_recovery_rpg/features/tools/presentation/recovery_tools_hub.dart';
import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('v6.0 Eclipse Chronicle Domain, Journal Merge, Bosses & Themes', () {
    test('Milestone Chronicle Journal persists & union-merges across 2 devices', () {
      final t1 = DateTime.utc(2026, 12, 1, 10);
      final t2 = DateTime.utc(2026, 12, 7, 10);
      final eAndroid = MilestoneJournalEntry(
        id: 'entry_android_7d',
        entryType: 'milestone',
        milestoneDay: 7,
        howCompleted: 'Morning vows + phone outside bedroom.',
        hardestMoments: 'Day 4 late night restlessness.',
        whatWorked: 'Cold water splash & 4-7-8 breath wave.',
        futureMessage: 'Protect sleep at all costs.',
        mood: 'Focused',
        energyLevel: 4,
        urgePeak: 6,
        createdAtUtc: t2,
        updatedAtUtc: t2,
      );
      final eWindows = MilestoneJournalEntry(
        id: 'entry_windows_daily',
        entryType: 'daily',
        howCompleted: 'Completed 3 Focus Raids.',
        hardestMoments: 'Afternoon boredom dip.',
        whatWorked: '10-minute walk outside.',
        futureMessage: 'Stay off short video feeds.',
        mood: 'Steady',
        energyLevel: 4,
        urgePeak: 3,
        createdAtUtc: t1,
        updatedAtUtc: t1,
      );

      final local = RecoverySnapshot(
        schemaVersion: 6,
        streakState: StreakState.initial(t1).copyWith(
          milestoneEntries: [eAndroid],
          completedCodexLessons: const ['nc_01', 'nc_02'],
          bossWinsById: const {'boss_mirage': 2},
          updatedAtUtc: t2,
        ),
        urgeLogs: const [],
        quests: const [],
        exportedAtUtc: t2,
      );
      final remote = RecoverySnapshot(
        schemaVersion: 6,
        streakState: StreakState.initial(t1).copyWith(
          milestoneEntries: [eWindows],
          completedCodexLessons: const ['nc_02', 'nc_03'],
          bossWinsById: const {'boss_mirage': 1, 'boss_siren': 3},
          updatedAtUtc: t1,
        ),
        urgeLogs: const [],
        quests: const [],
        exportedAtUtc: t1,
      );

      final merged = SyncEngine.mergeSnapshots(local, remote);
      expect(merged.schemaVersion, 6);
      expect(merged.streakState.milestoneEntries.length, 2);
      expect(
        merged.streakState.completedCodexLessons.toSet(),
        {'nc_01', 'nc_02', 'nc_03'},
      );
      expect(merged.streakState.bossWinsById['boss_mirage'], 2);
      expect(merged.streakState.bossWinsById['boss_siren'], 3);
      expect(eAndroid.toMarkdown(), contains('Day 7 Milestone Scroll'));
    });

    test('5 Shadow Bosses selection, 72h Chaser Shield & 30-Lesson Codex', () async {
      final now = DateTime.utc(2026, 12, 19, 23, 30);
      expect(kShadowBosses.length, 5);
      expect(kNeuroCodexLessons.length, 30);
      expect(kAudioRewiringSessions.length, 6);
      expect(kHaltOrbs.length, 5);

      final chaserBoss = selectShadowBoss(nowLocal: now, chaserActive: true);
      expect(chaserBoss.id, 'boss_hydra');

      final container = ProviderContainer(
        overrides: [
          storageProvider.overrideWithValue(InMemoryRecoveryStorage()),
          vaultProvider.overrideWithValue(InMemorySecretVault()),
          sfxServiceProvider.overrideWithValue(RpgSfxService(testSilent: true)),
          clockProvider.overrideWithValue(Clock.fixed(now)),
        ],
      );
      addTearDown(container.dispose);

      await container.read(recoveryProvider.future);
      final notifier = container.read(recoveryProvider.notifier);

      // Theme switching across all 5 themes
      for (final themeId in RpgThemeId.values) {
        await notifier.setTheme(themeId);
        expect(container.read(activeThemeProvider), themeId);
        expect(AppThemeEngine.buildThemeData(themeId).brightness, Brightness.dark);
      }

      // Codex lesson, Dopamine Menu, Perimeter, Dusk Debrief, Milestone Scroll
      expect(await notifier.completeCodexLesson('nc_01'), isTrue);
      await notifier.completeDopamineItem(kDopamineMenuItems.first);
      await notifier.togglePerimeterFortification('pf_dns');
      expect(await notifier.completeDuskDebrief(), isTrue);
      await notifier.saveMilestoneJournalEntry(
        entryType: 'milestone',
        milestoneDay: 7,
        howCompleted: 'Kept all dawn vows',
        hardestMoments: 'Late night stress',
        whatWorked: 'Physiological sigh',
        futureMessage: 'Keep guarding sleep',
        mood: 'Steady',
        energyLevel: 4,
        urgePeak: 5,
      );

      final cur = container.read(recoveryProvider).value!;
      expect(cur.streakState.completedCodexLessons, contains('nc_01'));
      expect(cur.streakState.dopamineCompletions, 1);
      expect(cur.streakState.perimeterDefenseScore(), 25);
      expect(cur.streakState.activeMilestoneEntries.length, 1);
      expect(notifier.buildAiContextSnapshot(cur), contains('Day 7 Milestone Scroll'));

      // Relapse activates 72h Chaser Shield without wiping progress
      await notifier.recordRelapsePostMortem(
        triggers: const ['Late Night'],
        mood: 'Tired',
        lessonNote: 'Dock phone earlier',
      );
      final afterSlip = container.read(recoveryProvider).value!;
      expect(afterSlip.streakState.isChaserShieldActive(now.add(const Duration(hours: 24))), isTrue);
      expect(afterSlip.streakState.completedCodexLessons, contains('nc_01'));
      expect(afterSlip.streakState.activeMilestoneEntries.length, 1);
    });
  });

  group('v6.0 Zero-Overflow Widget Smoke Tests (Mobile 390x844 & Desktop 1280x800)', () {
    for (final vp in [
      (label: 'Mobile 390x844 @ 1.15x', size: const Size(390, 844), scale: 1.15),
      (label: 'Desktop 1280x800', size: const Size(1280, 800), scale: 1.0),
    ]) {
      testWidgets('v6 Widgets + Safe3DViewport render cleanly on ${vp.label}', (tester) async {
        tester.view.physicalSize = vp.size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              storageProvider.overrideWithValue(InMemoryRecoveryStorage()),
              vaultProvider.overrideWithValue(InMemorySecretVault()),
              sfxServiceProvider.overrideWithValue(RpgSfxService(testSilent: true)),
            ],
            child: MaterialApp(
              theme: AppThemeEngine.buildThemeData(RpgThemeId.celestialEclipse),
              home: MediaQuery(
                data: MediaQueryData(
                  size: vp.size,
                  textScaler: TextScaler.linear(vp.scale),
                  disableAnimations: true,
                ),
                child: const Scaffold(
                  body: SingleChildScrollView(
                    padding: EdgeInsets.all(14),
                    child: Column(
                      children: [
                        EclipseCoreOrbCard(streakDays: 14),
                        SizedBox(height: 12),
                        ThemeSwitcherCard(),
                        SizedBox(height: 12),
                        MilestoneChronicleSection(),
                        SizedBox(height: 12),
                        RecoveryToolsHub(),
                        SizedBox(height: 12),
                        AiCoachAndBridgeCard(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 200));
        expect(find.byType(Safe3DViewport), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
