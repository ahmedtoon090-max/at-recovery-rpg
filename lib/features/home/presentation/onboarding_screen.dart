import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_icons.dart';
import '../../../core/theme/v10_theme.dart';
import '../application/recovery_controller.dart';
import '../domain/recovery_models.dart';

/// Calm, fast 3-step onboarding:
/// 1. Hero Name + Pick Pixel Pet
/// 2. Your "Why I'm Quitting" Vow
/// 3. Primary Danger Time & Theme Pick
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _nameCtrl = TextEditingController(text: 'Lantern Hero');
  final _whyCtrl = TextEditingController(
    text: 'Reclaim my focus, self-respect, and clear mind every day.',
  );
  int _step = 0;
  String _petId = 'pet_fox';
  String _dangerTime = kDangerTimes.first;
  AppThemeMode _theme = AppThemeMode.retroRpgLight;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _whyCtrl.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await ref.read(recoveryControllerProvider.notifier).completeOnboarding(
          heroName: _nameCtrl.text,
          petId: _petId,
          whyQuitting: _whyCtrl.text,
          dangerTime: _dangerTime,
          theme: _theme,
        );
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette p = ref.watch<AppPalette>(appPaletteProvider);
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'STEP ${_step + 1} OF 3',
                    style: p.mono(11, color: p.accent),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _step == 0
                        ? 'Name Your Hero & Companion'
                        : _step == 1
                            ? 'Why You Are Quitting'
                            : 'Danger Time & Theme',
                    style: p.heading(22),
                  ),
                  const SizedBox(height: 18),
                  AppCard(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_step == 0) ...[
                          TextField(
                            controller: _nameCtrl,
                            decoration: const InputDecoration(labelText: 'Hero Name'),
                          ),
                          const SizedBox(height: 16),
                          Text('Pick Starting Pixel Pet', style: p.body(13, color: p.textSecondary, weight: FontWeight.w600)),
                          const SizedBox(height: 10),
                          for (final pet in kPixelPets)
                            GestureDetector(
                              onTap: () => setState(() => _petId = pet.id),
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: _petId == pet.id ? p.accent.withValues(alpha: 0.14) : p.surfaceAlt,
                                  borderRadius: BorderRadius.circular(p.radius),
                                  border: Border.all(
                                    color: _petId == pet.id ? p.accent : p.borderSoft,
                                    width: p.borderWidth,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Image.asset(pet.asset, width: 44, height: 44, filterQuality: FilterQuality.none),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(pet.name, style: p.heading(13)),
                                          Text(pet.tagline, style: p.body(12, color: p.textSecondary)),
                                        ],
                                      ),
                                    ),
                                    if (_petId == pet.id)
                                      AppIcon(AppIconType.check, size: 18, color: p.emerald),
                                  ],
                                ),
                              ),
                            ),
                        ] else if (_step == 1) ...[
                          Text(
                            'Your vow appears during Panic Mode whenever an urge tries to bargain.',
                            style: p.body(13, color: p.textSecondary),
                          ),
                          const SizedBox(height: 14),
                          TextField(
                            controller: _whyCtrl,
                            maxLines: 4,
                            decoration: const InputDecoration(labelText: 'My Personal Vow'),
                          ),
                        ] else ...[
                          Text('Primary Danger Window', style: p.body(13, color: p.textSecondary, weight: FontWeight.w600)),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final dt in kDangerTimes)
                                GestureDetector(
                                  onTap: () => setState(() => _dangerTime = dt),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: _dangerTime == dt ? p.accent : p.surfaceAlt,
                                      borderRadius: BorderRadius.circular(p.radius),
                                      border: Border.all(color: p.borderSoft),
                                    ),
                                    child: Text(
                                      dt,
                                      style: p.body(
                                        12,
                                        color: _dangerTime == dt ? Colors.white : p.textPrimary,
                                        weight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text('Visual Theme', style: p.body(13, color: p.textSecondary, weight: FontWeight.w600)),
                          const SizedBox(height: 8),
                          for (final m in AppThemeMode.values)
                            GestureDetector(
                              onTap: () {
                                setState(() => _theme = m);
                                ref.read(activeThemeProvider.notifier).setMode(m);
                              },
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: _theme == m ? p.accent.withValues(alpha: 0.14) : p.surfaceAlt,
                                  borderRadius: BorderRadius.circular(p.radius),
                                  border: Border.all(
                                    color: _theme == m ? p.accent : p.borderSoft,
                                    width: p.borderWidth,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(m.label, style: p.heading(12)),
                                          Text(m.subtitle, style: p.body(11, color: p.textSecondary)),
                                        ],
                                      ),
                                    ),
                                    if (_theme == m)
                                      AppIcon(AppIconType.check, size: 18, color: p.emerald),
                                  ],
                                ),
                              ),
                            ),
                        ],
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            if (_step > 0) ...[
                              Expanded(
                                child: AppButton(
                                  label: 'BACK',
                                  outlined: true,
                                  onTap: () => setState(() => _step -= 1),
                                ),
                              ),
                              const SizedBox(width: 10),
                            ],
                            Expanded(
                              flex: 2,
                              child: AppButton(
                                label: _step < 2 ? 'CONTINUE' : 'BEGIN RECOVERY',
                                color: _step < 2 ? p.accent : p.emerald,
                                textColor: _step == 2 ? const Color(0xFF070A12) : null,
                                onTap: _step < 2 ? () => setState(() => _step += 1) : _finish,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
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
