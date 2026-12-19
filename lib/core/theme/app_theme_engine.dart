import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

/// 5 switchable RPG UI themes (plus 1-tap Discreet Mask handled at shell level).
enum RpgThemeId {
  celestialEclipse(
    id: 'celestial_eclipse',
    label: 'Celestial Eclipse',
    subtitle: 'iOS 27 Liquid Glass · Twilight & Molten Gold',
    badge: 'GLASS',
  ),
  shadowMonarch(
    id: 'shadow_monarch',
    label: 'Shadow Monarch',
    subtitle: '[SYSTEM] Cyan & Abyssal Violet Hunter HUD',
    badge: 'SYSTEM',
  ),
  pixelTavern(
    id: 'pixel_tavern',
    label: '16-Bit Pixel Tavern',
    subtitle: 'Classic Mahogany RPG Quest Board & Pixel Pet',
    badge: '16-BIT',
  ),
  retroCrt(
    id: 'retro_crt',
    label: 'Retro CRT Dungeon',
    subtitle: 'Dark Arcade Phosphor Scanlines & Chiptune',
    badge: 'CRT',
  ),
  sovereignDawn(
    id: 'sovereign_dawn',
    label: 'Sovereign Dawn',
    subtitle: 'Minimal OLED Obsidian & Gold for Late Night',
    badge: 'OLED',
  );

  const RpgThemeId({
    required this.id,
    required this.label,
    required this.subtitle,
    required this.badge,
  });

  final String id;
  final String label;
  final String subtitle;
  final String badge;

  static RpgThemeId fromId(String? raw) {
    for (final t in values) {
      if (t.id == raw || t.name == raw) return t;
    }
    return RpgThemeId.celestialEclipse;
  }
}

class RpgThemeSpec {
  const RpgThemeSpec({
    required this.id,
    required this.bgVoid,
    required this.bgSurface,
    required this.bgElevated,
    required this.primary,
    required this.secondary,
    required this.gold,
    required this.danger,
    required this.borderGlow,
    required this.textPrimary,
    required this.textSecondary,
    required this.cardRadius,
    required this.isPixel,
    required this.useCrtOverlay,
    required this.useLiquidGlass,
    required this.useSystemBrackets,
    required this.worldBackdropOverride,
    required this.usePixelSprites,
    required this.useRetroAudio,
  });

  final RpgThemeId id;
  final Color bgVoid;
  final Color bgSurface;
  final Color bgElevated;
  final Color primary;
  final Color secondary;
  final Color gold;
  final Color danger;
  final Color borderGlow;
  final Color textPrimary;
  final Color textSecondary;
  final double cardRadius;
  final bool isPixel;
  final bool useCrtOverlay;
  final bool useLiquidGlass;
  final bool useSystemBrackets;
  final String? worldBackdropOverride;
  final bool usePixelSprites;
  final bool useRetroAudio;

  TextStyle displayStyle({double size = 24, Color? color, double letterSpacing = 0.8}) {
    final c = color ?? textPrimary;
    return switch (id) {
      RpgThemeId.celestialEclipse || RpgThemeId.sovereignDawn => GoogleFonts.cinzel(
          fontSize: size,
          fontWeight: FontWeight.w700,
          color: c,
          letterSpacing: letterSpacing,
        ),
      RpgThemeId.shadowMonarch => GoogleFonts.rajdhani(
          fontSize: size * 1.08,
          fontWeight: FontWeight.w700,
          color: c,
          letterSpacing: letterSpacing + 0.6,
        ),
      RpgThemeId.pixelTavern => GoogleFonts.silkscreen(
          fontSize: size * 0.82,
          fontWeight: FontWeight.w700,
          color: c,
          letterSpacing: 0.4,
        ),
      RpgThemeId.retroCrt => GoogleFonts.pressStart2p(
          fontSize: size * 0.66,
          fontWeight: FontWeight.w400,
          color: c,
          letterSpacing: 0.4,
        ),
    };
  }

