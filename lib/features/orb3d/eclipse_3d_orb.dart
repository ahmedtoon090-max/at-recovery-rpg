import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme_engine.dart';
import '../../core/theme/rpg_sigils.dart';
import '../../core/theme/rpg_widgets.dart';
import 'safe_3d_viewport.dart';

/// Interactive 3D Evolving Vitality Orb ("The Eclipse Core") card + modal inspector.
class EclipseCoreOrbCard extends ConsumerWidget {
  const EclipseCoreOrbCard({
    super.key,
    required this.streakDays,
    this.breathScale = 1.0,
    this.compact = false,
  });

  final int streakDays;
  final double breathScale;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(activeThemeSpecProvider);
    final tier = orbTierForDays(streakDays);

    return OrnateRpgFrame(
      accentColor: tier.coreColor,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              RpgSigil(
                RpgSigilType.orb3d,
                size: 18,
                color: tier.coreColor,
                pixelStyle: theme.isPixel,
                glow: true,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      theme.formatSystemTitle('ECLIPSE CORE · TIER ${tier.tier}'),
                      style: theme.displayStyle(size: 13, color: tier.coreColor),
                    ),
                    Text(
                      '${tier.title} — ${tier.subtitle}',
                      style: TextStyle(fontSize: 11, color: theme.textSecondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Text(
                'DRAG 3D',
                style: theme.monoStyle(size: 10, color: theme.gold),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Safe3DViewport(
            tier: tier,
            breathScale: breathScale,
            height: compact ? 150 : 210,
          ),
        ],
      ),
    );
  }
}

/// Full-screen 3D Relic / Boss Trophy pedestal inspector modal.
Future<void> showRelic3DInspector(
  BuildContext context, {
  required String title,
  required String subtitle,
  required int tierIndex,
}) {
  final spec = kOrbTierSpecs[tierIndex.clamp(0, kOrbTierSpecs.length - 1)];
  return showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: const Color(0xFF0A0F22),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: spec.accentColor.withValues(alpha: 0.7)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                RpgSigil(RpgSigilType.orb3d, size: 20, color: spec.accentColor, glow: true),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFF8FAFC),
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.of(ctx).pop(),
                  child: const RpgSigil(RpgSigilType.close, size: 18, color: Color(0xFF94A3B8)),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Safe3DViewport(tier: spec, isRelicPedestal: true, height: 220),
            const SizedBox(height: 8),
            const Text(
              'Drag to orbit · Double-tap to zoom',
              style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
            ),
          ],
        ),
      ),
    ),
  );
}
