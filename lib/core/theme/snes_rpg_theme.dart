import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

/// 16-Bit SNES/GBA Pixel RPG Day & Night palettes (Chrono Trigger / Stardew craft).
enum SnesTimeMode {
  day(
    id: 'snes_day',
    label: 'Daylight Woods',
    subtitle: 'Warm parchment, walnut ink & woodland emerald',
  ),
  night(
    id: 'snes_night',
    label: 'Starlit Camp',
    subtitle: 'Midnight indigo sky, torchlight gold & lantern emerald',
  );

  const SnesTimeMode({
    required this.id,
    required this.label,
    required this.subtitle,
  });

  final String id;
  final String label;
  final String subtitle;

  static SnesTimeMode fromId(String? raw) =>
      raw == 'snes_night' || raw == 'night' ? SnesTimeMode.night : SnesTimeMode.day;
}

class SnesPalette {
  const SnesPalette({
    required this.mode,
    required this.brightness,
    required this.ground,
    required this.panel,
    required this.panelInset,
    required this.panelHighlight,
    required this.borderInk,
    required this.borderMuted,
    required this.shadowInk,
    required this.ink,
    required this.inkMuted,
    required this.emerald,
    required this.gold,
    required this.crimson,
    required this.cobalt,
    required this.amber,
    required this.studGold,
  });

  final SnesTimeMode mode;
  final Brightness brightness;
  final Color ground;
  final Color panel;
  final Color panelInset;
  final Color panelHighlight;
  final Color borderInk;
  final Color borderMuted;
  final Color shadowInk;
  final Color ink;
  final Color inkMuted;
  final Color emerald;
  final Color gold;
  final Color crimson;
  final Color cobalt;
  final Color amber;
  final Color studGold;

  bool get isNight => mode == SnesTimeMode.night;

  TextStyle pixel(double size, {Color? color}) => GoogleFonts.silkscreen(
        fontSize: size,
        fontWeight: FontWeight.w700,
        color: color ?? ink,
        letterSpacing: 0.2,
        height: 1.25,
      );

  TextStyle body(
    double size, {
    Color? color,
    FontWeight weight = FontWeight.w500,
  }) =>
      GoogleFonts.plusJakartaSans(
        fontSize: size,
        fontWeight: weight,
        color: color ?? ink,
        height: 1.45,
      );

  TextStyle mono(
    double size, {
    Color? color,
    FontWeight weight = FontWeight.w700,
  }) =>
      GoogleFonts.jetBrainsMono(
        fontSize: size,
        fontWeight: weight,
        color: color ?? ink,
        fontFeatures: const [FontFeature.tabularFigures()],
      );
}

abstract final class SnesThemes {
  static const day = SnesPalette(
    mode: SnesTimeMode.day,
    brightness: Brightness.light,
    ground: Color(0xFFE5D4B3),
    panel: Color(0xFFF7EED8),
    panelInset: Color(0xFFECE0C3),
    panelHighlight: Color(0xFFFFFDF6),
    borderInk: Color(0xFF2B1E14),
    borderMuted: Color(0xFFB59F7A),
    shadowInk: Color(0xFF3E2C1E),
    ink: Color(0xFF231810),
    inkMuted: Color(0xFF5A4837),
    emerald: Color(0xFF1F7A4C),
    gold: Color(0xFFB87114),
    crimson: Color(0xFFB82E2E),
    cobalt: Color(0xFF2E5C9A),
    amber: Color(0xFFD18218),
    studGold: Color(0xFFD99A2E),
  );

  static const night = SnesPalette(
    mode: SnesTimeMode.night,
    brightness: Brightness.dark,
    ground: Color(0xFF101424),
    panel: Color(0xFF1B223B),
    panelInset: Color(0xFF14192E),
    panelHighlight: Color(0xFF323E66),
    borderInk: Color(0xFF070A12),
    borderMuted: Color(0xFF3E4B78),
    shadowInk: Color(0xFF060810),
    ink: Color(0xFFF5ECD7),
    inkMuted: Color(0xFFA7B3D1),
    emerald: Color(0xFF2FD694),
    gold: Color(0xFFF4B942),
    crimson: Color(0xFFE54D57),
    cobalt: Color(0xFF5EA4F5),
    amber: Color(0xFFF59E2D),
    studGold: Color(0xFFF4B942),
  );