  TextStyle monoStyle({double size = 14, Color? color, FontWeight weight = FontWeight.w600}) =>
      GoogleFonts.jetBrainsMono(
        fontSize: size,
        fontWeight: weight,
        color: color ?? textPrimary,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  String formatSystemTitle(String raw) => useSystemBrackets ? '[ $raw ]' : raw;
}

abstract final class AppThemeEngine {
  static const RpgThemeSpec celestialEclipse = RpgThemeSpec(
    id: RpgThemeId.celestialEclipse,
    bgVoid: Color(0xFF090D1F),
    bgSurface: Color(0xFF0E142B),
    bgElevated: Color(0xFF172042),
    primary: Color(0xFF10E8A0),
    secondary: Color(0xFF06B6D4),
    gold: Color(0xFFF5B942),
    danger: Color(0xFFEF4444),
    borderGlow: Color(0xFFF5B942),
    textPrimary: Color(0xFFF8FAFC),
    textSecondary: Color(0xFF94A3B8),
    cardRadius: 20,
    isPixel: false,
    useCrtOverlay: false,
    useLiquidGlass: true,
    useSystemBrackets: false,
    worldBackdropOverride: null,
    usePixelSprites: false,
    useRetroAudio: false,
  );

  static const RpgThemeSpec shadowMonarch = RpgThemeSpec(
    id: RpgThemeId.shadowMonarch,
    bgVoid: Color(0xFF050712),
    bgSurface: Color(0xFF0A1024),
    bgElevated: Color(0xFF111B3A),
    primary: Color(0xFF00D4FF),
    secondary: Color(0xFF7C3AED),
    gold: Color(0xFF38BDF8),
    danger: Color(0xFFFF3B5C),
    borderGlow: Color(0xFF00D4FF),
    textPrimary: Color(0xFFEFF8FF),
    textSecondary: Color(0xFF8AA8C7),
    cardRadius: 6,
    isPixel: false,
    useCrtOverlay: false,
    useLiquidGlass: true,
    useSystemBrackets: true,
    worldBackdropOverride: 'assets/art/monarch_system_bg.png',
    usePixelSprites: false,
    useRetroAudio: false,
  );

  static const RpgThemeSpec pixelTavern = RpgThemeSpec(
    id: RpgThemeId.pixelTavern,
    bgVoid: Color(0xFF160E0B),
    bgSurface: Color(0xFF231712),
    bgElevated: Color(0xFF312018),
    primary: Color(0xFF34D399),
    secondary: Color(0xFF60A5FA),
    gold: Color(0xFFFBBF24),
    danger: Color(0xFFEF4444),
    borderGlow: Color(0xFFD97706),
    textPrimary: Color(0xFFFEF3C7),
    textSecondary: Color(0xFFD6B99B),
    cardRadius: 4,
    isPixel: true,
    useCrtOverlay: false,
    useLiquidGlass: false,
    useSystemBrackets: false,
    worldBackdropOverride: 'assets/art/tavern_pixel_bg.png',
    usePixelSprites: true,
    useRetroAudio: true,
  );

  static const RpgThemeSpec retroCrt = RpgThemeSpec(
    id: RpgThemeId.retroCrt,
    bgVoid: Color(0xFF070A0C),
    bgSurface: Color(0xFF10181C),
    bgElevated: Color(0xFF18242B),
    primary: Color(0xFF22FF88),
    secondary: Color(0xFFFF4FD8),
    gold: Color(0xFFFFD84D),
    danger: Color(0xFFFF3355),
    borderGlow: Color(0xFF22FF88),
    textPrimary: Color(0xFFE6FFF2),
    textSecondary: Color(0xFF7CA892),
    cardRadius: 2,
    isPixel: true,
    useCrtOverlay: true,
    useLiquidGlass: false,
    useSystemBrackets: true,
    worldBackdropOverride: 'assets/art/tavern_pixel_bg.png',
    usePixelSprites: true,
    useRetroAudio: true,
  );

