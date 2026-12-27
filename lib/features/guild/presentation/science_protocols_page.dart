import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/pixel_icons.dart';
import '../../../core/theme/retro_fx_widgets.dart';
import '../../../core/theme/snes_rpg_theme.dart';
import '../../home/application/rpg_controller.dart';
import '../../home/domain/rpg_models.dart';

/// Dedicated Evidence-Based Quitting Lab (v13.0):
/// 1. Fortress Perimeter Armor (ICD-11 CSBD Stimulus Control - lowers live JITAI Risk!)
/// 2. DBT TIPP Rapid-Reset Skill Deck (Temperature, Intense Exercise, Paced Breathing, Muscle Drop)
/// 3. Future-Self Vision Crystal Editor (Episodic Future Thinking - reverses delay discounting)
/// 4. Identity Creed Forge ("I do not..." - Patrick & Hagtvedt Empowerment)
class ScienceProtocolsPage extends ConsumerStatefulWidget {
  const ScienceProtocolsPage({super.key});

  @override
  ConsumerState<ScienceProtocolsPage> createState() => _ScienceProtocolsPageState();
}

class _ScienceProtocolsPageState extends ConsumerState<ScienceProtocolsPage> {
  final _creedCtrl = TextEditingController();
  final _v1Ctrl = TextEditingController();
  final _v2Ctrl = TextEditingController();
  final _v3Ctrl = TextEditingController();
  bool _loaded = false;
  String? _activeTippId;
  int _tippSecsLeft = 0;
  Timer? _tippTimer;
  String? _status;

  @override
  void dispose() {
    _tippTimer?.cancel();
    _creedCtrl.dispose();
    _v1Ctrl.dispose();
    _v2Ctrl.dispose();
    _v3Ctrl.dispose();
    super.dispose();
  }

  void _syncInitial(RpgHeroState hero) {
    if (_loaded) return;
    _loaded = true;
    _creedCtrl.text = hero.identityCreed;
    final v = hero.futureVisions;
    _v1Ctrl.text = v.isNotEmpty ? v[0] : kDefaultFutureVisions[0];
    _v2Ctrl.text = v.length > 1 ? v[1] : kDefaultFutureVisions[1];
    _v3Ctrl.text = v.length > 2 ? v[2] : kDefaultFutureVisions[2];
  }

