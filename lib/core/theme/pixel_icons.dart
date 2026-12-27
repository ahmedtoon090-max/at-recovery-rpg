import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'snes_rpg_theme.dart';

/// Bespoke 16-bit pixel-grid icons — ZERO Material `Icons.*` in `lib/features/`.
enum PixelIconType {
  camp,
  map,
  scroll,
  guild,
  search,
  sword,
  shield,
  heart,
  coin,
  crown,
  sun,
  moon,
  eyeOff,
  eyeOn,
  warning,
  check,
  wind,
  flame,
  potion,
  book,
  audio,
  brain,
  sync,
  lock,
  fingerprint,
  backspace,
  calendar,
  edit,
  trash,
  copy,
  close,
  chevronRight,
  trophy,
  timer,
  quest,
}

class PixelIcon extends ConsumerWidget {
  const PixelIcon(
    this.type, {
    super.key,
    this.size = 19,
    this.color,
  });

  final PixelIconType type;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final SnesPalette p = ref.watch<SnesPalette>(snesPaletteProvider);
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _PixelIconPainter(type: type, color: color ?? p.ink),
      ),
    );
  }
}

class _PixelIconPainter extends CustomPainter {
  const _PixelIconPainter({required this.type, required this.color});
  final PixelIconType type;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = math.min(size.width, size.height);
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = (s * 0.12).clamp(1.6, 2.8)
      ..strokeCap = StrokeCap.square
      ..strokeJoin = StrokeJoin.miter;
    final f = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    Offset o(double x, double y) => Offset(x * s, y * s);

