import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/platform/platform_bootstrap.dart';
import 'core/router/app_router.dart';
import 'core/security/pin_lock_screen.dart';
import 'core/theme/snes_rpg_theme.dart';
import 'features/discreet/presentation/pomodoro_screen.dart';
import 'features/home/application/rpg_controller.dart';
import 'features/home/presentation/onboarding_screen.dart';

class AtRecoveryApp extends ConsumerWidget {
  const AtRecoveryApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final SnesPalette p = ref.watch<SnesPalette>(snesPaletteProvider);
    final sessionAsync = ref.watch(rpgControllerProvider);
    final router = ref.watch(appRouterProvider);

    return sessionAsync.when(
      loading: () => MaterialApp(
        title: 'ATP Pomodoro',
        debugShowCheckedModeBanner: false,
        theme: SnesThemes.buildThemeData(p.mode),
        home: Scaffold(
          backgroundColor: p.ground,
          body: Center(child: CircularProgressIndicator(color: p.emerald)),
        ),
      ),
      error: (err, _) => MaterialApp(
        title: 'ATP Pomodoro',
        debugShowCheckedModeBanner: false,
        theme: SnesThemes.buildThemeData(p.mode),
        home: Scaffold(
          backgroundColor: p.ground,
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text('Error loading camp data: $err', style: p.body(14)),
            ),
          ),
        ),
      ),
      data: (session) {
        if (session.isLocked) {
          return MaterialApp(
            title: 'ATP Pomodoro',
            debugShowCheckedModeBanner: false,
            theme: SnesThemes.buildThemeData(p.mode),
            home: PinLockScreen(biometricsEnabled: session.biometricsEnabled),
          );
        }
        if (session.discreetMode) {
          return MaterialApp(
            title: 'ATP Pomodoro',
            debugShowCheckedModeBanner: false,
            theme: SnesThemes.buildThemeData(p.mode),
            home: const PomodoroScreen(),
          );
        }
        if (!session.hero.setupCompleted) {
          return MaterialApp(
            title: 'ATP Pomodoro',
            debugShowCheckedModeBanner: false,
            theme: SnesThemes.buildThemeData(p.mode),
            home: const OnboardingScreen(),
          );
        }
        return MaterialApp.router(
          title: 'ATP Pomodoro',
          debugShowCheckedModeBanner: false,
          theme: SnesThemes.buildThemeData(p.mode),
          routerConfig: router,
          builder: (context, child) => PlatformBootstrap.wrapDesktopFrame(
            discreetMode: session.discreetMode,
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
    );
  }
}
