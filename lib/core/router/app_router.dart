import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/hero/presentation/hero_screen.dart';
import '../../features/journal/presentation/journal_screen.dart';
import '../../features/journey/presentation/journey_screen.dart';
import '../../features/onboarding/presentation/onboarding_diagnostic_screen.dart';
import '../../features/panic/presentation/panic_screen.dart';
import '../../features/quests/presentation/pomodoro_discreet_screen.dart';
import '../../features/quests/presentation/quests_screen.dart';
import '../../features/sanctuary/application/recovery_controller.dart';
import '../../features/sanctuary/presentation/sanctuary_screen.dart';
import '../../features/sync_profile/presentation/profile_sync_screen.dart';
import '../platform/platform_bootstrap.dart';
import '../security/pin_lock_screen.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme_engine.dart';
import '../theme/app_typography.dart';
import '../theme/rpg_sigils.dart';
import '../theme/rpg_widgets.dart';

final _rootNavKey = GlobalKey<NavigatorState>();

final goRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavKey,
    initialLocation: '/sanctuary',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return _AdaptiveSanctuaryShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(routes: [GoRoute(path: '/sanctuary', builder: (_, _) => const SanctuaryScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/journey', builder: (_, _) => const JourneyScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/hero', builder: (_, _) => const HeroScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/quests', builder: (_, _) => const QuestsScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/journal', builder: (_, _) => const JournalScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/profile', builder: (_, _) => const ProfileSyncScreen())]),
        ],
      ),
      GoRoute(
        path: '/onboarding',
        parentNavigatorKey: _rootNavKey,
        builder: (_, _) => const OnboardingDiagnosticScreen(),
      ),
      GoRoute(
        path: '/panic',
        parentNavigatorKey: _rootNavKey,
        pageBuilder: (context, state) => CustomTransitionPage<void>(
          key: state.pageKey,
          transitionDuration: const Duration(milliseconds: 140),
          child: const PanicScreen(),
          transitionsBuilder: (_, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      ),
    ],
  );
});

class _AdaptiveSanctuaryShell extends ConsumerStatefulWidget {
  const _AdaptiveSanctuaryShell({required this.navigationShell});
  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<_AdaptiveSanctuaryShell> createState() => _AdaptiveSanctuaryShellState();
}

class _AdaptiveSanctuaryShellState extends ConsumerState<_AdaptiveSanctuaryShell> {
  // Compact 84px sleek icon-rail on Desktop by default so the 2D Citadel gets full real estate.
  bool _railExpanded = false;

  static const _destinations = [
    (label: 'World', sigil: RpgSigilType.worldCitadel),
    (label: 'Journey', sigil: RpgSigilType.journeyMap),
    (label: 'Hero', sigil: RpgSigilType.heroCrest),
    (label: 'Spells', sigil: RpgSigilType.spellbook),
    (label: 'Journal', sigil: RpgSigilType.journalQuill),
    (label: 'Stats', sigil: RpgSigilType.analyticsEye),
  ];

  // 6-Tab Theme-Aware Mobile Dock: World (0), Journey (1), Journal (4), Spells (3), Hero (2), Stats (5).
  static const List<int> _mobileBranchOrder = [0, 1, 4, 3, 2, 5];

  void _onSelectTab(int index, bool hapticsEnabled) {
    if (hapticsEnabled) HapticFeedback.selectionClick();
    widget.navigationShell.goBranch(
      index,
      initialLocation: index == widget.navigationShell.currentIndex,
    );
  }