    switch (type) {
      case PixelIconType.camp:
        final path = Path()
          ..moveTo(0.14 * s, 0.84 * s)
          ..lineTo(0.50 * s, 0.16 * s)
          ..lineTo(0.86 * s, 0.84 * s)
          ..close();
        canvas.drawPath(path, p);
        canvas.drawLine(o(0.50, 0.54), o(0.50, 0.84), p);
      case PixelIconType.map:
        final mp = Path()
          ..moveTo(0.14 * s, 0.24 * s)
          ..lineTo(0.38 * s, 0.16 * s)
          ..lineTo(0.62 * s, 0.26 * s)
          ..lineTo(0.86 * s, 0.18 * s)
          ..lineTo(0.86 * s, 0.78 * s)
          ..lineTo(0.62 * s, 0.86 * s)
          ..lineTo(0.38 * s, 0.76 * s)
          ..lineTo(0.14 * s, 0.84 * s)
          ..close();
        canvas.drawPath(mp, p);
        canvas.drawLine(o(0.38, 0.16), o(0.38, 0.76), p);
        canvas.drawLine(o(0.62, 0.26), o(0.62, 0.86), p);
      case PixelIconType.scroll:
        canvas.drawRect(Rect.fromLTWH(0.20 * s, 0.16 * s, 0.60 * s, 0.68 * s), p);
        canvas.drawLine(o(0.32, 0.36), o(0.68, 0.36), p);
        canvas.drawLine(o(0.32, 0.54), o(0.68, 0.54), p);
        canvas.drawLine(o(0.32, 0.70), o(0.54, 0.70), p);
      case PixelIconType.guild:
        final gp = Path()
          ..moveTo(0.16 * s, 0.84 * s)
          ..lineTo(0.16 * s, 0.36 * s)
          ..lineTo(0.34 * s, 0.36 * s)
          ..lineTo(0.34 * s, 0.48 * s)
          ..lineTo(0.46 * s, 0.48 * s)
          ..lineTo(0.46 * s, 0.24 * s)
          ..lineTo(0.54 * s, 0.24 * s)
          ..lineTo(0.54 * s, 0.48 * s)
          ..lineTo(0.66 * s, 0.48 * s)
          ..lineTo(0.66 * s, 0.36 * s)
          ..lineTo(0.84 * s, 0.36 * s)
          ..lineTo(0.84 * s, 0.84 * s)
          ..close();
        canvas.drawPath(gp, p);
      case PixelIconType.search:
        canvas.drawCircle(o(0.44, 0.44), 0.24 * s, p);
        canvas.drawLine(o(0.62, 0.62), o(0.84, 0.84), p);
      case PixelIconType.sword:
        canvas.drawLine(o(0.20, 0.80), o(0.80, 0.20), p);
        canvas.drawLine(o(0.28, 0.56), o(0.44, 0.72), p);
      case PixelIconType.shield:
        final sp = Path()
          ..moveTo(0.50 * s, 0.14 * s)
          ..lineTo(0.82 * s, 0.26 * s)
          ..lineTo(0.76 * s, 0.58 * s)
          ..lineTo(0.50 * s, 0.86 * s)
          ..lineTo(0.24 * s, 0.58 * s)
          ..lineTo(0.18 * s, 0.26 * s)
          ..close();
        canvas.drawPath(sp, p);
      case PixelIconType.heart:
        final hp = Path()
          ..moveTo(0.50 * s, 0.80 * s)
          ..lineTo(0.18 * s, 0.46 * s)
          ..lineTo(0.28 * s, 0.24 * s)
          ..lineTo(0.50 * s, 0.36 * s)
          ..lineTo(0.72 * s, 0.24 * s)
          ..lineTo(0.82 * s, 0.46 * s)
          ..close();
        canvas.drawPath(hp, f);
      case PixelIconType.coin:
        canvas.drawCircle(o(0.50, 0.50), 0.32 * s, p);
        canvas.drawLine(o(0.50, 0.34), o(0.50, 0.66), p);
      case PixelIconType.crown:
        final cp = Path()
          ..moveTo(0.16 * s, 0.74 * s)
          ..lineTo(0.20 * s, 0.30 * s)
          ..lineTo(0.38 * s, 0.52 * s)
          ..lineTo(0.50 * s, 0.24 * s)
          ..lineTo(0.62 * s, 0.52 * s)
          ..lineTo(0.80 * s, 0.30 * s)
          ..lineTo(0.84 * s, 0.74 * s)
          ..close();
        canvas.drawPath(cp, p);
      case PixelIconType.sun:
        canvas.drawCircle(o(0.50, 0.50), 0.20 * s, p);
        canvas.drawLine(o(0.50, 0.14), o(0.50, 0.24), p);
        canvas.drawLine(o(0.50, 0.76), o(0.50, 0.86), p);
        canvas.drawLine(o(0.14, 0.50), o(0.24, 0.50), p);
        canvas.drawLine(o(0.76, 0.50), o(0.86, 0.50), p);
      case PixelIconType.moon:
        canvas.drawArc(Rect.fromCircle(center: o(0.50, 0.50), radius: 0.30 * s), 0.5, 4.4, false, p);
        canvas.drawArc(Rect.fromCircle(center: o(0.60, 0.42), radius: 0.22 * s), 1.0, 3.2, false, p);
      case PixelIconType.eyeOff:
        canvas.drawLine(o(0.16, 0.84), o(0.84, 0.16), p);
        canvas.drawArc(Rect.fromCircle(center: o(0.50, 0.50), radius: 0.28 * s), 0.2, 2.6, false, p);
      case PixelIconType.eyeOn:
        final ep = Path()
          ..moveTo(0.14 * s, 0.50 * s)
          ..quadraticBezierTo(0.50 * s, 0.18 * s, 0.86 * s, 0.50 * s)
          ..quadraticBezierTo(0.50 * s, 0.82 * s, 0.14 * s, 0.50 * s)
          ..close();
        canvas.drawPath(ep, p);
        canvas.drawCircle(o(0.50, 0.50), 0.10 * s, f);
      case PixelIconType.warning:
        final wp = Path()
          ..moveTo(0.50 * s, 0.16 * s)
          ..lineTo(0.86 * s, 0.82 * s)
          ..lineTo(0.14 * s, 0.82 * s)
          ..close();
        canvas.drawPath(wp, p);
        canvas.drawLine(o(0.50, 0.42), o(0.50, 0.62), p);
        canvas.drawRect(Rect.fromLTWH(0.46 * s, 0.70 * s, 0.08 * s, 0.08 * s), f);
      case PixelIconType.check:
        final ch = Path()
          ..moveTo(0.20 * s, 0.52 * s)
          ..lineTo(0.42 * s, 0.74 * s)
          ..lineTo(0.82 * s, 0.28 * s);
        canvas.drawPath(ch, p);
      case PixelIconType.wind:
        canvas.drawLine(o(0.16, 0.34), o(0.72, 0.34), p);
        canvas.drawLine(o(0.22, 0.52), o(0.84, 0.52), p);
        canvas.drawLine(o(0.16, 0.70), o(0.62, 0.70), p);
      case PixelIconType.flame:
        final fp = Path()
          ..moveTo(0.50 * s, 0.14 * s)
          ..lineTo(0.76 * s, 0.52 * s)
          ..lineTo(0.68 * s, 0.84 * s)
          ..lineTo(0.32 * s, 0.84 * s)
          ..lineTo(0.24 * s, 0.52 * s)
          ..close();
        canvas.drawPath(fp, p);
      case PixelIconType.potion:
        canvas.drawRect(Rect.fromLTWH(0.40 * s, 0.16 * s, 0.20 * s, 0.16 * s), p);
        canvas.drawCircle(o(0.50, 0.60), 0.26 * s, p);
        canvas.drawLine(o(0.30, 0.60), o(0.70, 0.60), p);
      case PixelIconType.book:
        canvas.drawRect(Rect.fromLTWH(0.18 * s, 0.18 * s, 0.64 * s, 0.64 * s), p);
        canvas.drawLine(o(0.50, 0.18), o(0.50, 0.82), p);
      case PixelIconType.audio:
        canvas.drawLine(o(0.22, 0.42), o(0.22, 0.58), p);
        canvas.drawLine(o(0.40, 0.26), o(0.40, 0.74), p);
        canvas.drawLine(o(0.58, 0.34), o(0.58, 0.66), p);
        canvas.drawLine(o(0.76, 0.44), o(0.76, 0.56), p);
      case PixelIconType.brain:
        canvas.drawCircle(o(0.38, 0.48), 0.20 * s, p);
        canvas.drawCircle(o(0.62, 0.48), 0.20 * s, p);
        canvas.drawLine(o(0.50, 0.28), o(0.50, 0.74), p);
      case PixelIconType.sync:
        canvas.drawArc(Rect.fromCircle(center: o(0.50, 0.50), radius: 0.30 * s), -0.4, 2.6, false, p);
        canvas.drawArc(Rect.fromCircle(center: o(0.50, 0.50), radius: 0.30 * s), 2.7, 2.6, false, p);
      case PixelIconType.lock:
        canvas.drawRect(Rect.fromLTWH(0.22 * s, 0.46 * s, 0.56 * s, 0.38 * s), p);
        canvas.drawArc(Rect.fromLTWH(0.32 * s, 0.18 * s, 0.36 * s, 0.36 * s), math.pi, math.pi, false, p);
      case PixelIconType.fingerprint:
        canvas.drawArc(Rect.fromCircle(center: o(0.50, 0.52), radius: 0.32 * s), math.pi, math.pi, false, p);
        canvas.drawArc(Rect.fromCircle(center: o(0.50, 0.52), radius: 0.20 * s), math.pi, math.pi, false, p);
        canvas.drawLine(o(0.50, 0.48), o(0.50, 0.78), p);
      case PixelIconType.backspace:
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
      case PixelIconType.calendar:
        canvas.drawRect(Rect.fromLTWH(0.16 * s, 0.24 * s, 0.68 * s, 0.60 * s), p);
        canvas.drawLine(o(0.16, 0.42), o(0.84, 0.42), p);
        canvas.drawLine(o(0.34, 0.14), o(0.34, 0.30), p);
        canvas.drawLine(o(0.66, 0.14), o(0.66, 0.30), p);
      case PixelIconType.edit:
        canvas.drawLine(o(0.22, 0.78), o(0.76, 0.24), p);
        canvas.drawLine(o(0.62, 0.18), o(0.82, 0.38), p);
        canvas.drawLine(o(0.18, 0.82), o(0.34, 0.82), p);
      case PixelIconType.trash:
        canvas.drawLine(o(0.20, 0.26), o(0.80, 0.26), p);
        canvas.drawRect(Rect.fromLTWH(0.28 * s, 0.26 * s, 0.44 * s, 0.58 * s), p);
        canvas.drawLine(o(0.42, 0.40), o(0.42, 0.70), p);
        canvas.drawLine(o(0.58, 0.40), o(0.58, 0.70), p);
      case PixelIconType.copy:
        canvas.drawRect(Rect.fromLTWH(0.32 * s, 0.32 * s, 0.50 * s, 0.50 * s), p);
        canvas.drawLine(o(0.18, 0.68), o(0.18, 0.18), p);
        canvas.drawLine(o(0.18, 0.18), o(0.68, 0.18), p);
      case PixelIconType.close:
        canvas.drawLine(o(0.24, 0.24), o(0.76, 0.76), p);
        canvas.drawLine(o(0.76, 0.24), o(0.24, 0.76), p);
      case PixelIconType.chevronRight:
        final cr = Path()
          ..moveTo(0.38 * s, 0.24 * s)
          ..lineTo(0.66 * s, 0.50 * s)
          ..lineTo(0.38 * s, 0.76 * s);
        canvas.drawPath(cr, p);
      case PixelIconType.trophy:
        canvas.drawRect(Rect.fromLTWH(0.26 * s, 0.18 * s, 0.48 * s, 0.34 * s), p);
        canvas.drawLine(o(0.50, 0.52), o(0.50, 0.76), p);
        canvas.drawLine(o(0.30, 0.78), o(0.70, 0.78), p);
      case PixelIconType.timer:
        canvas.drawCircle(o(0.50, 0.54), 0.32 * s, p);
        canvas.drawLine(o(0.40, 0.14), o(0.60, 0.14), p);
        canvas.drawLine(o(0.50, 0.54), o(0.50, 0.34), p);
        canvas.drawLine(o(0.50, 0.54), o(0.66, 0.54), p);
      case PixelIconType.quest:
        canvas.drawRect(Rect.fromLTWH(0.20 * s, 0.16 * s, 0.60 * s, 0.68 * s), p);
        canvas.drawLine(o(0.50, 0.30), o(0.50, 0.56), p);
        canvas.drawRect(Rect.fromLTWH(0.46 * s, 0.66 * s, 0.08 * s, 0.08 * s), f);
    }
  }

  @override
  bool shouldRepaint(covariant _PixelIconPainter old) =>
      old.type != type || old.color != color;
}
