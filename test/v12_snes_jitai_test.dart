import 'package:at_recovery_rpg/app.dart';
import 'package:at_recovery_rpg/core/security/app_lock_service.dart';
import 'package:at_recovery_rpg/core/security/crypto_service.dart';
import 'package:at_recovery_rpg/core/storage/recovery_storage.dart';
import 'package:at_recovery_rpg/features/analytics/domain/jitai_engine.dart';
import 'package:at_recovery_rpg/features/boss/presentation/boss_arena_modal.dart';
import 'package:at_recovery_rpg/features/camp/presentation/living_camp_scene.dart';
import 'package:at_recovery_rpg/features/home/application/rpg_controller.dart';
import 'package:at_recovery_rpg/features/home/domain/rpg_models.dart';
import 'package:at_recovery_rpg/features/sync/rpg_sync_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('v12 16-Bit SNES RPG, JITAI Engine, CBT/ACT, Milestones & Sync Tests', () {
    test('pre-v12 state migrates cleanly to schemaVersion 12 and resets legacy theme', () {
      final legacy = {
        'schemaVersion': 10,
        'themeId': 'seed_obsidian',
        'heroName': 'Crono',
        'setupCompleted': true,
      };
      final migrated = RpgHeroState.fromJson(legacy);
      expect(migrated.schemaVersion, 12);
      expect(migrated.themeId, 'snes_day');
      expect(migrated.heroName, 'Crono');
      expect(migrated.urgeLogs, isEmpty);
      expect(migrated.clinicalCheckIns, isEmpty);
      expect(migrated.thoughtRecords, isEmpty);
    });

    test('JITAI Engine learns tactic effectiveness and prescribes highest-drop tactic', () async {
      final storage = InMemoryRecoveryStorage();
      final now = DateTime.now().toUtc();
      await storage.saveState(
        RpgHeroState.initial(now).copyWith(
          setupCompleted: true,
          sfxEnabled: false,
          startTimeUtc: now.subtract(const Duration(days: 8)),
        ),
      );
      final container = ProviderContainer(
        overrides: [
          recoveryStorageProvider.overrideWithValue(storage),
          secretVaultProvider.overrideWithValue(InMemorySecretVault()),
        ],
      );
      addTearDown(container.dispose);

      await container.read(rpgControllerProvider.future);
      final ctrl = container.read(rpgControllerProvider.notifier);

      // Log 2 urges with Physical Reset (avg drop 6) vs 1 with Play the Tape (drop 2)
      await ctrl.logUrgeMood(
        mood: 'Stressed',
        intensityBefore: 8,
        intensityAfter: 2,
        tacticUsed: 'Physical Reset',
        defeated: true,
      );
      await ctrl.logUrgeMood(
        mood: 'Stressed',
        intensityBefore: 9,
        intensityAfter: 3,
        tacticUsed: 'Physical Reset',
        defeated: true,
      );
      await ctrl.logUrgeMood(
        mood: 'Bored',
        intensityBefore: 6,
        intensityAfter: 4,
        tacticUsed: 'Play the Tape',
        defeated: true,
      );

      final hero = container.read(rpgControllerProvider).value!.hero;
      final ranked = JitaiEngine.computeTacticEffectiveness(hero);
      expect(ranked.first.tactic, 'Physical Reset');
      expect(ranked.first.avgDrop, 6.0);

      final prescription = JitaiEngine.prescribe(hero, now);
      expect(prescription.riskScore, inInclusiveRange(5, 100));
    });

    test('Clinical Check-In, CBT Thought Reframer, ACT Values & Milestone Shields', () async {
      final storage = InMemoryRecoveryStorage();
      final now = DateTime.now().toUtc();
      await storage.saveState(
        RpgHeroState.initial(now).copyWith(
          setupCompleted: true,
          sfxEnabled: false,
          startTimeUtc: now.subtract(const Duration(days: 8)),
        ),
      );
      final container = ProviderContainer(
        overrides: [
          recoveryStorageProvider.overrideWithValue(storage),
          secretVaultProvider.overrideWithValue(InMemorySecretVault()),
        ],
      );
      addTearDown(container.dispose);

      await container.read(rpgControllerProvider.future);
      final ctrl = container.read(rpgControllerProvider.notifier);

      // Milestone shields at Day 8 -> 24h, 3d, 7d unlocked (3 shields)
      final h0 = container.read(rpgControllerProvider).value!.hero;
      final unlockedCount = kMilestoneShields
          .where((s) => h0.currentStreak(now).inHours >= s.days * 24)
          .length;
      expect(unlockedCount, 3);

      // Clinical Check-In
      await ctrl.saveClinicalCheckIn(const [1, 2, 1, 0, 1, 1]);
      // CBT Thought Record
      await ctrl.saveThoughtRecord(
        distortion: 'Just One Peek',
        automaticThought: 'One quick peek will relax me',
        reframe: 'A peek always spikes cravings. Putting phone outside brings calm.',
      );
      // ACT Value toggle
      await ctrl.toggleActValue('Relationships');

      final h1 = container.read(rpgControllerProvider).value!.hero;
      expect(h1.activeClinicalCheckIns.length, 1);
      expect(h1.activeClinicalCheckIns.first.totalScore, 6);
      expect(h1.activeClinicalCheckIns.first.severityBand, 'Low / Stabilized');
      expect(h1.activeThoughtRecords.length, 1);
      expect(h1.actValues, contains('Relationships'));
    });

    test('PBKDF2 + AES-256-GCM QR Pairing & 2-Device UUID Merge (including v12 logs)', () async {
      final sync = RpgSyncService(crypto: CryptoService(iterations: 1000));
      final now = DateTime.now().toUtc();

      final qr = await sync.encodeQrPairing(
        gistId: 'gist_v12',
        pat: 'tok_sample',
        passphrase: 'pass-v12',
      );
      final dec = await sync.decodeQrPairing(payload: qr, passphrase: 'pass-v12');
      expect(dec.gistId, 'gist_v12');
      expect(dec.pat, 'tok_sample');

      final a = RpgHeroState.initial(now).copyWith(
        xp: 150,
        gold: 90,
        actValues: const ['Self-Respect'],
        urgeLogs: [
          UrgeMoodLog(
            id: 'u1',
            timestampUtc: now,
            mood: 'Bored',
            intensityBefore: 7,
            intensityAfter: 2,
            tacticUsed: '4-7-8 Breathing',
            defeated: true,
            note: 'Worked well',
            updatedAtUtc: now,
          ),
        ],
      );
      final b = RpgHeroState.initial(now).copyWith(
        xp: 260,
        gold: 60,
        actValues: const ['Relationships'],
        clinicalCheckIns: [
          ClinicalCheckIn(
            id: 'c1',
            timestampUtc: now,
            answers: const [1, 1, 1, 1, 1, 1],
            updatedAtUtc: now,
          ),
        ],
      );
      final merged = RpgSyncService.mergeStates(a, b);
      expect(merged.xp, 260);
      expect(merged.gold, 90);
      expect(merged.activeUrgeLogs.length, 1);
      expect(merged.activeClinicalCheckIns.length, 1);
      expect(merged.actValues, containsAll(['Self-Respect', 'Relationships']));
    });
  });

  group('Zero-Overflow Responsive Smoke Tests (390x844 @ 1.15x & 1280x800)', () {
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
        RpgHeroState.initial(now).copyWith(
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

      expect(find.byType(LivingCampScene), findsOneWidget);
      expect(find.text('SAGE PRESCRIPTION'), findsOneWidget);
      expect(find.text('NEXT MILESTONE SHIELD'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Open Active-Time Urge Boss Arena and arm a Crit Strike
      await tester.ensureVisible(find.text('URGE BOSS'));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.text('URGE BOSS'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(BossArenaModal), findsOneWidget);
      expect(find.text('BOSS HP'), findsOneWidget);
      expect(find.text('HERO HP'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Arm PLAY TAPE -> Crit Timing Bar appears -> Tap STRIKE NOW!
      await tester.ensureVisible(find.text('PLAY TAPE'));
      await tester.tap(find.text('PLAY TAPE'));
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('STRIKE NOW!'), findsOneWidget);
      await tester.ensureVisible(find.text('STRIKE NOW!'));
      await tester.tap(find.text('STRIKE NOW!'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.takeException(), isNull);

      // Return to Camp
      Navigator.of(tester.element(find.byType(BossArenaModal))).pop();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));

      // Visit WORLD (Shields Vault + Analytics Lab), SCROLLS, GUILD
      for (final tab in ['WORLD', 'SCROLLS', 'GUILD']) {
        await tester.tap(find.text(tab).last);
        await tester.pump(const Duration(milliseconds: 250));
        expect(tester.takeException(), isNull);
      }

      expect(find.text('CBT Thought Reframer & ACT Compass'), findsOneWidget);
      expect(find.text('Weekly Clinical Recovery Check-In'), findsOneWidget);
    }

    testWidgets('Mobile 390x844 @ 1.15x has zero overflow across v12 Camp, Active Boss, World & Guild', (tester) async {
      await verifyAllScreens(tester, const Size(390, 844), textScale: 1.15);
    });

    testWidgets('Desktop 1280x800 has zero overflow across v12 Camp, Active Boss, World & Guild', (tester) async {
      await verifyAllScreens(tester, const Size(1280, 800), textScale: 1.0);
    });
  });
}