  void _openPanic(bool hapticsEnabled) {
    if (hapticsEnabled) HapticFeedback.heavyImpact();
    context.push('/panic');
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final desktop = AppTypography.isDesktopWidth(width);
    final appState = ref.watch(recoveryProvider).value;
    final theme = ref.watch(activeThemeSpecProvider);
    final hapticsEnabled = appState?.hapticsEnabled ?? true;
    final currentBranch = widget.navigationShell.currentIndex;

    Widget content;
    if (appState?.isLocked == true) {
      content = PinLockScreen(biometricsEnabled: appState?.biometricsEnabled ?? false);
    } else if (appState?.discreetMode == true) {
      content = const PomodoroDiscreetScreen(isDiscreetShell: true);
    } else if (appState != null && !appState.streakState.prologueCompleted) {
      content = const OnboardingDiagnosticScreen();
    } else if (desktop) {
      content = Scaffold(
        backgroundColor: theme.bgVoid,
        body: Row(
          children: [
            _DesktopNavRail(
              expanded: _railExpanded,
              currentIndex: currentBranch,
              destinations: _destinations,
              theme: theme,
              onToggleExpand: () => setState(() => _railExpanded = !_railExpanded),
              onSelect: (idx) => _onSelectTab(idx, hapticsEnabled),
              onPanic: () => _openPanic(hapticsEnabled),
            ),
            Expanded(child: widget.navigationShell),
          ],
        ),
      );
    } else {
      content = Scaffold(
        backgroundColor: theme.bgVoid,
        body: Stack(
          children: [
            Positioned.fill(child: widget.navigationShell),
            Positioned(
              left: 10,
              right: 10,
              bottom: 10,
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (currentBranch != 0) ...[
                      RpgBevelButton(
                        compact: true,
                        variant: RpgButtonVariant.crimson,
                        sigil: RpgSigilType.bossSword,
                        label: 'Boss SOS',
                        onPressed: () => _openPanic(hapticsEnabled),
                      ),
                      const SizedBox(height: 8),
                    ],
                    _MobileObsidianGoldDock(
                      currentIndex: currentBranch,
                      destinations: _destinations,
                      branchOrder: _mobileBranchOrder,
                      theme: theme,
                      onSelect: (idx) => _onSelectTab(idx, hapticsEnabled),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return PlatformBootstrap.wrapDesktopFrame(
      child: content,
      discreetMode: appState?.discreetMode ?? false,
    );
  }
}

class _DesktopNavRail extends StatelessWidget {
  const _DesktopNavRail({
    required this.expanded,
    required this.currentIndex,
    required this.destinations,
    required this.theme,
    required this.onToggleExpand,
    required this.onSelect,
    required this.onPanic,
  });

  final bool expanded;
  final int currentIndex;
  final List<({String label, RpgSigilType sigil})> destinations;
  final RpgThemeSpec theme;
  final VoidCallback onToggleExpand;
  final ValueChanged<int> onSelect;
  final VoidCallback onPanic;

  @override
  Widget build(BuildContext context) {
    final railWidth = expanded ? 232.0 : 84.0;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      width: railWidth,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [theme.bgSurface, theme.bgVoid],
        ),
        border: Border(right: BorderSide(color: theme.borderGlow.withValues(alpha: 0.35))),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: expanded ? MainAxisAlignment.spaceBetween : MainAxisAlignment.center,
                children: [
                  if (expanded)
                    Flexible(
                      child: Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: Text(
                          'ATP Pomodoro',
                          style: theme.displayStyle(size: 14, color: theme.gold),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  IconButton(
                    tooltip: expanded ? 'Collapse rail' : 'Expand rail',
                    onPressed: onToggleExpand,
                    icon: RpgSigil(
                      expanded ? RpgSigilType.chevronLeft : RpgSigilType.chevronRight,
                      size: 18,
                      color: theme.textSecondary,
                      pixelStyle: theme.isPixel,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              for (var i = 0; i < destinations.length; i++) ...[
                _RailItem(
                  label: destinations[i].label,
                  sigil: destinations[i].sigil,
                  selected: currentIndex == i,
                  expanded: expanded,
                  theme: theme,
                  onTap: () => onSelect(i),
                ),
                const SizedBox(height: 6),
              ],
              const Spacer(),
              _RailPanicButton(compact: !expanded, onPressed: onPanic),
            ],
          ),
        ),
      ),
    );
  }
}

class _RailItem extends StatelessWidget {
  const _RailItem({
    required this.label,
    required this.sigil,
    required this.selected,
    required this.expanded,
    required this.theme,
    required this.onTap,
  });

  final String label;
  final RpgSigilType sigil;
  final bool selected;
  final bool expanded;
  final RpgThemeSpec theme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = theme.isPixel ? 4.0 : 14.0;
    return InkWell(
      borderRadius: BorderRadius.circular(radius),
      onTap: onTap,
      child: Container(
        height: 50,
        padding: EdgeInsets.symmetric(horizontal: expanded ? 12 : 4),
        decoration: BoxDecoration(
          gradient: selected
              ? LinearGradient(
                  colors: [
                    theme.gold.withValues(alpha: 0.22),
                    theme.primary.withValues(alpha: 0.14),
                  ],
                )
              : null,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(
            color: selected ? theme.gold.withValues(alpha: 0.65) : Colors.transparent,
          ),
        ),
        child: expanded
            ? Row(
                children: [
                  RpgSigil(
                    sigil,
                    size: 20,
                    color: selected ? theme.gold : theme.textSecondary,
                    pixelStyle: theme.isPixel,
                    glow: selected,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected ? theme.textPrimary : theme.textSecondary,
                    ),
                  ),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  RpgSigil(
                    sigil,
                    size: 20,
                    color: selected ? theme.gold : theme.textSecondary,
                    pixelStyle: theme.isPixel,
                    glow: selected,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected ? theme.gold : theme.textSecondary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
      ),
    );
  }
}

class _MobileObsidianGoldDock extends StatelessWidget {
  const _MobileObsidianGoldDock({
    required this.currentIndex,
    required this.destinations,
    required this.branchOrder,
    required this.theme,
    required this.onSelect,
  });

  final int currentIndex;
  final List<({String label, RpgSigilType sigil})> destinations;
  final List<int> branchOrder;
  final RpgThemeSpec theme;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final radius = theme.isPixel ? 6.0 : 20.0;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          height: 62,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                theme.bgSurface.withValues(alpha: 0.94),
                theme.bgElevated.withValues(alpha: 0.92),
              ],
            ),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: theme.borderGlow.withValues(alpha: 0.55), width: 1.3),
            boxShadow: [
              BoxShadow(
                color: theme.bgVoid.withValues(alpha: 0.65),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              for (final branchIdx in branchOrder)
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(radius - 4),
                    onTap: () => onSelect(branchIdx),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 5),
                      decoration: currentIndex == branchIdx
                          ? BoxDecoration(
                              color: theme.gold.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(theme.isPixel ? 4 : 12),
                              border: Border.all(color: theme.gold.withValues(alpha: 0.5)),
                            )
                          : null,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          RpgSigil(
                            destinations[branchIdx].sigil,
                            size: 18,
                            color: currentIndex == branchIdx ? theme.gold : theme.textSecondary,
                            pixelStyle: theme.isPixel,
                            glow: currentIndex == branchIdx,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            destinations[branchIdx].label,
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: currentIndex == branchIdx ? FontWeight.w700 : FontWeight.w500,
                              color: currentIndex == branchIdx ? theme.gold : theme.textSecondary,
                            ),
                            overflow: TextOverflow.ellipsis,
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
    );
  }
}

class _RailPanicButton extends StatelessWidget {
  const _RailPanicButton({required this.compact, required this.onPressed});
  final bool compact;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return IconButton(
        tooltip: 'Boss SOS',
        onPressed: onPressed,
        style: IconButton.styleFrom(
          backgroundColor: AppColors.accentCrimson,
          foregroundColor: AppColors.textPrimary,
          minimumSize: const Size(48, 48),
        ),
        icon: const RpgSigil(RpgSigilType.bossSword, size: 20, color: AppColors.textPrimary),
      );
    }
    return RpgBevelButton(
      compact: true,
      variant: RpgButtonVariant.crimson,
      sigil: RpgSigilType.bossSword,
      label: 'Boss SOS',
      onPressed: onPressed,
    );
  }
}
