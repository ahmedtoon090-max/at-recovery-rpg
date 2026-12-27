import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

/// 4 Authentic Retro Console Palettes:
/// - snesRoyal: Classic 16-bit Chrono Trigger / FF6 royal navy-blue windows with crisp white/gold double borders
/// - gbaParchment: Warm Stardew Valley / GBA sunlit parchment & walnut ink
/// - pocketDmg: 1989 Game Boy DMG olive-green handheld LCD aesthetic
/// - amberCrt: Nocturnal Zero-Blue-Light 1980s Amber Phosphor CRT (Eastward / circadian melatonin-safe)
enum SnesTimeMode {
  snesRoyal(
    id: 'snes_royal',
    shortTag: 'SNES',
    label: 'SNES Royal Blue',
    subtitle: 'Classic 16-bit JRPG midnight-blue windows, white/gold pixel frames',
  ),
  gbaParchment(
    id: 'gba_parchment',
    shortTag: 'GBA',
    label: 'GBA Parchment',
    subtitle: 'Warm sunlit parchment, walnut ink & woodland emerald',
  ),
  pocketDmg(
    id: 'pocket_dmg',
    shortTag: 'DMG',
    label: 'Pocket DMG 1989',
    subtitle: 'Classic handheld olive-green 4-tone LCD cartridge palette',
  ),
  amberCrt(
    id: 'amber_crt',
    shortTag: 'AMB',
    label: 'Amber CRT (Sleep-Safe)',
    subtitle: 'Zero-blue-light warm amber phosphor terminal for late-night protection',
  );

  const SnesTimeMode({
    required this.id,
    required this.shortTag,
    required this.label,
    required this.subtitle,
  });

  final String id;
  final String shortTag;
  final String label;
  final String subtitle;

  // Backward-compatible aliases
  static const SnesTimeMode day = gbaParchment;
  static const SnesTimeMode night = snesRoyal;

  SnesTimeMode get next {
    switch (this) {
      case SnesTimeMode.snesRoyal:
        return SnesTimeMode.gbaParchment;
      case SnesTimeMode.gbaParchment:
        return SnesTimeMode.pocketDmg;
      case SnesTimeMode.pocketDmg:
        return SnesTimeMode.amberCrt;
      case SnesTimeMode.amberCrt:
        return SnesTimeMode.snesRoyal;
    }
  }

  static SnesTimeMode fromId(String? raw) {
    switch (raw) {
      case 'gba_parchment':
      case 'snes_day':
      case 'day':
        return SnesTimeMode.gbaParchment;
      case 'pocket_dmg':
      case 'dmg':
        return SnesTimeMode.pocketDmg;
      case 'amber_crt':
      case 'amber':
        return SnesTimeMode.amberCrt;
      case 'snes_royal':
      case 'snes_night':
      case 'night':
      default:
        return SnesTimeMode.snesRoyal;
    }
  }
}