  static const RpgThemeSpec sovereignDawn = RpgThemeSpec(
    id: RpgThemeId.sovereignDawn,
    bgVoid: Color(0xFF000000),
    bgSurface: Color(0xFF0B0D12),
    bgElevated: Color(0xFF131720),
    primary: Color(0xFFD4AF37),
    secondary: Color(0xFF10B981),
    gold: Color(0xFFEAB308),
    danger: Color(0xFFDC2626),
    borderGlow: Color(0x88D4AF37),
    textPrimary: Color(0xFFF5F5F4),
    textSecondary: Color(0xFF8B949E),
    cardRadius: 16,
    isPixel: false,
    useCrtOverlay: false,
    useLiquidGlass: false,
    useSystemBrackets: false,
    worldBackdropOverride: null,
    usePixelSprites: false,
    useRetroAudio: false,
  );

  static RpgThemeSpec specFor(RpgThemeId id) => switch (id) {
        RpgThemeId.celestialEclipse => celestialEclipse,
        RpgThemeId.shadowMonarch => shadowMonarch,
        RpgThemeId.pixelTavern => pixelTavern,
        RpgThemeId.retroCrt => retroCrt,
        RpgThemeId.sovereignDawn => sovereignDawn,
      };

  static ThemeData buildThemeData(RpgThemeId id) {
    final spec = specFor(id);
    final bodyFont = GoogleFonts.plusJakartaSans();
    final baseText = ThemeData.dark().textTheme.copyWith(
          bodyLarge: bodyFont.copyWith(color: spec.textPrimary),
          bodyMedium: bodyFont.copyWith(color: spec.textPrimary),
          bodySmall: bodyFont.copyWith(color: spec.textSecondary),
          titleMedium: bodyFont.copyWith(color: spec.textPrimary, fontWeight: FontWeight.w700),
          titleSmall: bodyFont.copyWith(color: spec.textPrimary, fontWeight: FontWeight.w600),
        );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: spec.bgVoid,
      canvasColor: spec.bgSurface,
      colorScheme: ColorScheme.dark(
        primary: spec.primary,
        secondary: spec.secondary,
        tertiary: spec.gold,
        error: spec.danger,
        surface: spec.bgSurface,
        onPrimary: const Color(0xFF04140D),
        onSurface: spec.textPrimary,
      ),
      textTheme: baseText,
      cardTheme: CardThemeData(
        color: spec.bgSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(spec.cardRadius),
          side: BorderSide(color: spec.borderGlow.withValues(alpha: 0.35)),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: spec.borderGlow.withValues(alpha: 0.2),
        thickness: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: spec.bgElevated,
        hintStyle: TextStyle(color: spec.textSecondary.withValues(alpha: 0.7)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(spec.isPixel ? 4 : 14),
          borderSide: BorderSide(color: spec.borderGlow.withValues(alpha: 0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(spec.isPixel ? 4 : 14),
          borderSide: BorderSide(color: spec.borderGlow.withValues(alpha: 0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(spec.isPixel ? 4 : 14),
          borderSide: BorderSide(color: spec.primary, width: 1.5),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: spec.bgElevated,
        contentTextStyle: TextStyle(color: spec.textPrimary, fontSize: 13),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(spec.isPixel ? 4 : 14),
          side: BorderSide(color: spec.borderGlow.withValues(alpha: 0.4)),
        ),
      ),
    );
  }
}

/// Active theme notifier synced with storage/state.
class ActiveThemeNotifier extends Notifier<RpgThemeId> {
  @override
  RpgThemeId build() => RpgThemeId.celestialEclipse;

  void setTheme(RpgThemeId id) => state = id;
}

final activeThemeProvider = NotifierProvider<ActiveThemeNotifier, RpgThemeId>(
  ActiveThemeNotifier.new,
);

final activeThemeSpecProvider = Provider<RpgThemeSpec>(
  (ref) => AppThemeEngine.specFor(ref.watch(activeThemeProvider)),
);
