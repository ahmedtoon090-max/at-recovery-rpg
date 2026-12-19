import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

/// 3 switchable themes (Retro Guild Light is forced default on launch & v9 upgrade).
enum AppThemeMode {
  retroGuildLight(
    id: 'retro_rpg_guild',
    label: 'Retro Guild Light',
    subtitle: 'Cozy 16-bit parchment, royal plum & crisp pixel borders',
  ),
  retroTavernDark(
    id: 'retro_tavern_dark',
    label: 'Retro Tavern Dark',
    subtitle: 'Twilight plum, torchlight gold & dark-slate pixel panels',
  ),
  soloLeveling(
    id: 'solo_leveling',
    label: 'Solo Leveling [SYSTEM]',
    subtitle: 'Abyssal obsidian, sharp cyan [SYSTEM] frames & Hunter ranks',
  );

  const AppThemeMode({
    required this.id,
    required this.label,
    required this.subtitle,
  });

  final String id;
  final String label;
  final String subtitle;

  static AppThemeMode fromId(String? raw) {
    for (final m in values) {
      if (m.id == raw || m.name == raw) return m;
    }
    return AppThemeMode.retroGuildLight;
  }
}

class RetroPalette {
  const RetroPalette({
    required this.mode,
    required this.brightness,
    required this.scaffoldBg,
    required this.cardBg,
    required this.cardSubBg,
    required this.bannerPlum,
    required this.border,
    required this.borderSoft,
    required this.shadowColor,
    required this.textPrimary,
    required this.textSecondary,
    required this.hpRuby,
    required this.xpGold,
    required this.cleanEmerald,
    required this.coinGold,
    required this.accent,
    required this.danger,
    required this.amber,
    required this.radius,
    required this.isHardShadow,
    required this.isSystem,
  });

  final AppThemeMode mode;
  final Brightness brightness;
  final Color scaffoldBg;
  final Color cardBg;
  final Color cardSubBg;
  final Color bannerPlum;
  final Color border;
  final Color borderSoft;
  final Color shadowColor;
  final Color textPrimary;
  final Color textSecondary;
  final Color hpRuby;
  final Color xpGold;
  final Color cleanEmerald;
  final Color coinGold;
  final Color accent;
  final Color danger;
  final Color amber;
  final double radius;
  final bool isHardShadow;
  final bool isSystem;

  TextStyle heading(double size, {Color? color}) {
    final c = color ?? textPrimary;
    if (isSystem) {
      return GoogleFonts.rajdhani(
        fontSize: size * 1.15,
        fontWeight: FontWeight.w700,
        color: c,
        letterSpacing: 1.0,
      );
    }
    return GoogleFonts.silkscreen(
      fontSize: size * 0.84,
      fontWeight: FontWeight.w700,
      color: c,
      letterSpacing: 0.2,
    );
  }

  TextStyle body(double size, {Color? color, FontWeight weight = FontWeight.w400}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: size,
        fontWeight: weight,
        color: color ?? textPrimary,
        height: 1.42,
      );

  TextStyle mono(double size, {Color? color, FontWeight weight = FontWeight.w700}) =>
      GoogleFonts.jetBrainsMono(
        fontSize: size,
        fontWeight: weight,
        color: color ?? textPrimary,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  String sys(String label) => isSystem ? '[ $label ]' : label;
}

abstract final class RetroThemes {
  static const light = RetroPalette(
    mode: AppThemeMode.retroGuildLight,
    brightness: Brightness.light,
    scaffoldBg: Color(0xFFF5F2FA),
    cardBg: Color(0xFFFFFFFF),
    cardSubBg: Color(0xFFEDE8F6),
    bannerPlum: Color(0xFF432874),
    border: Color(0xFF2A194A),
    borderSoft: Color(0xFFD8D0EA),
    shadowColor: Color(0xFF2A194A),
    textPrimary: Color(0xFF1F1633),
    textSecondary: Color(0xFF5D5175),
    hpRuby: Color(0xFFFF5E62),
    xpGold: Color(0xFFF5A623),
    cleanEmerald: Color(0xFF22C58B),
    coinGold: Color(0xFFFFBE5D),
    accent: Color(0xFF432874),
    danger: Color(0xFFE11D48),
    amber: Color(0xFFD97706),
    radius: 8,
    isHardShadow: true,
    isSystem: false,
  );