class SnesPalette {
  const SnesPalette({
    required this.mode,
    required this.brightness,
    required this.ground,
    required this.panel,
    required this.panelBottom,
    required this.panelInset,
    required this.panelHighlight,
    required this.borderInk,
    required this.borderOuter,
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
  final Color panelBottom;
  final Color panelInset;
  final Color panelHighlight;
  final Color borderInk;
  final Color borderOuter;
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

  bool get isNight => brightness == Brightness.dark;
  bool get isDmg => mode == SnesTimeMode.pocketDmg;

  TextStyle pixel(double size, {Color? color}) => GoogleFonts.silkscreen(
        fontSize: size,
        fontWeight: FontWeight.w700,
        color: color ?? ink,
        letterSpacing: 0.25,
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
  static const snesRoyal = SnesPalette(
    mode: SnesTimeMode.snesRoyal,
    brightness: Brightness.dark,
    ground: Color(0xFF0A0F24),
    panel: Color(0xFF1A2861),
    panelBottom: Color(0xFF101940),
    panelInset: Color(0xFF0D1433),
    panelHighlight: Color(0xFFE8F0FF),
    borderInk: Color(0xFF050814),
    borderOuter: Color(0xFFD8E4FF),
    borderMuted: Color(0xFF455BA8),
    shadowInk: Color(0xFF03050D),
    ink: Color(0xFFF8FAFF),
    inkMuted: Color(0xFFB4C4EB),
    emerald: Color(0xFF34E0A1),
    gold: Color(0xFFFFCA4B),
    crimson: Color(0xFFFF5A67),
    cobalt: Color(0xFF63B3FF),
    amber: Color(0xFFFFA93A),
    studGold: Color(0xFFFFCA4B),
  );

  static const gbaParchment = SnesPalette(
    mode: SnesTimeMode.gbaParchment,
    brightness: Brightness.light,
    ground: Color(0xFFE5D4B3),
    panel: Color(0xFFF7EED8),
    panelBottom: Color(0xFFEEE1C4),
    panelInset: Color(0xFFE9DBBA),
    panelHighlight: Color(0xFFFFFDF6),
    borderInk: Color(0xFF2B1E14),
    borderOuter: Color(0xFF2B1E14),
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

  static const pocketDmg = SnesPalette(
    mode: SnesTimeMode.pocketDmg,
    brightness: Brightness.light,
    ground: Color(0xFF8BAC0F),
    panel: Color(0xFF9BBC0F),
    panelBottom: Color(0xFF90B20F),
    panelInset: Color(0xFF7B9B0E),
    panelHighlight: Color(0xFFC4DF53),
    borderInk: Color(0xFF0F380F),
    borderOuter: Color(0xFF0F380F),
    borderMuted: Color(0xFF306230),
    shadowInk: Color(0xFF0F380F),
    ink: Color(0xFF0F380F),
    inkMuted: Color(0xFF234D23),
    emerald: Color(0xFF0F380F),
    gold: Color(0xFF306230),
    crimson: Color(0xFF0F380F),
    cobalt: Color(0xFF234D23),
    amber: Color(0xFF306230),
    studGold: Color(0xFF0F380F),
  );

  static const amberCrt = SnesPalette(
    mode: SnesTimeMode.amberCrt,
    brightness: Brightness.dark,
    ground: Color(0xFF100B04),
    panel: Color(0xFF1E1407),
    panelBottom: Color(0xFF150E05),
    panelInset: Color(0xFF0C0803),
    panelHighlight: Color(0xFFFFD27D),
    borderInk: Color(0xFF050301),
    borderOuter: Color(0xFFFFB000),
    borderMuted: Color(0xFF7A5208),
    shadowInk: Color(0xFF040200),
    ink: Color(0xFFFFDF9E),
    inkMuted: Color(0xFFC99738),
    emerald: Color(0xFFFFB000),
    gold: Color(0xFFFFCC33),
    crimson: Color(0xFFFF6B35),
    cobalt: Color(0xFFE69500),
    amber: Color(0xFFFF9F1C),
    studGold: Color(0xFFFFCC33),
  );

  static const day = gbaParchment;
  static const night = snesRoyal;

  static SnesPalette of(SnesTimeMode mode) {
    switch (mode) {
      case SnesTimeMode.snesRoyal:
        return snesRoyal;
      case SnesTimeMode.gbaParchment:
        return gbaParchment;
      case SnesTimeMode.pocketDmg:
        return pocketDmg;
      case SnesTimeMode.amberCrt:
        return amberCrt;
    }
  }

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
        onPrimary: p.isNight ? const Color(0xFF071018) : (p.isDmg ? const Color(0xFF9BBC0F) : Colors.white),
        secondary: p.gold,
        onSecondary: const Color(0xFF1A120B),
        error: p.crimson,
        onError: p.isDmg ? const Color(0xFF9BBC0F) : Colors.white,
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
        labelStyle: TextStyle(color: p.inkMuted, fontWeight: FontWeight.w700),
        hintStyle: TextStyle(color: p.inkMuted.withValues(alpha: 0.78)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: p.borderOuter, width: 2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: p.borderMuted, width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: p.gold, width: 2.5),
        ),
      ),
    );
  }
}

class SnesTimeModeNotifier extends Notifier<SnesTimeMode> {
  @override
  SnesTimeMode build() => SnesTimeMode.snesRoyal;

  void setMode(SnesTimeMode mode) => state = mode;
}

final snesTimeModeProvider =
    NotifierProvider<SnesTimeModeNotifier, SnesTimeMode>(SnesTimeModeNotifier.new);

final snesPaletteProvider = Provider<SnesPalette>(
  (ref) => SnesThemes.of(ref.watch(snesTimeModeProvider)),
);

class CrtScanlinesNotifier extends Notifier<bool> {
  @override
  bool build() => true;

  void setEnabled(bool enabled) => state = enabled;
}

final crtScanlinesProvider =
    NotifierProvider<CrtScanlinesNotifier, bool>(CrtScanlinesNotifier.new);

