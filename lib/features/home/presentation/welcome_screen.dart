import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/seed_theme.dart';
import '../../orb/orb_stages.dart';
import '../../orb/seed_orb_3d.dart';
import '../application/seed_controller.dart';
import '../domain/seed_models.dart';

/// Calm 3-step welcome ritual before landing directly on the 3D Orb.
class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  int _step = 0;
  final _nameCtrl = TextEditingController();
  final _whyCtrl = TextEditingController(
    text: 'Reclaim my focus, peace of mind, and self-respect.',
  );
  String _dangerTrigger = 'Late Night';

  @override
  void dispose() {
    _nameCtrl.dispose();
    _whyCtrl.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await ref.read(seedControllerProvider.notifier).completeWelcome(
          name: _nameCtrl.text,
          whyQuitting: _whyCtrl.text,
          mainTrigger: _dangerTrigger,
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SeedColors.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(3, (i) {
                      final active = i <= _step;
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: i == _step ? 28 : 10,
                        height: 6,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(99),
                          color: active ? SeedColors.emerald : SeedColors.borderStrong,
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 24),
                  Center(
                    child: Safe3DOrbViewport(
                      stage: kSeedOrbStages[_step],
                      size: 170,
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (_step == 0) ...[
                    Text('Welcome to calm.', style: SeedType.display(28), textAlign: TextAlign.center),
                    const SizedBox(height: 8),
                    Text(
                      'What should we call you? Everything stays private on your device.',
                      style: SeedType.body(14.5),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 22),
                    TextField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(hintText: 'Your first name (optional)'),
                    ),
                  ] else if (_step == 1) ...[
                    Text('Why are you quitting?', style: SeedType.display(26), textAlign: TextAlign.center),
                    const SizedBox(height: 8),
                    Text(
                      'We will surface this exact vow whenever an urge hits.',
                      style: SeedType.body(14.5),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 22),
                    TextField(
                      controller: _whyCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(hintText: 'Write your personal reason...'),
                    ),
                  ] else ...[
                    Text('Main danger trigger?', style: SeedType.display(26), textAlign: TextAlign.center),
                    const SizedBox(height: 8),
                    Text(
                      'Pick the moment urges hit hardest so we tailor your panic tools.',
                      style: SeedType.body(14.5),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      alignment: WrapAlignment.center,
                      children: [
                        for (final trig in kCommonTriggers)
                          ChoiceChip(
                            label: Text(trig),
                            selected: _dangerTrigger == trig,
                            onSelected: (_) => setState(() => _dangerTrigger = trig),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 28),
                  SeedPillButton(
                    label: _step < 2 ? 'Continue' : 'Begin My Reset',
                    onTap: _step < 2 ? () => setState(() => _step++) : _finish,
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
