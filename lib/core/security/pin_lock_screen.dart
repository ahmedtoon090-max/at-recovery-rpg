import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/home/application/guild_controller.dart';
import '../theme/retro_icons.dart';
import '../theme/retro_theme.dart';

class PinLockScreen extends ConsumerStatefulWidget {
  const PinLockScreen({super.key, required this.biometricsEnabled});

  final bool biometricsEnabled;

  @override
  ConsumerState<PinLockScreen> createState() => _PinLockScreenState();
}

class _PinLockScreenState extends ConsumerState<PinLockScreen> {
  String _pin = '';
  String? _error;

  Future<void> _onDigit(String d) async {
    if (_pin.length >= 4) return;
    HapticFeedback.selectionClick();
    setState(() {
      _pin += d;
      _error = null;
    });
    if (_pin.length == 4) {
      final ok = await ref.read(guildControllerProvider.notifier).unlockWithPin(_pin);
      if (!ok && mounted) {
        HapticFeedback.heavyImpact();
        setState(() {
          _pin = '';
          _error = 'Incorrect PIN. Try again.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = ref.watch(paletteProvider);
    return Scaffold(
      backgroundColor: p.scaffoldBg,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 340),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: RetroCard(
                padding: const EdgeInsets.all(22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    RetroIcon(RetroIconType.lock, size: 32, color: p.accent),
                    const SizedBox(height: 12),
                    Text('ATP Pomodoro', style: p.heading(18)),
                    const SizedBox(height: 6),
                    Text('Enter your 4-digit PIN', style: p.body(13, color: p.textSecondary)),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(4, (i) {
                        final filled = i < _pin.length;
                        return Container(
                          margin: const EdgeInsets.symmetric(horizontal: 10),
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: filled ? p.cleanEmerald : Colors.transparent,
                            border: Border.all(
                              color: filled ? p.cleanEmerald : p.border,
                              width: 2,
                            ),
                          ),
                        );
                      }),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 10),
                      Text(_error!, style: p.body(12, color: p.danger, weight: FontWeight.w600)),
                    ],
                    const SizedBox(height: 22),
                    Wrap(
                      spacing: 12,
                      runSpacing: 10,
                      alignment: WrapAlignment.center,
                      children: [
                        for (final d in ['1', '2', '3', '4', '5', '6', '7', '8', '9'])
                          _PinKey(label: d, palette: p, onTap: () => _onDigit(d)),
                        if (widget.biometricsEnabled)
                          _PinIconKey(
                            icon: RetroIconType.fingerprint,
                            palette: p,
                            onTap: () => ref.read(guildControllerProvider.notifier).unlockWithBiometrics(),
                          )
                        else
                          const SizedBox(width: 68, height: 52),
                        _PinKey(label: '0', palette: p, onTap: () => _onDigit('0')),
                        _PinIconKey(
                          icon: RetroIconType.backspace,
                          palette: p,
                          onTap: () {
                            if (_pin.isNotEmpty) {
                              setState(() => _pin = _pin.substring(0, _pin.length - 1));
                            }
                          },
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
}

class _PinKey extends StatelessWidget {
  const _PinKey({required this.label, required this.palette, required this.onTap});
  final String label;
  final RetroPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 68,
        height: 52,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: palette.cardSubBg,
          borderRadius: BorderRadius.circular(palette.radius),
          border: Border.all(color: palette.border, width: 1.8),
        ),
        child: Text(label, style: palette.mono(19)),
      ),
    );
  }
}

class _PinIconKey extends StatelessWidget {
  const _PinIconKey({required this.icon, required this.palette, required this.onTap});
  final RetroIconType icon;
  final RetroPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 68,
        height: 52,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: palette.cardSubBg,
          borderRadius: BorderRadius.circular(palette.radius),
          border: Border.all(color: palette.border, width: 1.8),
        ),
        child: RetroIcon(icon, size: 20, color: palette.textSecondary),
      ),
    );
  }
}
