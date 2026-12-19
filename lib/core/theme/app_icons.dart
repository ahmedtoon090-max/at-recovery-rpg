import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'v10_theme.dart';

/// Custom crisp adaptive icons for v10.0 — ZERO Material `Icons.*` in `lib/features/`.
/// Adapts stroke cap/join between crisp pixel-grid (Retro RPG) and thin-stroke
/// vector (Solo Leveling & Seed Obsidian).
enum AppIconType {
  home,
  progress,
  journal,
  toolkit,
  orb,
  shield,
  sword,
  flame,
  wind,
  warning,
  check,
  coin,
  sparkle,
  palette,
  eyeOff,
  eyeOn,
  lock,
  fingerprint,
  backspace,
  timer,
  calendar,
  edit,
  trash,
  copy,
  sync,
  qr,
  book,
  audio,
  play,
  pause,
  chevronRight,
  close,
  potion,
  brain,
}

class AppIcon extends ConsumerWidget {
  const AppIcon(
    this.type, {
    super.key,
    this.size = 19,
    this.color,
  });

  final AppIconType type;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette p = ref.watch<AppPalette>(appPaletteProvider);
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _AppIconPainter(
          type: type,
          color: color ?? p.textPrimary,
          isRetro: p.isRetro,
        ),
      ),
    );
  }
}

class _AppIconPainter extends CustomPainter {
  const _AppIconPainter({
    required this.type,
    required this.color,
    required this.isRetro,
  });

  final AppIconType type;
  final Color color;
  final bool isRetro;

