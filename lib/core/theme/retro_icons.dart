import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Custom crisp vector/pixel icons for v9.0 — ZERO Material `Icons.*` in `lib/features/`.
enum RetroIconType {
  homeCastle,
  swordSos,
  relapseFlag,
  journalScroll,
  chestRewards,
  shield,
  heart,
  coin,
  sparkle,
  orb3d,
  palette,
  eyeOff,
  eyeOn,
  lock,
  sync,
  qr,
  copy,
  check,
  plus,
  trash,
  clock,
  play,
  pause,
  refresh,
  close,
  bolt,
  wave,
  brain,
  backspace,
  fingerprint,
  home,
  sword,
  warning,
  scroll,
  chest,
  flame,
  wind,
  timer,
  calendar,
  edit,
  potion,
  eye,
}

class RetroIcon extends StatelessWidget {
  const RetroIcon(
    this.type, {
    super.key,
    this.size = 18,
    this.color = const Color(0xFF1F1633),
  });

  final RetroIconType type;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _RetroIconPainter(type: type, color: color)),
    );
  }
}

class _RetroIconPainter extends CustomPainter {
  const _RetroIconPainter({required this.type, required this.color});
  final RetroIconType type;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = math.min(size.width, size.height);
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = (s * 0.11).clamp(1.6, 2.8)
      ..strokeCap = StrokeCap.square
      ..strokeJoin = StrokeJoin.miter;
    final fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    Offset o(double x, double y) => Offset(x * s, y * s);

