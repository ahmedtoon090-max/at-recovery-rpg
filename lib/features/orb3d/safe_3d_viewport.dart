import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:three_js/three_js.dart' as three;

import '../../core/theme/shader_backdrop.dart';

/// 7-tier 3D Eclipse Core visual definition.
class OrbTierSpec {
  const OrbTierSpec({
    required this.tier,
    required this.minDays,
    required this.title,
    required this.subtitle,
    required this.coreColor,
    required this.accentColor,
    required this.ringCount,
  });

  final int tier;
  final int minDays;
  final String title;
  final String subtitle;
  final Color coreColor;
  final Color accentColor;
  final int ringCount;
}

const List<OrbTierSpec> kOrbTierSpecs = [
  OrbTierSpec(
    tier: 1,
    minDays: 0,
    title: 'Smoldering Ember Seed',
    subtitle: 'Obsidian Octahedron · Pulsing Amber Core',
    coreColor: Color(0xFFFF8A3D),
    accentColor: Color(0xFFF5B942),
    ringCount: 0,
  ),
  OrbTierSpec(
    tier: 2,
    minDays: 3,
    title: 'Awakened Quartz',
    subtitle: 'Faceted Cyan-Emerald Crystal · 1 Orbit Ring',
    coreColor: Color(0xFF10E8A0),
    accentColor: Color(0xFF06B6D4),
    ringCount: 1,
  ),
  OrbTierSpec(
    tier: 3,
    minDays: 7,
    title: 'Arcane Prism',
    subtitle: 'Dual-Shell Rotating Crystal · Luminous Core',
    coreColor: Color(0xFF34D399),
    accentColor: Color(0xFF38BDF8),
    ringCount: 1,
  ),
  OrbTierSpec(
    tier: 4,
    minDays: 14,
    title: 'Vanguard Core',
    subtitle: 'Crystalline Lattice · Twin Gyroscope Gold Rings',
    coreColor: Color(0xFF10B981),
    accentColor: Color(0xFFF5B942),
    ringCount: 2,
  ),
  OrbTierSpec(
    tier: 5,
    minDays: 30,
    title: 'Astral Tesseract',
    subtitle: 'Counter-Rotating Halos · Starfield Shards',
    coreColor: Color(0xFF06B6D4),
    accentColor: Color(0xFFA78BFA),
    ringCount: 2,
  ),
  OrbTierSpec(
    tier: 6,
    minDays: 60,
    title: 'Monarch Singularity',
    subtitle: 'Event Horizon Sphere · Orbiting Shards',
    coreColor: Color(0xFF00D4FF),
    accentColor: Color(0xFF7C3AED),
    ringCount: 3,
  ),
  OrbTierSpec(
    tier: 7,
    minDays: 90,
    title: 'Celestial Sovereign Core',
    subtitle: 'Molten Gold & Emerald Dyson Rings',
    coreColor: Color(0xFFF5B942),
    accentColor: Color(0xFF10E8A0),
    ringCount: 3,
  ),
];

OrbTierSpec orbTierForDays(int days) {
  var current = kOrbTierSpecs.first;
  for (final spec in kOrbTierSpecs) {
    if (days >= spec.minDays) current = spec;
  }
  return current;
}

/// Cross-platform safe 3D viewport powered by `three_js` (`^0.3.1`).
///
/// Enforces Windows ANGLE/D3D11 safety (`toneMapping: three.NoToneMapping`,
/// no `RGBELoader`), and gracefully falls back to an interactive 2.5D
/// perspective-projected GLSL orb in headless tests or unsupported GPUs.
class Safe3DViewport extends StatefulWidget {
  const Safe3DViewport({
    super.key,
    required this.tier,
    this.breathScale = 1.0,
    this.isRelicPedestal = false,
    this.height = 240,
    this.enableNativeThreeJs = true,
  });

  final OrbTierSpec tier;
  final double breathScale;
  final bool isRelicPedestal;
  final double height;
  final bool enableNativeThreeJs;

  @override
  State<Safe3DViewport> createState() => _Safe3DViewportState();
}

