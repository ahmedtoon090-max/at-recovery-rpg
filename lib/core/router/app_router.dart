import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/boss_sos/presentation/boss_sos_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/journal/presentation/journal_screen.dart';
import '../../features/relapse/presentation/relapse_screen.dart';
import '../../features/rewards/presentation/rewards_orb_screen.dart';
import '../theme/retro_icons.dart';
import '../theme/retro_theme.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            _RetroShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/boss', builder: (context, state) => const BossSosScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/relapse', builder: (context, state) => const RelapseScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/journal', builder: (context, state) => const JournalScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/rewards', builder: (context, state) => const RewardsOrbScreen()),
            ],
          ),
        ],
      ),
    ],
  );
});

const List<({String label, RetroIconType icon})> _kTabs = [
  (label: 'Home', icon: RetroIconType.home),
  (label: 'Boss SOS', icon: RetroIconType.sword),
  (label: 'Relapse', icon: RetroIconType.warning),
  (label: 'Journal', icon: RetroIconType.scroll),
  (label: 'Rewards', icon: RetroIconType.chest),
];

class _RetroShell extends ConsumerWidget {
  const _RetroShell({required this.navigationShell});
  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(paletteProvider);
    final isWide = MediaQuery.sizeOf(context).width >= 760;
    final idx = navigationShell.currentIndex;

    void select(int i) => navigationShell.goBranch(i, initialLocation: i == idx);

    if (isWide) {
      return Scaffold(
        backgroundColor: p.scaffoldBg,
        body: Row(
          children: [
            Container(
              width: 210,
              decoration: BoxDecoration(
                color: p.cardBg,
                border: Border(right: BorderSide(color: p.border, width: 2)),
              ),
              child: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
                      child: Text(
                        p.isSystem ? '[ATP SYSTEM]' : 'ATP QUEST',
                        style: p.heading(15, color: p.accent),
                      ),
                    ),
                    for (var i = 0; i < _kTabs.length; i++)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        child: GestureDetector(
                          onTap: () => select(i),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                            decoration: BoxDecoration(
                              color: i == idx ? p.accent : Colors.transparent,
                              borderRadius: BorderRadius.circular(p.radius),
                              border: Border.all(
                                color: i == idx ? p.border : Colors.transparent,
                                width: 1.8,
                              ),
                            ),
                            child: Row(
                              children: [
                                RetroIcon(
                                  _kTabs[i].icon,
                                  size: 18,
                                  color: i == idx ? Colors.white : p.textSecondary,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    _kTabs[i].label,
                                    style: p.body(
                                      13,
                                      color: i == idx ? Colors.white : p.textPrimary,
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
      backgroundColor: p.scaffoldBg,
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: p.cardBg,
          border: Border(top: BorderSide(color: p.border, width: 2)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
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
                          color: i == idx ? p.accent.withValues(alpha: 0.16) : Colors.transparent,
                          borderRadius: BorderRadius.circular(p.radius),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            RetroIcon(
                              _kTabs[i].icon,
                              size: 19,
                              color: i == idx
                                  ? (i == 1 ? p.danger : p.accent)
                                  : p.textSecondary,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              _kTabs[i].label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: p.body(
                                10,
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
