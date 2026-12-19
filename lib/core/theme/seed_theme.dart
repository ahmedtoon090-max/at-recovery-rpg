import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

abstract final class SeedColors {
  static const bg = Color(0xFF07090F);
  static const surface = Color(0xFF101420);
  static const surfaceElevated = Color(0xFF161C2C);
  static const border = Color(0x14FFFFFF); // rgba(255,255,255,0.08)
  static const borderStrong = Color(0x26FFFFFF);
  static const textPrimary = Color(0xFFF8FAFC);
  static const textSecondary = Color(0xFF94A3B8);
  static const textMuted = Color(0xFF64748B);
  static const emerald = Color(0xFF10E8A0);
  static const panicCoral = Color(0xFFF43F5E);
  static const amber = Color(0xFFF59E0B);
}

abstract final class SeedType {
  static TextStyle display(double size, {Color color = SeedColors.textPrimary, FontWeight weight = FontWeight.w700}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: size,
        fontWeight: weight,
        color: color,
        letterSpacing: -0.02 * size,
      );

  static TextStyle body(double size, {Color color = SeedColors.textSecondary, FontWeight weight = FontWeight.w400}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: 1.45,
      );

  static TextStyle mono(double size, {Color color = SeedColors.textPrimary, FontWeight weight = FontWeight.w600}) =>
      GoogleFonts.jetBrainsMono(
        fontSize: size,
        fontWeight: weight,
        color: color,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static TextStyle label(double size, {Color color = SeedColors.textSecondary}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: size,
        fontWeight: FontWeight.w600,
        color: color,
        letterSpacing: 0.9,
      );
}

ThemeData buildSeedTheme() {
  final jakarta = GoogleFonts.plusJakartaSans();
  final baseText = ThemeData.dark().textTheme.copyWith(
        displayLarge: jakarta.copyWith(color: SeedColors.textPrimary, fontWeight: FontWeight.w800),
        headlineMedium: jakarta.copyWith(color: SeedColors.textPrimary, fontWeight: FontWeight.w700),
        titleMedium: jakarta.copyWith(color: SeedColors.textPrimary, fontWeight: FontWeight.w600),
        bodyLarge: jakarta.copyWith(color: SeedColors.textPrimary),
        bodyMedium: jakarta.copyWith(color: SeedColors.textPrimary),
        bodySmall: jakarta.copyWith(color: SeedColors.textSecondary),
      );
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: SeedColors.bg,
    canvasColor: SeedColors.surface,
    colorScheme: const ColorScheme.dark(
      primary: SeedColors.emerald,
      secondary: Color(0xFF38BDF8),
      error: SeedColors.panicCoral,
      surface: SeedColors.surface,
      onPrimary: SeedColors.bg,
      onSurface: SeedColors.textPrimary,
    ),
    textTheme: baseText,
    dividerTheme: const DividerThemeData(color: SeedColors.border, thickness: 1),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: SeedColors.surfaceElevated,
      hintStyle: const TextStyle(color: SeedColors.textMuted),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: SeedColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: SeedColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: SeedColors.emerald, width: 1.4),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: SeedColors.surfaceElevated,
      contentTextStyle: const TextStyle(color: SeedColors.textPrimary, fontSize: 13.5),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: SeedColors.borderStrong),
      ),
    ),
  );
}

class SeedCard extends StatelessWidget {
  const SeedCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.borderColor,
    this.backgroundColor,
    this.radius = 22,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? borderColor;
  final Color? backgroundColor;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor ?? SeedColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: BorderSide(color: borderColor ?? SeedColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: padding, child: child),
    );
  }
}

class SeedPressScale extends StatefulWidget {
  const SeedPressScale({
    super.key,
    required this.child,
    required this.onTap,
    this.haptic = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final bool haptic;

  @override
  State<SeedPressScale> createState() => _SeedPressScaleState();
}

class _SeedPressScaleState extends State<SeedPressScale> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final disabled = widget.onTap == null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: disabled ? null : (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: disabled ? null : (_) => setState(() => _down = false),
      onTap: disabled
          ? null
          : () {
              if (widget.haptic) HapticFeedback.lightImpact();
              widget.onTap?.call();
            },
      child: AnimatedScale(
        scale: _down ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOutCubic,
        child: Opacity(opacity: disabled ? 0.5 : 1.0, child: widget.child),
      ),
    );
  }
}

class SeedPillButton extends StatelessWidget {
  const SeedPillButton({
    super.key,
    required this.label,
    required this.onTap,
    this.leading,
    this.color = SeedColors.emerald,
    this.textColor = SeedColors.bg,
    this.outlined = false,
    this.compact = false,
  });

  final String label;
  final VoidCallback? onTap;
  final Widget? leading;
  final Color color;
  final Color textColor;
  final bool outlined;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return SeedPressScale(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 14 : 20,
          vertical: compact ? 10 : 15,
        ),
        decoration: BoxDecoration(
          color: outlined ? color.withValues(alpha: 0.08) : color,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: outlined ? color.withValues(alpha: 0.45) : Colors.transparent,
          ),
          boxShadow: outlined || onTap == null
              ? null
              : [
                  BoxShadow(
                    color: color.withValues(alpha: 0.28),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SeedType.display(
                  compact ? 13 : 15,
                  color: outlined ? color : textColor,
                  weight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