  static const tavernDark = RetroPalette(
    mode: AppThemeMode.retroTavernDark,
    brightness: Brightness.dark,
    scaffoldBg: Color(0xFF171326),
    cardBg: Color(0xFF231D3B),
    cardSubBg: Color(0xFF2D254B),
    bannerPlum: Color(0xFF35225C),
    border: Color(0xFF4A3E78),
    borderSoft: Color(0xFF3A3061),
    shadowColor: Color(0xFF0C0917),
    textPrimary: Color(0xFFF8F5FF),
    textSecondary: Color(0xFFB5A9D6),
    hpRuby: Color(0xFFFF5E62),
    xpGold: Color(0xFFFFBE5D),
    cleanEmerald: Color(0xFF2EE59D),
    coinGold: Color(0xFFFFBE5D),
    accent: Color(0xFF9F7AEA),
    danger: Color(0xFFFF4D6D),
    amber: Color(0xFFF59E0B),
    radius: 8,
    isHardShadow: true,
    isSystem: false,
  );

  static const soloLeveling = RetroPalette(
    mode: AppThemeMode.soloLeveling,
    brightness: Brightness.dark,
    scaffoldBg: Color(0xFF070A12),
    cardBg: Color(0xFF0F1524),
    cardSubBg: Color(0xFF162038),
    bannerPlum: Color(0xFF0B1328),
    border: Color(0xFF00D4FF),
    borderSoft: Color(0xFF1E3A5F),
    shadowColor: Color(0x5500D4FF),
    textPrimary: Color(0xFFECF8FF),
    textSecondary: Color(0xFF8CA8C8),
    hpRuby: Color(0xFFFF3B5C),
    xpGold: Color(0xFF00D4FF),
    cleanEmerald: Color(0xFF10E8A0),
    coinGold: Color(0xFF38BDF8),
    accent: Color(0xFF00D4FF),
    danger: Color(0xFFFF3B5C),
    amber: Color(0xFF8B5CF6),
    radius: 4,
    isHardShadow: false,
    isSystem: true,
  );

  static RetroPalette of(AppThemeMode mode) => switch (mode) {
        AppThemeMode.retroGuildLight => light,
        AppThemeMode.retroTavernDark => tavernDark,
        AppThemeMode.soloLeveling => soloLeveling,
      };

  static RetroPalette get guildLight => light;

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
      scaffoldBackgroundColor: p.scaffoldBg,
      canvasColor: p.cardBg,
      colorScheme: ColorScheme(
        brightness: p.brightness,
        primary: p.accent,
        onPrimary: Colors.white,
        secondary: p.cleanEmerald,
        onSecondary: const Color(0xFF101018),
        error: p.danger,
        onError: Colors.white,
        surface: p.cardBg,
        onSurface: p.textPrimary,
      ),
      textTheme: base,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.cardSubBg,
        hintStyle: TextStyle(color: p.textSecondary.withValues(alpha: 0.75)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(p.radius),
          borderSide: BorderSide(color: p.border, width: 1.8),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(p.radius),
          borderSide: BorderSide(color: p.borderSoft, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(p.radius),
          borderSide: BorderSide(color: p.accent, width: 2.0),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: p.bannerPlum,
        contentTextStyle: const TextStyle(color: Colors.white, fontSize: 13.5),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(p.radius),
          side: BorderSide(color: p.border, width: 2),
        ),
      ),
    );
  }
}

class ActiveThemeModeNotifier extends Notifier<AppThemeMode> {
  @override
  AppThemeMode build() => AppThemeMode.retroGuildLight;

  void setMode(AppThemeMode mode) => state = mode;
}

final activeThemeModeProvider =
    NotifierProvider<ActiveThemeModeNotifier, AppThemeMode>(
  ActiveThemeModeNotifier.new,
);

final paletteProvider = Provider<RetroPalette>(
  (ref) => RetroThemes.of(ref.watch(activeThemeModeProvider)),
);

/// Crisp 16-bit Retro Card with hard 0px 3px offset shadow (zero blurry glassmorphism).
class RetroCard extends ConsumerWidget {
  const RetroCard({
    super.key,
    this.palette,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderColor,
    this.backgroundColor,
    this.color,
  });

