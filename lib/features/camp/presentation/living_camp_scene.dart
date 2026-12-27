import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/snes_rpg_theme.dart';
import '../../home/domain/rpg_models.dart';

/// Full-width animated 60fps 16-Bit SNES/GBA Pixel Camp Diorama.
/// Layered meadow terrain, cobblestone clearing, stone-ringed firepit with
/// multi-tongue animated flame, rising drifting embers, warm radial firelight,
/// progressive camp structures, and larger centered Hero + patrolling/tappable Pet.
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
  int _petLineIndex = 0;
  String? _petBubble;

  @override
  void initState() {
    super.initState();
    _loop = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    )..repeat();
  }

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  void _tapPet(int days, String petName) {
    HapticFeedback.selectionClick();
    final lines = <String>[
      '$petName: "Lantern lit! Day $days strong."',
      '$petName: "Urge hits? Tap URGE BOSS to fight back!"',
      '$petName: "Every clean hour rewires your brain."',
      '$petName: "Log your mood so the Sage adapts!"',
    ];
    final msg = lines[_petLineIndex % lines.length];
    _petLineIndex += 1;
    setState(() => _petBubble = msg);
    Future<void>.delayed(const Duration(seconds: 3), () {
      if (mounted && _petBubble == msg) {
        setState(() => _petBubble = null);
      }
    });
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

    return LayoutBuilder(
      builder: (context, constraints) {
        final sceneW = constraints.maxWidth;
        final heroLeft = (sceneW * 0.24).clamp(16.0, 210.0);
        final petBaseLeft = (sceneW * 0.56).clamp(130.0, sceneW - 140.0);

        return Container(
          height: 248,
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
                // 1. 16-Bit Pixel Sky & Archway Backdrop
                Image.asset(
                  ThemeAssets.retroBanner,
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.none,
                ),

                // 2. Atmospheric Depth Wash
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: p.isNight
                          ? [
                              const Color(0xFF0A0F24).withValues(alpha: 0.45),
                              const Color(0xFF141B36).withValues(alpha: 0.65),
                            ]
                          : [
                              const Color(0xFF223E34).withValues(alpha: 0.18),
                              const Color(0xFF18241C).withValues(alpha: 0.55),
                            ],
                    ),
                  ),
                ),

                // 3. Layered Pixel Terrain, Stone Firepit, Multi-Flame, Embers & Architecture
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

                // 4. Centered Larger Hero standing left of the Campfire
                AnimatedBuilder(
                  animation: _loop,
                  builder: (context, _) {
                    final breathe = math.sin(_loop.value * math.pi * 4) * 1.8;
                    return Positioned(
                      left: heroLeft,
                      bottom: 24,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Transform.translate(
                            offset: Offset(0, breathe),
                            child: Image.asset(
                              ThemeAssets.heroAvatar,
                              width: 84,
                              height: 84,
                              filterQuality: FilterQuality.none,
                            ),
                          ),
                          // Ground shadow under hero
                          Container(
                            width: 44,
                            height: 6,
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.36),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),

                // 5. Patrolling & Hopping Interactive Pixel Pet (right of Campfire)
                AnimatedBuilder(
                  animation: _loop,
                  builder: (context, _) {
                    final patrolX = math.sin(_loop.value * math.pi * 2) * 18.0;
                    final hopY = (math.sin(_loop.value * math.pi * 8)).abs() * -5.0;
                    final facingLeft = math.cos(_loop.value * math.pi * 2) < 0;
                    return Positioned(
                      left: petBaseLeft + patrolX,
                      bottom: 22,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _tapPet(days, petName),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Transform.translate(
                              offset: Offset(0, hopY),
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Transform(
                                    alignment: Alignment.center,
                                    transform: Matrix4.diagonal3Values(
                                      facingLeft ? -1.0 : 1.0,
                                      1.0,
                                      1.0,
                                    ),
                                    child: Image.asset(
                                      pet.asset,
                                      width: 58,
                                      height: 58,
                                      filterQuality: FilterQuality.none,
                                    ),
                                  ),
                                  if (petTier >= 2)
                                    Positioned(
                                      top: -6,
                                      right: -4,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 4,
                                          vertical: 1,
                                        ),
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
                            Container(
                              width: 32,
                              height: 5,
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.34),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),

                // 6. Interactive Pet Speech Bubble
                if (_petBubble != null)
                  Positioned(
                    top: 46,
                    left: 16,
                    right: 16,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF161026).withValues(alpha: 0.94),
                          border: Border.all(color: const Color(0xFF38D399), width: 2),
                        ),
                        child: Text(
                          _petBubble!,
                          textAlign: TextAlign.center,
                          style: p.body(11.5, color: Colors.white, weight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ),

                // 7. Top-Left Camp Location Plaque
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFF161026).withValues(alpha: 0.9),
                      border: Border.all(color: const Color(0xFFF4B942), width: 2),
                    ),
                    child: Text(
                      tierName.toUpperCase(),
                      style: p.pixel(9, color: const Color(0xFFF8EED5)),
                    ),
                  ),
                ),

                // 8. Top-Right Tap Pet Hint Badge
                Positioned(
                  top: 10,
                  right: 10,
                  child: GestureDetector(
                    onTap: () => _tapPet(days, petName),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                      decoration: BoxDecoration(
                        color: const Color(0xFF161026).withValues(alpha: 0.88),
                        border: Border.all(color: const Color(0xFF38D399), width: 2),
                      ),
                      child: Text(
                        'PET: ${petName.toUpperCase()}',
                        style: p.pixel(8, color: const Color(0xFF9DF2CE)),
                      ),
                    ),
                  ),
                ),

                // 9. Bottom-Right Hero Plaque
                Positioned(
                  right: 10,
                  bottom: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF161026).withValues(alpha: 0.88),
                      border: Border.all(color: const Color(0xFFF4B942), width: 1.5),
                    ),
                    child: Text(
                      '${widget.hero.heroName} (${widget.hero.heroClass.name})',
                      style: p.pixel(8, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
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
    final groundY = h * 0.72;
    final fireX = w * 0.46;
    final fireY = groundY + 14;

    // 1. Distant Twilight Horizon Ridge
    final ridgePaint = Paint()
      ..color = isNight ? const Color(0xFF162038) : const Color(0xFF213C35);
    for (var x = 0.0; x < w; x += 28) {
      final bump = ((x.toInt() * 7) % 14).toDouble();
      canvas.drawRect(Rect.fromLTWH(x, groundY - 10 - bump, 30, 14 + bump), ridgePaint);
    }

    // 2. Layered Pixel Meadow Terrain
    canvas.drawRect(
      Rect.fromLTWH(0, groundY, w, h - groundY),
      Paint()..color = isNight ? const Color(0xFF172C26) : const Color(0xFF285231),
    );
    // Upper grass highlight edge + pixel grass tufts
    final grassBright = Paint()
      ..color = isNight ? const Color(0xFF2B5446) : const Color(0xFF478342);
    final grassDark = Paint()
      ..color = isNight ? const Color(0xFF11201C) : const Color(0xFF1E3E26);
    canvas.drawRect(Rect.fromLTWH(0, groundY, w, 5), grassBright);
    for (var x = 8.0; x < w - 8; x += 18) {
      final tuftH = (x.toInt() % 3 == 0) ? 6.0 : 4.0;
      canvas.drawRect(Rect.fromLTWH(x, groundY - tuftH, 4, tuftH), grassBright);
      canvas.drawRect(Rect.fromLTWH(x + 4, groundY - tuftH + 2, 3, tuftH - 2), grassBright);
      canvas.drawRect(Rect.fromLTWH(x + 2, groundY + 14 + (x.toInt() % 18), 6, 3), grassDark);
    }

    // 3. Cobblestone / Warm Dirt Clearing around the Sanctuary Firepit
    final dirtOuter = Paint()
      ..color = isNight ? const Color(0xFF2B242B) : const Color(0xFF5A4531);
    final dirtInner = Paint()
      ..color = isNight ? const Color(0xFF392E32) : const Color(0xFF73593E);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(fireX, fireY + 6), width: 170, height: 34),
      dirtOuter,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(fireX, fireY + 6), width: 132, height: 24),
      dirtInner,
    );
    // Cobblestone speckles
    final cobble = Paint()..color = const Color(0xFF8B7A68).withValues(alpha: 0.55);
    for (var i = -5; i <= 5; i++) {
      final cx = fireX + i * 14.0;
      final cy = fireY + 4 + ((i * 7) % 9).toDouble();
      canvas.drawRect(Rect.fromLTWH(cx, cy, 6, 3), cobble);
    }

    // 4. Progressive Camp Architecture on Far Right (Upgrades with Streak Tier 0..4)
    final archX = w * 0.79;
    final stoneDark = Paint()..color = const Color(0xFF343148);
    final stoneLight = Paint()..color = const Color(0xFF565170);
    final woodPaint = Paint()..color = const Color(0xFF7B4F2C);
    final woodDark = Paint()..color = const Color(0xFF4F311A);
    final roofPaint = Paint()..color = const Color(0xFF1F6A47);
    final goldPaint = Paint()..color = const Color(0xFFF4B942);
    final windowGlow = Paint()..color = const Color(0xFFFFD166);

    if (tier >= 1) {
      canvas.drawRect(Rect.fromLTWH(archX - 24, groundY - 44, 48, 44), woodPaint);
      canvas.drawRect(Rect.fromLTWH(archX - 30, groundY - 54, 60, 12), roofPaint);
      canvas.drawRect(Rect.fromLTWH(archX - 7, groundY - 26, 14, 14), windowGlow);
    }
    if (tier >= 2) {
      canvas.drawRect(Rect.fromLTWH(archX - 38, groundY - 68, 76, 68), stoneDark);
      canvas.drawRect(Rect.fromLTWH(archX - 34, groundY - 64, 68, 60), stoneLight);
      for (var i = -34; i <= 26; i += 15) {
        canvas.drawRect(Rect.fromLTWH(archX + i, groundY - 76, 10, 8), stoneDark);
      }
      canvas.drawRect(Rect.fromLTWH(archX - 10, groundY - 28, 20, 28), woodDark);
      canvas.drawRect(Rect.fromLTWH(archX - 24, groundY - 50, 10, 12), windowGlow);
      canvas.drawRect(Rect.fromLTWH(archX + 14, groundY - 50, 10, 12), windowGlow);
    }
    if (tier >= 3) {
      canvas.drawRect(Rect.fromLTWH(archX - 56, groundY - 94, 22, 94), stoneDark);
      canvas.drawRect(Rect.fromLTWH(archX + 34, groundY - 94, 22, 94), stoneDark);
      canvas.drawRect(Rect.fromLTWH(archX - 60, groundY - 104, 30, 12), roofPaint);
      canvas.drawRect(Rect.fromLTWH(archX + 30, groundY - 104, 30, 12), roofPaint);
      canvas.drawRect(Rect.fromLTWH(archX - 49, groundY - 78, 8, 10), windowGlow);
      canvas.drawRect(Rect.fromLTWH(archX + 41, groundY - 78, 8, 10), windowGlow);
    }
    if (tier >= 4) {
      canvas.drawRect(Rect.fromLTWH(archX - 14, groundY - 122, 28, 54), stoneLight);
      canvas.drawRect(Rect.fromLTWH(archX - 18, groundY - 132, 36, 12), goldPaint);
      canvas.drawRect(Rect.fromLTWH(archX - 2, groundY - 148, 4, 18), goldPaint);
    }

    // 5. Warm Flickering Radial Firelight Halo
    final flicker = math.sin(phase * math.pi * 12) * 4.0;
    final haloRadius = 64.0 + flicker;
    final haloPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFFA834).withValues(alpha: 0.42),
          const Color(0xFFFF6B2B).withValues(alpha: 0.14),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset(fireX, fireY - 8), radius: haloRadius));
    canvas.drawCircle(Offset(fireX, fireY - 8), haloRadius, haloPaint);

    // 6. Stone-Ringed Campfire Pit + Crossed Logs + Multi-Tongue Animated Flame
    final stoneRingDark = Paint()..color = const Color(0xFF4A4458);
    final stoneRingLight = Paint()..color = const Color(0xFF7B748C);
    for (final dx in [-18.0, -10.0, -2.0, 6.0, 14.0]) {
      canvas.drawRect(Rect.fromLTWH(fireX + dx, fireY + 2, 8, 6), stoneRingDark);
      canvas.drawRect(Rect.fromLTWH(fireX + dx + 1, fireY + 2, 5, 3), stoneRingLight);
    }
    // Crossed timber logs
    canvas.drawRect(Rect.fromLTWH(fireX - 14, fireY - 2, 28, 5), woodDark);
    canvas.drawRect(Rect.fromLTWH(fireX - 10, fireY - 5, 20, 4), woodPaint);

    // Multi-tongue 16-bit flame (outer crimson, mid orange, inner gold-white)
    final f1 = (math.sin(phase * math.pi * 14) * 4).abs();
    final f2 = (math.cos(phase * math.pi * 10) * 3).abs();
    final outerFlame = Paint()..color = const Color(0xFFE84A27);
    final midFlame = Paint()..color = const Color(0xFFFF962E);
    final coreFlame = Paint()..color = const Color(0xFFFFEE88);

    // Center flame spire
    canvas.drawRect(Rect.fromLTWH(fireX - 10, fireY - 22 - f1, 20, 20 + f1), outerFlame);
    canvas.drawRect(Rect.fromLTWH(fireX - 6, fireY - 28 - f1, 12, 10), outerFlame);
    // Left & right flickering flame tongues
    canvas.drawRect(Rect.fromLTWH(fireX - 14, fireY - 14 - f2, 6, 12 + f2), outerFlame);
    canvas.drawRect(Rect.fromLTWH(fireX + 8, fireY - 16 - (4 - f2), 6, 14), outerFlame);
    // Mid & core bright pixels
    canvas.drawRect(Rect.fromLTWH(fireX - 7, fireY - 18 - f1 * 0.7, 14, 15 + f1 * 0.7), midFlame);
    canvas.drawRect(Rect.fromLTWH(fireX - 4, fireY - 12 - f2 * 0.5, 8, 9 + f2 * 0.5), coreFlame);

    // 7. Rising Drifting Glowing Embers from Campfire
    for (var i = 0; i < 10; i++) {
      final t = (phase + i * 0.1) % 1.0;
      final ex = fireX + math.sin((t * 6 + i) * math.pi) * 14 + ((i % 3) - 1) * 5;
      final ey = (fireY - 18) - t * 92;
      final alpha = (1.0 - t).clamp(0.0, 1.0);
      canvas.drawRect(
        Rect.fromLTWH(ex, ey, i.isEven ? 3 : 2, i.isEven ? 3 : 2),
        Paint()..color = const Color(0xFFFFD166).withValues(alpha: alpha * 0.9),
      );
    }

    // 8. Twinkling Sky Stars & Woodland Fireflies
    final sparkPaint = Paint()
      ..color = (isNight ? const Color(0xFFFFE599) : const Color(0xFFA7F3D0))
          .withValues(alpha: 0.78);
    for (var i = 0; i < 10; i++) {
      final sx = ((i * 59 + 22) % w.toInt()).toDouble();
      final sy = (20 + (i * 17) % 74) + math.sin((phase + i * 0.2) * math.pi * 2) * 4;
      canvas.drawRect(Rect.fromLTWH(sx, sy, 3, 3), sparkPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _PixelCampPainter old) =>
      old.phase != phase || old.tier != tier || old.isNight != isNight;
}
