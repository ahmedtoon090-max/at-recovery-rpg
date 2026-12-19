import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

/// 3 Flagship Themes (Retro RPG includes a clean Light/Dark sub-switch).
/// Default forced on launch & v10 upgrade: `retro_rpg` (Retro RPG Dark or Light).
enum AppThemeMode {
  retroRpgLight(
    id: 'retro_rpg',
    label: 'Custom Retro RPG (Light)',
    shortLabel: 'Retro Light',
    subtitle: 'Cozy 16-bit parchment, royal plum & crisp pixel borders',
    isRetro: true,
    isSystem: false,
  ),
  retroRpgDark(
    id: 'retro_rpg_dark',
    label: 'Custom Retro RPG (Dark)',
    shortLabel: 'Retro Dark',
    subtitle: 'Twilight plum tavern, torchlight gold & crisp pixel panels',
    isRetro: true,
    isSystem: false,
  ),
  soloLeveling(
    id: 'solo_leveling',
    label: 'Solo Leveling [SYSTEM]',
    shortLabel: '[SYSTEM]',
    subtitle: 'Abyssal obsidian, glowing cyan frames & Hunter ranks',
    isRetro: false,
    isSystem: true,
  ),
  seedObsidian(
    id: 'seed_obsidian',
    label: 'Seed Obsidian',
    shortLabel: 'Seed Calm',
    subtitle: 'Ultra-calm cosmic black, hairline borders & ambient orb glow',
    isRetro: false,
    isSystem: false,
  );

  const AppThemeMode({
    required this.id,
    required this.label,
    required this.shortLabel,
    required this.subtitle,
    required this.isRetro,
    required this.isSystem,
  });

  final String id;
  final String label;
  final String shortLabel;
  final String subtitle;
  final bool isRetro;
  final bool isSystem;

  static AppThemeMode fromId(String? raw) {
    for (final m in values) {
      if (m.id == raw || m.name == raw) return m;
    }
    return AppThemeMode.retroRpgLight;
  }
}

class AppPalette {
  const AppPalette({
    required this.mode,
    required this.brightness,
    required this.bg,
    required this.surface,
    required this.surfaceAlt,
    required this.banner,
    required this.border,
    required this.borderSoft,
    required this.shadow,
    required this.textPrimary,
    required this.textSecondary,
    required this.accent,
    required this.emerald,
    required this.gold,
    required this.ruby,
    required this.panicCoral,
    required this.amber,
    required this.radius,
    required this.borderWidth,
    required this.hardShadow,
  });

  final AppThemeMode mode;
  final Brightness brightness;
  final Color bg;
  final Color surface;
  final Color surfaceAlt;
  final Color banner;
  final Color border;
  final Color borderSoft;
  final Color shadow;
  final Color textPrimary;
  final Color textSecondary;
  final Color accent;
  final Color emerald;
  final Color gold;
  final Color ruby;
  final Color panicCoral;
  final Color amber;
  final double radius;
  final double borderWidth;
  final bool hardShadow;

  bool get isRetro => mode.isRetro;
  bool get isSystem => mode.isSystem;

  TextStyle heading(double size, {Color? color}) {
    final c = color ?? textPrimary;
    if (isRetro) {
      return GoogleFonts.silkscreen(
        fontSize: size * 0.84,
        fontWeight: FontWeight.w700,
        color: c,
        letterSpacing: 0.2,
      );
    }
    if (isSystem) {
      return GoogleFonts.rajdhani(
        fontSize: size * 1.14,
        fontWeight: FontWeight.w700,
        color: c,
        letterSpacing: 1.0,
      );
    }
    return GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: FontWeight.w700,
      color: c,
      letterSpacing: -0.3,
    );
  }

  TextStyle body(
    double size, {
    Color? color,
    FontWeight weight = FontWeight.w400,
  }) =>
      GoogleFonts.plusJakartaSans(
        fontSize: size,
        fontWeight: weight,
        color: color ?? textPrimary,
        height: 1.44,
      );

  TextStyle mono(
    double size, {
    Color? color,
    FontWeight weight = FontWeight.w700,
  }) =>
      GoogleFonts.jetBrainsMono(
        fontSize: size,
        fontWeight: weight,
        color: color ?? textPrimary,
        fontFeatures: const [FontFeature.tabularFigures()],
      );
}

