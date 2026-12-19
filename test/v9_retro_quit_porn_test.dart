import 'package:at_recovery_rpg/app.dart';
import 'package:at_recovery_rpg/core/security/app_lock_service.dart';
import 'package:at_recovery_rpg/core/security/crypto_service.dart';
import 'package:at_recovery_rpg/core/storage/recovery_storage.dart';
import 'package:at_recovery_rpg/core/theme/retro_theme.dart';
import 'package:at_recovery_rpg/features/home/application/guild_controller.dart';
import 'package:at_recovery_rpg/features/home/domain/quit_porn_models.dart';
import 'package:at_recovery_rpg/features/rewards/presentation/safe_3d_orb_viewport.dart';
import 'package:at_recovery_rpg/features/sync/guild_sync_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('v9 Domain, Migration, Relapse & Sync Tests', () {
    test('legacy pre-v9 state hard-resets themeId to retro_rpg_guild', () {
      final legacy = {
        'schemaVersion': 6,
        'themeId': 'eclipse_liquid_glass',
        'heroName': 'TestHero',
        'setupCompleted': true,
      };
      final migrated = GuildHeroState.fromJson(legacy);
      expect(migrated.schemaVersion, 9);
      expect(migrated.themeId, 'retro_rpg_guild');
      expect(migrated.heroName, 'TestHero');
    });

    test('Full Relapse vs Close Call preserves Level, Gold, Pets & Journal', () async {
      final storage = InMemoryRecoveryStorage();
      final vault = InMemorySecretVault();
      final container = ProviderContainer(
        overrides: [
          recoveryStorageProvider.overrideWithValue(storage),
          secretVaultProvider.overrideWithValue(vault),
        ],
      );
      addTearDown(container.dispose);

      await container.read(guildControllerProvider.future);
      final ctrl = container.read(guildControllerProvider.notifier);

      await ctrl.completeSetup(
        heroName: 'Aegis',
        petId: 'pet_fox',
        whyQuitting: 'Stay sharp and free.',
      );
      final pledged = await ctrl.dailyCleanPledge();
      expect(pledged, isTrue);
      expect(await ctrl.dailyCleanPledge(), isFalse); // once per day

      await ctrl.recordUrgeSurvived();
      await ctrl.recordBossDefeated();
      await ctrl.saveMilestoneScroll(
        milestoneDay: 7,
        mood: 'Strong',
        howCompleted: 'Daily pledges and cold showers.',
        hardestDifficulties: 'Late night boredom.',
        whatWorked: 'Leaving phone in living room.',
        messageToFutureSelf: 'Keep going.',
      );

      final beforeRelapse = container.read(guildControllerProvider).value!.hero;
      expect(beforeRelapse.xp, 30 + 25 + 75 + 100);
      expect(beforeRelapse.gold, 40 + 20 + 15 + 40 + 50);
      expect(beforeRelapse.level, 3);
      expect(beforeRelapse.activeScrolls.length, 1);

      // Close call keeps streak, -10 HP, +15 XP
      final startBeforeClose = beforeRelapse.startTimeUtc;
      await ctrl.recordRelapse(
        isFullRelapse: false,
        timestampLocal: DateTime.now(),
        triggers: const ['Boredom'],
        context: 'Phone',
        note: 'Closed the app immediately.',
      );
      final afterClose = container.read(guildControllerProvider).value!.hero;
      expect(afterClose.startTimeUtc, startBeforeClose);
      expect(afterClose.hp, 90);
      expect(afterClose.activeRelapses.length, 1);

      // Full relapse resets streak, -25 HP, activates 72h Chaser Shield, preserves RPG progress
      await ctrl.recordRelapse(
        isFullRelapse: true,
        timestampLocal: DateTime.now(),
        triggers: const ['Late Night', 'Stress'],
        context: 'Bedroom',
        note: 'Took phone to bed.',
      );
      final afterFull = container.read(guildControllerProvider).value!.hero;
      expect(afterFull.hp, 65);
      expect(afterFull.isChaserShieldActive(DateTime.now().toUtc()), isTrue);
      expect(afterFull.gold, beforeRelapse.gold);
      expect(afterFull.level, greaterThanOrEqualTo(beforeRelapse.level));
      expect(afterFull.ownedPets, contains('pet_fox'));
      expect(afterFull.activeScrolls.length, 1);
      expect(afterFull.activeRelapses.length, 2);

      // Edit & delete relapse
      final first = afterFull.activeRelapses.first;
      await ctrl.updateRelapse(first.copyWith(note: 'Updated lesson'));
      expect(
        container.read(guildControllerProvider).value!.hero.activeRelapses.first.note,
        'Updated lesson',
      );
      await ctrl.deleteRelapse(first.id);
      expect(
        container.read(guildControllerProvider).value!.hero.activeRelapses.length,
        1,
      );
    });

    test('PBKDF2 + AES-256-GCM encryption, QR pairing & 2-device UUID merge', () async {
      final crypto = CryptoService(iterations: 1000);
      final sync = GuildSyncService(crypto: crypto);
      final now = DateTime.now().toUtc();

      final qr = await sync.encodeQrPairing(
        gistId: 'gist_123',
        pat: 'tok_sample_value',
        passphrase: 'strong-passphrase',
      );
      final decoded = await sync.decodeQrPairing(
        payload: qr,
        passphrase: 'strong-passphrase',
      );
      expect(decoded.gistId, 'gist_123');
      expect(decoded.pat, 'tok_sample_value');

      final devA = GuildHeroState.initial(now).copyWith(
        xp: 120,
        gold: 90,
        relapses: [
          RelapseRecord(
            id: 'r1',
            timestampUtc: now.subtract(const Duration(days: 2)),
            isFullRelapse: false,
            triggers: const ['Boredom'],
            contextDevice: 'Phone',
            note: 'Device A close call',
            streakSecondsBeforeRelapse: 86400,
            updatedAtUtc: now,
          ),
        ],
      );
      final devB = GuildHeroState.initial(now).copyWith(
        xp: 200,
        gold: 60,
        ownedPets: const ['pet_fox', 'pet_owl'],
        relapses: [
          RelapseRecord(
            id: 'r2',
            timestampUtc: now.subtract(const Duration(days: 1)),
            isFullRelapse: true,
            triggers: const ['Late Night'],
            contextDevice: 'Bedroom',
            note: 'Device B relapse',
            streakSecondsBeforeRelapse: 172800,
            updatedAtUtc: now.add(const Duration(seconds: 5)),
          ),
        ],
      );

      final merged = GuildSyncService.mergeStates(devA, devB);
      expect(merged.xp, 200);
      expect(merged.gold, 90);
      expect(merged.ownedPets, containsAll(['pet_fox', 'pet_owl']));
      expect(merged.activeRelapses.length, 2);
    });

    test('Theme switching updates activeThemeModeProvider', () async {
      final storage = InMemoryRecoveryStorage();
      final vault = InMemorySecretVault();
      final container = ProviderContainer(
        overrides: [
          recoveryStorageProvider.overrideWithValue(storage),
          secretVaultProvider.overrideWithValue(vault),
        ],
      );
      addTearDown(container.dispose);

      await container.read(guildControllerProvider.future);
      expect(container.read(activeThemeModeProvider), AppThemeMode.retroGuildLight);

      await container
          .read(guildControllerProvider.notifier)
          .setTheme(AppThemeMode.soloLeveling);
      expect(container.read(activeThemeModeProvider), AppThemeMode.soloLeveling);
    });
  });

  group('Zero-Overflow Responsive Smoke Tests (390x844 @ 1.15x & 1280x800)', () {
    Future<void> pumpAllTabsAtSize(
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
      await storage.saveHeroState(
        GuildHeroState.initial(now).copyWith(
          setupCompleted: true,
          heroName: 'Lantern Hero',
          startTimeUtc: now.subtract(const Duration(days: 5, hours: 3)),
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            recoveryStorageProvider.overrideWithValue(storage),
            secretVaultProvider.overrideWithValue(InMemorySecretVault()),
          ],
          child: MediaQuery(
            data: MediaQueryData(
              size: size,
              textScaler: TextScaler.linear(textScale),
            ),
            child: const AtRecoveryApp(),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.textContaining('DAYS CLEAN'), findsOneWidget);
      expect(tester.takeException(), isNull);

      for (final tab in ['Boss SOS', 'Relapse', 'Journal', 'Rewards']) {
        await tester.tap(find.text(tab).last);
        await tester.pump(const Duration(milliseconds: 250));
        expect(tester.takeException(), isNull);
      }

      // Open 3D Orb sub-tab and verify Safe3DOrbViewport renders cleanly
      await tester.tap(find.text('3D ORB'));
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.byType(Safe3DOrbViewport), findsOneWidget);
      expect(tester.takeException(), isNull);
    }

    testWidgets('Mobile 390x844 @ 1.15x text scale has zero overflow', (tester) async {
      await pumpAllTabsAtSize(tester, const Size(390, 844), textScale: 1.15);
    });

    testWidgets('Desktop 1280x800 has zero overflow', (tester) async {
      await pumpAllTabsAtSize(tester, const Size(1280, 800), textScale: 1.0);
    });
  });
}
