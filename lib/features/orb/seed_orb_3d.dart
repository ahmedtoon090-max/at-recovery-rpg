import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:three_js/three_js.dart' as three;

import '../home/domain/recovery_models.dart';

/// Bulletproof Interactive 3D Evolving Orb (`three_js` + Windows `NoToneMapping`
/// guard + interactive 2.5D depth-sorted quaternion ring fallback for Web &
/// headless `flutter test`). Supports drag-to-spin, tap pulse, and `breathScale`.
class Safe3DOrbViewport extends StatefulWidget {
  const Safe3DOrbViewport({
    super.key,
    required this.stage,
    this.height = 220,
    this.breathScale = 1.0,
    this.onTapOrb,
  });

  final OrbStageDef stage;
  final double height;
  final double breathScale;
  final VoidCallback? onTapOrb;

  @override
  State<Safe3DOrbViewport> createState() => _Safe3DOrbViewportState();
}

class _Safe3DOrbViewportState extends State<Safe3DOrbViewport>
    with SingleTickerProviderStateMixin {
  three.ThreeJS? _threeJs;
  three.Mesh? _coreMesh;
  three.Mesh? _ringMesh;
  bool _useFallback = false;
  double _rotX = 0.25;
  double _rotY = 0.0;
  double _tapPulse = 0.0;
  late final AnimationController _animCtrl;

  bool get _isHeadlessTest =>
      WidgetsBinding.instance.runtimeType.toString().contains('Test');

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();

    if (_isHeadlessTest || kIsWeb) {
      _useFallback = true;
    } else {
      _initThreeJs();
    }
  }

  void _initThreeJs() {
    try {
      _threeJs = three.ThreeJS(
        onSetupComplete: () {
          if (mounted) setState(() {});
        },
        setup: _setupScene,
        settings: three.Settings(
          enableShadowMap: false,
          clearAlpha: 0.0,
          useSourceTexture: false,
          // CRITICAL WINDOWS FIX: disable toneMapping on Windows ANGLE/D3D11
          // to prevent black-screen rendering.
          toneMapping: defaultTargetPlatform == TargetPlatform.windows
              ? three.NoToneMapping
              : three.ACESFilmicToneMapping,
        ),
      );
    } catch (_) {
      _useFallback = true;
    }
  }

  Future<void> _setupScene() async {
    final t = _threeJs;
    if (t == null) return;
    t.scene = three.Scene();
    t.camera = three.PerspectiveCamera(44, t.width / t.height, 0.1, 100);
    t.camera.position.setValues(0, 0, 4.4);

    t.scene.add(three.AmbientLight(0xffffff, 0.85));
    final key = three.DirectionalLight(0xffffff, 1.35);
    key.position.setValues(3, 4, 5);
    t.scene.add(key);

    final coreGeo = three.SphereGeometry(1.12, 28, 28);
    final coreMat = three.MeshStandardMaterial.fromMap({
      'color': widget.stage.coreColor.toARGB32() & 0x00FFFFFF,
      'emissive': widget.stage.coreColor.toARGB32() & 0x00FFFFFF,
      'emissiveIntensity': 0.38,
      'roughness': 0.22,
      'metalness': 0.32,
    });
    _coreMesh = three.Mesh(coreGeo, coreMat);
    t.scene.add(_coreMesh!);

    final ringGeo = three.TorusGeometry(1.62, 0.052, 14, 56);
    final ringMat = three.MeshStandardMaterial.fromMap({
      'color': widget.stage.ringColor.toARGB32() & 0x00FFFFFF,
      'emissive': widget.stage.ringColor.toARGB32() & 0x00FFFFFF,
      'emissiveIntensity': 0.52,
      'roughness': 0.2,
      'metalness': 0.6,
    });
    _ringMesh = three.Mesh(ringGeo, ringMat);
    _ringMesh!.rotation.x = 1.1;
    t.scene.add(_ringMesh!);

    t.addAnimationEvent((dt) {
      final scale = widget.breathScale + _tapPulse * 0.12;
      _tapPulse = math.max(0.0, _tapPulse - dt * 2.8);
      _coreMesh?.scale.setValues(scale, scale, scale);
      _coreMesh?.rotation.y += dt * 0.45;
      _coreMesh?.rotation.x = _rotX;
      _ringMesh?.rotation.z += dt * 0.65;
      _ringMesh?.rotation.y = _rotY;
    });
  }

  @override
  void didUpdateWidget(covariant Safe3DOrbViewport oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.stage.stage != widget.stage.stage && !_useFallback) {
      final coreHex = widget.stage.coreColor.toARGB32() & 0x00FFFFFF;
      final ringHex = widget.stage.ringColor.toARGB32() & 0x00FFFFFF;
      final cm = _coreMesh?.material;
      if (cm is three.MeshStandardMaterial) {
        cm.color.setFromHex32(coreHex);
        cm.emissive?.setFromHex32(coreHex);
      }
      final rm = _ringMesh?.material;
      if (rm is three.MeshStandardMaterial) {
        rm.color.setFromHex32(ringHex);
        rm.emissive?.setFromHex32(ringHex);
      }
    }
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    try {
      _threeJs?.dispose();
    } catch (_) {}
    super.dispose();
  }

  void _handleTap() {
    setState(() => _tapPulse = 1.0);
    widget.onTapOrb?.call();
    Future<void>.delayed(const Duration(milliseconds: 220), () {
      if (mounted) setState(() => _tapPulse = 0.0);
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _handleTap,
      onPanUpdate: (d) {
        setState(() {
          _rotY += d.delta.dx * 0.015;
          _rotX = (_rotX + d.delta.dy * 0.015).clamp(-1.2, 1.2);
        });
      },
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: (!_useFallback && _threeJs != null)
            ? ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: _threeJs!.build(),
              )
            : AnimatedBuilder(
                animation: _animCtrl,
                builder: (context, _) => CustomPaint(
                  painter: _SeedOrb25DPainter(
                    stage: widget.stage,
                    phase: _animCtrl.value * math.pi * 2,
                    rotX: _rotX,
                    rotY: _rotY,
                    scale: widget.breathScale + _tapPulse * 0.08,
                  ),
                ),
              ),
      ),
    );
  }
}

