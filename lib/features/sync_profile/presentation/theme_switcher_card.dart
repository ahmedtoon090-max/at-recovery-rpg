import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme_engine.dart';
import '../../../core/theme/rpg_sigils.dart';
import '../../../core/theme/rpg_widgets.dart';
import '../../sanctuary/application/recovery_controller.dart';

/// 1-Tap 5-Theme Engine Switcher (Celestial Eclipse Liquid Glass, Shadow Monarch,
/// 16-Bit Pixel Tavern, Retro CRT Dungeon, Sovereign Dawn OLED).
class ThemeSwitcherCard extends ConsumerWidget {
  const ThemeSwitcherCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeId = ref.watch(activeThemeProvider);
    final theme = ref.watch(activeThemeSpecProvider);

    return OrnateRpgFrame(
      accentColor: theme.gold,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              RpgSigil(RpgSigilType.themePalette, size: 18, color: theme.gold, glow: true),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  theme.formatSystemTitle('REALM THEME ENGINE'),
                  style: theme.displayStyle(size: 14, color: theme.textPrimary),
                ),
              ),
              Text(activeId.badge, style: theme.monoStyle(size: 11, color: theme.primary)),
            ],
          ),
          const SizedBox(height: 10),
          for (final t in RpgThemeId.values) ...[
            Builder(builder: (_) {
              final spec = AppThemeEngine.specFor(t);
              final selected = t == activeId;
              return GestureDetector(
                onTap: () => ref.read(recoveryProvider.notifier).setTheme(t),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: spec.bgSurface,
                    borderRadius: BorderRadius.circular(spec.isPixel ? 4 : 14),
                    border: Border.all(
                      color: selected ? spec.primary : spec.borderGlow.withValues(alpha: 0.35),
                      width: selected ? 1.8 : 1.0,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          shape: spec.isPixel ? BoxShape.rectangle : BoxShape.circle,
                          color: spec.primary,
                          border: Border.all(color: spec.gold, width: 1.5),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t.label,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: spec.textPrimary,
                              ),
                            ),
                            Text(
                              t.subtitle,
                              style: TextStyle(fontSize: 11, color: spec.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      if (selected)
                        RpgSigil(RpgSigilType.check, size: 16, color: spec.primary)
                      else
                        Text(t.badge, style: spec.monoStyle(size: 10, color: spec.gold)),
                    ],
                  ),
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}