  void _startTipp(({String id, String letter, String title, int seconds, String instruction}) s) {
    _tippTimer?.cancel();
    setState(() {
      _activeTippId = s.id;
      _tippSecsLeft = s.seconds;
    });
    _tippTimer = Timer.periodic(const Duration(seconds: 1), (t) async {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_tippSecsLeft <= 1) {
        t.cancel();
        setState(() {
          _activeTippId = null;
          _tippSecsLeft = 0;
          _status = 'DBT TIPP "${s.title}" complete! +25 XP, +15 G, -30 Raid DMG.';
        });
        await ref.read(rpgControllerProvider.notifier).completeTippSkill(s.title);
      } else {
        setState(() => _tippSecsLeft -= 1);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final SnesPalette p = ref.watch<SnesPalette>(snesPaletteProvider);
    final hero = ref.watch(rpgControllerProvider).value?.hero;
    if (hero == null) return const SizedBox.shrink();
    _syncInitial(hero);
    final ctrl = ref.read(rpgControllerProvider.notifier);

    return Scaffold(
      backgroundColor: p.ground,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: p.panel,
                        border: Border.all(color: p.borderOuter, width: 2),
                      ),
                      child: Text('BACK', style: p.pixel(9.5)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'RECOVERY SCIENCE LAB',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: p.pixel(12.5),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 700),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_status != null) ...[
                          JrpgWindow(
                            accentBorder: p.emerald,
                            padding: const EdgeInsets.all(12),
                            showStuds: false,
                            child: Text(_status!, style: p.body(12.5, weight: FontWeight.w700)),
                          ),
                          const SizedBox(height: 12),
                        ],

                        // 1. FORTRESS PERIMETER ARMOR (STIMULUS CONTROL)
                        JrpgWindow(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  PixelIcon(PixelIconType.shield, size: 18, color: p.emerald),
                                  const SizedBox(width: 8),
                                  Expanded(child: Text('FORTRESS PERIMETER ARMOR', style: p.pixel(10.5))),
                                  Text('${hero.perimeterArmorPercent}%', style: p.mono(12, color: p.emerald)),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'ICD-11 CSBD Stimulus Control: engineering physical friction before cues fire lowers your live JITAI Risk Score.',
                                style: p.body(12, color: p.inkMuted),
                              ),
                              const SizedBox(height: 8),
                              JrpgBar(
                                label: 'PERIMETER DEFENSE',
                                valueText: '${hero.perimeterDefenses.length}/${kPerimeterDefenses.length}',
                                progress: hero.perimeterArmorPercent / 100.0,
                                fillColor: p.emerald,
                              ),
                              const SizedBox(height: 10),
                              for (final d in kPerimeterDefenses) ...[
                                Builder(
                                  builder: (context) {
                                    final on = hero.perimeterDefenses.contains(d.id);
                                    return GestureDetector(
                                      onTap: () => ctrl.togglePerimeterDefense(d.id),
                                      child: Container(
                                        margin: const EdgeInsets.only(bottom: 8),
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: on ? p.emerald.withValues(alpha: 0.16) : p.panelInset,
                                          border: Border.all(
                                            color: on ? p.emerald : p.borderMuted,
                                            width: 1.8,
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 22,
                                              height: 22,
                                              alignment: Alignment.center,
                                              color: on ? p.emerald : p.panel,
                                              child: on
                                                  ? PixelIcon(
                                                      PixelIconType.check,
                                                      size: 13,
                                                      color: p.isNight ? const Color(0xFF071018) : Colors.white,
                                                    )
                                                  : null,
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(d.title, style: p.body(13, weight: FontWeight.w700)),
                                                  Text(d.detail, style: p.body(11.5, color: p.inkMuted)),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            Text('-${d.riskDrop} RISK', style: p.mono(10, color: p.gold)),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ],
                          ),
                        ),

                        const SizedBox(height: 14),

                        // 2. DBT TIPP RAPID-RESET SKILL DECK
                        JrpgWindow(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  PixelIcon(PixelIconType.flame, size: 18, color: p.crimson),
                                  const SizedBox(width: 8),
                                  Expanded(child: Text('DBT TIPP CRISIS DECK', style: p.pixel(10.5))),
                                  Text('${hero.tippResetsCompleted} DONE', style: p.mono(10.5, color: p.gold)),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'When an urge hits 8-10/10, reset your nervous system physically first using DBT TIPP:',
                                style: p.body(12, color: p.inkMuted),
                              ),
                              const SizedBox(height: 10),
                              for (final s in kTippSkills) ...[
                                Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: p.panelInset,
                                    border: Border.all(
                                      color: _activeTippId == s.id ? p.gold : p.borderMuted,
                                      width: 1.8,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            width: 26,
                                            height: 26,
                                            alignment: Alignment.center,
                                            color: p.crimson,
                                            child: Text(s.letter, style: p.pixel(11, color: Colors.white)),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(child: Text(s.title, style: p.pixel(10))),
                                          JrpgButton(
                                            label: _activeTippId == s.id ? '${_tippSecsLeft}S' : 'START ${s.seconds}S',
                                            compact: true,
                                            color: _activeTippId == s.id ? p.gold : p.emerald,
                                            textColor: _activeTippId == s.id ? const Color(0xFF1A120B) : null,
                                            onTap: () => _startTipp(s),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(s.instruction, style: p.body(12, color: p.inkMuted)),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),

                        const SizedBox(height: 14),

                        // 3. FUTURE-SELF VISION CRYSTAL (EPISODIC FUTURE THINKING)
                        JrpgWindow(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  PixelIcon(PixelIconType.crown, size: 18, color: p.gold),
                                  const SizedBox(width: 8),
                                  Expanded(child: Text('FUTURE-SELF VISION CRYSTAL (EFT)', style: p.pixel(10.5))),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Episodic Future Thinking reverses delay discounting. These 3 vivid scenes power your VISION CRYSTAL Crit in Boss Battles:',
                                style: p.body(12, color: p.inkMuted),
                              ),
                              const SizedBox(height: 10),
                              TextField(controller: _v1Ctrl, maxLines: 2, decoration: const InputDecoration(labelText: '30-Day Future Scene')),
                              const SizedBox(height: 8),
                              TextField(controller: _v2Ctrl, maxLines: 2, decoration: const InputDecoration(labelText: '90-Day Future Scene')),
                              const SizedBox(height: 8),
                              TextField(controller: _v3Ctrl, maxLines: 2, decoration: const InputDecoration(labelText: '1-Year Future Scene')),
                              const SizedBox(height: 10),
                              JrpgButton(
                                label: 'CHARGE VISION CRYSTAL',
                                color: p.gold,
                                textColor: const Color(0xFF1A120B),
                                onTap: () async {
                                  await ctrl.saveFutureVisions([_v1Ctrl.text, _v2Ctrl.text, _v3Ctrl.text]);
                                  if (mounted) setState(() => _status = 'Vision Crystal charged! Use it inside the Urge Boss Arena.');
                                },
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 14),

                        // 4. IDENTITY CREED FORGE ("I DO NOT...")
                        TypewriterDialogueBox(
                          speaker: 'PATRICK & HAGTVEDT (2012)',
                          portraitAsset: ThemeAssets.heroAvatar,
                          accentColor: p.cobalt,
                          text: 'Saying "I cannot" feels like deprivation. Saying "I do not" anchors an empowered identity that stops relapse spirals.',
                        ),
                        const SizedBox(height: 10),
                        JrpgWindow(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text('IDENTITY CREED FORGE', style: p.pixel(10.5, color: p.gold)),
                              const SizedBox(height: 8),
                              TextField(
                                controller: _creedCtrl,
                                maxLines: 2,
                                decoration: const InputDecoration(
                                  labelText: 'Your "I do not..." Creed',
                                  hintText: 'I do not trade my clarity and self-respect for pixels.',
                                ),
                              ),
                              const SizedBox(height: 10),
                              JrpgButton(
                                label: 'FORGE IDENTITY CREED',
                                color: p.emerald,
                                onTap: () async {
                                  await ctrl.updateIdentityCreed(_creedCtrl.text);
                                  if (mounted) setState(() => _status = 'Identity Creed updated on Camp & Boss Arena!');
                                },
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
          ],
        ),
      ),
    );
  }
}
