import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/discreet/pomodoro_screen.dart';
import '../../features/home/application/seed_controller.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/home/presentation/welcome_screen.dart';
import '../../features/journal/presentation/journal_screen.dart';
import '../../features/panic/presentation/panic_screen.dart';
import '../../features/progress/presentation/progress_screen.dart';
import '../platform/platform_bootstrap.dart';
import '../security/pin_lock_screen.dart';
import '../theme/app_icons.dart';
import '../theme/seed_theme.dart';

final _rootKey = GlobalKey<NavigatorState>();

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: '/home',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => _SeedShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [GoRoute(path: '/home', builder: (_, _) => const HomeScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/panic', builder: (_, _) => const PanicScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/journal', builder: (_, _) => const JournalScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/progress', builder: (_, _) => const ProgressScreen())]),
        ],
      ),
    ],
  );
});

class _SeedShell extends ConsumerWidget {
  const _SeedShell({required this.shell});
  final StatefulNavigationShell shell;

  static const _tabs = [
    (label: 'Home', icon: SeedIconType.orb),
    (label: 'Panic', icon: SeedIconType.shield),
    (label: 'Journal', icon: SeedIconType.feather),
    (label: 'Progress', icon: SeedIconType.chart),
  ];

  void _go(int index) {
    HapticFeedback.selectionClick();
    shell.goBranch(index, initialLocation: index == shell.currentIndex);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final app = ref.watch(seedControllerProvider).value;
    final desktop = MediaQuery.sizeOf(context).width >= 720;

    Widget body;
    if (app?.isLocked == true) {
      body = PinLockScreen(biometricsEnabled: app?.biometricsEnabled ?? false);
    } else if (app?.discreetMode == true) {
      body = const PomodoroDiscreetScreen();
    } else if (app != null && !app.user.welcomeCompleted) {
      body = const WelcomeScreen();
    } else if (desktop) {
      body = Scaffold(
        backgroundColor: SeedColors.bg,
        body: Row(
          children: [
            Container(
              width: 84,
              decoration: const BoxDecoration(
                color: SeedColors.surface,
                border: Border(right: BorderSide(color: SeedColors.border)),
              ),
              child: SafeArea(
                child: Column(
                  children: [
                    const SizedBox(height: 18),
                    const SeedIcon(SeedIconType.orb, size: 26, color: SeedColors.emerald),
                    const SizedBox(height: 24),
                    for (var i = 0; i < _tabs.length; i++)
                      _NavItem(
                        label: _tabs[i].label,
                        icon: _tabs[i].icon,
                        selected: shell.currentIndex == i,
                        isPanic: i == 1,
                        onTap: () => _go(i),
                      ),
                  ],
                ),
              ),
            ),
            Expanded(child: shell),
          ],
        ),
      );
    } else {
      body = Scaffold(
        backgroundColor: SeedColors.bg,
        body: Stack(
          children: [
            Positioned.fill(child: shell),
            Positioned(
              left: 16,
              right: 16,
              bottom: 12,
              child: SafeArea(
                top: false,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                    child: Container(
                      height: 66,
                      decoration: BoxDecoration(
                        color: SeedColors.surface.withValues(alpha: 0.90),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: SeedColors.borderStrong),
                      ),
                      child: Row(
                        children: [
                          for (var i = 0; i < _tabs.length; i++)
                            Expanded(
                              child: _NavItem(
                                label: _tabs[i].label,
                                icon: _tabs[i].icon,
                                selected: shell.currentIndex == i,
                                isPanic: i == 1,
                                onTap: () => _go(i),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return PlatformBootstrap.wrapDesktopFrame(
      child: body,
      discreetMode: app?.discreetMode ?? false,
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.isPanic,
    required this.onTap,
  });

  final String label;
  final SeedIconType icon;
  final bool selected;
  final bool isPanic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final activeColor = isPanic ? SeedColors.panicCoral : SeedColors.emerald;
    final color = selected ? activeColor : SeedColors.textSecondary;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SeedIcon(icon, size: 21, color: color),
            const SizedBox(height: 4),
            Text(
              label,
              style: SeedType.body(
                11,
                color: color,
                weight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
