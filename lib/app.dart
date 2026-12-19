import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/platform/platform_bootstrap.dart';
import 'core/router/app_router.dart';
import 'core/security/pin_lock_screen.dart';
import 'core/theme/v10_theme.dart';
import 'features/discreet/presentation/pomodoro_screen.dart';
import 'features/home/application/recovery_controller.dart';
import 'features/home/presentation/onboarding_screen.dart';

class AtRecoveryApp extends ConsumerWidget {
  const AtRecoveryApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette p = ref.watch<AppPalette>(appPaletteProvider);
    final sessionAsync = ref.watch(recoveryControllerProvider);
    final router = ref.watch(appRouterProvider);

    return sessionAsync.when(
      loading: () => MaterialApp(
        title: 'ATP Pomodoro',
        debugShowCheckedModeBanner: false,
        theme: AppThemes.buildThemeData(p.mode),
        home: Scaffold(
          backgroundColor: p.bg,
          body: Center(child: CircularProgressIndicator(color: p.accent)),
        ),
      ),
      error: (err, _) => MaterialApp(
        title: 'ATP Pomodoro',
        debugShowCheckedModeBanner: false,
        theme: AppThemes.buildThemeData(p.mode),
        home: Scaffold(
          backgroundColor: p.bg,
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text('Error loading data: $err', style: p.body(14)),
            ),
          ),
        ),
      ),
      data: (session) {
        if (session.isLocked) {
          return MaterialApp(
            title: 'ATP Pomodoro',
            debugShowCheckedModeBanner: false,
            theme: AppThemes.buildThemeData(p.mode),
            home: PinLockScreen(biometricsEnabled: session.biometricsEnabled),
          );
        }
        if (session.discreetMode) {
          return MaterialApp(
            title: 'ATP Pomodoro',
            debugShowCheckedModeBanner: false,
            theme: AppThemes.buildThemeData(p.mode),
            home: const PomodoroScreen(),
          );
        }
        if (!session.data.setupCompleted) {
          return MaterialApp(
            title: 'ATP Pomodoro',
            debugShowCheckedModeBanner: false,
            theme: AppThemes.buildThemeData(p.mode),
            home: const OnboardingScreen(),
          );
        }
        return MaterialApp.router(
          title: 'ATP Pomodoro',
          debugShowCheckedModeBanner: false,
          theme: AppThemes.buildThemeData(p.mode),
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
