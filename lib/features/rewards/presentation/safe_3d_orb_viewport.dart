import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:three_js/three_js.dart' as three;

import '../../home/domain/quit_porn_models.dart';

/// Interactive 3D Rewiring Orb powered by `three_js` with:
/// - Explicit Windows `NoToneMapping` guard (prevents ANGLE/D3D11 black screen)
/// - Automatic fallback to an interactive 2.5D depth-sorted orbital sphere in
///   headless `flutter test` environments or unsupported GPUs.
class Safe3DOrbViewport extends StatefulWidget {
  const Safe3DOrbViewport({
    super.key,
    required this.stage,
    this.height = 240,
  });

  final OrbStageDef stage;
  final double height;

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
  late final AnimationController _fallbackCtrl;

  bool get _isHeadlessTest =>
      WidgetsBinding.instance.runtimeType.toString().contains('Test');

  @override
  void initState() {
    super.initState();
    _fallbackCtrl = AnimationController(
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
    t.camera = three.PerspectiveCamera(45, t.width / t.height, 0.1, 100);
    t.camera.position.setValues(0, 0, 4.4);

    final ambient = three.AmbientLight(0xffffff, 0.85);
    t.scene.add(ambient);

    final keyLight = three.DirectionalLight(0xffffff, 1.3);
    keyLight.position.setValues(3, 4, 5);
    t.scene.add(keyLight);

    final coreGeo = three.SphereGeometry(1.15, 28, 28);
    final coreMat = three.MeshStandardMaterial.fromMap({
      'color': widget.stage.coreColor.toARGB32() & 0x00FFFFFF,
      'emissive': widget.stage.coreColor.toARGB32() & 0x00FFFFFF,
      'emissiveIntensity': 0.35,
      'roughness': 0.25,
      'metalness': 0.35,
    });
    _coreMesh = three.Mesh(coreGeo, coreMat);
    t.scene.add(_coreMesh!);

    final ringGeo = three.TorusGeometry(1.65, 0.055, 14, 56);
    final ringMat = three.MeshStandardMaterial.fromMap({
      'color': widget.stage.ringColor.toARGB32() & 0x00FFFFFF,
      'emissive': widget.stage.ringColor.toARGB32() & 0x00FFFFFF,
      'emissiveIntensity': 0.5,
      'roughness': 0.2,
      'metalness': 0.6,
    });
    _ringMesh = three.Mesh(ringGeo, ringMat);
    _ringMesh!.rotation.x = 1.1;
    t.scene.add(_ringMesh!);

    t.addAnimationEvent((dt) {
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
      final coreColor = widget.stage.coreColor.toARGB32() & 0x00FFFFFF;
      final ringColor = widget.stage.ringColor.toARGB32() & 0x00FFFFFF;
      final cm = _coreMesh?.material;
      if (cm is three.MeshStandardMaterial) {
        cm.color.setFromHex32(coreColor);
        cm.emissive?.setFromHex32(coreColor);
      }
      final rm = _ringMesh?.material;
      if (rm is three.MeshStandardMaterial) {
        rm.color.setFromHex32(ringColor);
        rm.emissive?.setFromHex32(ringColor);
      }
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
      onPanUpdate: (details) {
        setState(() {
          _rotY += details.delta.dx * 0.014;
          _rotX = (_rotX + details.delta.dy * 0.014).clamp(-1.2, 1.2);
        });
      },
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: (!_useFallback && _threeJs != null)
            ? ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: _threeJs!.build(),
              )
            : AnimatedBuilder(
                animation: _fallbackCtrl,
                builder: (context, _) => CustomPaint(
                  painter: _Orb25DPainter(
                    stage: widget.stage,
                    phase: _fallbackCtrl.value * math.pi * 2,
                    rotX: _rotX,
                    rotY: _rotY,
                  ),
                ),
              ),
      ),
    );
  }
}

class _Orb25DPainter extends CustomPainter {
  const _Orb25DPainter({
    required this.stage,
    required this.phase,
    required this.rotX,
    required this.rotY,
  });

  final OrbStageDef stage;
  final double phase;
  final double rotX;
  final double rotY;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) * 0.30;

    // Ambient halo
    final haloPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          stage.coreColor.withValues(alpha: 0.42),
          stage.ringColor.withValues(alpha: 0.14),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius * 1.9));
    canvas.drawCircle(center, radius * 1.9, haloPaint);

    // Back orbital ring particles
    _drawRingParticles(canvas, center, radius * 1.48, backHalf: true);

    // 3D Lit Sphere
    final spherePaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.32, -0.35),
        radius: 0.92,
        colors: [
          Colors.white.withValues(alpha: 0.85),
          stage.coreColor,
          Color.lerp(stage.coreColor, const Color(0xFF0A0816), 0.72)!,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, spherePaint);

    // Rim specular highlight
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..color = stage.ringColor.withValues(alpha: 0.75),
    );

    // Front orbital ring particles
    _drawRingParticles(canvas, center, radius * 1.48, backHalf: false);
  }

  void _drawRingParticles(
    Canvas canvas,
    Offset center,
    double ringR, {
    required bool backHalf,
  }) {
    final count = 18 + stage.stage * 4;
    final tilt = 0.45 + rotX * 0.35;
    for (var i = 0; i < count; i++) {
      final a = (i / count) * math.pi * 2 + phase + rotY;
      final z = math.sin(a);
      if (backHalf && z >= 0) continue;
      if (!backHalf && z < 0) continue;
      final x = math.cos(a) * ringR;
      final y = z * ringR * tilt;
      final p = Paint()
        ..color = stage.ringColor.withValues(alpha: backHalf ? 0.38 : 0.92);
      canvas.drawCircle(center + Offset(x, y), backHalf ? 2.2 : 3.4, p);
    }
  }

  @override
  bool shouldRepaint(covariant _Orb25DPainter old) =>
      old.phase != phase ||
      old.rotX != rotX ||
      old.rotY != rotY ||
      old.stage.stage != stage.stage;
}
