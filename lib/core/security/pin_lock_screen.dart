import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/home/application/seed_controller.dart';
import '../theme/app_icons.dart';
import '../theme/seed_theme.dart';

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
      final ok = await ref.read(seedControllerProvider.notifier).unlockWithPin(_pin);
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
    return Scaffold(
      backgroundColor: SeedColors.bg,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 340),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SeedIcon(SeedIconType.lock, size: 32, color: SeedColors.emerald),
                  const SizedBox(height: 14),
                  Text('ATP Pomodoro', style: SeedType.display(22)),
                  const SizedBox(height: 6),
                  Text('Enter your 4-digit PIN', style: SeedType.body(14)),
                  const SizedBox(height: 24),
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
                          color: filled ? SeedColors.emerald : Colors.transparent,
                          border: Border.all(
                            color: filled ? SeedColors.emerald : SeedColors.borderStrong,
                            width: 1.6,
                          ),
                        ),
                      );
                    }),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(_error!, style: SeedType.body(13, color: SeedColors.panicCoral)),
                  ],
                  const SizedBox(height: 28),
                  Wrap(
                    spacing: 16,
                    runSpacing: 14,
                    alignment: WrapAlignment.center,
                    children: [
                      for (final d in ['1', '2', '3', '4', '5', '6', '7', '8', '9'])
                        _PinKey(label: d, onTap: () => _onDigit(d)),
                      if (widget.biometricsEnabled)
                        _PinIconKey(
                          icon: SeedIconType.fingerprint,
                          onTap: () => ref.read(seedControllerProvider.notifier).unlockWithBiometrics(),
                        )
                      else
                        const SizedBox(width: 72, height: 58),
                      _PinKey(label: '0', onTap: () => _onDigit('0')),
                      _PinIconKey(
                        icon: SeedIconType.backspace,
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
    );
  }
}

class _PinKey extends StatelessWidget {
  const _PinKey({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SeedPressScale(
      onTap: onTap,
      child: Container(
        width: 72,
        height: 58,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: SeedColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: SeedColors.border),
        ),
        child: Text(label, style: SeedType.mono(20)),
      ),
    );
  }
}

class _PinIconKey extends StatelessWidget {
  const _PinIconKey({required this.icon, required this.onTap});
  final SeedIconType icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SeedPressScale(
      onTap: onTap,
      child: Container(
        width: 72,
        height: 58,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: SeedColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: SeedColors.border),
        ),
        child: SeedIcon(icon, size: 22, color: SeedColors.textSecondary),
      ),
    );
  }
}