/// Authentic 16-bit SNES/GBA stepped-pixel JRPG window with crisp double border,
/// optional vertical SNES gradient fill, corner pixel studs, and solid pixel shadow.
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
    final outer = accentBorder ?? p.borderOuter;
    final hasCustomBg = color != null;

    final box = Container(
      decoration: BoxDecoration(
        color: hasCustomBg ? color : null,
        gradient: hasCustomBg
            ? null
            : LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [p.panel, p.panelBottom],
              ),
        border: Border.all(color: p.borderInk, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: p.shadowInk.withValues(alpha: p.isNight ? 0.88 : 0.36),
            offset: const Offset(0, 4),
            blurRadius: 0,
          ),
        ],
      ),
      child: Stack(
        children: [
          // Inner crisp 16-bit SNES double rim
          Positioned.fill(
            child: IgnorePointer(
              child: Container(
                margin: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: accentBorder ?? p.panelHighlight, width: 2),
                    left: BorderSide(color: accentBorder ?? p.panelHighlight, width: 2),
                    right: BorderSide(color: outer.withValues(alpha: 0.72), width: 2),
                    bottom: BorderSide(color: outer.withValues(alpha: 0.8), width: 2),
                  ),
                ),
              ),
            ),
          ),
          // Stepped pixel corner studs
          if (showStuds) ...[
            Positioned(top: 5, left: 5, child: _PixelStud(color: accentBorder ?? p.studGold)),
            Positioned(top: 5, right: 5, child: _PixelStud(color: accentBorder ?? p.studGold)),
            Positioned(bottom: 5, left: 5, child: _PixelStud(color: accentBorder ?? p.studGold)),
            Positioned(bottom: 5, right: 5, child: _PixelStud(color: accentBorder ?? p.studGold)),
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
        color: color.withValues(alpha: 0.85),
      );
}

/// Tactile 16-bit RPG command button (44px+ tap target, visible keyboard focus ring).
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
    this.showCursor = false,
  });

  final String label;
  final VoidCallback? onTap;
  final Color? color;
  final Color? textColor;
  final Widget? icon;
  final bool compact;
  final bool outlined;
  final bool showCursor;

  @override
  ConsumerState<JrpgButton> createState() => _JrpgButtonState();
}

class _JrpgButtonState extends ConsumerState<JrpgButton> {
  bool _down = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final SnesPalette p = ref.watch<SnesPalette>(snesPaletteProvider);
    final bg = widget.outlined ? p.panelInset : (widget.color ?? p.emerald);
    final isBrightFill = !p.isDmg &&
        (widget.color == p.gold ||
            widget.color == p.amber ||
            (p.isNight && (widget.color == null || widget.color == p.emerald)));
    final defaultFg = widget.outlined
        ? (widget.color ?? p.ink)
        : (p.isDmg
            ? const Color(0xFF9BBC0F)
            : (isBrightFill ? const Color(0xFF140F0A) : Colors.white));
    final fg = widget.textColor ?? defaultFg;
    final disabled = widget.onTap == null;

