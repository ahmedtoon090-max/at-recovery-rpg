import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/retro_icons.dart';
import '../../../core/theme/retro_theme.dart';
import '../application/guild_controller.dart';
import '../domain/quit_porn_models.dart';

/// Fast 3-step onboarding: Hero Name, Starting Pixel Pet, and Why I'm Quitting.
class SetupScreen extends ConsumerStatefulWidget {
  const SetupScreen({super.key});

  @override
  ConsumerState<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends ConsumerState<SetupScreen> {
  final _nameCtrl = TextEditingController(text: 'Lantern Hero');
  final _whyCtrl = TextEditingController(
    text: 'Reclaim my focus, self-respect, and clear mind every day.',
  );
  int _step = 0;
  String _selectedPet = 'pet_fox';

  @override
  void dispose() {
    _nameCtrl.dispose();
    _whyCtrl.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await ref.read(guildControllerProvider.notifier).completeSetup(
          heroName: _nameCtrl.text,
          petId: _selectedPet,
          whyQuitting: _whyCtrl.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final p = ref.watch(paletteProvider);
    return Scaffold(
      backgroundColor: p.scaffoldBg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(p.radius),
                    child: Container(
                      height: 120,
                      decoration: BoxDecoration(
                        border: Border.all(color: p.border, width: 2),
                        borderRadius: BorderRadius.circular(p.radius),
                      ),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset(ThemeAssets.heroBannerBg, fit: BoxFit.cover),
                          Container(color: p.bannerPlum.withValues(alpha: 0.55)),
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Image.asset(
                                  ThemeAssets.heroAvatar,
                                  width: 68,
                                  height: 68,
                                  filterQuality: FilterQuality.none,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'CLEAN QUEST SETUP',
                                        style: p.heading(15, color: Colors.white),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Step ${_step + 1} of 3 · 100% Private & Local',
                                        style: p.body(12, color: const Color(0xFFE2DAF7)),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  RetroCard(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_step == 0) ...[
                          Text('1. NAME YOUR HERO', style: p.heading(15)),
                          const SizedBox(height: 8),
                          Text(
                            'Your name appears on your guild banner and milestone scrolls.',
                            style: p.body(13, color: p.textSecondary),
                          ),
                          const SizedBox(height: 14),
                          TextField(
                            controller: _nameCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Hero Name',
                              hintText: 'e.g. Lantern Hero',
                            ),
                          ),
                        ] else if (_step == 1) ...[
                          Text('2. PICK YOUR PIXEL PET', style: p.heading(15)),
                          const SizedBox(height: 8),
                          Text(
                            'Your companion stands guard beside your clean streak timer.',
                            style: p.body(13, color: p.textSecondary),
                          ),
                          const SizedBox(height: 14),
                          for (final pet in kPixelPets) ...[
                            GestureDetector(
                              onTap: () => setState(() => _selectedPet = pet.id),
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: _selectedPet == pet.id
                                      ? p.accent.withValues(alpha: 0.14)
                                      : p.cardSubBg,
                                  borderRadius: BorderRadius.circular(p.radius),
                                  border: Border.all(
                                    color: _selectedPet == pet.id ? p.accent : p.borderSoft,
                                    width: 2,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Image.asset(
                                      pet.asset,
                                      width: 48,
                                      height: 48,
                                      filterQuality: FilterQuality.none,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(pet.name, style: p.heading(13)),
                                          const SizedBox(height: 2),
                                          Text(pet.tagline, style: p.body(12, color: p.textSecondary)),
                                        ],
                                      ),
                                    ),
                                    if (_selectedPet == pet.id)
                                      RetroIcon(RetroIconType.check, size: 20, color: p.cleanEmerald),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ] else ...[
                          Text('3. WHY I AM QUITTING', style: p.heading(15)),
                          const SizedBox(height: 8),
                          Text(
                            'Shown during Panic Boss SOS when an urge tries to bargain.',
                            style: p.body(13, color: p.textSecondary),
                          ),
                          const SizedBox(height: 14),
                          TextField(
                            controller: _whyCtrl,
                            maxLines: 3,
                            decoration: const InputDecoration(
                              labelText: 'My Personal Vow',
                            ),
                          ),
                        ],
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            if (_step > 0) ...[
                              Expanded(
                                child: RetroButton(
                                  label: 'BACK',
                                  outlined: true,
                                  onTap: () => setState(() => _step -= 1),
                                ),
                              ),
                              const SizedBox(width: 10),
                            ],
                            Expanded(
                              flex: 2,
                              child: RetroButton(
                                label: _step < 2 ? 'NEXT' : 'START CLEAN STREAK',
                                color: _step < 2 ? p.accent : p.cleanEmerald,
                                onTap: _step < 2
                                    ? () => setState(() => _step += 1)
                                    : _finish,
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
