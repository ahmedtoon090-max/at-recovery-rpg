import 'package:at_recovery_rpg/app.dart';
import 'package:at_recovery_rpg/core/security/app_lock_service.dart';
import 'package:at_recovery_rpg/core/security/crypto_service.dart';
import 'package:at_recovery_rpg/core/storage/recovery_storage.dart';
import 'package:at_recovery_rpg/core/theme/snes_rpg_theme.dart';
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

  group('v11 16-Bit SNES RPG Domain, Overworld, HALT, Relapse & Sync Tests', () {
    test('pre-v11 state hard-resets themeId to snes_day', () {
      final legacy = {
        'schemaVersion': 10,
        'themeId': 'seed_obsidian',
        'heroName': 'Crono',
        'setupCompleted': true,
      };
      final migrated = RpgHeroState.fromJson(legacy);
      expect(migrated.schemaVersion, 11);
      expect(migrated.themeId, 'snes_day');
      expect(migrated.heroName, 'Crono');
    });

    test('Overworld Milestone Chest, HALT Risk, Pet Evolution, Relapse & Journal', () async {
      final storage = InMemoryRecoveryStorage();
      final now = DateTime.now().toUtc();
      await storage.saveState(
        RpgHeroState.initial(now).copyWith(
          setupCompleted: true,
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

      // Pet evolution at Day 8 -> Tier 2 (Lantern Fox)
      final h0 = container.read(rpgControllerProvider).value!.hero;
      expect(h0.activePet.evolutionTier(8), 2);
      expect(h0.activePet.evolvedName(8), 'Lantern Fox');
      expect(h0.campTier(now), 2); // Stone Keep

      // Claim Day 7 Overworld Chest
      final day7 = kOverworldMilestones.firstWhere((m) => m.day == 7);
      final chestMsg = await ctrl.claimOverworldChest(day7);
      expect(chestMsg, contains('Opened'));
      expect(
        container.read(rpgControllerProvider).value!.hero.claimedMilestoneDays,
        contains(7),
      );

      // HALT check increases risk score & grants daily quest XP
      final riskBefore = container.read(rpgControllerProvider).value!.hero.riskScore(now);
      await ctrl.toggleHaltFlag('Tired');
      final riskAfter = container.read(rpgControllerProvider).value!.hero.riskScore(now);
      expect(riskAfter, greaterThan(riskBefore));

      // Pledge, Boss Victory, Lesson, Journal Scroll
      expect(await ctrl.dailyPledge(), isTrue);
      await ctrl.recordBossVictory(comboBonus: 15);
      expect(await ctrl.completeScienceLesson('sci_1'), isTrue);
      await ctrl.saveScroll(
        milestoneDay: 7,
        mood: 'Strong',
        howCompleted: 'Daily pledges and camp walks.',
        hardestMoments: 'Late night fatigue.',
        whatHelped: 'Phone outside bedroom.',
        futureMessage: 'Protect the camp.',
      );

      // Zero-shame Full Relapse keeps Gold, Level, Pets, Gear, Claimed Chests, and Scrolls
      final beforeSlip = container.read(rpgControllerProvider).value!.hero;
      await ctrl.recordRelapse(
        isFullRelapse: true,
        timestampLocal: DateTime.now(),
        triggers: const ['Late Night', 'Tired'],
        contextDevice: 'Bedroom',
        note: 'Stayed up too late.',
      );
      final afterSlip = container.read(rpgControllerProvider).value!.hero;
      expect(afterSlip.isChaserShieldActive(DateTime.now().toUtc()), isTrue);
      expect(afterSlip.gold, beforeSlip.gold);
      expect(afterSlip.level, greaterThanOrEqualTo(beforeSlip.level));
      expect(afterSlip.claimedMilestoneDays, contains(7));
      expect(afterSlip.activeScrolls.length, 1);
      expect(afterSlip.activeRelapses.length, 1);
    });

    test('Day/Night palette toggle updates snesTimeModeProvider', () async {
      final container = ProviderContainer(
        overrides: [
          recoveryStorageProvider.overrideWithValue(InMemoryRecoveryStorage()),
          secretVaultProvider.overrideWithValue(InMemorySecretVault()),
        ],
      );
      addTearDown(container.dispose);

      await container.read(rpgControllerProvider.future);
      expect(container.read(snesTimeModeProvider), SnesTimeMode.day);
      await container.read(rpgControllerProvider.notifier).toggleDayNight();
      expect(container.read(snesTimeModeProvider), SnesTimeMode.night);
    });

    test('PBKDF2 + AES-256-GCM QR Pairing & 2-Device UUID Merge', () async {
      final sync = RpgSyncService(crypto: CryptoService(iterations: 1000));
      final now = DateTime.now().toUtc();

      final qr = await sync.encodeQrPairing(
        gistId: 'gist_v11',
        pat: 'tok_sample',
        passphrase: 'pass-v11',
      );
      final dec = await sync.decodeQrPairing(payload: qr, passphrase: 'pass-v11');
      expect(dec.gistId, 'gist_v11');
      expect(dec.pat, 'tok_sample');

      final a = RpgHeroState.initial(now).copyWith(
        xp: 150,
        gold: 90,
        claimedMilestoneDays: const [1, 3],
        ownedGear: const ['gear_lantern', 'gear_iron_shield'],
      );
      final b = RpgHeroState.initial(now).copyWith(
        xp: 260,
        gold: 60,
        claimedMilestoneDays: const [7],
        ownedGear: const ['gear_lantern', 'gear_dawn_blade'],
      );
      final merged = RpgSyncService.mergeStates(a, b);
      expect(merged.xp, 260);
      expect(merged.gold, 90);
      expect(merged.claimedMilestoneDays, containsAll([1, 3, 7]));
      expect(merged.ownedGear, containsAll(['gear_iron_shield', 'gear_dawn_blade']));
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
      expect(find.textContaining('DAYS'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Open Urge Boss Arena
      await tester.ensureVisible(find.text('URGE BOSS'));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.text('URGE BOSS'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(BossArenaModal), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Return to Camp
      Navigator.of(tester.element(find.byType(BossArenaModal))).pop();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));

      // Visit all 3 other tabs: WORLD, SCROLLS, GUILD
      for (final tab in ['WORLD', 'SCROLLS', 'GUILD']) {
        await tester.tap(find.text(tab).last);
        await tester.pump(const Duration(milliseconds: 250));
        expect(tester.takeException(), isNull);
      }

      // Open Global RPG Search from Guild header
      await tester.tap(find.text('SEARCH'));
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('RPG GLOBAL SEARCH'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }

    testWidgets('Mobile 390x844 @ 1.15x has zero overflow across all 4 tabs + Boss Arena + Search', (tester) async {
      await verifyAllScreens(tester, const Size(390, 844), textScale: 1.15);
    });

    testWidgets('Desktop 1280x800 has zero overflow across all 4 tabs + Boss Arena + Search', (tester) async {
      await verifyAllScreens(tester, const Size(1280, 800), textScale: 1.0);
    });
  });
}
