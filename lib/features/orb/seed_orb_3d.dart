import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:three_js/three_js.dart' as three;

import 'orb_stages.dart';

/// Bulletproof Seed-style interactive 3D Evolving Orb.
///
/// Primary engine: `three_js` (`^0.3.1`) with Windows ANGLE/D3D11 safety
/// (`toneMapping: three.NoToneMapping`, no `RGBELoader`).
/// High-craft fail-safe: Pure-Flutter 3D Raymarched GLSL plasma sphere
/// (`assets/shaders/seed_orb.frag`) sandwiched between real 3D depth-sorted
/// back & front orbital rings and stardust particles (protects headless tests
/// and constrained GPUs with zero black screens).
class Safe3DOrbViewport extends StatefulWidget {
  const Safe3DOrbViewport({
    super.key,
    required this.stage,
    this.size = 250,
    this.breathScale = 1.0,
    this.onTapOrb,
    this.useNativeThreeJs = true,
  });

  final SeedOrbStage stage;
  final double size;
  final double breathScale;
  final VoidCallback? onTapOrb;
  final bool useNativeThreeJs;

  @override
  State<Safe3DOrbViewport> createState() => _Safe3DOrbViewportState();
}

class _Safe3DOrbViewportState extends State<Safe3DOrbViewport>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ticker;
  ui.FragmentProgram? _orbShader;
  three.ThreeJS? _threeJs;
  bool _threeReady = false;
  bool _threeFailed = false;

  double _yaw = 0.0;
  double _pitch = 0.25;
  double _velYaw = 0.0;
  double _velPitch = 0.0;
  double _tapRipple = 0.0;

  bool get _isTestEnv =>
      WidgetsBinding.instance.runtimeType.toString().contains('Test');

  bool get _canUseThree =>
      widget.useNativeThreeJs && !_isTestEnv && !_threeFailed;

  @override
  void initState() {
    super.initState();
    _ticker = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 16),
    )..addListener(_onFrame);
    if (!_isTestEnv) {
      _ticker.repeat();
    }
    _loadShader();
    if (_canUseThree) {
      _initThree();
    }
  }

  Future<void> _loadShader() async {
    try {
      final p = await ui.FragmentProgram.fromAsset('assets/shaders/seed_orb.frag');
      if (mounted) setState(() => _orbShader = p);
    } catch (_) {
      // Graceful Canvas fallback if shader fails on a constrained host.
    }
  }

  void _onFrame() {
    _yaw += _velYaw;
    _pitch = (_pitch + _velPitch).clamp(-1.1, 1.1);
    _velYaw *= 0.94;
    _velPitch *= 0.94;
    if (_tapRipple > 0.001) {
      _tapRipple = (_tapRipple - 0.032).clamp(0.0, 1.0);
    }
  }

  void _initThree() {
    try {
      // CRITICAL WINDOWS GUARD: Always keep NoToneMapping on Windows ANGLE/D3D11.
      final settings = three.Settings(
        alpha: true,
        antialias: !kIsWeb,
        clearColor: 0x07090F,
        clearAlpha: 0.0,
        toneMapping: three.NoToneMapping,
        enableShadowMap: false,
      );
      _threeJs = three.ThreeJS(
        settings: settings,
        size: Size(widget.size, widget.size),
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
      t.camera = three.PerspectiveCamera(42, 1.0, 0.1, 100);
      t.camera.position.setValues(0, 0.25, 5.2);
      t.camera.lookAt(t.scene.position);

      final coreHex = widget.stage.coreColor.toARGB32() & 0xFFFFFF;
      final auraHex = widget.stage.auraColor.toARGB32() & 0xFFFFFF;

      t.scene.add(three.AmbientLight(0xffffff, 0.55));
      final keyLight = three.DirectionalLight(coreHex, 2.0);
      keyLight.position.setValues(3, 4, 5);
      t.scene.add(keyLight);
      final rimLight = three.PointLight(auraHex, 2.4, 24);
      rimLight.position.setValues(-3, -2, 3);
      t.scene.add(rimLight);

      final group = three.Group();

      // Smooth glowing core sphere
      final core = three.Mesh(
        three.SphereGeometry(1.08, 36, 36),
        three.MeshStandardMaterial.fromMap({
          'color': coreHex,
          'emissive': coreHex,
          'emissiveIntensity': 0.42,
          'roughness': 0.20,
          'metalness': 0.35,
        }),
      );
      group.add(core);

      // Translucent Fresnel-like outer energy shell
      final shell = three.Mesh(
        three.SphereGeometry(1.24, 32, 32),
        three.MeshStandardMaterial.fromMap({
          'color': auraHex,
          'emissive': auraHex,
          'emissiveIntensity': 0.35,
          'transparent': true,
          'opacity': 0.28,
          'roughness': 0.10,
          'metalness': 0.65,
        }),
      );
      group.add(shell);

      // 1-3 angled rotating 3D torus rings
      final rings = <three.Mesh>[];
      for (var i = 0; i < widget.stage.ringCount; i++) {
        final ring = three.Mesh(
          three.TorusGeometry(1.56 + i * 0.24, 0.026, 12, 56),
          three.MeshStandardMaterial.fromMap({
            'color': i.isEven ? auraHex : coreHex,
            'emissive': i.isEven ? auraHex : coreHex,
            'emissiveIntensity': 0.55,
            'roughness': 0.15,
            'metalness': 0.80,
          }),
        );
        ring.rotation.x = 1.05 + i * 0.55;
        ring.rotation.y = i * 0.7;
        rings.add(ring);
        group.add(ring);
      }

      t.scene.add(group);

      t.addAnimationEvent((dt) {
        final step = dt.clamp(0.0, 0.05);
        _yaw += step * 0.42;
        group.rotation.y = _yaw;
        group.rotation.x = _pitch;
        final sc = widget.breathScale * (1.0 + _tapRipple * 0.08);
        group.scale.setValues(sc, sc, sc);
        for (var i = 0; i < rings.length; i++) {
          rings[i].rotation.z += step * (i.isEven ? 0.65 : -0.5);
        }
      });
    } catch (_) {
      if (mounted) setState(() => _threeFailed = true);
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    try {
      _threeJs?.dispose();
    } catch (_) {}
    super.dispose();
  }

  void _handleTap() {
    HapticFeedback.lightImpact();
    setState(() => _tapRipple = 1.0);
    widget.onTapOrb?.call();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    return GestureDetector(
      onTap: _handleTap,
      onPanUpdate: (d) {
        setState(() {
          _velYaw = d.delta.dx * 0.014;
          _velPitch = d.delta.dy * 0.011;
          _yaw += _velYaw;
          _pitch = (_pitch + _velPitch).clamp(-1.1, 1.1);
        });
      },
      child: SizedBox(
        width: s,
        height: s,
        child: AnimatedBuilder(
          animation: _ticker,
          builder: (_, _) {
            final t = _ticker.value * math.pi * 2;
            final pulse = widget.breathScale * (1.0 + _tapRipple * 0.075);

            return Stack(
              alignment: Alignment.center,
              children: [
                // Ambient radial glow behind the 3D orb
                Container(
                  width: s * 0.96,
                  height: s * 0.96,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        widget.stage.auraColor.withValues(alpha: 0.28 + _tapRipple * 0.16),
                        widget.stage.coreColor.withValues(alpha: 0.10),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
                if (_canUseThree && _threeReady && _threeJs != null)
                  SizedBox(width: s, height: s, child: _threeJs!.build())
                else ...[
                  // Back-half of 3D depth-sorted orbital rings & stardust
                  CustomPaint(
                    size: Size(s, s),
                    painter: _OrbitalRings3DPainter(
                      stage: widget.stage,
                      time: t,
                      yaw: _yaw,
                      pitch: _pitch,
                      pulse: pulse,
                      drawFrontHalf: false,
                    ),
                  ),
                  // True 3D Raymarched Plasma Sphere (GLSL shader or gradient fallback)
                  CustomPaint(
                    size: Size(s, s),
                    painter: _RaymarchedOrbPainter(
                      program: _orbShader,
                      stage: widget.stage,
                      time: t,
                      yaw: _yaw,
                      pitch: _pitch,
                      pulse: pulse,
                    ),
                  ),
                  // Front-half of 3D depth-sorted orbital rings & stardust
                  CustomPaint(
                    size: Size(s, s),
                    painter: _OrbitalRings3DPainter(
                      stage: widget.stage,
                      time: t,
                      yaw: _yaw,
                      pitch: _pitch,
                      pulse: pulse,
                      drawFrontHalf: true,
                    ),
                  ),
                ],
                // Tap ripple wave
                if (_tapRipple > 0.02)
                  IgnorePointer(
                    child: Container(
                      width: s * (0.58 + (1.0 - _tapRipple) * 0.36),
                      height: s * (0.58 + (1.0 - _tapRipple) * 0.36),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: widget.stage.coreColor.withValues(alpha: _tapRipple * 0.55),
                          width: 2.0,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _RaymarchedOrbPainter extends CustomPainter {
  const _RaymarchedOrbPainter({
    required this.program,
    required this.stage,
    required this.time,
    required this.yaw,
    required this.pitch,
    required this.pulse,
  });

  final ui.FragmentProgram? program;
  final SeedOrbStage stage;
  final double time;
  final double yaw;
  final double pitch;
  final double pulse;

  @override
  void paint(Canvas canvas, Size size) {
    if (program != null) {
      try {
        final shader = program!.fragmentShader()
          ..setFloat(0, size.width)
          ..setFloat(1, size.height)
          ..setFloat(2, time)
          ..setFloat(3, yaw)
          ..setFloat(4, pitch)
          ..setFloat(5, pulse)
          ..setFloat(6, stage.coreColor.r)
          ..setFloat(7, stage.coreColor.g)
          ..setFloat(8, stage.coreColor.b)
          ..setFloat(9, stage.auraColor.r)
          ..setFloat(10, stage.auraColor.g)
          ..setFloat(11, stage.auraColor.b);
        canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
        return;
      } catch (_) {
        // Fall through to luminous Canvas sphere.
      }
    }

    final center = Offset(size.width / 2, size.height / 2);
    final r = math.min(size.width, size.height) * 0.33 * pulse;
    final spherePaint = Paint()
      ..shader = RadialGradient(
        center: Alignment(
          -0.32 + math.sin(yaw) * 0.14,
          -0.34 + math.sin(pitch) * 0.12,
        ),
        colors: [
          Colors.white.withValues(alpha: 0.92),
          stage.coreColor,
          stage.auraColor.withValues(alpha: 0.85),
          const Color(0xFF0A0D18),
        ],
        stops: const [0.0, 0.32, 0.72, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: r));
    canvas.drawCircle(center, r, spherePaint);
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = Colors.white.withValues(alpha: 0.32),
    );
  }

  @override
  bool shouldRepaint(covariant _RaymarchedOrbPainter old) =>
      old.time != time ||
      old.yaw != yaw ||
      old.pitch != pitch ||
      old.pulse != pulse ||
      old.stage.stageNumber != stage.stageNumber ||
      old.program != program;
}

class _OrbitalRings3DPainter extends CustomPainter {
  const _OrbitalRings3DPainter({
    required this.stage,
    required this.time,
    required this.yaw,
    required this.pitch,
    required this.pulse,
    required this.drawFrontHalf,
  });

  final SeedOrbStage stage;
  final double time;
  final double yaw;
  final double pitch;
  final double pulse;
  final bool drawFrontHalf;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final baseR = math.min(size.width, size.height) * 0.36 * pulse;

    // 3D depth-sorted orbital rings
    for (var ringIdx = 0; ringIdx < stage.ringCount; ringIdx++) {
      final rad = baseR * (1.20 + ringIdx * 0.14);
      final tiltX = 0.65 + ringIdx * 0.42 + pitch * 0.55;
      final tiltZ = ringIdx * 0.85 + yaw * 0.35;
      final color = ringIdx.isEven ? stage.coreColor : stage.auraColor;

      const steps = 64;
      Offset? prev;
      for (var i = 0; i <= steps; i++) {
        final a = (i / steps) * math.pi * 2 + time * (ringIdx.isEven ? 0.4 : -0.32);
        var x = math.cos(a) * rad;
        var y = math.sin(a) * rad;
        var z = 0.0;

        // Rotate X
        final y1 = y * math.cos(tiltX) - z * math.sin(tiltX);
        final z1 = y * math.sin(tiltX) + z * math.cos(tiltX);
        y = y1;
        z = z1;

        // Rotate Z
        final x2 = x * math.cos(tiltZ) - y * math.sin(tiltZ);
        final y2 = x * math.sin(tiltZ) + y * math.cos(tiltZ);
        x = x2;
        y = y2;

        final isFront = z >= 0;
        final pt = Offset(c.dx + x, c.dy + y);
        if (prev != null && isFront == drawFrontHalf) {
          final depthAlpha = (0.35 + (z / (rad * 2.0) + 0.5) * 0.55).clamp(0.18, 0.88);
          canvas.drawLine(
            prev,
            pt,
            Paint()
              ..color = color.withValues(alpha: depthAlpha)
              ..strokeWidth = isFront ? 1.8 : 1.1
              ..strokeCap = StrokeCap.round,
          );
        }
        prev = pt;
      }
    }

    // Orbiting 3D stardust particles
    final count = stage.particleCount;
    for (var i = 0; i < count; i++) {
      final phase = i * 2.39996 + time * (0.25 + (i % 5) * 0.07) + yaw * 0.5;
      final lat = math.sin(i * 1.17 + pitch * 0.4) * 0.9;
      final orbitR = baseR * (1.16 + (i % 7) * 0.05);
      final x = math.cos(phase) * math.cos(lat) * orbitR;
      final y = math.sin(lat) * orbitR * 0.85;
      final z = math.sin(phase) * math.cos(lat) * orbitR;
      final isFront = z >= 0;
      if (isFront != drawFrontHalf) continue;
      final dotR = isFront ? (1.4 + (i % 3) * 0.6) : 1.0;
      final col = i.isEven ? stage.coreColor : Colors.white;
      canvas.drawCircle(
        Offset(c.dx + x, c.dy + y),
        dotR,
        Paint()..color = col.withValues(alpha: isFront ? 0.78 : 0.30),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _OrbitalRings3DPainter old) =>
      old.time != time ||
      old.yaw != yaw ||
      old.pitch != pitch ||
      old.pulse != pulse ||
      old.stage.stageNumber != stage.stageNumber;
}
