import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/pixel_icons.dart';
import '../../../core/theme/snes_rpg_theme.dart';
import '../application/rpg_controller.dart';
import '../domain/rpg_models.dart';

/// Fast 3-step 16-Bit Character Creation:
/// 1. Hero Name, Class (Paladin/Ranger/Sage/Monk) & Starting Pixel Pet
/// 2. Personal Vow ("Why I Am Quitting")
/// 3. Danger Window & Day/Night Palette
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
  String _classId = 'paladin';
  String _petId = 'pet_fox';
  String _dangerTime = kDangerTimes.first;
  SnesTimeMode _mode = SnesTimeMode.day;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _whyCtrl.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await ref.read(rpgControllerProvider.notifier).completeOnboarding(
          heroName: _nameCtrl.text,
          heroClassId: _classId,
          petId: _petId,
          whyQuitting: _whyCtrl.text,
          dangerTime: _dangerTime,
          mode: _mode,
        );
  }

  @override
  Widget build(BuildContext context) {
    final SnesPalette p = ref.watch<SnesPalette>(snesPaletteProvider);
    return Scaffold(
      backgroundColor: p.ground,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('CHARACTER CREATION (${_step + 1}/3)', style: p.pixel(11, color: p.emerald)),
                  const SizedBox(height: 6),
                  Text(
                    _step == 0
                        ? 'FORGE YOUR HERO'
                        : _step == 1
                            ? 'SEAL YOUR VOW'
                            : 'CAMP WATCH SETTINGS',
                    style: p.pixel(17).copyWith(height: 1.4),
                  ),
                  const SizedBox(height: 20),
                  JrpgWindow(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_step == 0) ...[
                          TextField(
                            controller: _nameCtrl,
                            decoration: const InputDecoration(labelText: 'Hero Name'),
                          ),
                          const SizedBox(height: 14),
                          Text('HERO CLASS', style: p.pixel(10, color: p.inkMuted)),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final c in kHeroClasses)
                                GestureDetector(
                                  onTap: () => setState(() => _classId = c.id),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: _classId == c.id ? p.emerald : p.panelInset,
                                      border: Border.all(color: p.borderInk, width: 2),
                                    ),
                                    child: Text(
                                      c.name.toUpperCase(),
                                      style: p.pixel(
                                        9.5,
                                        color: _classId == c.id
                                            ? (p.isNight ? const Color(0xFF0A1014) : Colors.white)
                                            : p.ink,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            heroClassById(_classId).perk,
                            style: p.body(12, color: p.inkMuted),
                          ),
                          const SizedBox(height: 14),
                          Text('STARTING PIXEL PET', style: p.pixel(10, color: p.inkMuted)),
                          const SizedBox(height: 8),
                          for (final pet in kPixelPets)
                            GestureDetector(
                              onTap: () => setState(() => _petId = pet.id),
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: _petId == pet.id ? p.emerald.withValues(alpha: 0.16) : p.panelInset,
                                  border: Border.all(
                                    color: _petId == pet.id ? p.emerald : p.borderMuted,
                                    width: 2,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Image.asset(pet.asset, width: 42, height: 42, filterQuality: FilterQuality.none),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(pet.name, style: p.pixel(10.5)),
                                          Text(pet.tagline, style: p.body(11.5, color: p.inkMuted)),
                                        ],
                                      ),
                                    ),
                                    if (_petId == pet.id)
                                      PixelIcon(PixelIconType.check, size: 18, color: p.emerald),
                                  ],
                                ),
                              ),
                            ),
                        ] else if (_step == 1) ...[
                          Text(
                            'Your vow appears in Boss Battle Mode whenever an urge tries to bargain.',
                            style: p.body(13, color: p.inkMuted),
                          ),
                          const SizedBox(height: 14),
                          TextField(
                            controller: _whyCtrl,
                            maxLines: 4,
                            decoration: const InputDecoration(labelText: 'Why I Am Quitting'),
                          ),
                        ] else ...[
                          Text('PRIMARY DANGER WINDOW', style: p.pixel(10, color: p.inkMuted)),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final dt in kDangerTimes)
                                GestureDetector(
                                  onTap: () => setState(() => _dangerTime = dt),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: _dangerTime == dt ? p.gold : p.panelInset,
                                      border: Border.all(color: p.borderInk, width: 1.8),
                                    ),
                                    child: Text(
                                      dt,
                                      style: p.body(
                                        12,
                                        color: _dangerTime == dt ? const Color(0xFF231810) : p.ink,
                                        weight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text('CAMP LIGHTING', style: p.pixel(10, color: p.inkMuted)),
                          const SizedBox(height: 8),
                          for (final m in SnesTimeMode.values)
                            GestureDetector(
                              onTap: () {
                                setState(() => _mode = m);
                                ref.read(snesTimeModeProvider.notifier).setMode(m);
                              },
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: _mode == m ? p.emerald.withValues(alpha: 0.16) : p.panelInset,
                                  border: Border.all(
                                    color: _mode == m ? p.emerald : p.borderMuted,
                                    width: 2,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(m.label, style: p.pixel(10.5)),
                                          Text(m.subtitle, style: p.body(11.5, color: p.inkMuted)),
                                        ],
                                      ),
                                    ),
                                    if (_mode == m)
                                      PixelIcon(PixelIconType.check, size: 18, color: p.emerald),
                                  ],
                                ),
                              ),
                            ),
                        ],
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            if (_step > 0) ...[
                              Expanded(
                                child: JrpgButton(
                                  label: 'BACK',
                                  outlined: true,
                                  onTap: () => setState(() => _step -= 1),
                                ),
                              ),
                              const SizedBox(width: 10),
                            ],
                            Expanded(
                              flex: 2,
                              child: JrpgButton(
                                label: _step < 2 ? 'NEXT' : 'ENTER CAMP',
                                color: p.emerald,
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