abstract final class AppThemes {
  static const retroLight = AppPalette(
    mode: AppThemeMode.retroRpgLight,
    brightness: Brightness.light,
    bg: Color(0xFFF5F2FA),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFEDE7F8),
    banner: Color(0xFF432874),
    border: Color(0xFF2A194A),
    borderSoft: Color(0xFFD5CBEB),
    shadow: Color(0xFF2A194A),
    textPrimary: Color(0xFF1F1633),
    textSecondary: Color(0xFF5D5278),
    accent: Color(0xFF6133B4),
    emerald: Color(0xFF22C58B),
    gold: Color(0xFFF5A623),
    ruby: Color(0xFFFF5E62),
    panicCoral: Color(0xFFE11D48),
    amber: Color(0xFFF59E0B),
    radius: 6,
    borderWidth: 2.0,
    hardShadow: true,
  );

  static const retroDark = AppPalette(
    mode: AppThemeMode.retroRpgDark,
    brightness: Brightness.dark,
    bg: Color(0xFF171326),
    surface: Color(0xFF231D3B),
    surfaceAlt: Color(0xFF1C1630),
    banner: Color(0xFF332259),
    border: Color(0xFF534585),
    borderSoft: Color(0xFF372D5C),
    shadow: Color(0xFF0A0714),
    textPrimary: Color(0xFFF8F6FF),
    textSecondary: Color(0xFFB5A9D4),
    accent: Color(0xFF8B5CF6),
    emerald: Color(0xFF2EE59D),
    gold: Color(0xFFFFBE5D),
    ruby: Color(0xFFFF5E62),
    panicCoral: Color(0xFFF43F5E),
    amber: Color(0xFFFBBF24),
    radius: 6,
    borderWidth: 2.0,
    hardShadow: true,
  );

  static const soloLeveling = AppPalette(
    mode: AppThemeMode.soloLeveling,
    brightness: Brightness.dark,
    bg: Color(0xFF070A12),
    surface: Color(0xFF0F1524),
    surfaceAlt: Color(0xFF141C30),
    banner: Color(0xFF0A1224),
    border: Color(0xFF00D4FF),
    borderSoft: Color(0xFF1E3252),
    shadow: Color(0x5500D4FF),
    textPrimary: Color(0xFFF1F5F9),
    textSecondary: Color(0xFF94A3B8),
    accent: Color(0xFF00D4FF),
    emerald: Color(0xFF10E8A0),
    gold: Color(0xFFF5B942),
    ruby: Color(0xFFFF4D6D),
    panicCoral: Color(0xFFF43F5E),
    amber: Color(0xFFF59E0B),
    radius: 14,
    borderWidth: 1.2,
    hardShadow: false,
  );

  static const seedObsidian = AppPalette(
    mode: AppThemeMode.seedObsidian,
    brightness: Brightness.dark,
    bg: Color(0xFF07090F),
    surface: Color(0xFF111522),
    surfaceAlt: Color(0xFF171C2D),
    banner: Color(0xFF101524),
    border: Color(0x26FFFFFF),
    borderSoft: Color(0x14FFFFFF),
    shadow: Color(0x40000000),
    textPrimary: Color(0xFFF8FAFC),
    textSecondary: Color(0xFF94A3B8),
    accent: Color(0xFF10E8A0),
    emerald: Color(0xFF10E8A0),
    gold: Color(0xFFF5B942),
    ruby: Color(0xFFF43F5E),
    panicCoral: Color(0xFFF43F5E),
    amber: Color(0xFFF59E0B),
    radius: 20,
    borderWidth: 1.0,
    hardShadow: false,
  );

  static AppPalette of(AppThemeMode mode) => switch (mode) {
        AppThemeMode.retroRpgLight => retroLight,
        AppThemeMode.retroRpgDark => retroDark,
        AppThemeMode.soloLeveling => soloLeveling,
        AppThemeMode.seedObsidian => seedObsidian,
      };

  static ThemeData buildThemeData(AppThemeMode mode) {
    final p = of(mode);
    final jakarta = GoogleFonts.plusJakartaSans();
    final base = (p.brightness == Brightness.dark ? ThemeData.dark() : ThemeData.light())
        .textTheme
        .copyWith(
          bodyLarge: jakarta.copyWith(color: p.textPrimary),
          bodyMedium: jakarta.copyWith(color: p.textPrimary),
          bodySmall: jakarta.copyWith(color: p.textSecondary),
          titleMedium: jakarta.copyWith(color: p.textPrimary, fontWeight: FontWeight.w700),
        );
    return ThemeData(
      useMaterial3: true,
      brightness: p.brightness,
      scaffoldBackgroundColor: p.bg,
      canvasColor: p.surface,
      colorScheme: ColorScheme(
        brightness: p.brightness,
        primary: p.accent,
        onPrimary: p.mode == AppThemeMode.seedObsidian || p.isSystem
            ? const Color(0xFF070A12)
            : Colors.white,
        secondary: p.emerald,
        onSecondary: const Color(0xFF070A12),
        error: p.panicCoral,
        onError: Colors.white,
        surface: p.surface,
        onSurface: p.textPrimary,
      ),
      textTheme: base,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.surfaceAlt,
        hintStyle: TextStyle(color: p.textSecondary.withValues(alpha: 0.72)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(p.radius),
          borderSide: BorderSide(color: p.border, width: p.borderWidth),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(p.radius),
          borderSide: BorderSide(color: p.borderSoft, width: p.borderWidth),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(p.radius),
          borderSide: BorderSide(color: p.accent, width: p.borderWidth + 0.4),
        ),
      ),
    );
  }
}