  static SnesPalette of(SnesTimeMode mode) =>
      mode == SnesTimeMode.night ? night : day;

  static ThemeData buildThemeData(SnesTimeMode mode) {
    final p = of(mode);
    final base = (p.isNight ? ThemeData.dark() : ThemeData.light()).textTheme;
    return ThemeData(
      useMaterial3: true,
      brightness: p.brightness,
      scaffoldBackgroundColor: p.ground,
      canvasColor: p.panel,
      colorScheme: ColorScheme(
        brightness: p.brightness,
        primary: p.emerald,
        onPrimary: p.isNight ? const Color(0xFF0B1218) : Colors.white,
        secondary: p.gold,
        onSecondary: const Color(0xFF231810),
        error: p.crimson,
        onError: Colors.white,
        surface: p.panel,
        onSurface: p.ink,
      ),
      textTheme: base.apply(
        fontFamily: GoogleFonts.plusJakartaSans().fontFamily,
        bodyColor: p.ink,
        displayColor: p.ink,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.panelInset,
        labelStyle: TextStyle(color: p.inkMuted, fontWeight: FontWeight.w600),
        hintStyle: TextStyle(color: p.inkMuted.withValues(alpha: 0.75)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(3),
          borderSide: BorderSide(color: p.borderInk, width: 2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(3),
          borderSide: BorderSide(color: p.borderMuted, width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(3),
          borderSide: BorderSide(color: p.emerald, width: 2.2),
        ),
      ),
    );
  }
}

class SnesTimeModeNotifier extends Notifier<SnesTimeMode> {
  @override
  SnesTimeMode build() => SnesTimeMode.day;

  void setMode(SnesTimeMode mode) => state = mode;
}

final snesTimeModeProvider =
    NotifierProvider<SnesTimeModeNotifier, SnesTimeMode>(SnesTimeModeNotifier.new);

final snesPaletteProvider = Provider<SnesPalette>(
  (ref) => SnesThemes.of(ref.watch(snesTimeModeProvider)),
);

/// Classic 16-bit SNES/GBA double-beveled JRPG window with corner brass studs
/// and crisp solid pixel drop shadow (zero blurry glassmorphism, zero SaaS look).
class JrpgWindow extends ConsumerWidget {
  const JrpgWindow({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color,
    this.accentBorder,
    this.showStuds = true,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Color? accentBorder;
  final bool showStuds;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final SnesPalette p = ref.watch<SnesPalette>(snesPaletteProvider);
    final bg = color ?? p.panel;
    final outer = accentBorder ?? p.borderInk;

    final box = Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: outer, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: p.shadowInk.withValues(alpha: p.isNight ? 0.85 : 0.32),
            offset: const Offset(0, 4),
            blurRadius: 0,
          ),
        ],
      ),
      child: Stack(
        children: [
          // Inner carved 16-bit bevel rim
          Positioned.fill(
            child: IgnorePointer(
              child: Container(
                margin: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: p.panelHighlight, width: 2),
                    left: BorderSide(color: p.panelHighlight, width: 2),
                    right: BorderSide(color: p.borderMuted.withValues(alpha: 0.6), width: 2),
                    bottom: BorderSide(color: p.borderMuted.withValues(alpha: 0.7), width: 2),
                  ),
                ),
              ),
            ),
          ),
          if (showStuds) ...[
            Positioned(top: 5, left: 5, child: _PixelStud(color: p.studGold)),
            Positioned(top: 5, right: 5, child: _PixelStud(color: p.studGold)),
            Positioned(bottom: 5, left: 5, child: _PixelStud(color: p.studGold)),
            Positioned(bottom: 5, right: 5, child: _PixelStud(color: p.studGold)),
          ],
          Material(
            type: MaterialType.transparency,
            child: Padding(padding: padding, child: child),
          ),
        ],
      ),
    );

    if (onTap == null) return box;
    return InkWell(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap?.call();
      },
      child: box,
    );
  }
}

