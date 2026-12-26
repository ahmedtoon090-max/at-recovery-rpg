import 'package:at_recovery_rpg/app.dart';
import 'package:at_recovery_rpg/core/security/app_lock_service.dart';
import 'package:at_recovery_rpg/core/security/crypto_service.dart';
import 'package:at_recovery_rpg/core/storage/recovery_storage.dart';
import 'package:at_recovery_rpg/core/theme/snes_rpg_theme.dart';
import 'package:at_recovery_rpg/features/analytics/domain/jitai_engine.dart';
import 'package:at_recovery_rpg/features/boss/presentation/boss_arena_modal.dart';
import 'package:at_recovery_rpg/features/boss/presentation/urge_surfer_modal.dart';
import 'package:at_recovery_rpg/features/camp/presentation/living_camp_scene.dart';
import 'package:at_recovery_rpg/features/home/application/rpg_controller.dart';
import 'package:at_recovery_rpg/features/home/domain/rpg_models.dart';
import 'package:at_recovery_rpg/features/map/presentation/pixel_overworld_canvas.dart';
import 'package:at_recovery_rpg/features/sync/rpg_sync_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('v13 Retro Cartridge, Clinical Quitting Science, Weekly Raid & Sync Tests', () {
    test('pre-v13 state migrates cleanly to schemaVersion 13 with SNES Royal Blue default', () {
      final legacy = {
        'schemaVersion': 12,
        'themeId': 'snes_day',
        'heroName': 'Crono',
        'setupCompleted': true,
      };
      final migrated = RpgHeroState.fromJson(legacy);
      expect(migrated.schemaVersion, 13);
      expect(migrated.themeId, 'snes_royal');
      expect(migrated.crtScanlinesEnabled, isTrue);
      expect(migrated.extinctionReps, 0);
      expect(migrated.perimeterDefenses, contains('perim_phone'));
      expect(migrated.futureVisions.length, 3);
    });

    test('3-Palette cycling (SNES -> GBA -> DMG), CRT toggle & Sanctuary Inn Rest', () async {
      final storage = InMemoryRecoveryStorage();
      final now = DateTime.now().toUtc();
      await storage.saveState(
        RpgHeroState.initial(now).copyWith(setupCompleted: true, sfxEnabled: false),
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

      expect(container.read(snesTimeModeProvider), SnesTimeMode.snesRoyal);
      await ctrl.cycleRetroTheme();
      expect(container.read(snesTimeModeProvider), SnesTimeMode.gbaParchment);
      await ctrl.cycleRetroTheme();
      expect(container.read(snesTimeModeProvider), SnesTimeMode.pocketDmg);
      await ctrl.cycleRetroTheme();
      expect(container.read(snesTimeModeProvider), SnesTimeMode.snesRoyal);

      expect(container.read(crtScanlinesProvider), isTrue);
      await ctrl.toggleCrtScanlines();
      expect(container.read(crtScanlinesProvider), isFalse);

      await ctrl.toggleInnRest();
      expect(
        container.read(rpgControllerProvider).value!.hero.isInnResting(DateTime.now().toUtc()),
        isTrue,
      );
    });

    test('Urge Surfer Extinction Reps, Perimeter Armor risk drop, DBT TIPP & Weekly Raid Chest', () async {
      final storage = InMemoryRecoveryStorage();
      final now = DateTime.now().toUtc();
      await storage.saveState(
        RpgHeroState.initial(now).copyWith(
          setupCompleted: true,
          sfxEnabled: false,
          startTimeUtc: now.subtract(const Duration(days: 8)),
          perimeterDefenses: const [],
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

      // Perimeter Armor actively lowers live JITAI risk score
      final riskNoArmor = JitaiEngine.computeAdaptiveRisk(
        container.read(rpgControllerProvider).value!.hero,
        now,
      );
      await ctrl.togglePerimeterDefense('perim_phone');
      await ctrl.togglePerimeterDefense('perim_dns');
      await ctrl.togglePerimeterDefense('perim_feeds');
      final riskWithArmor = JitaiEngine.computeAdaptiveRisk(
        container.read(rpgControllerProvider).value!.hero,
        now,
      );
      expect(riskWithArmor, lessThan(riskNoArmor));

      // Urge Surf -> Extinction Rep +1 & Weekly Raid DMG +35
      await ctrl.completeUrgeSurf(urgeBefore: 8, urgeAfter: 2);
      // DBT TIPP -> TIPP Reset +1 & Weekly Raid DMG +30
      await ctrl.completeTippSkill('Temperature Drop');
      // Multiple Boss Victories + Pledge push Weekly Raid to 300/300
      await ctrl.dailyPledge();
      for (var i = 0; i < 4; i++) {
        await ctrl.recordBossVictory(comboBonus: 10);
      }

      final heroBeforeChest = container.read(rpgControllerProvider).value!.hero;
      expect(heroBeforeChest.extinctionReps, 1);
      expect(heroBeforeChest.tippResetsCompleted, 1);
      expect(heroBeforeChest.currentWeeklyRaidDamage(now), 300);
      expect(heroBeforeChest.willStat(now), greaterThan(10));
      expect(heroBeforeChest.courageStat, greaterThan(10));

      final msg = await ctrl.claimWeeklyRaidChest();
      expect(msg, contains('+150 XP'));
      expect(
        container.read(rpgControllerProvider).value!.hero.isWeeklyRaidClaimed(now),
        isTrue,
      );
    });

    test('PBKDF2 + AES-256-GCM 2-Device UUID Merge preserves v13 clinical & raid fields', () async {
      final now = DateTime.now().toUtc();
      final a = RpgHeroState.initial(now).copyWith(
        extinctionReps: 4,
        tippResetsCompleted: 2,
        perimeterDefenses: const ['perim_phone', 'perim_dns'],
        weeklyRaidDamage: 120,
      );
      final b = RpgHeroState.initial(now).copyWith(
        extinctionReps: 7,
        tippResetsCompleted: 5,
        perimeterDefenses: const ['perim_curfew'],
        weeklyRaidDamage: 240,
      );
      final merged = RpgSyncService.mergeStates(a, b);
      expect(merged.extinctionReps, 7);
      expect(merged.tippResetsCompleted, 5);
      expect(merged.weeklyRaidDamage, 240);
      expect(merged.perimeterDefenses, containsAll(['perim_phone', 'perim_dns', 'perim_curfew']));

      final sync = RpgSyncService(crypto: CryptoService(iterations: 1000));
      final qr = await sync.encodeQrPairing(gistId: 'g13', pat: 'tok', passphrase: 'pw');
      final dec = await sync.decodeQrPairing(payload: qr, passphrase: 'pw');
      expect(dec.gistId, 'g13');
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
          sfxEnabled: false,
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
      expect(find.text('WEEKLY RAID: SHADOW TITAN'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Open 90s Pixel Wave Urge Surfer
      await tester.ensureVisible(find.text('SURF 90S'));
      await tester.pump(const Duration(milliseconds: 150));
      await tester.tap(find.text('SURF 90S'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(UrgeSurferModal), findsOneWidget);
      expect(tester.takeException(), isNull);
      Navigator.of(tester.element(find.byType(UrgeSurferModal))).pop();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump(const Duration(milliseconds: 350));

      // Open Active-Time Boss Arena (with Vision Crystal & Identity Creed)
      await tester.ensureVisible(find.text('URGE BOSS'));
      await tester.pump(const Duration(milliseconds: 150));
      await tester.tap(find.text('URGE BOSS'));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.byType(BossArenaModal), findsOneWidget);
      expect(find.text('VISION CRYSTAL'), findsOneWidget);
      expect(tester.takeException(), isNull);
      Navigator.of(tester.element(find.byType(BossArenaModal))).pop();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));

      // Visit WORLD (Interactive Pixel Overworld Canvas + Shields Vault + Analytics), SCROLLS, GUILD
      await tester.tap(find.text('WORLD').last);
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.byType(PixelOverworldCanvas), findsOneWidget);
      expect(tester.takeException(), isNull);

      for (final tab in ['SCROLLS', 'GUILD']) {
        await tester.tap(find.text(tab).last);
        await tester.pump(const Duration(milliseconds: 250));
        expect(tester.takeException(), isNull);
      }

      expect(find.text('Recovery Science Lab (TIPP & Armor)'), findsOneWidget);
    }

    testWidgets('Mobile 390x844 @ 1.15x has zero overflow across all v13 retro screens', (tester) async {
      await verifyAllScreens(tester, const Size(390, 844), textScale: 1.15);
    });

    testWidgets('Desktop 1280x800 has zero overflow across all v13 retro screens', (tester) async {
      await verifyAllScreens(tester, const Size(1280, 800), textScale: 1.0);
    });
  });
}
