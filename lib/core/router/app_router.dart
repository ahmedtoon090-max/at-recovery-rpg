import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/home/presentation/home_screen.dart';
import '../../features/journal/presentation/journal_screen.dart';
import '../../features/progress/presentation/progress_screen.dart';
import '../../features/toolkit/presentation/toolkit_screen.dart';
import '../theme/app_icons.dart';
import '../theme/v10_theme.dart';

/// Exact QUITTR x Seed 4-tab navigation shell: Home, Progress, Journal, Toolkit.
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            _AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: '/', builder: (c, s) => const HomeScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/progress', builder: (c, s) => const ProgressScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/journal', builder: (c, s) => const JournalScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/toolkit', builder: (c, s) => const ToolkitScreen())],
          ),
        ],
      ),
    ],
  );
});

const List<({String label, AppIconType icon})> _kTabs = [
  (label: 'Home', icon: AppIconType.home),
  (label: 'Progress', icon: AppIconType.progress),
  (label: 'Journal', icon: AppIconType.journal),
  (label: 'Toolkit', icon: AppIconType.toolkit),
];

class _AppShell extends ConsumerWidget {
  const _AppShell({required this.navigationShell});
  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette p = ref.watch<AppPalette>(appPaletteProvider);
    final isWide = MediaQuery.sizeOf(context).width >= 760;
    final idx = navigationShell.currentIndex;

    void select(int i) => navigationShell.goBranch(i, initialLocation: i == idx);

    if (isWide) {
      return Scaffold(
        backgroundColor: p.bg,
        body: Row(
          children: [
            Container(
              width: 210,
              decoration: BoxDecoration(
                color: p.surface,
                border: Border(right: BorderSide(color: p.border, width: p.borderWidth)),
              ),
              child: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 20, 18, 16),
                      child: Text(
                        p.isSystem ? '[ATP SYSTEM]' : 'ATP POMODORO',
                        style: p.heading(14, color: p.accent),
                      ),
                    ),
                    for (var i = 0; i < _kTabs.length; i++)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        child: GestureDetector(
                          onTap: () => select(i),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                            decoration: BoxDecoration(
                              color: i == idx ? p.accent : Colors.transparent,
                              borderRadius: BorderRadius.circular(p.radius),
                            ),
                            child: Row(
                              children: [
                                AppIcon(
                                  _kTabs[i].icon,
                                  size: 18,
                                  color: i == idx
                                      ? (p.mode == AppThemeMode.seedObsidian || p.isSystem
                                          ? const Color(0xFF070A12)
                                          : Colors.white)
                                      : p.textSecondary,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    _kTabs[i].label,
                                    style: p.body(
                                      13.5,
                                      color: i == idx
                                          ? (p.mode == AppThemeMode.seedObsidian || p.isSystem
                                              ? const Color(0xFF070A12)
                                              : Colors.white)
                                          : p.textPrimary,
                                      weight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Expanded(child: navigationShell),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: p.bg,
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: p.surface,
          border: Border(top: BorderSide(color: p.border, width: p.borderWidth)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
            child: Row(
              children: [
                for (var i = 0; i < _kTabs.length; i++)
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => select(i),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        decoration: BoxDecoration(
                          color: i == idx ? p.accent.withValues(alpha: 0.14) : Colors.transparent,
                          borderRadius: BorderRadius.circular(p.radius),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AppIcon(
                              _kTabs[i].icon,
                              size: 20,
                              color: i == idx ? p.accent : p.textSecondary,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              _kTabs[i].label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: p.body(
                                11,
                                color: i == idx ? p.textPrimary : p.textSecondary,
                                weight: i == idx ? FontWeight.w700 : FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