class ActiveThemeNotifier extends Notifier<AppThemeMode> {
  @override
  AppThemeMode build() => AppThemeMode.retroRpgLight;

  void setMode(AppThemeMode mode) => state = mode;
}

final activeThemeProvider =
    NotifierProvider<ActiveThemeNotifier, AppThemeMode>(ActiveThemeNotifier.new);

final appPaletteProvider = Provider<AppPalette>(
  (ref) => AppThemes.of(ref.watch(activeThemeProvider)),
);

/// Adaptive surface card: crisp 6px pixel border + solid 0px 3px shadow in
/// Retro RPG; glowing cyan frame in Solo Leveling; hairline 20px obsidian card
/// in Seed mode.
class AppCard extends ConsumerWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.color,
    this.borderColor,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Color? borderColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette p = ref.watch<AppPalette>(appPaletteProvider);
    final card = Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(p.radius),
        boxShadow: [
          BoxShadow(
            color: p.shadow,
            offset: p.hardShadow ? const Offset(0, 3) : const Offset(0, 4),
            blurRadius: p.hardShadow ? 0 : 14,
          ),
        ],
      ),
      child: Material(
        color: color ?? p.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(p.radius),
          side: BorderSide(
            color: borderColor ?? p.border,
            width: p.borderWidth,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Padding(padding: padding, child: child),
      ),
    );
    if (onTap == null) return card;
    return GestureDetector(onTap: onTap, child: card);
  }
}

/// Tactile press-scaled primary/secondary button adapting to all 3 themes.
class AppButton extends ConsumerStatefulWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onTap,
    this.color,
    this.textColor,
    this.icon,
    this.compact = false,
    this.outlined = false,
  });

  final String label;
  final VoidCallback? onTap;
  final Color? color;
  final Color? textColor;
  final Widget? icon;
  final bool compact;
  final bool outlined;

  @override
  ConsumerState<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends ConsumerState<AppButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = ref.watch<AppPalette>(appPaletteProvider);
    final bg = widget.outlined ? p.surface : (widget.color ?? p.accent);
    final defaultFg = (widget.color == null &&
            (p.mode == AppThemeMode.seedObsidian || p.isSystem))
        ? const Color(0xFF070A12)
        : Colors.white;
    final fg = widget.outlined
        ? (widget.color ?? p.textPrimary)
        : (widget.textColor ?? defaultFg);
    final disabled = widget.onTap == null;

    return GestureDetector(
      onTapDown: disabled ? null : (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: disabled ? null : (_) => setState(() => _pressed = false),
      onTap: disabled
          ? null
          : () {
              HapticFeedback.lightImpact();
              widget.onTap?.call();
            },
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 90),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: widget.compact ? 13 : 18,
            vertical: widget.compact ? 10 : 14,
          ),
          decoration: BoxDecoration(
            color: disabled ? bg.withValues(alpha: 0.45) : bg,
            borderRadius: BorderRadius.circular(p.radius),
            border: Border.all(
              color: widget.outlined ? (widget.color ?? p.border) : p.border,
              width: p.borderWidth,
            ),
            boxShadow: _pressed || disabled
                ? null
                : [
                    BoxShadow(
                      color: p.shadow,
                      offset: p.hardShadow ? const Offset(0, 3) : const Offset(0, 3),
                      blurRadius: p.hardShadow ? 0 : 10,
                    ),
                  ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.icon != null) ...[
                widget.icon!,
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  widget.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: p.heading(widget.compact ? 12 : 13.5, color: fg),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Clean progress / RPG stat bar adapting cleanly to Retro, System, and Seed.
class AppStatBar extends ConsumerWidget {
  const AppStatBar({
    super.key,
    required this.label,
    required this.valueText,
    required this.progress,
    required this.fillColor,
  });

  final String label;
  final String valueText;
  final double progress;
  final Color fillColor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette p = ref.watch<AppPalette>(appPaletteProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: p.mono(11, color: p.textSecondary),
              ),
            ),
            const SizedBox(width: 8),
            Text(valueText, style: p.mono(11, color: p.textPrimary)),
          ],
        ),
        const SizedBox(height: 5),
        Container(
          height: p.isRetro ? 11 : 8,
          decoration: BoxDecoration(
            color: p.surfaceAlt,
            borderRadius: BorderRadius.circular(p.isRetro ? 3 : 99),
            border: Border.all(color: p.borderSoft, width: p.isRetro ? 1.5 : 1.0),
          ),
          clipBehavior: Clip.antiAlias,
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: progress.clamp(0.0, 1.0),
            child: Container(color: fillColor),
          ),
        ),
      ],
    );
  }
}