  final RetroPalette? palette;
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? borderColor;
  final Color? backgroundColor;
  final Color? color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final RetroPalette p = palette ?? ref.watch<RetroPalette>(paletteProvider);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(p.radius),
        boxShadow: [
          BoxShadow(
            color: p.shadowColor,
            offset: p.isHardShadow ? const Offset(0, 3) : const Offset(0, 0),
            blurRadius: p.isHardShadow ? 0 : 10,
          ),
        ],
      ),
      child: Material(
        color: color ?? backgroundColor ?? p.cardBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(p.radius),
          side: BorderSide(
            color: borderColor ?? p.border,
            width: p.isSystem ? 1.2 : 2.0,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Chunky tactile Retro RPG button with hard bottom shadow press effect.
class RetroButton extends ConsumerStatefulWidget {
  const RetroButton({
    super.key,
    this.palette,
    required this.label,
    required this.onTap,
    this.color,
    this.textColor,
    this.leading,
    this.icon,
    this.compact = false,
    this.outlined = false,
  });

  final RetroPalette? palette;
  final String label;
  final VoidCallback? onTap;
  final Color? color;
  final Color? textColor;
  final Widget? leading;
  final Widget? icon;
  final bool compact;
  final bool outlined;

  @override
  ConsumerState<RetroButton> createState() => _RetroButtonState();
}

class _RetroButtonState extends ConsumerState<RetroButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final RetroPalette p = widget.palette ?? ref.watch<RetroPalette>(paletteProvider);
    final bg = widget.outlined ? p.cardBg : (widget.color ?? p.accent);
    final fg = widget.outlined ? (widget.color ?? p.textPrimary) : (widget.textColor ?? Colors.white);
    final disabled = widget.onTap == null;
    final lead = widget.leading ?? widget.icon;

    return GestureDetector(
      onTapDown: disabled ? null : (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: disabled ? null : (_) => setState(() => _down = false),
      onTap: disabled
          ? null
          : () {
              HapticFeedback.lightImpact();
              widget.onTap?.call();
            },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        transform: Matrix4.translationValues(0, _down ? 2 : 0, 0),
        padding: EdgeInsets.symmetric(
          horizontal: widget.compact ? 12 : 16,
          vertical: widget.compact ? 9 : 13,
        ),
        decoration: BoxDecoration(
          color: disabled ? bg.withValues(alpha: 0.45) : bg,
          borderRadius: BorderRadius.circular(p.radius),
          border: Border.all(
            color: widget.outlined ? (widget.color ?? p.border) : p.border,
            width: p.isSystem ? 1.3 : 2.0,
          ),
          boxShadow: _down || disabled
              ? null
              : [
                  BoxShadow(
                    color: p.shadowColor,
                    offset: p.isHardShadow ? const Offset(0, 3) : const Offset(0, 0),
                    blurRadius: p.isHardShadow ? 0 : 8,
                  ),
                ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (lead != null) ...[
              lead,
              const SizedBox(width: 7),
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
    );
  }
}

/// Chunky 16-bit Pixel Stat Bar (HP / XP / Streak progress).
class RetroStatBar extends ConsumerWidget {
  const RetroStatBar({
    super.key,
    this.palette,
    required this.label,
    required this.valueText,
    double? ratio,
    double? progress,
    required this.fillColor,
    this.onDarkBanner = false,
    this.textColor,
  }) : ratio = ratio ?? progress ?? 0.0;

  final RetroPalette? palette;
  final String label;
  final String valueText;
  final double ratio;
  final Color fillColor;
  final bool onDarkBanner;
  final Color? textColor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final RetroPalette p = palette ?? ref.watch<RetroPalette>(paletteProvider);
    final textCol = textColor ?? (onDarkBanner ? Colors.white : p.textPrimary);
    final dark = onDarkBanner || textColor == Colors.white;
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
                style: p.mono(10.5, color: textCol),
              ),
            ),
            const SizedBox(width: 6),
            Text(valueText, style: p.mono(10.5, color: textCol)),
          ],
        ),
        const SizedBox(height: 3),
        Container(
          height: 11,
          decoration: BoxDecoration(
            color: dark ? const Color(0xFF1A1030) : p.cardSubBg,
            borderRadius: BorderRadius.circular(3),
            border: Border.all(
              color: dark ? const Color(0xFF120B22) : p.border,
              width: 1.5,
            ),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: ratio.clamp(0.0, 1.0),
            child: Container(
              decoration: BoxDecoration(
                color: fillColor,
                border: Border(
                  top: BorderSide(color: Colors.white.withValues(alpha: 0.35), width: 2),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