    switch (type) {
      case RetroIconType.homeCastle:
        final path = Path()
          ..moveTo(0.16 * s, 0.86 * s)
          ..lineTo(0.16 * s, 0.36 * s)
          ..lineTo(0.32 * s, 0.36 * s)
          ..lineTo(0.32 * s, 0.48 * s)
          ..lineTo(0.44 * s, 0.48 * s)
          ..lineTo(0.44 * s, 0.24 * s)
          ..lineTo(0.50 * s, 0.14 * s)
          ..lineTo(0.56 * s, 0.24 * s)
          ..lineTo(0.56 * s, 0.48 * s)
          ..lineTo(0.68 * s, 0.48 * s)
          ..lineTo(0.68 * s, 0.36 * s)
          ..lineTo(0.84 * s, 0.36 * s)
          ..lineTo(0.84 * s, 0.86 * s)
          ..close();
        canvas.drawPath(path, p);
      case RetroIconType.swordSos:
        canvas.drawLine(o(0.20, 0.80), o(0.80, 0.20), p);
        canvas.drawLine(o(0.24, 0.56), o(0.44, 0.76), p);
        canvas.drawLine(o(0.64, 0.20), o(0.80, 0.20), p);
        canvas.drawLine(o(0.80, 0.20), o(0.80, 0.36), p);
      case RetroIconType.relapseFlag:
        canvas.drawLine(o(0.26, 0.16), o(0.26, 0.86), p);
        final fl = Path()
          ..moveTo(0.26 * s, 0.20 * s)
          ..lineTo(0.80 * s, 0.34 * s)
          ..lineTo(0.26 * s, 0.52 * s)
          ..close();
        canvas.drawPath(fl, p);
      case RetroIconType.journalScroll:
        canvas.drawRect(Rect.fromLTWH(0.20 * s, 0.16 * s, 0.60 * s, 0.68 * s), p);
        canvas.drawLine(o(0.32, 0.36), o(0.68, 0.36), p);
        canvas.drawLine(o(0.32, 0.52), o(0.68, 0.52), p);
        canvas.drawLine(o(0.32, 0.68), o(0.56, 0.68), p);
      case RetroIconType.chestRewards:
        canvas.drawRect(Rect.fromLTWH(0.16 * s, 0.28 * s, 0.68 * s, 0.52 * s), p);
        canvas.drawLine(o(0.16, 0.48), o(0.84, 0.48), p);
        canvas.drawRect(Rect.fromCenter(center: o(0.50, 0.50), width: 0.16 * s, height: 0.16 * s), fill);
      case RetroIconType.shield:
        final sh = Path()
          ..moveTo(0.50 * s, 0.12 * s)
          ..lineTo(0.82 * s, 0.24 * s)
          ..lineTo(0.76 * s, 0.62 * s)
          ..lineTo(0.50 * s, 0.88 * s)
          ..lineTo(0.24 * s, 0.62 * s)
          ..lineTo(0.18 * s, 0.24 * s)
          ..close();
        canvas.drawPath(sh, p);
      case RetroIconType.heart:
        final h = Path()
          ..moveTo(0.50 * s, 0.82 * s)
          ..lineTo(0.18 * s, 0.48 * s)
          ..lineTo(0.18 * s, 0.30 * s)
          ..lineTo(0.34 * s, 0.20 * s)
          ..lineTo(0.50 * s, 0.34 * s)
          ..lineTo(0.66 * s, 0.20 * s)
          ..lineTo(0.82 * s, 0.30 * s)
          ..lineTo(0.82 * s, 0.48 * s)
          ..close();
        canvas.drawPath(h, fill);
      case RetroIconType.coin:
        canvas.drawCircle(o(0.50, 0.50), 0.34 * s, p);
        canvas.drawLine(o(0.50, 0.32), o(0.50, 0.68), p);
      case RetroIconType.sparkle:
        final sp = Path()
          ..moveTo(0.50 * s, 0.12 * s)
          ..lineTo(0.62 * s, 0.38 * s)
          ..lineTo(0.88 * s, 0.50 * s)
          ..lineTo(0.62 * s, 0.62 * s)
          ..lineTo(0.50 * s, 0.88 * s)
          ..lineTo(0.38 * s, 0.62 * s)
          ..lineTo(0.12 * s, 0.50 * s)
          ..lineTo(0.38 * s, 0.38 * s)
          ..close();
        canvas.drawPath(sp, p);
      case RetroIconType.orb3d:
        canvas.drawCircle(o(0.50, 0.50), 0.24 * s, p);
        canvas.save();
        canvas.translate(0.50 * s, 0.50 * s);
        canvas.rotate(-0.42);
        canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: 0.78 * s, height: 0.28 * s), p);
        canvas.restore();
      case RetroIconType.palette:
        canvas.drawCircle(o(0.50, 0.50), 0.34 * s, p);
        canvas.drawCircle(o(0.36, 0.42), 0.06 * s, fill);
        canvas.drawCircle(o(0.56, 0.34), 0.06 * s, fill);
        canvas.drawCircle(o(0.62, 0.56), 0.06 * s, fill);
      case RetroIconType.eyeOff:
        canvas.drawLine(o(0.18, 0.18), o(0.82, 0.82), p);
        canvas.drawArc(Rect.fromCircle(center: o(0.50, 0.50), radius: 0.24 * s), 0.3, 2.3, false, p);
      case RetroIconType.eyeOn:
        final e = Path()
          ..moveTo(0.12 * s, 0.50 * s)
          ..quadraticBezierTo(0.50 * s, 0.18 * s, 0.88 * s, 0.50 * s)
          ..quadraticBezierTo(0.50 * s, 0.82 * s, 0.12 * s, 0.50 * s);
        canvas.drawPath(e, p);
        canvas.drawCircle(o(0.50, 0.50), 0.10 * s, fill);
      case RetroIconType.lock:
        canvas.drawRect(Rect.fromLTWH(0.22 * s, 0.44 * s, 0.56 * s, 0.40 * s), p);
        canvas.drawArc(Rect.fromLTWH(0.32 * s, 0.18 * s, 0.36 * s, 0.44 * s), math.pi, math.pi, false, p);
      case RetroIconType.sync:
        canvas.drawArc(Rect.fromCircle(center: o(0.50, 0.50), radius: 0.30 * s), -0.4, 2.4, false, p);
        canvas.drawArc(Rect.fromCircle(center: o(0.50, 0.50), radius: 0.30 * s), 2.75, 2.4, false, p);
      case RetroIconType.qr:
        canvas.drawRect(Rect.fromLTWH(0.16 * s, 0.16 * s, 0.26 * s, 0.26 * s), p);
        canvas.drawRect(Rect.fromLTWH(0.58 * s, 0.16 * s, 0.26 * s, 0.26 * s), p);
        canvas.drawRect(Rect.fromLTWH(0.16 * s, 0.58 * s, 0.26 * s, 0.26 * s), p);
        canvas.drawRect(Rect.fromLTWH(0.60 * s, 0.60 * s, 0.14 * s, 0.14 * s), fill);
      case RetroIconType.copy:
        canvas.drawRect(Rect.fromLTWH(0.30 * s, 0.28 * s, 0.48 * s, 0.54 * s), p);
        canvas.drawLine(o(0.20, 0.18), o(0.62, 0.18), p);
        canvas.drawLine(o(0.20, 0.18), o(0.20, 0.66), p);
      case RetroIconType.check:
        final ck = Path()
          ..moveTo(0.20 * s, 0.54 * s)
          ..lineTo(0.42 * s, 0.74 * s)
          ..lineTo(0.82 * s, 0.28 * s);
        canvas.drawPath(ck, p);
      case RetroIconType.plus:
        canvas.drawLine(o(0.50, 0.20), o(0.50, 0.80), p);
        canvas.drawLine(o(0.20, 0.50), o(0.80, 0.50), p);
      case RetroIconType.trash:
        canvas.drawLine(o(0.22, 0.28), o(0.78, 0.28), p);
        canvas.drawRect(Rect.fromLTWH(0.28 * s, 0.28 * s, 0.44 * s, 0.54 * s), p);
      case RetroIconType.clock:
        canvas.drawCircle(o(0.50, 0.52), 0.32 * s, p);
        canvas.drawLine(o(0.50, 0.52), o(0.50, 0.34), p);
        canvas.drawLine(o(0.50, 0.52), o(0.64, 0.52), p);
      case RetroIconType.play:
        final tri = Path()
          ..moveTo(0.30 * s, 0.20 * s)
          ..lineTo(0.80 * s, 0.50 * s)
          ..lineTo(0.30 * s, 0.80 * s)
          ..close();
        canvas.drawPath(tri, fill);
      case RetroIconType.pause:
        canvas.drawLine(o(0.36, 0.24), o(0.36, 0.76), p);
        canvas.drawLine(o(0.64, 0.24), o(0.64, 0.76), p);
      case RetroIconType.refresh:
        canvas.drawArc(Rect.fromCircle(center: o(0.50, 0.50), radius: 0.30 * s), -0.5, 4.9, false, p);
      case RetroIconType.close:
        canvas.drawLine(o(0.24, 0.24), o(0.76, 0.76), p);
        canvas.drawLine(o(0.76, 0.24), o(0.24, 0.76), p);
      case RetroIconType.bolt:
        final b = Path()
          ..moveTo(0.56 * s, 0.14 * s)
          ..lineTo(0.24 * s, 0.54 * s)
          ..lineTo(0.48 * s, 0.54 * s)
          ..lineTo(0.42 * s, 0.86 * s)
          ..lineTo(0.76 * s, 0.44 * s)
          ..lineTo(0.52 * s, 0.44 * s)
          ..close();
        canvas.drawPath(b, fill);
      case RetroIconType.wave:
        final w = Path()
          ..moveTo(0.14 * s, 0.62 * s)
          ..cubicTo(0.32 * s, 0.24 * s, 0.44 * s, 0.24 * s, 0.54 * s, 0.50 * s)
          ..cubicTo(0.66 * s, 0.76 * s, 0.78 * s, 0.72 * s, 0.86 * s, 0.38 * s);
        canvas.drawPath(w, p);
      case RetroIconType.brain:
        canvas.drawCircle(o(0.38, 0.46), 0.20 * s, p);
        canvas.drawCircle(o(0.62, 0.46), 0.20 * s, p);
        canvas.drawLine(o(0.50, 0.28), o(0.50, 0.74), p);
      case RetroIconType.backspace:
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
      case RetroIconType.fingerprint:
        canvas.drawArc(Rect.fromCircle(center: o(0.50, 0.52), radius: 0.32 * s), math.pi, math.pi, false, p);
        canvas.drawArc(Rect.fromCircle(center: o(0.50, 0.52), radius: 0.20 * s), math.pi, math.pi, false, p);
        canvas.drawLine(o(0.50, 0.48), o(0.50, 0.78), p);
      case RetroIconType.home:
        final hp = Path()
          ..moveTo(0.16 * s, 0.86 * s)
          ..lineTo(0.16 * s, 0.44 * s)
          ..lineTo(0.50 * s, 0.16 * s)
          ..lineTo(0.84 * s, 0.44 * s)
          ..lineTo(0.84 * s, 0.86 * s)
          ..close();
        canvas.drawPath(hp, p);
      case RetroIconType.sword:
        canvas.drawLine(o(0.20, 0.80), o(0.80, 0.20), p);
        canvas.drawLine(o(0.28, 0.58), o(0.42, 0.72), p);
      case RetroIconType.warning:
        final wp = Path()
          ..moveTo(0.50 * s, 0.16 * s)
          ..lineTo(0.86 * s, 0.82 * s)
          ..lineTo(0.14 * s, 0.82 * s)
          ..close();
        canvas.drawPath(wp, p);
        canvas.drawLine(o(0.50, 0.42), o(0.50, 0.62), p);
        canvas.drawCircle(o(0.50, 0.72), 0.04 * s, fill);
      case RetroIconType.scroll:
        canvas.drawRect(Rect.fromLTWH(0.22 * s, 0.16 * s, 0.56 * s, 0.68 * s), p);
        canvas.drawLine(o(0.32, 0.36), o(0.68, 0.36), p);
        canvas.drawLine(o(0.32, 0.54), o(0.68, 0.54), p);
        canvas.drawLine(o(0.32, 0.70), o(0.56, 0.70), p);
      case RetroIconType.chest:
        canvas.drawRect(Rect.fromLTWH(0.16 * s, 0.30 * s, 0.68 * s, 0.52 * s), p);
        canvas.drawLine(o(0.16, 0.50), o(0.84, 0.50), p);
        canvas.drawRect(Rect.fromLTWH(0.44 * s, 0.44 * s, 0.12 * s, 0.14 * s), fill);
      case RetroIconType.flame:
        final fp = Path()
          ..moveTo(0.50 * s, 0.14 * s)
          ..quadraticBezierTo(0.80 * s, 0.42 * s, 0.74 * s, 0.70 * s)
          ..quadraticBezierTo(0.68 * s, 0.86 * s, 0.50 * s, 0.86 * s)
          ..quadraticBezierTo(0.32 * s, 0.86 * s, 0.26 * s, 0.70 * s)
          ..quadraticBezierTo(0.20 * s, 0.46 * s, 0.50 * s, 0.14 * s)
          ..close();
        canvas.drawPath(fp, p);
      case RetroIconType.wind:
        canvas.drawLine(o(0.16, 0.34), o(0.74, 0.34), p);
        canvas.drawLine(o(0.22, 0.52), o(0.84, 0.52), p);
        canvas.drawLine(o(0.16, 0.70), o(0.64, 0.70), p);
      case RetroIconType.timer:
        canvas.drawCircle(o(0.50, 0.54), 0.32 * s, p);
        canvas.drawLine(o(0.40, 0.14), o(0.60, 0.14), p);
        canvas.drawLine(o(0.50, 0.54), o(0.50, 0.34), p);
        canvas.drawLine(o(0.50, 0.54), o(0.66, 0.54), p);
      case RetroIconType.calendar:
        canvas.drawRect(Rect.fromLTWH(0.16 * s, 0.24 * s, 0.68 * s, 0.60 * s), p);
        canvas.drawLine(o(0.16, 0.42), o(0.84, 0.42), p);
        canvas.drawLine(o(0.34, 0.14), o(0.34, 0.30), p);
        canvas.drawLine(o(0.66, 0.14), o(0.66, 0.30), p);
      case RetroIconType.edit:
        canvas.drawLine(o(0.22, 0.78), o(0.76, 0.24), p);
        canvas.drawLine(o(0.62, 0.18), o(0.82, 0.38), p);
        canvas.drawLine(o(0.18, 0.82), o(0.34, 0.82), p);
      case RetroIconType.potion:
        canvas.drawRect(Rect.fromLTWH(0.40 * s, 0.16 * s, 0.20 * s, 0.16 * s), p);
        canvas.drawCircle(o(0.50, 0.60), 0.26 * s, p);
        canvas.drawLine(o(0.30, 0.60), o(0.70, 0.60), p);
      case RetroIconType.eye:
        final ep = Path()
          ..moveTo(0.14 * s, 0.50 * s)
          ..quadraticBezierTo(0.50 * s, 0.18 * s, 0.86 * s, 0.50 * s)
          ..quadraticBezierTo(0.50 * s, 0.82 * s, 0.14 * s, 0.50 * s)
          ..close();
        canvas.drawPath(ep, p);
        canvas.drawCircle(o(0.50, 0.50), 0.11 * s, fill);
    }
  }

  @override
  bool shouldRepaint(covariant _RetroIconPainter old) =>
      old.type != type || old.color != color;
}