  @override
  void paint(Canvas canvas, Size size) {
    final s = math.min(size.width, size.height);
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = (s * (isRetro ? 0.115 : 0.09)).clamp(1.5, 2.6)
      ..strokeCap = isRetro ? StrokeCap.square : StrokeCap.round
      ..strokeJoin = isRetro ? StrokeJoin.miter : StrokeJoin.round;
    final fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    Offset o(double x, double y) => Offset(x * s, y * s);

    switch (type) {
      case AppIconType.home:
        final path = Path()
          ..moveTo(0.16 * s, 0.46 * s)
          ..lineTo(0.50 * s, 0.16 * s)
          ..lineTo(0.84 * s, 0.46 * s)
          ..lineTo(0.84 * s, 0.84 * s)
          ..lineTo(0.16 * s, 0.84 * s)
          ..close();
        canvas.drawPath(path, p);
      case AppIconType.progress:
        canvas.drawLine(o(0.18, 0.82), o(0.84, 0.82), p);
        canvas.drawLine(o(0.28, 0.82), o(0.28, 0.56), p);
        canvas.drawLine(o(0.50, 0.82), o(0.50, 0.36), p);
        canvas.drawLine(o(0.72, 0.82), o(0.72, 0.22), p);
      case AppIconType.journal:
        canvas.drawRect(Rect.fromLTWH(0.22 * s, 0.16 * s, 0.56 * s, 0.68 * s), p);
        canvas.drawLine(o(0.34, 0.36), o(0.66, 0.36), p);
        canvas.drawLine(o(0.34, 0.54), o(0.66, 0.54), p);
        canvas.drawLine(o(0.34, 0.70), o(0.54, 0.70), p);
      case AppIconType.toolkit:
        canvas.drawRect(Rect.fromLTWH(0.16 * s, 0.16 * s, 0.28 * s, 0.28 * s), p);
        canvas.drawRect(Rect.fromLTWH(0.56 * s, 0.16 * s, 0.28 * s, 0.28 * s), p);
        canvas.drawRect(Rect.fromLTWH(0.16 * s, 0.56 * s, 0.28 * s, 0.28 * s), p);
        canvas.drawRect(Rect.fromLTWH(0.56 * s, 0.56 * s, 0.28 * s, 0.28 * s), p);
      case AppIconType.orb:
        canvas.drawCircle(o(0.50, 0.50), 0.28 * s, p);
        canvas.drawOval(Rect.fromCenter(center: o(0.50, 0.50), width: 0.82 * s, height: 0.30 * s), p);
      case AppIconType.shield:
        final sp = Path()
          ..moveTo(0.50 * s, 0.14 * s)
          ..lineTo(0.82 * s, 0.26 * s)
          ..lineTo(0.78 * s, 0.58 * s)
          ..lineTo(0.50 * s, 0.86 * s)
          ..lineTo(0.22 * s, 0.58 * s)
          ..lineTo(0.18 * s, 0.26 * s)
          ..close();
        canvas.drawPath(sp, p);
      case AppIconType.sword:
        canvas.drawLine(o(0.20, 0.80), o(0.80, 0.20), p);
        canvas.drawLine(o(0.28, 0.56), o(0.44, 0.72), p);
      case AppIconType.flame:
        final fp = Path()
          ..moveTo(0.50 * s, 0.14 * s)
          ..quadraticBezierTo(0.82 * s, 0.44 * s, 0.74 * s, 0.72 * s)
          ..quadraticBezierTo(0.66 * s, 0.86 * s, 0.50 * s, 0.86 * s)
          ..quadraticBezierTo(0.34 * s, 0.86 * s, 0.26 * s, 0.72 * s)
          ..quadraticBezierTo(0.18 * s, 0.46 * s, 0.50 * s, 0.14 * s)
          ..close();
        canvas.drawPath(fp, p);
      case AppIconType.wind:
        canvas.drawLine(o(0.16, 0.34), o(0.72, 0.34), p);
        canvas.drawLine(o(0.22, 0.52), o(0.84, 0.52), p);
        canvas.drawLine(o(0.16, 0.70), o(0.62, 0.70), p);
      case AppIconType.warning:
        final wp = Path()
          ..moveTo(0.50 * s, 0.16 * s)
          ..lineTo(0.86 * s, 0.82 * s)
          ..lineTo(0.14 * s, 0.82 * s)
          ..close();
        canvas.drawPath(wp, p);
        canvas.drawLine(o(0.50, 0.42), o(0.50, 0.62), p);
        canvas.drawCircle(o(0.50, 0.72), 0.04 * s, fill);
      case AppIconType.check:
        final cp = Path()
          ..moveTo(0.20 * s, 0.52 * s)
          ..lineTo(0.42 * s, 0.74 * s)
          ..lineTo(0.82 * s, 0.28 * s);
        canvas.drawPath(cp, p);
      case AppIconType.coin:
        canvas.drawCircle(o(0.50, 0.50), 0.32 * s, p);
        canvas.drawLine(o(0.50, 0.34), o(0.50, 0.66), p);
      case AppIconType.sparkle:
        canvas.drawLine(o(0.50, 0.14), o(0.50, 0.86), p);
        canvas.drawLine(o(0.14, 0.50), o(0.86, 0.50), p);
        canvas.drawLine(o(0.28, 0.28), o(0.72, 0.72), p);
        canvas.drawLine(o(0.72, 0.28), o(0.28, 0.72), p);
      case AppIconType.palette:
        canvas.drawCircle(o(0.50, 0.50), 0.34 * s, p);
        canvas.drawCircle(o(0.38, 0.40), 0.05 * s, fill);
        canvas.drawCircle(o(0.60, 0.38), 0.05 * s, fill);
        canvas.drawCircle(o(0.62, 0.58), 0.05 * s, fill);
      case AppIconType.eyeOff:
        canvas.drawLine(o(0.16, 0.84), o(0.84, 0.16), p);
        canvas.drawArc(Rect.fromCircle(center: o(0.50, 0.50), radius: 0.28 * s), 0.2, 2.6, false, p);
      case AppIconType.eyeOn:
        final ep = Path()
          ..moveTo(0.14 * s, 0.50 * s)
          ..quadraticBezierTo(0.50 * s, 0.18 * s, 0.86 * s, 0.50 * s)
          ..quadraticBezierTo(0.50 * s, 0.82 * s, 0.14 * s, 0.50 * s)
          ..close();
        canvas.drawPath(ep, p);
        canvas.drawCircle(o(0.50, 0.50), 0.10 * s, fill);
      case AppIconType.lock:
        canvas.drawRect(Rect.fromLTWH(0.22 * s, 0.46 * s, 0.56 * s, 0.38 * s), p);
        canvas.drawArc(Rect.fromLTWH(0.32 * s, 0.18 * s, 0.36 * s, 0.36 * s), math.pi, math.pi, false, p);
      case AppIconType.fingerprint:
        canvas.drawArc(Rect.fromCircle(center: o(0.50, 0.52), radius: 0.32 * s), math.pi, math.pi, false, p);
        canvas.drawArc(Rect.fromCircle(center: o(0.50, 0.52), radius: 0.20 * s), math.pi, math.pi, false, p);
        canvas.drawLine(o(0.50, 0.48), o(0.50, 0.78), p);
      case AppIconType.backspace:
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
      case AppIconType.timer:
        canvas.drawCircle(o(0.50, 0.54), 0.32 * s, p);
        canvas.drawLine(o(0.40, 0.14), o(0.60, 0.14), p);
        canvas.drawLine(o(0.50, 0.54), o(0.50, 0.34), p);
        canvas.drawLine(o(0.50, 0.54), o(0.66, 0.54), p);
      case AppIconType.calendar:
        canvas.drawRect(Rect.fromLTWH(0.16 * s, 0.24 * s, 0.68 * s, 0.60 * s), p);
        canvas.drawLine(o(0.16, 0.42), o(0.84, 0.42), p);
        canvas.drawLine(o(0.34, 0.14), o(0.34, 0.30), p);
        canvas.drawLine(o(0.66, 0.14), o(0.66, 0.30), p);
      case AppIconType.edit:
        canvas.drawLine(o(0.22, 0.78), o(0.76, 0.24), p);
        canvas.drawLine(o(0.62, 0.18), o(0.82, 0.38), p);
        canvas.drawLine(o(0.18, 0.82), o(0.34, 0.82), p);
      case AppIconType.trash:
        canvas.drawLine(o(0.20, 0.26), o(0.80, 0.26), p);
        canvas.drawRect(Rect.fromLTWH(0.28 * s, 0.26 * s, 0.44 * s, 0.58 * s), p);
        canvas.drawLine(o(0.42, 0.40), o(0.42, 0.70), p);
        canvas.drawLine(o(0.58, 0.40), o(0.58, 0.70), p);
      case AppIconType.copy:
        canvas.drawRect(Rect.fromLTWH(0.32 * s, 0.32 * s, 0.50 * s, 0.50 * s), p);
        canvas.drawLine(o(0.18, 0.68), o(0.18, 0.18), p);
        canvas.drawLine(o(0.18, 0.18), o(0.68, 0.18), p);
      case AppIconType.sync:
        canvas.drawArc(Rect.fromCircle(center: o(0.50, 0.50), radius: 0.30 * s), -0.4, 2.6, false, p);
        canvas.drawArc(Rect.fromCircle(center: o(0.50, 0.50), radius: 0.30 * s), 2.7, 2.6, false, p);
      case AppIconType.qr:
        canvas.drawRect(Rect.fromLTWH(0.16 * s, 0.16 * s, 0.26 * s, 0.26 * s), p);
        canvas.drawRect(Rect.fromLTWH(0.58 * s, 0.16 * s, 0.26 * s, 0.26 * s), p);
        canvas.drawRect(Rect.fromLTWH(0.16 * s, 0.58 * s, 0.26 * s, 0.26 * s), p);
        canvas.drawRect(Rect.fromLTWH(0.60 * s, 0.60 * s, 0.22 * s, 0.22 * s), fill);
      case AppIconType.book:
        canvas.drawRect(Rect.fromLTWH(0.18 * s, 0.18 * s, 0.64 * s, 0.64 * s), p);
        canvas.drawLine(o(0.50, 0.18), o(0.50, 0.82), p);
      case AppIconType.audio:
        canvas.drawLine(o(0.22, 0.42), o(0.22, 0.58), p);
        canvas.drawLine(o(0.40, 0.26), o(0.40, 0.74), p);
        canvas.drawLine(o(0.58, 0.34), o(0.58, 0.66), p);
        canvas.drawLine(o(0.76, 0.44), o(0.76, 0.56), p);
      case AppIconType.play:
        final pp = Path()
          ..moveTo(0.30 * s, 0.20 * s)
          ..lineTo(0.78 * s, 0.50 * s)
          ..lineTo(0.30 * s, 0.80 * s)
          ..close();
        canvas.drawPath(pp, fill);
      case AppIconType.pause:
        canvas.drawRect(Rect.fromLTWH(0.26 * s, 0.22 * s, 0.16 * s, 0.56 * s), fill);
        canvas.drawRect(Rect.fromLTWH(0.58 * s, 0.22 * s, 0.16 * s, 0.56 * s), fill);
      case AppIconType.chevronRight:
        final cr = Path()
          ..moveTo(0.38 * s, 0.24 * s)
          ..lineTo(0.66 * s, 0.50 * s)
          ..lineTo(0.38 * s, 0.76 * s);
        canvas.drawPath(cr, p);
      case AppIconType.close:
        canvas.drawLine(o(0.24, 0.24), o(0.76, 0.76), p);
        canvas.drawLine(o(0.76, 0.24), o(0.24, 0.76), p);
      case AppIconType.potion:
        canvas.drawRect(Rect.fromLTWH(0.40 * s, 0.16 * s, 0.20 * s, 0.16 * s), p);
        canvas.drawCircle(o(0.50, 0.60), 0.26 * s, p);
        canvas.drawLine(o(0.30, 0.60), o(0.70, 0.60), p);
      case AppIconType.brain:
        canvas.drawCircle(o(0.38, 0.48), 0.20 * s, p);
        canvas.drawCircle(o(0.62, 0.48), 0.20 * s, p);
        canvas.drawLine(o(0.50, 0.28), o(0.50, 0.74), p);
    }
  }

  @override
  bool shouldRepaint(covariant _AppIconPainter old) =>
      old.type != type || old.color != color || old.isRetro != isRetro;
}
