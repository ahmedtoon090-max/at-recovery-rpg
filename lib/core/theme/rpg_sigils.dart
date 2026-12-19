import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Bespoke theme-aware RPG sigil vocabulary — replaces every generic Material Icon.
enum RpgSigilType {
  worldCitadel,
  journeyMap,
  bossSword,
  spellbook,
  journalQuill,
  heroCrest,
  orb3d,
  analyticsEye,
  audioWaves,
  aiOracle,
  syncRune,
  discreetPomodoro,
  haltHungry,
  haltAngry,
  haltLonely,
  haltTired,
  haltBored,
  statResolve,
  statClarity,
  statVitality,
  statDiscipline,
  lockShield,
  settingsGear,
  themePalette,
  chest,
  flame,
  crown,
  rankCrest,
  check,
  add,
  close,
  play,
  pause,
  refresh,
  shuffle,
  volumeOn,
  volumeOff,
  qrCode,
  exportRune,
  importRune,
  deleteTrash,
  chevronLeft,
  chevronRight,
  expandMore,
  expandLess,
  biometric,
  pinKey,
  backspace,
  visibilityOn,
  visibilityOff,
  coin,
  bolt,
  breathWave,
  heartShield,
  copyScroll,
}

class RpgSigil extends StatelessWidget {
  const RpgSigil(
    this.type, {
    super.key,
    this.size = 20,
    this.color = const Color(0xFFF5B942),
    this.pixelStyle = false,
    this.glow = false,
  });

  final RpgSigilType type;
  final double size;
  final Color color;
  final bool pixelStyle;
  final bool glow;

  @override
  Widget build(BuildContext context) {
    final paintWidget = SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RpgSigilPainter(
          type: type,
          color: color,
          pixelStyle: pixelStyle,
        ),
      ),
    );
    if (!glow) return paintWidget;
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.35),
            blurRadius: size * 0.55,
            spreadRadius: 0.5,
          ),
        ],
      ),
      child: paintWidget,
    );
  }
}

class _RpgSigilPainter extends CustomPainter {
  const _RpgSigilPainter({
    required this.type,
    required this.color,
    required this.pixelStyle,
  });

  final RpgSigilType type;
  final Color color;
  final bool pixelStyle;

