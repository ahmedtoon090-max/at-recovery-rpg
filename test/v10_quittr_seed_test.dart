import 'package:at_recovery_rpg/app.dart';
import 'package:at_recovery_rpg/core/security/app_lock_service.dart';
import 'package:at_recovery_rpg/core/security/crypto_service.dart';
import 'package:at_recovery_rpg/core/storage/recovery_storage.dart';
import 'package:at_recovery_rpg/core/theme/v10_theme.dart';
import 'package:at_recovery_rpg/features/home/application/recovery_controller.dart';
import 'package:at_recovery_rpg/features/home/domain/recovery_models.dart';
import 'package:at_recovery_rpg/features/orb/seed_orb_3d.dart';
import 'package:at_recovery_rpg/features/panic/presentation/panic_modal.dart';
import 'package:at_recovery_rpg/features/sync/recovery_sync_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('v10 Domain, Migration, Relapse, Journal & Sync Tests', () {
    test('pre-v10 state hard-resets themeId to retro_rpg', () {
      final legacy = {
        'schemaVersion': 9,
        'themeId': 'eclipse_liquid_glass',
        'heroName': 'Aegis',
        'setupCompleted': true,
      };
      final migrated = RecoveryState.fromJson(legacy);
      expect(migrated.schemaVersion, 10);
      expect(migrated.themeId, 'retro_rpg');
      expect(migrated.heroName, 'Aegis');
    });

    test('Relapse Recorder (Full vs Close Call), Pledge, Panic, Lesson & Journal', () async {
      final storage = InMemoryRecoveryStorage();
      final container = ProviderContainer(
        overrides: [
          recoveryStorageProvider.overrideWithValue(storage),
          secretVaultProvider.overrideWithValue(InMemorySecretVault()),
        ],
      );
      addTearDown(container.dispose);

      await container.read(recoveryControllerProvider.future);
      final ctrl = container.read(recoveryControllerProvider.notifier);

      await ctrl.completeOnboarding(
        heroName: 'Aegis',
        petId: 'pet_fox',
        whyQuitting: 'Clarity and freedom.',
        dangerTime: kDangerTimes.first,
        theme: AppThemeMode.retroRpgLight,
      );

      expect(await ctrl.dailyPledge(), isTrue);
      expect(await ctrl.dailyPledge(), isFalse);
      await ctrl.recordUrgeWin();
      await ctrl.recordPanicVictory();
      expect(await ctrl.completeScienceLesson('sci_1'), isTrue);
      await ctrl.saveScroll(
        milestoneDay: 7,
        mood: 'Strong',
        howCompleted: 'Daily pledges and breathing.',
        hardestMoments: 'Late night stress.',
        whatHelped: 'Phone outside bedroom.',
        futureMessage: 'Stay vigilant.',
      );

      final before = container.read(recoveryControllerProvider).value!.data;
      expect(before.xp, 30 + 25 + 75 + 15 + 100);
      expect(before.gold, 40 + 20 + 15 + 40 + 5 + 50);
      expect(before.activeScrolls.length, 1);

      // Close call keeps streak, -10 HP
      final startBefore = before.startTimeUtc;
      await ctrl.recordRelapse(
        isFullRelapse: false,
        timestampLocal: DateTime.now(),
        triggers: const ['Boredom'],
        contextDevice: 'Phone',
        note: 'Closed app fast.',
      );
      final afterClose = container.read(recoveryControllerProvider).value!.data;
      expect(afterClose.startTimeUtc, startBefore);
      expect(afterClose.hp, 90);

      // Full relapse resets streak, -25 HP, activates 72h Chaser Shield, preserves RPG progress
      await ctrl.recordRelapse(
        isFullRelapse: true,
        timestampLocal: DateTime.now(),
        triggers: const ['Late Night', 'Stress'],
        contextDevice: 'Bedroom',
        note: 'Phone in bed.',
      );
      final afterFull = container.read(recoveryControllerProvider).value!.data;
      expect(afterFull.hp, 65);
      expect(afterFull.isChaserShieldActive(DateTime.now().toUtc()), isTrue);
      expect(afterFull.gold, before.gold);
      expect(afterFull.level, greaterThanOrEqualTo(before.level));
      expect(afterFull.ownedPets, contains('pet_fox'));
      expect(afterFull.activeScrolls.length, 1);
      expect(afterFull.activeRelapses.length, 2);

      // Edit & delete
      final top = afterFull.activeRelapses.first;
      await ctrl.updateRelapse(top.copyWith(note: 'Updated boundary'));
      expect(
        container.read(recoveryControllerProvider).value!.data.activeRelapses.first.note,
        'Updated boundary',
      );
      await ctrl.deleteRelapse(top.id);
      expect(
        container.read(recoveryControllerProvider).value!.data.activeRelapses.length,
        1,
      );
    });

    test('Theme switching cycles all 4 modes cleanly', () async {
      final container = ProviderContainer(
        overrides: [
          recoveryStorageProvider.overrideWithValue(InMemoryRecoveryStorage()),
          secretVaultProvider.overrideWithValue(InMemorySecretVault()),
        ],
      );
      addTearDown(container.dispose);

      await container.read(recoveryControllerProvider.future);
      expect(container.read(activeThemeProvider), AppThemeMode.retroRpgLight);
      for (final mode in AppThemeMode.values) {
        await container.read(recoveryControllerProvider.notifier).setTheme(mode);
        expect(container.read(activeThemeProvider), mode);
      }
    });

    test('PBKDF2 + AES-256-GCM QR pairing & 2-device UUID merge', () async {
      final sync = RecoverySyncService(crypto: CryptoService(iterations: 1000));
      final now = DateTime.now().toUtc();

      final qr = await sync.encodeQrPairing(
        gistId: 'gist_v10',
        pat: 'tok_example',
        passphrase: 'pass-v10',
      );
      final dec = await sync.decodeQrPairing(payload: qr, passphrase: 'pass-v10');
      expect(dec.gistId, 'gist_v10');
      expect(dec.pat, 'tok_example');

      final a = RecoveryState.initial(now).copyWith(
        xp: 120,
        gold: 80,
        completedLessonIds: const ['sci_1'],
        relapses: [
          RelapseRecord(
            id: 'r1',
            isFullRelapse: false,
            timestampUtc: now.subtract(const Duration(days: 2)),
            streakSecondsBeforeRelapse: 86400,
            triggers: const ['Boredom'],
            contextDevice: 'Phone',
            note: 'A',
            updatedAtUtc: now,
          ),
        ],
      );
      final b = RecoveryState.initial(now).copyWith(
        xp: 220,
        gold: 60,
        completedLessonIds: const ['sci_2'],
        relapses: [
          RelapseRecord(
            id: 'r2',
            isFullRelapse: true,
            timestampUtc: now.subtract(const Duration(days: 1)),
            streakSecondsBeforeRelapse: 172800,
            triggers: const ['Late Night'],
            contextDevice: 'Bedroom',
            note: 'B',
            updatedAtUtc: now.add(const Duration(seconds: 5)),
          ),
        ],
      );
      final merged = RecoverySyncService.mergeStates(a, b);
      expect(merged.xp, 220);
      expect(merged.gold, 80);
      expect(merged.completedLessonIds, containsAll(['sci_1', 'sci_2']));
      expect(merged.activeRelapses.length, 2);
    });
  });

  group('Zero-Overflow Smoke Tests (390x844 @ 1.15x & 1280x800)', () {
    Future<void> verifyAllScreens(
      WidgetTester tester,
      Size size, {
      double textScale = 1.0,
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final storage = InMemoryRecoveryStorage();
      final now = DateTime.now().toUtc();
      await storage.saveState(
        RecoveryState.initial(now).copyWith(
          setupCompleted: true,
          startTimeUtc: now.subtract(const Duration(days: 10, hours: 4)),
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            recoveryStorageProvider.overrideWithValue(storage),
            secretVaultProvider.overrideWithValue(InMemorySecretVault()),
          ],
          child: MediaQuery(
            data: MediaQueryData(size: size, textScaler: TextScaler.linear(textScale)),
            child: const AtRecoveryApp(),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(Safe3DOrbViewport), findsOneWidget);
      expect(find.textContaining('DAYS'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Open full-screen Panic Modal (Boss Battle + Calm Relief toggle)
      await tester.ensureVisible(find.text('PANIC BUTTON — BEAT THIS URGE'));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.text('PANIC BUTTON — BEAT THIS URGE'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(PanicModalScreen), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('CALM RELIEF'));
      await tester.pump(const Duration(milliseconds: 250));
      expect(tester.takeException(), isNull);

      // Return to Home
      Navigator.of(tester.element(find.byType(PanicModalScreen))).pop();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump(const Duration(milliseconds: 350));

      // Visit all 3 other tabs: Progress, Journal, Toolkit
      for (final tab in ['Progress', 'Journal', 'Toolkit']) {
        await tester.tap(find.text(tab).last);
        await tester.pump(const Duration(milliseconds: 250));
        expect(tester.takeException(), isNull);
      }
    }

    testWidgets('Mobile 390x844 @ 1.15x has zero overflow across all 4 tabs + Panic Modal', (tester) async {
      await verifyAllScreens(tester, const Size(390, 844), textScale: 1.15);
    });

    testWidgets('Desktop 1280x800 has zero overflow across all 4 tabs + Panic Modal', (tester) async {
      await verifyAllScreens(tester, const Size(1280, 800), textScale: 1.0);
    });
  });
}
