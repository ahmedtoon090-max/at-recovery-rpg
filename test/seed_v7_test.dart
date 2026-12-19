import 'package:at_recovery_rpg/core/audio/calm_audio_service.dart';
import 'package:at_recovery_rpg/core/security/app_lock_service.dart';
import 'package:at_recovery_rpg/core/security/crypto_service.dart';
import 'package:at_recovery_rpg/core/security/pin_lock_screen.dart';
import 'package:at_recovery_rpg/core/storage/recovery_storage.dart';
import 'package:at_recovery_rpg/core/theme/seed_theme.dart';
import 'package:at_recovery_rpg/features/discreet/pomodoro_screen.dart';
import 'package:at_recovery_rpg/features/home/application/seed_controller.dart';
import 'package:at_recovery_rpg/features/home/domain/seed_models.dart';
import 'package:at_recovery_rpg/features/home/presentation/home_screen.dart';
import 'package:at_recovery_rpg/features/home/presentation/welcome_screen.dart';
import 'package:at_recovery_rpg/features/journal/presentation/journal_screen.dart';
import 'package:at_recovery_rpg/features/orb/orb_stages.dart';
import 'package:at_recovery_rpg/features/orb/seed_orb_3d.dart';
import 'package:at_recovery_rpg/features/panic/presentation/panic_screen.dart';
import 'package:at_recovery_rpg/features/progress/presentation/progress_screen.dart';
import 'package:at_recovery_rpg/features/sync/seed_sync_service.dart';
import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('Seed v7.0 Core Logic, Orb Stages, Journal, Zero-Shame Reset & Sync', () {
    test('3D Orb evolves across all 7 streak stages accurately', () {
      expect(orbStageForDays(0).name, 'Seed Spark');
      expect(orbStageForDays(3).name, 'First Light');
      expect(orbStageForDays(7).name, 'Emerald Pulse');
      expect(orbStageForDays(14).name, 'Sapphire Sphere');
      expect(orbStageForDays(30).name, 'Amethyst Core');
      expect(orbStageForDays(60).name, 'Solar Halo');
      expect(orbStageForDays(90).name, 'Celestial Prism');
      expect(orbStageForDays(180).stageNumber, 7);
    });

    test('Welcome, Pledge, Urge Crusher, Milestone Journal & Zero-Shame Reset', () async {
      final t0 = DateTime.utc(2026, 12, 1, 9);
      final t10 = DateTime.utc(2026, 12, 11, 9);
      var currentNow = t10;
      final storage = InMemoryRecoveryStorage();
      await storage.saveUserState(
        SeedUserState.initial(t0).copyWith(welcomeCompleted: true, updatedAtUtc: t0),
      );

      final container = ProviderContainer(
        overrides: [
          storageProvider.overrideWithValue(storage),
          vaultProvider.overrideWithValue(InMemorySecretVault()),
          calmAudioProvider.overrideWithValue(CalmAudioService(testSilent: true)),
          clockProvider.overrideWithValue(Clock(() => currentNow)),
        ],
      );
      addTearDown(container.dispose);

      await container.read(seedControllerProvider.future);
      final ctrl = container.read(seedControllerProvider.notifier);

      expect(await ctrl.pledgeToday(), isTrue);
      expect(await ctrl.pledgeToday(), isFalse); // idempotent same day
      await ctrl.recordUrgePassed(trigger: 'Late Night', note: 'Cold water');
      await ctrl.saveJournalEntry(
        milestoneDay: 7,
        howCompleted: 'Phone charged outside bedroom.',
        hardestMoments: 'Day 4 boredom.',
        whatWorked: '4-7-8 breathing + walks.',
        futureNote: 'Never trade calm for 10 seconds of noise.',
        mood: 'Strong',
      );

      var u = container.read(seedControllerProvider).value!.user;
      expect(u.currentDays(t10), 10);
      expect(u.urgesDefeated, 1);
      expect(u.activeJournal.length, 1);
      expect(u.activeJournal.first.toMarkdown(), contains('Day 7 Milestone'));

      // Zero-Shame Reset preserves Best Streak, Clean %, Hours Saved & Journal, activates 72h Guard
      await ctrl.resetStreakZeroShame(trigger: 'Stress', note: 'Need earlier sleep');
      u = container.read(seedControllerProvider).value!.user;
      expect(u.currentDays(t10), 0);
      expect(u.effectiveBestDays(t10), 10);
      expect(u.activeJournal.length, 1);
      expect(u.isExtraGuardActive(t10.add(const Duration(hours: 24))), isTrue);
      expect(SeedSyncService.buildAiSummaryMarkdown(u, t10), contains('Day 7 Milestone'));
    });

    test('AES-256-GCM crypto round-trip and 2-device UUID entity merge', () async {
      final crypto = CryptoService();
      final cipher = await crypto.encryptString('seed-secret-payload', 'my-strong-pass');
      expect(await crypto.decryptString(cipher, 'my-strong-pass'), 'seed-secret-payload');

      final t1 = DateTime.utc(2026, 12, 5, 10);
      final t2 = DateTime.utc(2026, 12, 8, 10);
      final j1 = JournalEntry(
        id: 'j_phone',
        milestoneDay: 7,
        howCompleted: 'Phone entry',
        hardestMoments: 'Night',
        whatWorked: 'Walk',
        futureNote: 'Hold steady',
        mood: 'Strong',
        createdAtUtc: t2,
        updatedAtUtc: t2,
      );
      final j2 = JournalEntry(
        id: 'j_pc',
        howCompleted: 'PC entry',
        hardestMoments: 'Boredom',
        whatWorked: 'Deep work',
        futureNote: '',
        mood: 'Steady',
        createdAtUtc: t1,
        updatedAtUtc: t1,
      );

      final phone = SeedUserState.initial(t1).copyWith(
        journalEntries: [j1],
        urgesDefeated: 4,
        updatedAtUtc: t2,
      );
      final pc = SeedUserState.initial(t1).copyWith(
        journalEntries: [j2],
        urgesDefeated: 2,
        updatedAtUtc: t1,
      );

      final merged = SeedSyncService.mergeStates(phone, pc);
      expect(merged.activeJournal.length, 2);
      expect(merged.urgesDefeated, 4);
    });
  });

  group('Zero-Overflow Responsive Smoke Tests (390x844 @ 1.15x & 1280x800)', () {
    final screens = <(String, Widget)>[
      ('WelcomeScreen', const WelcomeScreen()),
      ('HomeScreen', const HomeScreen()),
      ('PanicScreen', const PanicScreen()),
      ('JournalScreen', const JournalScreen()),
      ('ProgressScreen', const ProgressScreen()),
      ('PomodoroDiscreetScreen', const PomodoroDiscreetScreen()),
      ('PinLockScreen', const PinLockScreen(biometricsEnabled: true)),
    ];

    for (final vp in [
      (label: 'Mobile 390x844 @ 1.15x', size: const Size(390, 844), scale: 1.15),
      (label: 'Desktop 1280x800', size: const Size(1280, 800), scale: 1.0),
    ]) {
      for (final entry in screens) {
        testWidgets('${entry.$1} renders cleanly on ${vp.label}', (tester) async {
          tester.view.physicalSize = vp.size;
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);

          final storage = InMemoryRecoveryStorage();
          await storage.saveUserState(
            SeedUserState.initial(DateTime.utc(2026, 12, 1)).copyWith(welcomeCompleted: true),
          );

          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                storageProvider.overrideWithValue(storage),
                vaultProvider.overrideWithValue(InMemorySecretVault()),
                calmAudioProvider.overrideWithValue(CalmAudioService(testSilent: true)),
                clockProvider.overrideWithValue(Clock.fixed(DateTime.utc(2026, 12, 19, 12))),
              ],
              child: MaterialApp(
                theme: buildSeedTheme(),
                home: MediaQuery(
                  data: MediaQueryData(
                    size: vp.size,
                    textScaler: TextScaler.linear(vp.scale),
                    disableAnimations: true,
                  ),
                  child: Scaffold(body: entry.$2),
                ),
              ),
            ),
          );
          await tester.pump(const Duration(milliseconds: 250));
          expect(tester.takeException(), isNull);
          if (entry.$1 == 'HomeScreen' || entry.$1 == 'PanicScreen') {
            expect(find.byType(Safe3DOrbViewport), findsOneWidget);
          }
        });
      }
    }
  });
}
