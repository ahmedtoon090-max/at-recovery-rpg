import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/snes_rpg_theme.dart';
import '../../home/domain/rpg_models.dart';

/// Interactive 16-Bit Tile-Painted Overworld Map (Chrono Trigger / FF6 world map feel).
/// Renders pixel trees, mountains, river, winding golden road across 7 regions
/// (Day 1 -> Day 365), tappable shrine nodes, and an animated Hero marker.
class PixelOverworldCanvas extends ConsumerStatefulWidget {
  const PixelOverworldCanvas({
    super.key,
    required this.hero,
    required this.nowUtc,
    required this.onClaimChest,
  });

  final RpgHeroState hero;
  final DateTime nowUtc;
  final ValueChanged<OverworldMilestoneDef> onClaimChest;

  @override
  ConsumerState<PixelOverworldCanvas> createState() => _PixelOverworldCanvasState();
}

class _PixelOverworldCanvasState extends ConsumerState<PixelOverworldCanvas>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;

  // 7 major region nodes normalized (x, y) across the 16-bit map canvas
  static const List<({int milestoneIdx, double x, double y})> _nodes = [
    (milestoneIdx: 0, x: 0.12, y: 0.78), // Day 1 Ember Meadow
    (milestoneIdx: 1, x: 0.25, y: 0.56), // Day 3 72h Gate
    (milestoneIdx: 2, x: 0.39, y: 0.72), // Day 7 Whispering Woods
    (milestoneIdx: 4, x: 0.53, y: 0.44), // Day 21 Iron Ridge
    (milestoneIdx: 5, x: 0.67, y: 0.66), // Day 30 One-Month Bastion
    (milestoneIdx: 7, x: 0.80, y: 0.38), // Day 60 Lantern Spire
    (milestoneIdx: 8, x: 0.90, y: 0.22), // Day 90 Sovereign Crown
  ];

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  void _openNodePopup(SnesPalette p, OverworldMilestoneDef m, bool reached, bool claimed) {
    showDialog<void>(
      context: context,
      useRootNavigator: true,
      builder: (ctx) => CallbackShortcuts(
        bindings: <ShortcutActivator, VoidCallback>{
          const SingleActivator(LogicalKeyboardKey.escape): () =>
              Navigator.of(ctx, rootNavigator: true).maybePop(),
        },
        child: Focus(
          autofocus: true,
          child: Dialog(
            backgroundColor: Colors.transparent,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: JrpgWindow(
                accentBorder: reached ? p.gold : p.borderOuter,
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('DAY ${m.day}: ${m.shrineName.toUpperCase()}', style: p.pixel(11, color: p.gold)),
                    const SizedBox(height: 4),
                    Text(m.region, style: p.body(12, color: p.emerald, weight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    Text(m.brainChange, style: p.body(12.5)),
                    const SizedBox(height: 10),
                    Text(
                      'Shrine Chest: +${m.chestXp} XP, +${m.chestGold} Gold',
                      style: p.mono(11, color: p.gold),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (reached && !claimed)
                          JrpgButton(
                            label: 'OPEN CHEST',
                            compact: true,
                            color: p.gold,
                            textColor: const Color(0xFF1A120B),
                            onTap: () {
                              Navigator.of(ctx, rootNavigator: true).pop();
                              widget.onClaimChest(m);
                            },
                          ),
                        JrpgButton(
                          label: 'CLOSE',
                          compact: true,
                          outlined: true,
                          onTap: () => Navigator.of(ctx, rootNavigator: true).pop(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final SnesPalette p = ref.watch<SnesPalette>(snesPaletteProvider);
    final days = widget.hero.currentDays(widget.nowUtc);

    var currentNodeIndex = 0;
    for (var i = 0; i < _nodes.length; i++) {
      final m = kOverworldMilestones[_nodes[i].milestoneIdx];
      if (days >= m.day) currentNodeIndex = i;
    }

    return Container(
      height: 210,
      decoration: BoxDecoration(
        color: const Color(0xFF17362A),
        border: Border.all(color: p.borderOuter, width: 3),
        boxShadow: [
          BoxShadow(
            color: p.shadowInk.withValues(alpha: 0.55),
            offset: const Offset(0, 4),
            blurRadius: 0,
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final h = constraints.maxHeight;
          final heroNode = _nodes[currentNodeIndex];

          return Stack(
            children: [
              // 1. Tile-Painted 16-bit World Terrain & Winding Road
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _anim,
                  builder: (context, _) => CustomPaint(
                    painter: _PixelOverworldPainter(
                      phase: _anim.value,
                      nodes: _nodes,
                      currentNodeIndex: currentNodeIndex,
                    ),
                  ),
                ),
              ),

              // 2. Tappable Region Shrine Nodes
              for (var i = 0; i < _nodes.length; i++)
                Builder(
                  builder: (context) {
                    final n = _nodes[i];
                    final m = kOverworldMilestones[n.milestoneIdx];
                    final reached = days >= m.day;
                    final claimed = widget.hero.claimedMilestoneDays.contains(m.day);
                    return Positioned(
                      left: (n.x * w) - 20,
                      top: (n.y * h) - 18,
                      child: GestureDetector(
                        onTap: () => _openNodePopup(p, m, reached, claimed),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 24,
                              height: 24,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: claimed
                                    ? const Color(0xFF34E0A1)
                                    : reached
                                        ? const Color(0xFFFFCA4B)
                                        : const Color(0xFF1F2A4D),
                                border: Border.all(color: const Color(0xFF0A0F24), width: 2),
                              ),
                              child: Text(
                                '${m.day}',
                                style: p.mono(
                                  9,
                                  color: reached ? const Color(0xFF140F0A) : Colors.white,
                                ),
                              ),
                            ),
                            Container(
                              margin: const EdgeInsets.only(top: 2),
                              padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
                              color: const Color(0xFF0A0F24).withValues(alpha: 0.82),
                              child: Text(
                                'D${m.day}',
                                style: p.pixel(7, color: const Color(0xFFFFE599)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),

              // 3. Animated Hero Sprite Standing on Current Region
              AnimatedBuilder(
                animation: _anim,
                builder: (context, _) {
                  final bob = math.sin(_anim.value * math.pi * 2) * 3.0;
                  return Positioned(
                    left: (heroNode.x * w) - 18,
                    top: (heroNode.y * h) - 48 + bob,
                    child: IgnorePointer(
                      child: Image.asset(
                        ThemeAssets.heroAvatar,
                        width: 36,
                        height: 36,
                        filterQuality: FilterQuality.none,
                      ),
                    ),
                  );
                },
              ),

              // 4. Top-Left Map Legend Plaque
              Positioned(
                top: 8,
                left: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0E1538).withValues(alpha: 0.9),
                    border: Border.all(color: const Color(0xFFFFCA4B), width: 1.8),
                  ),
                  child: Text(
                    'TAP ANY SHRINE NODE',
                    style: p.pixel(7.5, color: const Color(0xFFFFE599)),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _PixelOverworldPainter extends CustomPainter {
  const _PixelOverworldPainter({
    required this.phase,
    required this.nodes,
    required this.currentNodeIndex,
  });

  final double phase;
  final List<({int milestoneIdx, double x, double y})> nodes;
  final int currentNodeIndex;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Pixel Meadow Base + Biome Bands
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), Paint()..color = const Color(0xFF214A34));
    // Northern alpine highland
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h * 0.34), Paint()..color = const Color(0xFF243B5C));
    // Winding pixel river
    final riverP = Paint()..color = const Color(0xFF2E7BA6);
    for (var y = 0.0; y < h; y += 8) {
      final rx = w * 0.46 + math.sin(y / 28) * 18;
      canvas.drawRect(Rect.fromLTWH(rx, y, 16, 9), riverP);
    }

    // 2. Pixel Pine Trees & Mountain Peaks
    final treeDark = Paint()..color = const Color(0xFF143322);
    final treeLight = Paint()..color = const Color(0xFF337349);
    for (var i = 0; i < 16; i++) {
      final tx = ((i * 61 + 14) % w.toInt()).toDouble();
      final ty = h * 0.38 + ((i * 29) % (h * 0.52).toInt());
      canvas.drawRect(Rect.fromLTWH(tx, ty, 10, 8), treeDark);
      canvas.drawRect(Rect.fromLTWH(tx + 2, ty - 5, 6, 6), treeLight);
    }
    final mtnP = Paint()..color = const Color(0xFF475C82);
    final snowP = Paint()..color = const Color(0xFFD8E4FF);
    for (var i = 0; i < 7; i++) {
      final mx = (i * (w / 7)) + 16;
      final my = 22.0 + (i % 2) * 10;
      canvas.drawRect(Rect.fromLTWH(mx, my, 24, 16), mtnP);
      canvas.drawRect(Rect.fromLTWH(mx + 6, my - 6, 12, 8), snowP);
    }

    // 3. Winding Pixel Road Connecting All 7 Region Nodes
    for (var i = 0; i < nodes.length - 1; i++) {
      final a = Offset(nodes[i].x * w, nodes[i].y * h);
      final b = Offset(nodes[i + 1].x * w, nodes[i + 1].y * h);
      final lit = i < currentNodeIndex;
      final roadPaint = Paint()
        ..color = lit ? const Color(0xFFFFCA4B) : const Color(0xFF8B7A62)
        ..strokeWidth = 5
        ..style = PaintingStyle.stroke;
      canvas.drawLine(a, b, roadPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _PixelOverworldPainter old) =>
      old.phase != phase || old.currentNodeIndex != currentNodeIndex;
}