class _PixelStud extends StatelessWidget {
  const _PixelStud({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        width: 4,
        height: 4,
        color: color.withValues(alpha: 0.72),
      );
}

/// Tactile 16-bit RPG command button (46px+ tap target for R-03 compliance).
class JrpgButton extends ConsumerStatefulWidget {
  const JrpgButton({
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
  ConsumerState<JrpgButton> createState() => _JrpgButtonState();
}

class _JrpgButtonState extends ConsumerState<JrpgButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final SnesPalette p = ref.watch<SnesPalette>(snesPaletteProvider);
    final bg = widget.outlined ? p.panel : (widget.color ?? p.emerald);
    final isBrightFill = widget.color == p.gold ||
        widget.color == p.amber ||
        (p.isNight && (widget.color == null || widget.color == p.emerald));
    final defaultFg = widget.outlined
        ? (widget.color ?? p.ink)
        : (isBrightFill ? const Color(0xFF1A120B) : Colors.white);
    final fg = widget.textColor ?? defaultFg;
    final disabled = widget.onTap == null;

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
        duration: const Duration(milliseconds: 70),
        constraints: BoxConstraints(minHeight: widget.compact ? 40 : 48),
        transform: Matrix4.translationValues(0, _down ? 3 : 0, 0),
        padding: EdgeInsets.symmetric(
          horizontal: widget.compact ? 12 : 16,
          vertical: widget.compact ? 8 : 11,
        ),
        decoration: BoxDecoration(
          color: disabled ? bg.withValues(alpha: 0.45) : bg,
          borderRadius: BorderRadius.circular(3),
          border: Border.all(
            color: widget.outlined ? (widget.color ?? p.borderInk) : p.borderInk,
            width: 2.2,
          ),
          boxShadow: _down || disabled
              ? null
              : [
                  BoxShadow(
                    color: p.shadowInk.withValues(alpha: p.isNight ? 0.9 : 0.4),
                    offset: const Offset(0, 3),
                    blurRadius: 0,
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
                style: p.pixel(widget.compact ? 10.5 : 11.5, color: fg),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Chunky 16-bit segmented pixel gauge (HP / XP / Rewiring).
class JrpgBar extends ConsumerWidget {
  const JrpgBar({
    super.key,
    required this.label,
    required this.valueText,
    required this.progress,
    required this.fillColor,
    this.onDarkBackdrop = false,
  });

  final String label;
  final String valueText;
  final double progress;
  final Color fillColor;
  final bool onDarkBackdrop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final SnesPalette p = ref.watch<SnesPalette>(snesPaletteProvider);
    final labelColor = onDarkBackdrop ? const Color(0xFFF4B942) : p.inkMuted;
    final valueColor = onDarkBackdrop ? Colors.white : p.ink;
    final trackColor = onDarkBackdrop ? const Color(0xFF140E24) : p.panelInset;
    final borderColor = onDarkBackdrop ? const Color(0xFF53437A) : p.borderInk;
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
                style: p.pixel(9.5, color: labelColor),
              ),
            ),
            const SizedBox(width: 6),
            Text(valueText, style: p.mono(11, color: valueColor)),
          ],
        ),
        const SizedBox(height: 4),
        Container(
          height: 14,
          decoration: BoxDecoration(
            color: trackColor,
            borderRadius: BorderRadius.circular(2),
            border: Border.all(color: borderColor, width: 2),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: progress.clamp(0.0, 1.0),
            child: Container(
              decoration: BoxDecoration(
                color: fillColor,
                border: Border(
                  top: BorderSide(color: Colors.white.withValues(alpha: 0.42), width: 2.5),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