  @override
  void paint(Canvas canvas, Size size) {
    final s = math.min(size.width, size.height);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = (pixelStyle ? s * 0.11 : s * 0.085).clamp(1.3, 3.0)
      ..strokeCap = pixelStyle ? StrokeCap.square : StrokeCap.round
      ..strokeJoin = pixelStyle ? StrokeJoin.miter : StrokeJoin.round;
    final fill = Paint()
      ..color = color.withValues(alpha: 0.22)
      ..style = PaintingStyle.fill;
    final solid = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    Offset p(double x, double y) => Offset(x * s, y * s);

    switch (type) {
      case RpgSigilType.worldCitadel:
        final path = Path()
          ..moveTo(0.16 * s, 0.86 * s)
          ..lineTo(0.16 * s, 0.40 * s)
          ..lineTo(0.28 * s, 0.40 * s)
          ..lineTo(0.28 * s, 0.48 * s)
          ..lineTo(0.40 * s, 0.48 * s)
          ..lineTo(0.40 * s, 0.24 * s)
          ..lineTo(0.50 * s, 0.12 * s)
          ..lineTo(0.60 * s, 0.24 * s)
          ..lineTo(0.60 * s, 0.48 * s)
          ..lineTo(0.72 * s, 0.48 * s)
          ..lineTo(0.72 * s, 0.40 * s)
          ..lineTo(0.84 * s, 0.40 * s)
          ..lineTo(0.84 * s, 0.86 * s)
          ..close();
        canvas.drawPath(path, fill);
        canvas.drawPath(path, stroke);
        canvas.drawArc(
          Rect.fromLTWH(0.41 * s, 0.62 * s, 0.18 * s, 0.24 * s),
          math.pi,
          math.pi,
          false,
          stroke,
        );
      case RpgSigilType.journeyMap:
        final path = Path()
          ..moveTo(0.16 * s, 0.78 * s)
          ..cubicTo(0.32 * s, 0.78 * s, 0.28 * s, 0.50 * s, 0.50 * s, 0.50 * s)
          ..cubicTo(0.72 * s, 0.50 * s, 0.66 * s, 0.22 * s, 0.84 * s, 0.22 * s);
        canvas.drawPath(path, stroke);
        canvas.drawCircle(p(0.18, 0.78), 0.08 * s, solid);
        canvas.drawCircle(p(0.50, 0.50), 0.07 * s, stroke);
        canvas.drawCircle(p(0.82, 0.22), 0.09 * s, solid);
      case RpgSigilType.bossSword:
        canvas.drawLine(p(0.20, 0.80), p(0.80, 0.20), stroke);
        canvas.drawLine(p(0.80, 0.20), p(0.66, 0.20), stroke);
        canvas.drawLine(p(0.80, 0.20), p(0.80, 0.34), stroke);
        canvas.drawLine(p(0.26, 0.54), p(0.46, 0.74), stroke);
        canvas.drawLine(p(0.20, 0.20), p(0.80, 0.80), stroke..color = color.withValues(alpha: 0.65));
      case RpgSigilType.spellbook:
        final book = Path()
          ..moveTo(0.18 * s, 0.22 * s)
          ..lineTo(0.48 * s, 0.28 * s)
          ..lineTo(0.82 * s, 0.22 * s)
          ..lineTo(0.82 * s, 0.76 * s)
          ..lineTo(0.50 * s, 0.82 * s)
          ..lineTo(0.18 * s, 0.76 * s)
          ..close();
        canvas.drawPath(book, fill);
        canvas.drawPath(book, stroke);
        canvas.drawLine(p(0.50, 0.28), p(0.50, 0.82), stroke);
        canvas.drawCircle(p(0.50, 0.14), 0.05 * s, solid);
      case RpgSigilType.journalQuill:
        final feather = Path()
          ..moveTo(0.82 * s, 0.16 * s)
          ..quadraticBezierTo(0.42 * s, 0.22 * s, 0.20 * s, 0.82 * s)
          ..quadraticBezierTo(0.62 * s, 0.68 * s, 0.82 * s, 0.16 * s);
        canvas.drawPath(feather, fill);
        canvas.drawPath(feather, stroke);
        canvas.drawLine(p(0.20, 0.82), p(0.66, 0.34), stroke);
      case RpgSigilType.heroCrest:
      case RpgSigilType.lockShield:
      case RpgSigilType.heartShield:
        final shield = Path()
          ..moveTo(0.50 * s, 0.12 * s)
          ..lineTo(0.82 * s, 0.25 * s)
          ..lineTo(0.76 * s, 0.60 * s)
          ..lineTo(0.50 * s, 0.88 * s)
          ..lineTo(0.24 * s, 0.60 * s)
          ..lineTo(0.18 * s, 0.25 * s)
          ..close();
        canvas.drawPath(shield, fill);
        canvas.drawPath(shield, stroke);
        if (type == RpgSigilType.heroCrest) {
          canvas.drawLine(p(0.50, 0.28), p(0.50, 0.70), stroke);
          canvas.drawLine(p(0.35, 0.45), p(0.65, 0.45), stroke);
        } else if (type == RpgSigilType.lockShield) {
          canvas.drawCircle(p(0.50, 0.48), 0.09 * s, solid);
        } else {
          canvas.drawCircle(p(0.50, 0.50), 0.12 * s, stroke);
        }
      case RpgSigilType.orb3d:
        canvas.drawCircle(p(0.50, 0.50), 0.24 * s, fill);
        canvas.drawCircle(p(0.50, 0.50), 0.24 * s, stroke);
        canvas.save();
        canvas.translate(0.50 * s, 0.50 * s);
        canvas.rotate(-0.45);
        canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: 0.78 * s, height: 0.28 * s), stroke);
        canvas.restore();
      case RpgSigilType.analyticsEye:
        final eye = Path()
          ..moveTo(0.12 * s, 0.50 * s)
          ..quadraticBezierTo(0.50 * s, 0.18 * s, 0.88 * s, 0.50 * s)
          ..quadraticBezierTo(0.50 * s, 0.82 * s, 0.12 * s, 0.50 * s);
        canvas.drawPath(eye, fill);
        canvas.drawPath(eye, stroke);
        canvas.drawCircle(p(0.50, 0.50), 0.13 * s, solid);
      case RpgSigilType.audioWaves:
        for (final entry in [(0.20, 0.36), (0.35, 0.22), (0.50, 0.14), (0.65, 0.26), (0.80, 0.38)]) {
          canvas.drawLine(p(entry.$1, entry.$2), p(entry.$1, 1.0 - entry.$2), stroke);
        }
      case RpgSigilType.aiOracle:
        final diamond = Path()
          ..moveTo(0.50 * s, 0.10 * s)
          ..lineTo(0.62 * s, 0.38 * s)
          ..lineTo(0.90 * s, 0.50 * s)
          ..lineTo(0.62 * s, 0.62 * s)
          ..lineTo(0.50 * s, 0.90 * s)
          ..lineTo(0.38 * s, 0.62 * s)
          ..lineTo(0.10 * s, 0.50 * s)
          ..lineTo(0.38 * s, 0.38 * s)
          ..close();
        canvas.drawPath(diamond, fill);
        canvas.drawPath(diamond, stroke);
      case RpgSigilType.syncRune:
        canvas.drawArc(Rect.fromCircle(center: p(0.50, 0.50), radius: 0.30 * s), -0.4, 2.5, false, stroke);
        canvas.drawArc(Rect.fromCircle(center: p(0.50, 0.50), radius: 0.30 * s), 2.75, 2.5, false, stroke);
        canvas.drawCircle(p(0.50, 0.50), 0.07 * s, solid);
      case RpgSigilType.discreetPomodoro:
        canvas.drawCircle(p(0.50, 0.54), 0.32 * s, fill);
        canvas.drawCircle(p(0.50, 0.54), 0.32 * s, stroke);
        canvas.drawLine(p(0.42, 0.14), p(0.58, 0.14), stroke);
        canvas.drawLine(p(0.50, 0.54), p(0.50, 0.36), stroke);
        canvas.drawLine(p(0.50, 0.54), p(0.65, 0.54), stroke);
      case RpgSigilType.haltHungry:
        canvas.drawArc(Rect.fromLTWH(0.18 * s, 0.36 * s, 0.64 * s, 0.44 * s), 0, math.pi, false, stroke);
        canvas.drawLine(p(0.16, 0.58), p(0.84, 0.58), stroke);
        canvas.drawLine(p(0.40, 0.24), p(0.40, 0.42), stroke);
        canvas.drawLine(p(0.60, 0.20), p(0.60, 0.42), stroke);
      case RpgSigilType.haltAngry:
      case RpgSigilType.flame:
        final flame = Path()
          ..moveTo(0.50 * s, 0.12 * s)
          ..quadraticBezierTo(0.84 * s, 0.44 * s, 0.72 * s, 0.76 * s)
          ..quadraticBezierTo(0.50 * s, 0.92 * s, 0.28 * s, 0.76 * s)
          ..quadraticBezierTo(0.16 * s, 0.48 * s, 0.50 * s, 0.12 * s);
        canvas.drawPath(flame, fill);
        canvas.drawPath(flame, stroke);
      case RpgSigilType.haltLonely:
        canvas.drawCircle(p(0.50, 0.34), 0.14 * s, stroke);
        canvas.drawArc(Rect.fromLTWH(0.22 * s, 0.54 * s, 0.56 * s, 0.36 * s), math.pi, math.pi, false, stroke);
      case RpgSigilType.haltTired:
        final moon = Path()
          ..moveTo(0.62 * s, 0.18 * s)
          ..arcToPoint(p(0.62, 0.82), radius: Radius.circular(0.34 * s), clockwise: false)
          ..arcToPoint(p(0.62, 0.18), radius: Radius.circular(0.26 * s), clockwise: true);
        canvas.drawPath(moon, fill);
        canvas.drawPath(moon, stroke);
      case RpgSigilType.haltBored:
        final hg = Path()
          ..moveTo(0.26 * s, 0.16 * s)
          ..lineTo(0.74 * s, 0.16 * s)
          ..lineTo(0.50 * s, 0.50 * s)
          ..lineTo(0.74 * s, 0.84 * s)
          ..lineTo(0.26 * s, 0.84 * s)
          ..lineTo(0.50 * s, 0.50 * s)
          ..close();
        canvas.drawPath(hg, fill);
        canvas.drawPath(hg, stroke);
      case RpgSigilType.statResolve:
        final hex = Path()
          ..moveTo(0.50 * s, 0.12 * s)
          ..lineTo(0.84 * s, 0.32 * s)
          ..lineTo(0.84 * s, 0.68 * s)
          ..lineTo(0.50 * s, 0.88 * s)
          ..lineTo(0.16 * s, 0.68 * s)
          ..lineTo(0.16 * s, 0.32 * s)
          ..close();
        canvas.drawPath(hex, fill);
        canvas.drawPath(hex, stroke);
      case RpgSigilType.statClarity:
        canvas.drawCircle(p(0.50, 0.50), 0.28 * s, stroke);
        canvas.drawLine(p(0.50, 0.10), p(0.50, 0.30), stroke);
        canvas.drawLine(p(0.50, 0.70), p(0.50, 0.90), stroke);
        canvas.drawLine(p(0.10, 0.50), p(0.30, 0.50), stroke);
        canvas.drawLine(p(0.70, 0.50), p(0.90, 0.50), stroke);
      case RpgSigilType.statVitality:
        final pulse = Path()
          ..moveTo(0.12 * s, 0.54 * s)
          ..lineTo(0.34 * s, 0.54 * s)
          ..lineTo(0.44 * s, 0.24 * s)
          ..lineTo(0.58 * s, 0.78 * s)
          ..lineTo(0.68 * s, 0.54 * s)
          ..lineTo(0.88 * s, 0.54 * s);
        canvas.drawPath(pulse, stroke);
      case RpgSigilType.statDiscipline:
      case RpgSigilType.bolt:
        final bolt = Path()
          ..moveTo(0.56 * s, 0.12 * s)
          ..lineTo(0.24 * s, 0.54 * s)
          ..lineTo(0.48 * s, 0.54 * s)
          ..lineTo(0.42 * s, 0.88 * s)
          ..lineTo(0.76 * s, 0.44 * s)
          ..lineTo(0.52 * s, 0.44 * s)
          ..close();
        canvas.drawPath(bolt, fill);
        canvas.drawPath(bolt, stroke);
      case RpgSigilType.settingsGear:
        canvas.drawCircle(p(0.50, 0.50), 0.16 * s, stroke);
        canvas.drawCircle(p(0.50, 0.50), 0.30 * s, stroke);
        for (var i = 0; i < 6; i++) {
          final a = i * math.pi / 3;
          canvas.drawLine(
            Offset((0.50 + math.cos(a) * 0.30) * s, (0.50 + math.sin(a) * 0.30) * s),
            Offset((0.50 + math.cos(a) * 0.40) * s, (0.50 + math.sin(a) * 0.40) * s),
            stroke,
          );
        }
      case RpgSigilType.themePalette:
        canvas.drawCircle(p(0.50, 0.50), 0.34 * s, fill);
        canvas.drawCircle(p(0.50, 0.50), 0.34 * s, stroke);
        canvas.drawCircle(p(0.36, 0.42), 0.06 * s, solid);
        canvas.drawCircle(p(0.56, 0.34), 0.06 * s, solid);
        canvas.drawCircle(p(0.62, 0.56), 0.06 * s, solid);
      case RpgSigilType.chest:
        final rect = Rect.fromLTWH(0.16 * s, 0.30 * s, 0.68 * s, 0.50 * s);
        canvas.drawRect(rect, fill);
        canvas.drawRect(rect, stroke);
        canvas.drawLine(p(0.16, 0.48), p(0.84, 0.48), stroke);
        canvas.drawRect(Rect.fromCenter(center: p(0.50, 0.50), width: 0.14 * s, height: 0.16 * s), solid);
      case RpgSigilType.crown:
      case RpgSigilType.rankCrest:
        final cr = Path()
          ..moveTo(0.16 * s, 0.74 * s)
          ..lineTo(0.20 * s, 0.32 * s)
          ..lineTo(0.38 * s, 0.52 * s)
          ..lineTo(0.50 * s, 0.22 * s)
          ..lineTo(0.62 * s, 0.52 * s)
          ..lineTo(0.80 * s, 0.32 * s)
          ..lineTo(0.84 * s, 0.74 * s)
          ..close();
        canvas.drawPath(cr, fill);
        canvas.drawPath(cr, stroke);
      case RpgSigilType.check:
        final ck = Path()
          ..moveTo(0.20 * s, 0.54 * s)
          ..lineTo(0.42 * s, 0.74 * s)
          ..lineTo(0.82 * s, 0.28 * s);
        canvas.drawPath(ck, stroke);
      case RpgSigilType.add:
        canvas.drawLine(p(0.50, 0.20), p(0.50, 0.80), stroke);
        canvas.drawLine(p(0.20, 0.50), p(0.80, 0.50), stroke);
      case RpgSigilType.close:
        canvas.drawLine(p(0.24, 0.24), p(0.76, 0.76), stroke);
        canvas.drawLine(p(0.76, 0.24), p(0.24, 0.76), stroke);
      case RpgSigilType.play:
        final tri = Path()
          ..moveTo(0.30 * s, 0.20 * s)
          ..lineTo(0.80 * s, 0.50 * s)
          ..lineTo(0.30 * s, 0.80 * s)
          ..close();
        canvas.drawPath(tri, fill);
        canvas.drawPath(tri, stroke);
      case RpgSigilType.pause:
        canvas.drawLine(p(0.36, 0.22), p(0.36, 0.78), stroke..strokeWidth = s * 0.14);
        canvas.drawLine(p(0.64, 0.22), p(0.64, 0.78), stroke..strokeWidth = s * 0.14);
      case RpgSigilType.refresh:
        canvas.drawArc(Rect.fromCircle(center: p(0.50, 0.50), radius: 0.30 * s), -0.6, 5.0, false, stroke);
        canvas.drawLine(p(0.76, 0.24), p(0.76, 0.42), stroke);
        canvas.drawLine(p(0.76, 0.42), p(0.58, 0.40), stroke);
      case RpgSigilType.shuffle:
        canvas.drawLine(p(0.18, 0.30), p(0.82, 0.70), stroke);
        canvas.drawLine(p(0.18, 0.70), p(0.82, 0.30), stroke);
      case RpgSigilType.volumeOn:
        final sp = Path()
          ..moveTo(0.18 * s, 0.40 * s)
          ..lineTo(0.36 * s, 0.40 * s)
          ..lineTo(0.54 * s, 0.22 * s)
          ..lineTo(0.54 * s, 0.78 * s)
          ..lineTo(0.36 * s, 0.60 * s)
          ..lineTo(0.18 * s, 0.60 * s)
          ..close();
        canvas.drawPath(sp, fill);
        canvas.drawPath(sp, stroke);
        canvas.drawArc(Rect.fromCircle(center: p(0.56, 0.50), radius: 0.18 * s), -0.8, 1.6, false, stroke);
        canvas.drawArc(Rect.fromCircle(center: p(0.56, 0.50), radius: 0.30 * s), -0.8, 1.6, false, stroke);
      case RpgSigilType.volumeOff:
        final sp = Path()
          ..moveTo(0.18 * s, 0.40 * s)
          ..lineTo(0.36 * s, 0.40 * s)
          ..lineTo(0.54 * s, 0.22 * s)
          ..lineTo(0.54 * s, 0.78 * s)
          ..lineTo(0.36 * s, 0.60 * s)
          ..lineTo(0.18 * s, 0.60 * s)
          ..close();
        canvas.drawPath(sp, stroke);
        canvas.drawLine(p(0.66, 0.38), p(0.86, 0.62), stroke);
        canvas.drawLine(p(0.86, 0.38), p(0.66, 0.62), stroke);
      case RpgSigilType.qrCode:
        canvas.drawRect(Rect.fromLTWH(0.16 * s, 0.16 * s, 0.26 * s, 0.26 * s), stroke);
        canvas.drawRect(Rect.fromLTWH(0.58 * s, 0.16 * s, 0.26 * s, 0.26 * s), stroke);
        canvas.drawRect(Rect.fromLTWH(0.16 * s, 0.58 * s, 0.26 * s, 0.26 * s), stroke);
        canvas.drawRect(Rect.fromLTWH(0.60 * s, 0.60 * s, 0.12 * s, 0.12 * s), solid);
        canvas.drawRect(Rect.fromLTWH(0.74 * s, 0.74 * s, 0.10 * s, 0.10 * s), solid);
      case RpgSigilType.exportRune:
        canvas.drawLine(p(0.50, 0.70), p(0.50, 0.20), stroke);
        canvas.drawLine(p(0.32, 0.38), p(0.50, 0.20), stroke);
        canvas.drawLine(p(0.68, 0.38), p(0.50, 0.20), stroke);
        canvas.drawLine(p(0.20, 0.80), p(0.80, 0.80), stroke);
      case RpgSigilType.importRune:
        canvas.drawLine(p(0.50, 0.20), p(0.50, 0.70), stroke);
        canvas.drawLine(p(0.32, 0.52), p(0.50, 0.70), stroke);
        canvas.drawLine(p(0.68, 0.52), p(0.50, 0.70), stroke);
        canvas.drawLine(p(0.20, 0.82), p(0.80, 0.82), stroke);
      case RpgSigilType.deleteTrash:
        canvas.drawLine(p(0.22, 0.28), p(0.78, 0.28), stroke);
        canvas.drawRect(Rect.fromLTWH(0.28 * s, 0.28 * s, 0.44 * s, 0.54 * s), stroke);
        canvas.drawLine(p(0.42, 0.18), p(0.58, 0.18), stroke);
      case RpgSigilType.chevronLeft:
        canvas.drawLine(p(0.62, 0.22), p(0.36, 0.50), stroke);
        canvas.drawLine(p(0.36, 0.50), p(0.62, 0.78), stroke);
      case RpgSigilType.chevronRight:
        canvas.drawLine(p(0.38, 0.22), p(0.64, 0.50), stroke);
        canvas.drawLine(p(0.64, 0.50), p(0.38, 0.78), stroke);
      case RpgSigilType.expandMore:
        canvas.drawLine(p(0.22, 0.38), p(0.50, 0.64), stroke);
        canvas.drawLine(p(0.50, 0.64), p(0.78, 0.38), stroke);
      case RpgSigilType.expandLess:
        canvas.drawLine(p(0.22, 0.62), p(0.50, 0.36), stroke);
        canvas.drawLine(p(0.50, 0.36), p(0.78, 0.62), stroke);
      case RpgSigilType.biometric:
        canvas.drawArc(Rect.fromCircle(center: p(0.50, 0.52), radius: 0.32 * s), math.pi, math.pi, false, stroke);
        canvas.drawArc(Rect.fromCircle(center: p(0.50, 0.52), radius: 0.20 * s), math.pi, math.pi, false, stroke);
        canvas.drawLine(p(0.50, 0.48), p(0.50, 0.78), stroke);
      case RpgSigilType.pinKey:
        canvas.drawCircle(p(0.36, 0.50), 0.16 * s, stroke);
        canvas.drawLine(p(0.52, 0.50), p(0.84, 0.50), stroke);
        canvas.drawLine(p(0.72, 0.50), p(0.72, 0.64), stroke);
        canvas.drawLine(p(0.82, 0.50), p(0.82, 0.60), stroke);
      case RpgSigilType.backspace:
        final bp = Path()
          ..moveTo(0.36 * s, 0.26 * s)
          ..lineTo(0.84 * s, 0.26 * s)
          ..lineTo(0.84 * s, 0.74 * s)
          ..lineTo(0.36 * s, 0.74 * s)
          ..lineTo(0.16 * s, 0.50 * s)
          ..close();
        canvas.drawPath(bp, stroke);
        canvas.drawLine(p(0.48, 0.40), p(0.68, 0.60), stroke);
        canvas.drawLine(p(0.68, 0.40), p(0.48, 0.60), stroke);
      case RpgSigilType.visibilityOn:
        final e = Path()
          ..moveTo(0.14 * s, 0.50 * s)
          ..quadraticBezierTo(0.50 * s, 0.20 * s, 0.86 * s, 0.50 * s)
          ..quadraticBezierTo(0.50 * s, 0.80 * s, 0.14 * s, 0.50 * s);
        canvas.drawPath(e, stroke);
        canvas.drawCircle(p(0.50, 0.50), 0.11 * s, solid);
      case RpgSigilType.visibilityOff:
        canvas.drawLine(p(0.18, 0.18), p(0.82, 0.82), stroke);
        canvas.drawArc(Rect.fromCircle(center: p(0.50, 0.50), radius: 0.22 * s), 0.4, 2.2, false, stroke);
      case RpgSigilType.coin:
        canvas.drawCircle(p(0.50, 0.50), 0.34 * s, fill);
        canvas.drawCircle(p(0.50, 0.50), 0.34 * s, stroke);
        canvas.drawCircle(p(0.50, 0.50), 0.18 * s, stroke);
      case RpgSigilType.breathWave:
        final w = Path()
          ..moveTo(0.12 * s, 0.62 * s)
          ..cubicTo(0.30 * s, 0.22 * s, 0.42 * s, 0.22 * s, 0.54 * s, 0.50 * s)
          ..cubicTo(0.66 * s, 0.78 * s, 0.78 * s, 0.74 * s, 0.88 * s, 0.38 * s);
        canvas.drawPath(w, stroke);
      case RpgSigilType.copyScroll:
        canvas.drawRect(Rect.fromLTWH(0.28 * s, 0.26 * s, 0.48 * s, 0.56 * s), fill);
        canvas.drawRect(Rect.fromLTWH(0.28 * s, 0.26 * s, 0.48 * s, 0.56 * s), stroke);
        canvas.drawLine(p(0.20, 0.18), p(0.64, 0.18), stroke);
        canvas.drawLine(p(0.20, 0.18), p(0.20, 0.66), stroke);
    }
  }

  @override
  bool shouldRepaint(covariant _RpgSigilPainter oldDelegate) =>
      oldDelegate.type != type ||
      oldDelegate.color != color ||
      oldDelegate.pixelStyle != pixelStyle;
}
