import 'package:at_recovery_rpg/app.dart';
import 'package:at_recovery_rpg/core/security/app_lock_service.dart';
import 'package:at_recovery_rpg/core/security/crypto_service.dart';
import 'package:at_recovery_rpg/core/storage/recovery_storage.dart';
import 'package:at_recovery_rpg/core/theme/snes_rpg_theme.dart';
import 'package:at_recovery_rpg/features/analytics/domain/jitai_engine.dart';
import 'package:at_recovery_rpg/features/boss/presentation/boss_arena_modal.dart';
import 'package:at_recovery_rpg/features/boss/presentation/cyclic_sigh_modal.dart';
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

  group('v14 Neuro-Medical & Tactile Cartridge RPG Tests', () {
    test('pre-v14 state migrates cleanly to schemaVersion 14 with zero data loss', () {
      final legacy = {
        'schemaVersion': 13,
        'themeId': 'snes_royal',
        'heroName': 'Crono',
        'setupCompleted': true,
        'extinctionReps': 3,
      };
      final migrated = RpgHeroState.fromJson(legacy);
      expect(migrated.schemaVersion, 14);
      expect(migrated.themeId, 'snes_royal');
      expect(migrated.extinctionReps, 3);
      expect(migrated.vagalSighSessions, 0);
      expect(migrated.activationsCompleted, 0);
      expect(migrated.activeBpsAssessments, isEmpty);
      expect(migrated.activeAbcChains, isEmpty);
      expect(dopamineD2RecoveryPercent(0), 8);
      expect(dopamineD2RecoveryPercent(30), 59);
      expect(dopamineD2RecoveryPercent(90), 100);
    });

    test('4-Palette cycling (SNES -> GBA -> DMG -> AMB -> SNES) & CRT toggle', () async {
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
      expect(container.read(snesTimeModeProvider), SnesTimeMode.amberCrt);
      expect(container.read(snesPaletteProvider).mode.shortTag, 'AMB');
      await ctrl.cycleRetroTheme();
      expect(container.read(snesTimeModeProvider), SnesTimeMode.snesRoyal);

      expect(container.read(crtScanlinesProvider), isTrue);
      await ctrl.toggleCrtScanlines();
      expect(container.read(crtScanlinesProvider), isFalse);
    });

    test('Stanford Cyclic Sighing, Circadian/BDNF Bio-Shield risk drop, Behavioral Activation, BPS-5 & ABC Chains', () async {
      final storage = InMemoryRecoveryStorage();
      final now = DateTime.now().toUtc();
      await storage.saveState(
        RpgHeroState.initial(now).copyWith(
          setupCompleted: true,
          sfxEnabled: false,
          startTimeUtc: now.subtract(const Duration(days: 14)),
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

      // Circadian & BDNF Bio-Rhythm Shield lowers live JITAI risk (-4 each, up to -12)
      final riskBeforeBio = JitaiEngine.computeAdaptiveRisk(
        container.read(rpgControllerProvider).value!.hero,
        now,
      );
      await ctrl.toggleBioShieldPillar('bio_sun');
      await ctrl.toggleBioShieldPillar('bio_bdnf');
      final heroBio = container.read(rpgControllerProvider).value!.hero;
      final riskAfterBio = JitaiEngine.computeAdaptiveRisk(heroBio, now);
      expect(riskAfterBio, lessThan(riskBeforeBio));
      expect(heroBio.heroBioMoodState(now), 'BDNF CHARGED');

      // Stanford Cyclic Sighing & Behavioral Activation
      await ctrl.completeCyclicSigh(urgeBefore: 8, urgeAfter: 2);
      await ctrl.completeBehavioralActivation('Step outside for fresh air');

      // Validated BPS-5 Screen (<4 High Control vs >=4 Clinical Vigilance)
      await ctrl.saveBpsAssessment([2, 1, 1, 1, 1]); // score 6 >= 4
      await ctrl.saveBpsAssessment([1, 0, 1, 0, 0]); // score 2 < 4

      // CBT ABC Functional Trigger-Chain CRUD
      await ctrl.saveAbcChain(
        antecedent: 'Alone at 11:30 PM tired',
        behaviorImpulse: 'Scroll late-night feeds',
        shortTermIllusion: 'Quick relief',
        longTermReality: '2h sleep loss and brain fog',
        replacementAction: 'Dock phone outside + 50s Cyclic Sigh',
      );

      final updated = container.read(rpgControllerProvider).value!.hero;
      expect(updated.vagalSighSessions, 1);
      expect(updated.activationsCompleted, 1);
      expect(updated.activeBpsAssessments.length, 2);
      expect(updated.activeBpsAssessments.first.totalScore, 2);
      expect(updated.activeBpsAssessments.first.clinicalBand, contains('Below Cut-off'));
      expect(updated.activeBpsAssessments.last.totalScore, 6);
      expect(updated.activeAbcChains.length, 1);

      await ctrl.deleteAbcChain(updated.activeAbcChains.first.id);
      expect(container.read(rpgControllerProvider).value!.hero.activeAbcChains, isEmpty);
    });

    test('PBKDF2 + AES-256-GCM 2-Device UUID Merge preserves v14 BPS-5, ABC Chains & Vagal Sighs', () async {
      final now = DateTime.now().toUtc();
      final a = RpgHeroState.initial(now).copyWith(
        vagalSighSessions: 3,
        activationsCompleted: 2,
        bpsAssessments: [
          BpsAssessment(id: 'bps_a', timestampUtc: now, scores: const [1, 1, 0, 0, 0], updatedAtUtc: now),
        ],
      );
      final b = RpgHeroState.initial(now).copyWith(
        vagalSighSessions: 6,
        activationsCompleted: 5,
        abcChains: [
          AbcTriggerChain(
            id: 'abc_b',
            timestampUtc: now,
            antecedent: 'Stress after work',
            behaviorImpulse: 'Peek',
            shortTermIllusion: 'Escape',
            longTermReality: 'Fog',
            replacementAction: '15m walk',
            updatedAtUtc: now,
          ),
        ],
      );
      final merged = RpgSyncService.mergeStates(a, b);
      expect(merged.vagalSighSessions, 6);
      expect(merged.activationsCompleted, 5);
      expect(merged.activeBpsAssessments.length, 1);
      expect(merged.activeAbcChains.length, 1);

      final sync = RpgSyncService(crypto: CryptoService(iterations: 1000));
      final qr = await sync.encodeQrPairing(gistId: 'g14', pat: 'tok', passphrase: 'pw');
      final dec = await sync.decodeQrPairing(payload: qr, passphrase: 'pw');
      expect(dec.gistId, 'g14');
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
          startTimeUtc: now.subtract(const Duration(days: 14, hours: 6)),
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
      expect(find.text('CIRCADIAN & BDNF SHIELD'), findsOneWidget);
      expect(find.text('NATURAL DOPAMINE QUESTS'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Open Stanford Cyclic Physiological Sigh Bio-Resonator
      await tester.ensureVisible(find.text('STANFORD VAGAL SIGH (50S CALM RESET)'));
      await tester.pump(const Duration(milliseconds: 150));
      await tester.tap(find.text('STANFORD VAGAL SIGH (50S CALM RESET)'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(CyclicSighModal), findsOneWidget);
      expect(tester.takeException(), isNull);
      Navigator.of(tester.element(find.byType(CyclicSighModal))).pop();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));

      // Open 90s Pixel Wave Urge Surfer
      await tester.ensureVisible(find.text('SURF 90S'));
      await tester.pump(const Duration(milliseconds: 150));
      await tester.tap(find.text('SURF 90S'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(UrgeSurferModal), findsOneWidget);
      expect(tester.takeException(), isNull);
      Navigator.of(tester.element(find.byType(UrgeSurferModal))).pop();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));

      // Open Active-Time Boss Arena (with VAGAL SIGH + VISION CRYSTAL)
      await tester.ensureVisible(find.text('URGE BOSS'));
      await tester.pump(const Duration(milliseconds: 150));
      await tester.tap(find.text('URGE BOSS'));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.byType(BossArenaModal), findsOneWidget);
      expect(find.text('VAGAL SIGH'), findsOneWidget);
      expect(tester.takeException(), isNull);
      Navigator.of(tester.element(find.byType(BossArenaModal))).pop();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));

      // Visit WORLD (Overworld Canvas + Unified Ruled KPI Ledger + Dopamine D2 Curve)
      await tester.tap(find.text('WORLD').last);
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.byType(PixelOverworldCanvas), findsOneWidget);
      expect(find.text('DOPAMINE D2 & DLPFC CURVE'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Visit SCROLLS (Diegetic Travelogue Tome + ABC Trigger Chains toggle)
      await tester.tap(find.text('SCROLLS').last);
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('TRAVELOGUE TOME'), findsOneWidget);
      await tester.tap(find.textContaining('ABC TRIGGER CHAINS'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('CBT ABC FUNCTIONAL TRIGGER ANALYSIS (+30 XP)'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Visit GUILD
      await tester.tap(find.text('GUILD').last);
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('BPS-5 & Clinical Recovery Check-In'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }

    testWidgets('Mobile 390x844 @ 1.15x has zero overflow across all v14 screens', (tester) async {
      await verifyAllScreens(tester, const Size(390, 844), textScale: 1.15);
    });

    testWidgets('Desktop 1280x800 has zero overflow across all v14 screens', (tester) async {
      await verifyAllScreens(tester, const Size(1280, 800), textScale: 1.0);
    });
  });
}