    return FocusableActionDetector(
      enabled: !disabled,
      onShowFocusHighlight: (v) => setState(() => _focused = v),
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
        SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
      },
      actions: <Type, Action<Intent>>{
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            if (!disabled) {
              HapticFeedback.lightImpact();
              widget.onTap?.call();
            }
            return null;
          },
        ),
      },
      child: GestureDetector(
        onTapDown: disabled ? null : (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: disabled ? null : (_) => setState(() => _down = false),
        onTap: disabled
            ? null
            : () {
                HapticFeedback.lightImpact();
                widget.onTap?.call();
              },
        child: AnimatedScale(
          scale: (!MediaQuery.disableAnimationsOf(context) && _down) ? 0.965 : 1.0,
          duration: const Duration(milliseconds: 65),
          child: AnimatedContainer(
          duration: const Duration(milliseconds: 65),
          constraints: BoxConstraints(minHeight: widget.compact ? 42 : 48),
          transform: Matrix4.translationValues(0, _down ? 3 : 0, 0),
          padding: EdgeInsets.symmetric(
            horizontal: widget.compact ? 12 : 16,
            vertical: widget.compact ? 8 : 11,
          ),
          decoration: BoxDecoration(
            color: disabled ? bg.withValues(alpha: 0.45) : bg,
            border: Border.all(
              color: _focused
                  ? p.gold
                  : (widget.outlined ? (widget.color ?? p.borderOuter) : p.borderInk),
              width: _focused ? 3 : 2.2,
            ),
            boxShadow: _down || disabled
                ? null
                : [
                    BoxShadow(
                      color: p.shadowInk.withValues(alpha: p.isNight ? 0.9 : 0.42),
                      offset: const Offset(0, 3),
                      blurRadius: 0,
                    ),
                  ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.showCursor || _focused) ...[
                BlinkingPixelCursor(color: fg, size: widget.compact ? 9 : 10),
                const SizedBox(width: 6),
              ],
              if (widget.icon != null) ...[
                widget.icon!,
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  widget.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: p.pixel(widget.compact ? 10 : 11, color: fg),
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

/// Authentic segmented 16-bit pixel block gauge (Mega Man / Chrono Trigger energy cells).
class JrpgBar extends ConsumerWidget {
  const JrpgBar({
    super.key,
    required this.label,
    required this.valueText,
    required this.progress,
    required this.fillColor,
    this.onDarkBackdrop = false,
    this.segments = 16,
  });

  final String label;
  final String valueText;
  final double progress;
  final Color fillColor;
  final bool onDarkBackdrop;
  final int segments;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final SnesPalette p = ref.watch<SnesPalette>(snesPaletteProvider);
    final labelColor = onDarkBackdrop ? const Color(0xFFFFCA4B) : p.inkMuted;
    final valueColor = onDarkBackdrop ? Colors.white : p.ink;
    final trackColor = onDarkBackdrop ? const Color(0xFF0E0A20) : p.panelInset;
    final borderColor = onDarkBackdrop ? const Color(0xFF7B69B5) : p.borderOuter;
    final clamped = progress.clamp(0.0, 1.0);
    final litCount = (clamped * segments).round();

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
          height: 15,
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: trackColor,
            border: Border.all(color: borderColor, width: 2),
          ),
          child: Row(
            children: [
              for (var i = 0; i < segments; i++)
                Expanded(
                  child: Container(
                    margin: EdgeInsets.only(right: i < segments - 1 ? 1.5 : 0),
                    decoration: BoxDecoration(
                      color: i < litCount
                          ? fillColor
                          : (onDarkBackdrop
                              ? Colors.white.withValues(alpha: 0.07)
                              : p.borderMuted.withValues(alpha: 0.25)),
                      border: i < litCount
                          ? Border(
                              top: BorderSide(
                                color: Colors.white.withValues(alpha: 0.4),
                                width: 2,
                              ),
                            )
                          : null,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Classic 2Hz blinking retro RPG selection arrow (`►` or `▼`).
class BlinkingPixelCursor extends StatefulWidget {
  const BlinkingPixelCursor({
    super.key,
    required this.color,
    this.glyph = '►',
    this.size = 10,
  });

  final Color color;
  final String glyph;
  final double size;

  @override
  State<BlinkingPixelCursor> createState() => _BlinkingPixelCursorState();
}

class _BlinkingPixelCursorState extends State<BlinkingPixelCursor>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      return Text(
        widget.glyph,
        style: TextStyle(fontSize: widget.size, color: widget.color, height: 1.0),
      );
    }
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) => Opacity(
        opacity: _ctrl.value > 0.35 ? 1.0 : 0.25,
        child: child,
      ),
      child: Text(
        widget.glyph,
        style: TextStyle(fontSize: widget.size, color: widget.color, height: 1.0),
      ),
    );
  }
}

/// Lightweight 60fps CRT Scanline & subtle phosphor vignette overlay (zero pointer interference).
class CrtScanlineOverlay extends ConsumerWidget {
  const CrtScanlineOverlay({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enabled = ref.watch(crtScanlinesProvider);
    final p = ref.watch(snesPaletteProvider);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Stack(
      children: [
        child,
        if (enabled && !reduceMotion)
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _CrtPainter(isNight: p.isNight, isDmg: p.isDmg),
              ),
            ),
          ),
      ],
    );
  }
}

class _CrtPainter extends CustomPainter {
  const _CrtPainter({required this.isNight, required this.isDmg});
  final bool isNight;
  final bool isDmg;

  @override
  void paint(Canvas canvas, Size size) {
    final lineAlpha = isDmg ? 0.08 : (isNight ? 0.11 : 0.045);
    final linePaint = Paint()..color = Colors.black.withValues(alpha: lineAlpha);
    for (var y = 0.0; y < size.height; y += 3.0) {
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, 1.0), linePaint);
    }
    // Subtle corner CRT vignette
    final rect = Offset.zero & size;
    final vig = Paint()
      ..shader = RadialGradient(
        radius: 0.95,
        colors: [
          Colors.transparent,
          Colors.black.withValues(alpha: isNight ? 0.22 : 0.08),
        ],
      ).createShader(rect);
    canvas.drawRect(rect, vig);
  }

  @override
  bool shouldRepaint(covariant _CrtPainter old) =>
      old.isNight != isNight || old.isDmg != isDmg;
}
