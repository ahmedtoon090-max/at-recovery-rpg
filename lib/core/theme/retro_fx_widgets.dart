import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'pixel_icons.dart';
import 'snes_rpg_theme.dart';

/// Floating retro RPG reward popup event (+XP, +Gold, Raid Hit, Level Up!).
class FloatingRewardEvent {
  const FloatingRewardEvent({
    required this.id,
    required this.headline,
    this.subline,
    this.isLevelUp = false,
  });

  final int id;
  final String headline;
  final String? subline;
  final bool isLevelUp;
}

class FloatingRewardNotifier extends Notifier<FloatingRewardEvent?> {
  int _seq = 0;
  Timer? _clearTimer;

  @override
  FloatingRewardEvent? build() {
    ref.onDispose(() => _clearTimer?.cancel());
    return null;
  }

  void show({
    required String headline,
    String? subline,
    bool isLevelUp = false,
  }) {
    final nextId = ++_seq;
    _clearTimer?.cancel();
    state = FloatingRewardEvent(
      id: nextId,
      headline: headline,
      subline: subline,
      isLevelUp: isLevelUp,
    );
    _clearTimer = Timer(Duration(milliseconds: isLevelUp ? 3200 : 2100), () {
      if (!ref.mounted) return;
      if (state?.id == nextId) {
        state = null;
      }
    });
  }
}

final floatingRewardProvider =
    NotifierProvider<FloatingRewardNotifier, FloatingRewardEvent?>(
  FloatingRewardNotifier.new,
);

/// Global transform-only floating pixel reward popup & 16-bit LEVEL UP! banner.
class FloatingRewardOverlay extends ConsumerWidget {
  const FloatingRewardOverlay({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final event = ref.watch(floatingRewardProvider);
    final p = ref.watch(snesPaletteProvider);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Stack(
      children: [
        child,
        if (event != null)
          Positioned(
            top: 56,
            left: 16,
            right: 16,
            child: IgnorePointer(
              child: Center(
                child: TweenAnimationBuilder<double>(
                  key: ValueKey<int>(event.id),
                  tween: Tween<double>(begin: reduceMotion ? 1.0 : 0.0, end: 1.0),
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeOutBack,
                  builder: (context, t, child) => Transform.translate(
                    offset: Offset(0, (1 - t) * 18),
                    child: Opacity(opacity: t.clamp(0.0, 1.0), child: child),
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: event.isLevelUp ? p.gold : const Color(0xFF10183B),
                      border: Border.all(
                        color: event.isLevelUp ? const Color(0xFF1A120B) : p.gold,
                        width: 2.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.65),
                          offset: const Offset(0, 4),
                          blurRadius: 0,
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          event.headline,
                          textAlign: TextAlign.center,
                          style: p.pixel(
                            event.isLevelUp ? 12.5 : 10.5,
                            color: event.isLevelUp ? const Color(0xFF1A120B) : p.gold,
                          ),
                        ),
                        if (event.subline != null) ...[
                          const SizedBox(height: 3),
                          Text(
                            event.subline!,
                            textAlign: TextAlign.center,
                            style: p.body(
                              11.5,
                              color: event.isLevelUp
                                  ? const Color(0xFF1A120B)
                                  : Colors.white,
                              weight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Classic 16-bit JRPG Portrait Dialogue Box with protruding Name Tag,
/// character-by-character typewriter text (tap to instant-reveal), and blinking `▼`.
class TypewriterDialogueBox extends ConsumerStatefulWidget {
  const TypewriterDialogueBox({
    super.key,
    required this.speaker,
    required this.text,
    this.portraitAsset,
    this.accentColor,
    this.trailingAction,
    this.onDarkBackdrop = false,
  });

  final String speaker;
  final String text;
  final String? portraitAsset;
  final Color? accentColor;
  final Widget? trailingAction;
  final bool onDarkBackdrop;

  @override
  ConsumerState<TypewriterDialogueBox> createState() => _TypewriterDialogueBoxState();
}

class _TypewriterDialogueBoxState extends ConsumerState<TypewriterDialogueBox> {
  Timer? _timer;
  int _visibleChars = 0;

  @override
  void initState() {
    super.initState();
    _startTyping();
  }

  @override
  void didUpdateWidget(covariant TypewriterDialogueBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text || oldWidget.speaker != widget.speaker) {
      _startTyping();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTyping() {
    _timer?.cancel();
    _visibleChars = 0;
    _timer = Timer.periodic(const Duration(milliseconds: 16), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_visibleChars >= widget.text.length) {
        t.cancel();
        return;
      }
      setState(() => _visibleChars = (_visibleChars + 2).clamp(0, widget.text.length));
    });
  }

  void _revealAll() {
    _timer?.cancel();
    if (_visibleChars < widget.text.length) {
      setState(() => _visibleChars = widget.text.length);
    }
  }

  @override
  Widget build(BuildContext context) {
    final SnesPalette p = ref.watch<SnesPalette>(snesPaletteProvider);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final shown = reduceMotion
        ? widget.text
        : widget.text.substring(0, _visibleChars.clamp(0, widget.text.length));
    final done = shown.length >= widget.text.length;
    final accent = widget.accentColor ?? p.gold;
    final bg = widget.onDarkBackdrop ? const Color(0xFF101738) : null;
    final textColor = widget.onDarkBackdrop ? Colors.white : p.ink;

    return GestureDetector(
      onTap: _revealAll,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Protruding SNES Name Tag
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: accent,
              border: Border(
                top: BorderSide(color: p.borderInk, width: 2),
                left: BorderSide(color: p.borderInk, width: 2),
                right: BorderSide(color: p.borderInk, width: 2),
              ),
            ),
            child: Text(
              widget.speaker.toUpperCase(),
              style: p.pixel(
                8.5,
                color: p.isDmg
                    ? const Color(0xFF9BBC0F)
                    : (accent == p.crimson ? Colors.white : const Color(0xFF140F0A)),
              ),
            ),
          ),
          JrpgWindow(
            color: bg,
            accentBorder: accent,
            padding: const EdgeInsets.all(12),
            showStuds: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (widget.portraitAsset != null) ...[
                      Container(
                        width: 52,
                        height: 52,
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0C122B),
                          border: Border.all(color: accent, width: 2),
                        ),
                        child: Image.asset(
                          widget.portraitAsset!,
                          fit: BoxFit.contain,
                          filterQuality: FilterQuality.none,
                        ),
                      ),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: Text(
                        shown,
                        style: p.body(12.5, color: textColor, weight: FontWeight.w600),
                      ),
                    ),
                    if (done)
                      Padding(
                        padding: const EdgeInsets.only(left: 6, top: 2),
                        child: BlinkingPixelCursor(color: accent, glyph: '▼', size: 9),
                      ),
                  ],
                ),
                if (widget.trailingAction != null) ...[
                  const SizedBox(height: 10),
                  widget.trailingAction!,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Classic 5-Heart Pixel HP Row (Zelda / SNES RPG life meter).
class PixelHeartRow extends ConsumerWidget {
  const PixelHeartRow({super.key, required this.hp});
  final int hp;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(snesPaletteProvider);
    final lit = (hp / 20).ceil().clamp(0, 5);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 5; i++) ...[
          PixelIcon(
            PixelIconType.heart,
            size: 15,
            color: i < lit ? p.crimson : p.borderMuted.withValues(alpha: 0.45),
          ),
          if (i < 4) const SizedBox(width: 3),
        ],
        const SizedBox(width: 6),
        Text('$hp/100', style: p.mono(10.5, color: p.inkMuted)),
      ],
    );
  }
}
