import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/camp/presentation/camp_home_screen.dart';
import '../../features/guild/presentation/guild_screen.dart';
import '../../features/journal/presentation/journal_screen.dart';
import '../../features/map/presentation/overworld_map_screen.dart';
import '../../features/search/presentation/global_search_modal.dart';
import '../theme/pixel_icons.dart';
import '../theme/snes_rpg_theme.dart';

/// 4-Tab 16-Bit SNES RPG Shell (Camp, World, Scrolls, Guild) + Ctrl+K Global Search.
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            _SnesShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: '/', builder: (c, s) => const CampHomeScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/map', builder: (c, s) => const OverworldMapScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/journal', builder: (c, s) => const JournalScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/guild', builder: (c, s) => const GuildScreen())],
          ),
        ],
      ),
    ],
  );
});

const List<({String label, PixelIconType icon})> _kTabs = [
  (label: 'CAMP', icon: PixelIconType.camp),
  (label: 'WORLD', icon: PixelIconType.map),
  (label: 'SCROLLS', icon: PixelIconType.scroll),
  (label: 'GUILD', icon: PixelIconType.guild),
];

class _OpenSearchIntent extends Intent {
  const _OpenSearchIntent();
}

class _SnesShell extends ConsumerWidget {
  const _SnesShell({required this.navigationShell});
  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final SnesPalette p = ref.watch<SnesPalette>(snesPaletteProvider);
    final isWide = MediaQuery.sizeOf(context).width >= 760;
    final idx = navigationShell.currentIndex;

    void select(int i) => navigationShell.goBranch(i, initialLocation: i == idx);

    final bodyWidget = isWide
        ? Scaffold(
            backgroundColor: p.ground,
            body: Row(
              children: [
                Container(
                  width: 214,
                  decoration: BoxDecoration(
                    color: p.panel,
                    border: Border(right: BorderSide(color: p.borderInk, width: 2.5)),
                  ),
                  child: SafeArea(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
                          child: Text('ATP QUEST', style: p.pixel(14, color: p.emerald)),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          child: JrpgButton(
                            label: 'SEARCH (CTRL+K)',
                            compact: true,
                            outlined: true,
                            icon: PixelIcon(PixelIconType.search, size: 14, color: p.emerald),
                            onTap: () => showGlobalRpgSearch(context),
                          ),
                        ),
                        const SizedBox(height: 8),
                        for (var i = 0; i < _kTabs.length; i++)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            child: GestureDetector(
                              onTap: () => select(i),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                                decoration: BoxDecoration(
                                  color: i == idx ? p.emerald : Colors.transparent,
                                  border: Border.all(
                                    color: i == idx ? p.borderInk : Colors.transparent,
                                    width: 2,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    PixelIcon(
                                      _kTabs[i].icon,
                                      size: 18,
                                      color: i == idx
                                          ? (p.isNight ? const Color(0xFF0A1014) : Colors.white)
                                          : p.inkMuted,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        _kTabs[i].label,
                                        style: p.pixel(
                                          10.5,
                                          color: i == idx
                                              ? (p.isNight ? const Color(0xFF0A1014) : Colors.white)
                                              : p.ink,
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
          )
        : Scaffold(
            backgroundColor: p.ground,
            body: navigationShell,
            bottomNavigationBar: Container(
              decoration: BoxDecoration(
                color: p.panel,
                border: Border(top: BorderSide(color: p.borderInk, width: 2.5)),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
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
                                color: i == idx ? p.emerald.withValues(alpha: 0.18) : Colors.transparent,
                                border: Border.all(
                                  color: i == idx ? p.borderInk : Colors.transparent,
                                  width: 1.6,
                                ),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  PixelIcon(
                                    _kTabs[i].icon,
                                    size: 19,
                                    color: i == idx ? p.emerald : p.inkMuted,
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    _kTabs[i].label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: p.pixel(
                                      8.5,
                                      color: i == idx ? p.ink : p.inkMuted,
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

    return Shortcuts(
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.keyK, control: true): _OpenSearchIntent(),
        SingleActivator(LogicalKeyboardKey.keyK, meta: true): _OpenSearchIntent(),
      },
      child: Actions(
        actions: <Type, Action<Intent>>{
          _OpenSearchIntent: CallbackAction<_OpenSearchIntent>(
            onInvoke: (_) {
              showGlobalRpgSearch(context);
              return null;
            },
          ),
        },
        child: Focus(autofocus: true, child: bodyWidget),
      ),
    );
  }
}