class _SeedOrb25DPainter extends CustomPainter {
  const _SeedOrb25DPainter({
    required this.stage,
    required this.phase,
    required this.rotX,
    required this.rotY,
    required this.scale,
  });

  final OrbStageDef stage;
  final double phase;
  final double rotX;
  final double rotY;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final baseR = math.min(size.width, size.height) * 0.29 * scale.clamp(0.75, 1.25);

    // Soft ambient stage halo
    final halo = Paint()
      ..shader = RadialGradient(
        colors: [
          stage.coreColor.withValues(alpha: 0.44),
          stage.ringColor.withValues(alpha: 0.14),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: baseR * 1.95));
    canvas.drawCircle(center, baseR * 1.95, halo);

    _drawRings(canvas, center, baseR * 1.48, backHalf: true);

    // 3D Lit Sphere with specular core
    final sphere = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.34, -0.36),
        radius: 0.92,
        colors: [
          Colors.white.withValues(alpha: 0.90),
          stage.coreColor,
          Color.lerp(stage.coreColor, const Color(0xFF0A0816), 0.74)!,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: baseR));
    canvas.drawCircle(center, baseR, sphere);

    // Fresnel rim highlight
    canvas.drawCircle(
      center,
      baseR,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..color = stage.ringColor.withValues(alpha: 0.78),
    );

    _drawRings(canvas, center, baseR * 1.48, backHalf: false);
  }

  void _drawRings(Canvas canvas, Offset center, double ringR, {required bool backHalf}) {
    final count = 18 + stage.stage * 4;
    final tilt = 0.44 + rotX * 0.32;
    for (var r = 0; r < stage.rings; r++) {
      final offsetAngle = r * 0.9;
      final radius = ringR * (1.0 + r * 0.12);
      for (var i = 0; i < count; i++) {
        final a = (i / count) * math.pi * 2 + phase * (r.isEven ? 1 : -1) + rotY + offsetAngle;
        final z = math.sin(a);
        if (backHalf && z >= 0) continue;
        if (!backHalf && z < 0) continue;
        final x = math.cos(a) * radius;
        final y = z * radius * tilt;
        canvas.drawCircle(
          center + Offset(x, y),
          backHalf ? 2.0 : 3.2,
          Paint()..color = stage.ringColor.withValues(alpha: backHalf ? 0.34 : 0.92),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SeedOrb25DPainter old) =>
      old.phase != phase ||
      old.rotX != rotX ||
      old.rotY != rotY ||
      old.scale != scale ||
      old.stage.stage != stage.stage;
}
