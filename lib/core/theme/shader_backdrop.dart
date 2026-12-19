import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Safe GLSL FragmentShader overlay with zero-crash fallback in headless tests.
class SafeShaderOverlay extends StatefulWidget {
  const SafeShaderOverlay({
    super.key,
    required this.shaderAsset,
    required this.time,
    this.colorA = const Color(0xFF10E8A0),
    this.colorB = const Color(0xFF06B6D4),
    this.fallbackColor,
  });

  final String shaderAsset;
  final double time;
  final Color colorA;
  final Color colorB;
  final Color? fallbackColor;

  @override
  State<SafeShaderOverlay> createState() => _SafeShaderOverlayState();
}

class _SafeShaderOverlayState extends State<SafeShaderOverlay> {
  ui.FragmentProgram? _program;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final p = await ui.FragmentProgram.fromAsset(widget.shaderAsset);
      if (mounted) setState(() => _program = p);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_failed || _program == null) {
      if (widget.fallbackColor == null) return const SizedBox.shrink();
      return IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              colors: [
                widget.fallbackColor!.withValues(alpha: 0.16),
                Colors.transparent,
              ],
            ),
          ),
        ),
      );
    }
    return IgnorePointer(
      child: CustomPaint(
        painter: _ShaderCanvasPainter(
          program: _program!,
          asset: widget.shaderAsset,
          time: widget.time,
          colorA: widget.colorA,
          colorB: widget.colorB,
        ),
        size: Size.infinite,
      ),
    );
  }
}

class _ShaderCanvasPainter extends CustomPainter {
  const _ShaderCanvasPainter({
    required this.program,
    required this.asset,
    required this.time,
    required this.colorA,
    required this.colorB,
  });

  final ui.FragmentProgram program;
  final String asset;
  final double time;
  final Color colorA;
  final Color colorB;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    try {
      final shader = program.fragmentShader();
      shader
        ..setFloat(0, size.width)
        ..setFloat(1, size.height)
        ..setFloat(2, time);
      if (asset.contains('aurora') || asset.contains('orb_aura')) {
        shader
          ..setFloat(3, colorA.r)
          ..setFloat(4, colorA.g)
          ..setFloat(5, colorA.b)
          ..setFloat(6, colorB.r)
          ..setFloat(7, colorB.g)
          ..setFloat(8, colorB.b);
      } else if (asset.contains('liquid_rim')) {
        shader
          ..setFloat(3, colorA.r)
          ..setFloat(4, colorA.g)
          ..setFloat(5, colorA.b);
      }
      canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
    } catch (_) {
      // Ignore uniform mismatch on constrained backends.
    }
  }

  @override
  bool shouldRepaint(covariant _ShaderCanvasPainter old) =>
      old.time != time || old.colorA != colorA || old.colorB != colorB;
}