class _Safe3DViewportState extends State<Safe3DViewport>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fallbackCtrl;
  three.ThreeJS? _threeJs;
  three.Mesh? _outerRing;
  three.Mesh? _innerRing;
  bool _threeReady = false;
  bool _threeFailed = false;
  double _yaw = 0.0;
  double _pitch = 0.22;
  double _zoom = 1.0;

  bool get _isHeadlessTest =>
      WidgetsBinding.instance.runtimeType.toString().contains('Test');

  bool get _shouldAttemptThreeJs =>
      widget.enableNativeThreeJs && !_isHeadlessTest && !_threeFailed;

  @override
  void initState() {
    super.initState();
    _fallbackCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
    if (_shouldAttemptThreeJs) {
      _initThree();
    }
  }

  void _initThree() {
    try {
      // CRITICAL Windows ANGLE/D3D11 guard: ALWAYS keep NoToneMapping!
      final settings = three.Settings(
        alpha: true,
        antialias: !kIsWeb,
        clearColor: 0x090D1F,
        clearAlpha: 0.0,
        toneMapping: three.NoToneMapping,
        enableShadowMap: false,
      );
      _threeJs = three.ThreeJS(
        settings: settings,
        size: Size(widget.height, widget.height),
        onSetupComplete: () {
          if (mounted) setState(() => _threeReady = true);
        },
        setup: _setupThreeScene,
      );
    } catch (_) {
      _threeFailed = true;
    }
  }

  Future<void> _setupThreeScene() async {
    final t = _threeJs;
    if (t == null) return;
    try {
      t.scene = three.Scene();
      t.camera = three.PerspectiveCamera(45, 1.0, 0.1, 100);
      t.camera.position.setValues(0, 0.4, 5.2);
      t.camera.lookAt(t.scene.position);

      t.scene.add(three.AmbientLight(0xffffff, 0.65));
      final keyLight = three.DirectionalLight(widget.tier.coreColor.toARGB32() & 0xFFFFFF, 1.8);
      keyLight.position.setValues(3, 4, 5);
      t.scene.add(keyLight);
      final rimLight = three.PointLight(widget.tier.accentColor.toARGB32() & 0xFFFFFF, 2.2, 20);
      rimLight.position.setValues(-3, -2, 3);
      t.scene.add(rimLight);

      final group = three.Group();
      final coreHex = widget.tier.coreColor.toARGB32() & 0xFFFFFF;
      final accentHex = widget.tier.accentColor.toARGB32() & 0xFFFFFF;

      final coreGeo = widget.isRelicPedestal
          ? three.OctahedronGeometry(1.15, 0)
          : (widget.tier.tier <= 2
              ? three.OctahedronGeometry(1.1, widget.tier.tier - 1)
              : (widget.tier.tier <= 5
                  ? three.IcosahedronGeometry(1.08, 1)
                  : three.TorusKnotGeometry(0.82, 0.24, 64, 12)));
      final coreMat = three.MeshStandardMaterial.fromMap({
        'color': coreHex,
        'emissive': coreHex,
        'emissiveIntensity': 0.35,
        'roughness': 0.22,
        'metalness': 0.65,
        'flatShading': widget.tier.tier <= 4,
      });
      group.add(three.Mesh(coreGeo, coreMat));

      if (widget.tier.ringCount >= 1 || widget.isRelicPedestal) {
        final r1 = three.Mesh(
          three.TorusGeometry(1.55, 0.045, 12, 48),
          three.MeshStandardMaterial.fromMap({
            'color': accentHex,
            'emissive': accentHex,
            'emissiveIntensity': 0.5,
            'metalness': 0.85,
            'roughness': 0.15,
          }),
        );
        r1.rotation.x = 1.1;
        _outerRing = r1;
        group.add(r1);
      }

      if (widget.tier.ringCount >= 2) {
        final r2 = three.Mesh(
          three.TorusGeometry(1.88, 0.032, 10, 48),
          three.MeshStandardMaterial.fromMap({
            'color': coreHex,
            'emissive': coreHex,
            'emissiveIntensity': 0.4,
            'metalness': 0.75,
            'roughness': 0.2,
          }),
        );
        r2.rotation.y = 0.8;
        _innerRing = r2;
        group.add(r2);
      }

      t.scene.add(group);

      t.addAnimationEvent((dt) {
        final step = dt.clamp(0.0, 0.05);
        _yaw += step * 0.55;
        group.rotation.y = _yaw;
        group.rotation.x = _pitch;
        final sc = widget.breathScale * _zoom;
        group.scale.setValues(sc, sc, sc);
        _outerRing?.rotation.z += step * 0.85;
        _innerRing?.rotation.x -= step * 0.65;
      });
    } catch (_) {
      if (mounted) setState(() => _threeFailed = true);
    }
  }

  @override
  void dispose() {
    _fallbackCtrl.dispose();
    try {
      _threeJs?.dispose();
    } catch (_) {}
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanUpdate: (d) {
        setState(() {
          _yaw += d.delta.dx * 0.012;
          _pitch = (_pitch + d.delta.dy * 0.01).clamp(-1.1, 1.1);
        });
      },
      onDoubleTap: () => setState(() {
        _zoom = _zoom > 1.1 ? 1.0 : 1.22;
      }),
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: Stack(
          alignment: Alignment.center,
          children: [
            AnimatedBuilder(
              animation: _fallbackCtrl,
              builder: (_, _) => SafeShaderOverlay(
                shaderAsset: 'assets/shaders/orb_aura.frag',
                time: _fallbackCtrl.value * math.pi * 2,
                colorA: widget.tier.coreColor,
                colorB: widget.tier.accentColor,
                fallbackColor: widget.tier.coreColor,
              ),
            ),
            if (_shouldAttemptThreeJs && _threeReady && _threeJs != null)
              Center(
                child: SizedBox(
                  width: widget.height,
                  height: widget.height,
                  child: _threeJs!.build(),
                ),
              )
            else
              AnimatedBuilder(
                animation: _fallbackCtrl,
                builder: (_, _) => CustomPaint(
                  size: Size(widget.height, widget.height),
                  painter: _Perspective25DOrbPainter(
                    tier: widget.tier,
                    angle: _fallbackCtrl.value * math.pi * 2 + _yaw,
                    pitch: _pitch,
                    scale: widget.breathScale * _zoom,
                    isRelicPedestal: widget.isRelicPedestal,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Interactive drag-to-orbit 2.5D perspective-projected fallback orb.
class _Perspective25DOrbPainter extends CustomPainter {
  const _Perspective25DOrbPainter({
    required this.tier,
    required this.angle,
    required this.pitch,
    required this.scale,
    required this.isRelicPedestal,
  });

  final OrbTierSpec tier;
  final double angle;
  final double pitch;
  final double scale;
  final bool isRelicPedestal;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final baseR = math.min(size.width, size.height) * 0.27 * scale.clamp(0.75, 1.35);

    // Outer ambient bloom
    final bloom = Paint()
      ..shader = RadialGradient(
        colors: [
          tier.coreColor.withValues(alpha: 0.42),
          tier.accentColor.withValues(alpha: 0.14),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: baseR * 1.9));
    canvas.drawCircle(center, baseR * 1.9, bloom);

    // Orbiting gyroscope rings
    final ringCount = math.max(tier.ringCount, isRelicPedestal ? 1 : 0);
    for (var i = 0; i < ringCount; i++) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(angle * (i.isEven ? 0.6 : -0.45) + i * 0.85 + pitch * 0.5);
      final rx = baseR * (1.32 + i * 0.24);
      final ry = rx * (0.34 + 0.12 * math.sin(angle + i));
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: rx * 2, height: ry * 2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0
          ..color = (i.isEven ? tier.accentColor : tier.coreColor).withValues(alpha: 0.78),
      );
      final dotAng = angle * (i.isEven ? 1.8 : -1.5) + i * 2.1;
      canvas.drawCircle(
        Offset(math.cos(dotAng) * rx, math.sin(dotAng) * ry),
        3.5,
        Paint()..color = Colors.white.withValues(alpha: 0.9),
      );
      canvas.restore();
    }

    // Core faceted 3D-projected polyhedron
    final coreShader = RadialGradient(
      center: const Alignment(-0.35, -0.35),
      colors: [
        Colors.white.withValues(alpha: 0.92),
        tier.coreColor,
        tier.accentColor.withValues(alpha: 0.85),
        const Color(0xFF090D1F),
      ],
      stops: const [0.0, 0.36, 0.72, 1.0],
    ).createShader(Rect.fromCircle(center: center, radius: baseR));

    final facets = isRelicPedestal ? 6 : (tier.tier <= 2 ? 6 : 8);
    final poly = Path();
    for (var i = 0; i < facets; i++) {
      final a = angle * 0.4 + i * (math.pi * 2 / facets);
      final pt = Offset(center.dx + math.cos(a) * baseR, center.dy + math.sin(a) * baseR);
      if (i == 0) {
        poly.moveTo(pt.dx, pt.dy);
      } else {
        poly.lineTo(pt.dx, pt.dy);
      }
    }
    poly.close();
    canvas.drawPath(poly, Paint()..shader = coreShader);
    canvas.drawPath(
      poly,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = Colors.white.withValues(alpha: 0.55),
    );

    // Wireframe meridian lattice lines
    final lattice = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = Colors.white.withValues(alpha: 0.25);
    for (var i = 0; i < facets; i++) {
      final a = angle * 0.4 + i * (math.pi * 2 / facets);
      final pt = Offset(center.dx + math.cos(a) * baseR, center.dy + math.sin(a) * baseR);
      canvas.drawLine(center, pt, lattice);
    }
  }

  @override
  bool shouldRepaint(covariant _Perspective25DOrbPainter old) =>
      old.angle != angle ||
      old.pitch != pitch ||
      old.scale != scale ||
      old.tier.tier != tier.tier;
}
