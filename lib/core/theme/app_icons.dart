import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Thin-stroke minimal custom vector icons for Seed v7.0 (zero Material Icons in lib/features/).
enum SeedIconType {
  orb,
  shield,
  feather,
  chart,
  lock,
  eye,
  eyeOff,
  sync,
  audioWave,
  plus,
  check,
  settings,
  play,
  pause,
  refresh,
  qr,
  copy,
  close,
  trash,
  sparkle,
  clock,
  chevronRight,
  backspace,
  fingerprint,
}

class SeedIcon extends StatelessWidget {
  const SeedIcon(
    this.type, {
    super.key,
    this.size = 20,
    this.color = const Color(0xFFF8FAFC),
    this.strokeWidth,
  });

  final SeedIconType type;
  final double size;
  final Color color;
  final double? strokeWidth;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _SeedIconPainter(
          type: type,
          color: color,
          strokeWidth: strokeWidth ?? (size * 0.082).clamp(1.4, 2.4),
        ),
      ),
    );
  }
}

class _SeedIconPainter extends CustomPainter {
  const _SeedIconPainter({
    required this.type,
    required this.color,
    required this.strokeWidth,
  });

  final SeedIconType type;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final s = math.min(size.width, size.height);
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    Offset o(double x, double y) => Offset(x * s, y * s);

