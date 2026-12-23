import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/snes_rpg_theme.dart';
import '../../home/domain/rpg_models.dart';

/// Full-width animated 16-Bit SNES/GBA Pixel Camp Scene.
/// Visibly upgrades from Campfire (Day 0) -> Timber Watchpost (Day 3) ->
/// Stone Keep (Day 7) -> Twin-Tower Citadel (Day 21) -> Sovereign Castle (Day 60+)
/// with animated Hero, evolving Pixel Pet, flickering fire, and fireflies/stars.
class LivingCampScene extends ConsumerStatefulWidget {
  const LivingCampScene({
    super.key,
    required this.hero,
    required this.nowUtc,
  });

  final RpgHeroState hero;
  final DateTime nowUtc;

  @override
  ConsumerState<LivingCampScene> createState() => _LivingCampSceneState();
}

class _LivingCampSceneState extends ConsumerState<LivingCampScene>
    with SingleTickerProviderStateMixin {
  late final AnimationController _loop;

  @override
  void initState() {
    super.initState();
    _loop = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();
  }

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final SnesPalette p = ref.watch<SnesPalette>(snesPaletteProvider);
    final days = widget.hero.currentDays(widget.nowUtc);
    final tier = widget.hero.campTier(widget.nowUtc);
    final tierName = widget.hero.campTierName(widget.nowUtc);
    final pet = widget.hero.activePet;
    final petName = pet.evolvedName(days);
    final petTier = pet.evolutionTier(days);

    return Container(
      height: 224,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: p.borderInk, width: 3),
        boxShadow: [
          BoxShadow(
            color: p.shadowInk.withValues(alpha: p.isNight ? 0.9 : 0.35),
            offset: const Offset(0, 4),
            blurRadius: 0,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(1),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // 1. 16-Bit Pixel Sky & Hills Backdrop
            Image.asset(
              ThemeAssets.retroBanner,
              fit: BoxFit.cover,
              filterQuality: FilterQuality.none,
            ),

            // 2. Day vs Night Atmospheric Wash (keeps contrast crisp)
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: p.isNight
                      ? [
                          const Color(0xFF0B1026).withValues(alpha: 0.52),
                          const Color(0xFF141B36).withValues(alpha: 0.72),
                        ]
                      : [
                          const Color(0xFF284B3C).withValues(alpha: 0.25),
                          const Color(0xFF1D2B1F).withValues(alpha: 0.62),
                        ],
                ),
              ),
            ),

            // 3. Animated Pixel Camp Structure + Stars/Fireflies + Campfire
            AnimatedBuilder(
              animation: _loop,
              builder: (context, _) => CustomPaint(
                painter: _PixelCampPainter(
                  phase: _loop.value,
                  tier: tier,
                  isNight: p.isNight,
                ),
              ),
            ),

            // 4. Animated Hero + Evolving Pixel Pet on the Camp Ground
            Positioned(
              left: 18,
              bottom: 18,
              child: AnimatedBuilder(
                animation: _loop,
                builder: (context, child) {
                  final bob = math.sin(_loop.value * math.pi * 2) * 2.5;
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Transform.translate(
                        offset: Offset(0, bob * 0.5),
                        child: Image.asset(
                          ThemeAssets.heroAvatar,
                          width: 68,
                          height: 68,
                          filterQuality: FilterQuality.none,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Transform.translate(
                        offset: Offset(0, -bob),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Image.asset(
                              pet.asset,
                              width: 48,
                              height: 48,
                              filterQuality: FilterQuality.none,
                            ),
                            if (petTier >= 2)
                              Positioned(
                                top: -6,
                                right: -4,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                  color: const Color(0xFFF4B942),
                                  child: Text(
                                    'T$petTier',
                                    style: p.pixel(7.5, color: const Color(0xFF1E140B)),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),

            // 5. Top-Left Camp Location Plaque (SNES Area Banner)
            Positioned(
              top: 10,
              left: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFF181226).withValues(alpha: 0.88),
                  border: Border.all(color: const Color(0xFFF4B942), width: 2),
                ),
                child: Text(
                  tierName.toUpperCase(),
                  style: p.pixel(9, color: const Color(0xFFF8EED5)),
                ),
              ),
            ),

            // 6. Bottom-Right Hero & Pet Nameplate
            Positioned(
              right: 12,
              bottom: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF181226).withValues(alpha: 0.88),
                  border: Border.all(color: const Color(0xFF38D399), width: 2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${widget.hero.heroName} (${widget.hero.heroClass.name})',
                      style: p.pixel(8.5, color: Colors.white),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Pet: $petName',
                      style: p.body(10.5, color: const Color(0xFF9DF2CE), weight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PixelCampPainter extends CustomPainter {
  const _PixelCampPainter({
    required this.phase,
    required this.tier,
    required this.isNight,
  });

  final double phase;
  final int tier;
  final bool isNight;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final groundY = h * 0.78;

    // Pixel meadow ground strip
    canvas.drawRect(
      Rect.fromLTWH(0, groundY, w, h - groundY),
      Paint()..color = isNight ? const Color(0xFF1B302C) : const Color(0xFF2D5A36),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, groundY, w, 4),
      Paint()..color = isNight ? const Color(0xFF2E594B) : const Color(0xFF4F8A47),
    );

    // Pixel Camp Architecture on Right Side (upgrades with streak tier 0..4)
    final cx = w * 0.68;
    final stoneDark = Paint()..color = const Color(0xFF3A364B);
    final stoneLight = Paint()..color = const Color(0xFF5D5775);
    final woodPaint = Paint()..color = const Color(0xFF7B4F2C);
    final roofPaint = Paint()..color = const Color(0xFF246A46);
    final goldPaint = Paint()..color = const Color(0xFFF4B942);
    final windowGlow = Paint()..color = const Color(0xFFFFD166);

    if (tier >= 1) {
      // Timber Watchpost
      canvas.drawRect(Rect.fromLTWH(cx - 26, groundY - 46, 52, 46), woodPaint);
      canvas.drawRect(Rect.fromLTWH(cx - 32, groundY - 56, 64, 12), roofPaint);
      canvas.drawRect(Rect.fromLTWH(cx - 8, groundY - 28, 16, 16), windowGlow);
    }
    if (tier >= 2) {
      // Stone Keep
      canvas.drawRect(Rect.fromLTWH(cx - 40, groundY - 68, 80, 68), stoneDark);
      canvas.drawRect(Rect.fromLTWH(cx - 36, groundY - 64, 72, 60), stoneLight);
      for (var i = -36; i <= 28; i += 16) {
        canvas.drawRect(Rect.fromLTWH(cx + i, groundY - 76, 10, 8), stoneDark);
      }
      canvas.drawRect(Rect.fromLTWH(cx - 10, groundY - 30, 20, 30), woodPaint);
      canvas.drawRect(Rect.fromLTWH(cx - 24, groundY - 50, 10, 12), windowGlow);
      canvas.drawRect(Rect.fromLTWH(cx + 14, groundY - 50, 10, 12), windowGlow);
    }
    if (tier >= 3) {
      // Twin-Tower Citadel
      canvas.drawRect(Rect.fromLTWH(cx - 60, groundY - 94, 24, 94), stoneDark);
      canvas.drawRect(Rect.fromLTWH(cx + 36, groundY - 94, 24, 94), stoneDark);
      canvas.drawRect(Rect.fromLTWH(cx - 64, groundY - 104, 32, 12), roofPaint);
      canvas.drawRect(Rect.fromLTWH(cx + 32, groundY - 104, 32, 12), roofPaint);
      canvas.drawRect(Rect.fromLTWH(cx - 52, groundY - 78, 8, 10), windowGlow);
      canvas.drawRect(Rect.fromLTWH(cx + 44, groundY - 78, 8, 10), windowGlow);
    }
    if (tier >= 4) {
      // Sovereign Castle Central Spire + Gold Banner
      canvas.drawRect(Rect.fromLTWH(cx - 16, groundY - 122, 32, 54), stoneLight);
      canvas.drawRect(Rect.fromLTWH(cx - 20, groundY - 132, 40, 12), goldPaint);
      canvas.drawRect(Rect.fromLTWH(cx - 3, groundY - 148, 6, 18), goldPaint);
    }

    // Flickering Sanctuary Campfire (always visible in foreground)
    final fx = w * 0.44;
    final flicker = math.sin(phase * math.pi * 8) * 3;
    canvas.drawRect(Rect.fromLTWH(fx - 12, groundY - 4, 24, 6), woodPaint);
    canvas.drawRect(
      Rect.fromLTWH(fx - 8, groundY - 18 - flicker.abs(), 16, 14 + flicker.abs()),
      Paint()..color = const Color(0xFFFF7A2F),
    );
    canvas.drawRect(
      Rect.fromLTWH(fx - 4, groundY - 13 - flicker.abs() * 0.5, 8, 9),
      Paint()..color = const Color(0xFFFFE066),
    );

    // Twinkling pixel stars / woodland fireflies
    final sparkPaint = Paint()
      ..color = (isNight ? const Color(0xFFFFE599) : const Color(0xFFA7F3D0))
          .withValues(alpha: 0.78);
    for (var i = 0; i < 8; i++) {
      final sx = ((i * 53 + 24) % w.toInt()).toDouble();
      final sy = (24 + (i * 19) % 72) + math.sin((phase + i * 0.2) * math.pi * 2) * 5;
      canvas.drawRect(Rect.fromLTWH(sx, sy, 3, 3), sparkPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _PixelCampPainter old) =>
      old.phase != phase || old.tier != tier || old.isNight != isNight;
}
