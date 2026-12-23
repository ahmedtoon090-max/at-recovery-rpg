import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/pixel_icons.dart';
import '../../../core/theme/snes_rpg_theme.dart';
import '../../home/application/rpg_controller.dart';
import '../../home/domain/rpg_models.dart';
import '../domain/jitai_engine.dart';

/// Fast 10-second Ecological Momentary Assessment (EMA) Urge & Mood Logger.
/// Feeds directly into the JITAI adaptive prescription algorithm.
Future<String?> showUrgeMoodSheet(
  BuildContext context, {
  String? initialTactic,
}) {
  return showModalBottomSheet<String>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _UrgeMoodSheet(initialTactic: initialTactic),
  );
}

class _UrgeMoodSheet extends ConsumerStatefulWidget {
  const _UrgeMoodSheet({this.initialTactic});
  final String? initialTactic;

  @override
  ConsumerState<_UrgeMoodSheet> createState() => _UrgeMoodSheetState();
}

class _UrgeMoodSheetState extends ConsumerState<_UrgeMoodSheet> {
  String _mood = kUrgeMoods[1]; // Bored
  int _urgeBefore = 6;
  int _urgeAfter = 2;
  late String _tactic = widget.initialTactic ?? JitaiEngine.kTrackedTactics.first;
  bool _defeated = true;
  final _noteCtrl = TextEditingController();

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await ref.read(rpgControllerProvider.notifier).logUrgeMood(
          mood: _mood,
          intensityBefore: _urgeBefore,
          intensityAfter: _urgeAfter,
          tacticUsed: _tactic,
          defeated: _defeated,
          note: _noteCtrl.text.trim(),
        );
    if (mounted) {
      final drop = (_urgeBefore - _urgeAfter).clamp(0, 10);
      Navigator.of(context).pop(
        'Mood & Urge logged ($_mood, drop -$drop). JITAI Sage updated! +20 XP, +10 G.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final SnesPalette p = ref.watch<SnesPalette>(snesPaletteProvider);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        constraints: const BoxConstraints(maxHeight: 680),
        decoration: BoxDecoration(
          color: p.panel,
          border: Border(top: BorderSide(color: p.borderInk, width: 3)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    PixelIcon(PixelIconType.brain, size: 20, color: p.emerald),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text('LOG MOOD & URGE (EMA)', style: p.pixel(12)),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        width: 40,
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: p.panelInset,
                          border: Border.all(color: p.borderInk, width: 2),
                        ),
                        child: PixelIcon(PixelIconType.close, size: 16, color: p.ink),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Every check-in trains your JITAI Sage to prescribe the exact tactic that lowers your urges fastest.',
                  style: p.body(12, color: p.inkMuted),
                ),
                const SizedBox(height: 14),

                Text('CURRENT MOOD', style: p.pixel(9.5, color: p.gold)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final m in kUrgeMoods)
                      GestureDetector(
                        onTap: () => setState(() => _mood = m),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                          decoration: BoxDecoration(
                            color: _mood == m ? p.emerald : p.panelInset,
                            border: Border.all(color: p.borderInk, width: 1.8),
                          ),
                          child: Text(
                            m,
                            style: p.body(
                              12,
                              color: _mood == m
                                  ? (p.isNight ? const Color(0xFF0A1014) : Colors.white)
                                  : p.ink,
                              weight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),

                _IntensityPicker(
                  p: p,
                  label: 'URGE INTENSITY BEFORE (1-10)',
                  value: _urgeBefore,
                  activeColor: p.crimson,
                  onChanged: (v) => setState(() {
                    _urgeBefore = v;
                    if (_urgeAfter > v) _urgeAfter = v;
                  }),
                ),
                const SizedBox(height: 12),
                _IntensityPicker(
                  p: p,
                  label: 'URGE INTENSITY AFTER (1-10)',
                  value: _urgeAfter,
                  activeColor: p.emerald,
                  onChanged: (v) => setState(() => _urgeAfter = v),
                ),
                const SizedBox(height: 14),

                Text('TACTIC USED', style: p.pixel(9.5, color: p.gold)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final t in JitaiEngine.kTrackedTactics)
                      GestureDetector(
                        onTap: () => setState(() => _tactic = t),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                          decoration: BoxDecoration(
                            color: _tactic == t ? p.gold : p.panelInset,
                            border: Border.all(color: p.borderInk, width: 1.8),
                          ),
                          child: Text(
                            t,
                            style: p.body(
                              11.5,
                              color: _tactic == t ? const Color(0xFF231810) : p.ink,
                              weight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: JrpgButton(
                        label: 'URGE DEFEATED',
                        compact: true,
                        color: _defeated ? p.emerald : p.panelInset,
                        textColor: _defeated ? null : p.inkMuted,
                        onTap: () => setState(() => _defeated = true),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: JrpgButton(
                        label: 'STILL FIGHTING',
                        compact: true,
                        color: !_defeated ? p.amber : p.panelInset,
                        textColor: !_defeated ? const Color(0xFF231810) : p.inkMuted,
                        onTap: () => setState(() => _defeated = false),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _noteCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Quick note (optional)',
                    hintText: 'What triggered it or helped most?',
                  ),
                ),
                const SizedBox(height: 14),
                JrpgButton(
                  label: 'SAVE EMA LOG (+20 XP)',
                  color: p.emerald,
                  icon: PixelIcon(
                    PixelIconType.check,
                    size: 16,
                    color: p.isNight ? const Color(0xFF0A1014) : Colors.white,
                  ),
                  onTap: _save,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _IntensityPicker extends StatelessWidget {
  const _IntensityPicker({
    required this.p,
    required this.label,
    required this.value,
    required this.activeColor,
    required this.onChanged,
  });

  final SnesPalette p;
  final String label;
  final int value;
  final Color activeColor;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: p.pixel(9, color: p.inkMuted))),
            Text('$value/10', style: p.mono(12, color: activeColor)),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            for (var i = 1; i <= 10; i++)
              Expanded(
                child: GestureDetector(
                  onTap: () => onChanged(i),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 1.5),
                    height: 30,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: i <= value ? activeColor : p.panelInset,
                      border: Border.all(color: p.borderInk, width: 1.4),
                    ),
                    child: Text(
                      '$i',
                      style: p.mono(
                        10,
                        color: i <= value
                            ? (activeColor == p.emerald && p.isNight
                                ? const Color(0xFF0A1014)
                                : Colors.white)
                            : p.inkMuted,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