    switch (type) {
      case SeedIconType.orb:
        canvas.drawCircle(o(0.5, 0.5), 0.25 * s, p);
        canvas.save();
        canvas.translate(0.5 * s, 0.5 * s);
        canvas.rotate(-0.42);
        canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: 0.78 * s, height: 0.28 * s), p);
        canvas.restore();
      case SeedIconType.shield:
        final path = Path()
          ..moveTo(0.50 * s, 0.12 * s)
          ..lineTo(0.82 * s, 0.24 * s)
          ..lineTo(0.76 * s, 0.60 * s)
          ..quadraticBezierTo(0.68 * s, 0.78 * s, 0.50 * s, 0.88 * s)
          ..quadraticBezierTo(0.32 * s, 0.78 * s, 0.24 * s, 0.60 * s)
          ..lineTo(0.18 * s, 0.24 * s)
          ..close();
        canvas.drawPath(path, p);
      case SeedIconType.feather:
        final f = Path()
          ..moveTo(0.82 * s, 0.16 * s)
          ..quadraticBezierTo(0.42 * s, 0.22 * s, 0.20 * s, 0.82 * s)
          ..quadraticBezierTo(0.62 * s, 0.68 * s, 0.82 * s, 0.16 * s);
        canvas.drawPath(f, p);
        canvas.drawLine(o(0.20, 0.82), o(0.64, 0.36), p);
      case SeedIconType.chart:
        canvas.drawLine(o(0.18, 0.80), o(0.82, 0.80), p);
        canvas.drawLine(o(0.26, 0.80), o(0.26, 0.54), p);
        canvas.drawLine(o(0.50, 0.80), o(0.50, 0.34), p);
        canvas.drawLine(o(0.74, 0.80), o(0.74, 0.20), p);
      case SeedIconType.lock:
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(0.22 * s, 0.44 * s, 0.56 * s, 0.40 * s), Radius.circular(0.08 * s)),
          p,
        );
        canvas.drawArc(Rect.fromLTWH(0.32 * s, 0.18 * s, 0.36 * s, 0.44 * s), math.pi, math.pi, false, p);
      case SeedIconType.eye:
        final e = Path()
          ..moveTo(0.12 * s, 0.50 * s)
          ..quadraticBezierTo(0.50 * s, 0.18 * s, 0.88 * s, 0.50 * s)
          ..quadraticBezierTo(0.50 * s, 0.82 * s, 0.12 * s, 0.50 * s);
        canvas.drawPath(e, p);
        canvas.drawCircle(o(0.50, 0.50), 0.10 * s, fill);
      case SeedIconType.eyeOff:
        canvas.drawLine(o(0.18, 0.18), o(0.82, 0.82), p);
        canvas.drawArc(Rect.fromCircle(center: o(0.50, 0.50), radius: 0.24 * s), 0.3, 2.3, false, p);
      case SeedIconType.sync:
        canvas.drawArc(Rect.fromCircle(center: o(0.50, 0.50), radius: 0.30 * s), -0.4, 2.4, false, p);
        canvas.drawArc(Rect.fromCircle(center: o(0.50, 0.50), radius: 0.30 * s), 2.75, 2.4, false, p);
      case SeedIconType.audioWave:
        for (final bar in [(0.20, 0.38), (0.35, 0.24), (0.50, 0.16), (0.65, 0.28), (0.80, 0.38)]) {
          canvas.drawLine(o(bar.$1, bar.$2), o(bar.$1, 1.0 - bar.$2), p);
        }
      case SeedIconType.plus:
        canvas.drawLine(o(0.50, 0.20), o(0.50, 0.80), p);
        canvas.drawLine(o(0.20, 0.50), o(0.80, 0.50), p);
      case SeedIconType.check:
        final ck = Path()
          ..moveTo(0.20 * s, 0.54 * s)
          ..lineTo(0.42 * s, 0.74 * s)
          ..lineTo(0.82 * s, 0.28 * s);
        canvas.drawPath(ck, p);
      case SeedIconType.settings:
        canvas.drawCircle(o(0.50, 0.50), 0.15 * s, p);
        canvas.drawCircle(o(0.50, 0.50), 0.30 * s, p);
        for (var i = 0; i < 6; i++) {
          final a = i * math.pi / 3;
          canvas.drawLine(
            Offset((0.50 + math.cos(a) * 0.30) * s, (0.50 + math.sin(a) * 0.30) * s),
            Offset((0.50 + math.cos(a) * 0.40) * s, (0.50 + math.sin(a) * 0.40) * s),
            p,
          );
        }
      case SeedIconType.play:
        final tri = Path()
          ..moveTo(0.32 * s, 0.22 * s)
          ..lineTo(0.78 * s, 0.50 * s)
          ..lineTo(0.32 * s, 0.78 * s)
          ..close();
        canvas.drawPath(tri, p);
      case SeedIconType.pause:
        canvas.drawLine(o(0.36, 0.24), o(0.36, 0.76), p);
        canvas.drawLine(o(0.64, 0.24), o(0.64, 0.76), p);
      case SeedIconType.refresh:
        canvas.drawArc(Rect.fromCircle(center: o(0.50, 0.50), radius: 0.30 * s), -0.5, 4.9, false, p);
        canvas.drawLine(o(0.76, 0.24), o(0.76, 0.42), p);
        canvas.drawLine(o(0.76, 0.42), o(0.58, 0.40), p);
      case SeedIconType.qr:
        canvas.drawRect(Rect.fromLTWH(0.16 * s, 0.16 * s, 0.26 * s, 0.26 * s), p);
        canvas.drawRect(Rect.fromLTWH(0.58 * s, 0.16 * s, 0.26 * s, 0.26 * s), p);
        canvas.drawRect(Rect.fromLTWH(0.16 * s, 0.58 * s, 0.26 * s, 0.26 * s), p);
        canvas.drawRect(Rect.fromLTWH(0.60 * s, 0.60 * s, 0.12 * s, 0.12 * s), fill);
        canvas.drawRect(Rect.fromLTWH(0.74 * s, 0.74 * s, 0.10 * s, 0.10 * s), fill);
      case SeedIconType.copy:
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(0.30 * s, 0.28 * s, 0.48 * s, 0.54 * s), Radius.circular(0.08 * s)), p);
        canvas.drawLine(o(0.20, 0.18), o(0.62, 0.18), p);
        canvas.drawLine(o(0.20, 0.18), o(0.20, 0.66), p);
      case SeedIconType.close:
        canvas.drawLine(o(0.24, 0.24), o(0.76, 0.76), p);
        canvas.drawLine(o(0.76, 0.24), o(0.24, 0.76), p);
      case SeedIconType.trash:
        canvas.drawLine(o(0.22, 0.28), o(0.78, 0.28), p);
        canvas.drawRect(Rect.fromLTWH(0.28 * s, 0.28 * s, 0.44 * s, 0.54 * s), p);
        canvas.drawLine(o(0.42, 0.18), o(0.58, 0.18), p);
      case SeedIconType.sparkle:
        final sp = Path()
          ..moveTo(0.50 * s, 0.12 * s)
          ..lineTo(0.60 * s, 0.40 * s)
          ..lineTo(0.88 * s, 0.50 * s)
          ..lineTo(0.60 * s, 0.60 * s)
          ..lineTo(0.50 * s, 0.88 * s)
          ..lineTo(0.40 * s, 0.60 * s)
          ..lineTo(0.12 * s, 0.50 * s)
          ..lineTo(0.40 * s, 0.40 * s)
          ..close();
        canvas.drawPath(sp, p);
      case SeedIconType.clock:
        canvas.drawCircle(o(0.50, 0.52), 0.32 * s, p);
        canvas.drawLine(o(0.50, 0.52), o(0.50, 0.34), p);
        canvas.drawLine(o(0.50, 0.52), o(0.64, 0.52), p);
      case SeedIconType.chevronRight:
        canvas.drawLine(o(0.38, 0.24), o(0.64, 0.50), p);
        canvas.drawLine(o(0.64, 0.50), o(0.38, 0.76), p);
      case SeedIconType.backspace:
        final bp = Path()
          ..moveTo(0.36 * s, 0.26 * s)
          ..lineTo(0.84 * s, 0.26 * s)
          ..lineTo(0.84 * s, 0.74 * s)
          ..lineTo(0.36 * s, 0.74 * s)
          ..lineTo(0.16 * s, 0.50 * s)
          ..close();
        canvas.drawPath(bp, p);
        canvas.drawLine(o(0.48, 0.40), o(0.68, 0.60), p);
        canvas.drawLine(o(0.68, 0.40), o(0.48, 0.60), p);
      case SeedIconType.fingerprint:
        canvas.drawArc(Rect.fromCircle(center: o(0.50, 0.52), radius: 0.32 * s), math.pi, math.pi, false, p);
        canvas.drawArc(Rect.fromCircle(center: o(0.50, 0.52), radius: 0.20 * s), math.pi, math.pi, false, p);
        canvas.drawLine(o(0.50, 0.48), o(0.50, 0.78), p);
    }
  }

  @override
  bool shouldRepaint(covariant _SeedIconPainter old) =>
      old.type != type || old.color != color || old.strokeWidth != strokeWidth;
}
