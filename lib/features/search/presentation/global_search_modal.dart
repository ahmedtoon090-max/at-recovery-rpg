import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/pixel_icons.dart';
import '../../../core/theme/snes_rpg_theme.dart';
import '../../home/application/rpg_controller.dart';
import '../../home/domain/rpg_models.dart';

/// Opens the Global RPG Search / Command Palette (triggered by top Search icon
/// or Ctrl+K on desktop) searching across Journal Scrolls, Relapses/Triggers,
/// Overworld Milestones, Science Codex, IF-THEN Spells, Gear/Pets, and Trophies.
Future<void> showGlobalRpgSearch(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => const _GlobalSearchDialog(),
  );
}

enum _SearchCat { all, journal, relapses, milestones, codex, spells, armory, trophies }

class _SearchHit {
  const _SearchHit({
    required this.category,
    required this.title,
    required this.subtitle,
    required this.route,
  });

  final _SearchCat category;
  final String title;
  final String subtitle;
  final String route;
}

class _GlobalSearchDialog extends ConsumerStatefulWidget {
  const _GlobalSearchDialog();

  @override
  ConsumerState<_GlobalSearchDialog> createState() => _GlobalSearchDialogState();
}

class _GlobalSearchDialogState extends ConsumerState<_GlobalSearchDialog> {
  final _ctrl = TextEditingController();
  String _query = '';
  _SearchCat _cat = _SearchCat.all;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  List<_SearchHit> _buildIndex(RpgHeroState hero, DateTime nowUtc) {
    final hits = <_SearchHit>[];
    for (final s in hero.activeScrolls) {
      hits.add(_SearchHit(
        category: _SearchCat.journal,
        title: s.title,
        subtitle: '${s.mood}: ${s.whatHelped.isNotEmpty ? s.whatHelped : s.howCompleted}',
        route: '/journal',
      ));
    }
    for (final c in hero.activeAbcChains) {
      hits.add(_SearchHit(
        category: _SearchCat.journal,
        title: 'ABC Chain: ${c.antecedent}',
        subtitle: 'Replacement: ${c.replacementAction}',
        route: '/journal',
      ));
    }
    for (final r in hero.activeRelapses) {
      hits.add(_SearchHit(
        category: _SearchCat.relapses,
        title: '${r.isFullRelapse ? 'Relapse' : 'Close Call'} (${r.triggers.join(', ')})',
        subtitle: '${formatDateKey(r.timestampUtc)} | ${r.contextDevice}: ${r.note}',
        route: '/map',
      ));
    }
    for (final m in kOverworldMilestones) {
      hits.add(_SearchHit(
        category: _SearchCat.milestones,
        title: 'Day ${m.day}: ${m.shrineName}',
        subtitle: '${m.region} | ${m.brainChange}',
        route: '/map',
      ));
    }
    for (final l in kScienceLessons) {
      hits.add(_SearchHit(
        category: _SearchCat.codex,
        title: '${l.title} (${l.tag})',
        subtitle: l.summary,
        route: '/guild',
      ));
    }
    for (final sp in hero.activeSpells) {
      hits.add(_SearchHit(
        category: _SearchCat.spells,
        title: 'IF ${sp.triggerCue}',
        subtitle: 'THEN ${sp.actionPlan}',
        route: '/guild',
      ));
    }
    for (final g in kGearItems) {
      hits.add(_SearchHit(
        category: _SearchCat.armory,
        title: '${g.name} (${g.slot})',
        subtitle: '${g.bonus} (${g.costGold} G)',
        route: '/guild',
      ));
    }
    for (final pet in kPixelPets) {
      hits.add(_SearchHit(
        category: _SearchCat.armory,
        title: 'Pet: ${pet.name}',
        subtitle: '${pet.tagline} (${pet.costGold} G)',
        route: '/guild',
      ));
    }
    for (final tr in kTrophies) {
      final unlocked = tr.isUnlocked(hero, nowUtc);
      hits.add(_SearchHit(
        category: _SearchCat.trophies,
        title: '${tr.title} [${unlocked ? 'UNLOCKED' : 'LOCKED'}]',
        subtitle: tr.desc,
        route: '/guild',
      ));
    }
    return hits;
  }

  @override
  Widget build(BuildContext context) {
    final SnesPalette p = ref.watch<SnesPalette>(snesPaletteProvider);
    final hero = ref.watch(rpgControllerProvider).value?.hero;
    if (hero == null) return const SizedBox.shrink();

    final nowUtc = clock.now().toUtc();
    final all = _buildIndex(hero, nowUtc);
    final q = _query.trim().toLowerCase();
    final filtered = all.where((h) {
      if (_cat != _SearchCat.all && h.category != _cat) return false;
      if (q.isEmpty) return true;
      return h.title.toLowerCase().contains(q) || h.subtitle.toLowerCase().contains(q);
    }).take(25).toList();

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.of(context, rootNavigator: true).maybePop(),
      },
      child: Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600, maxHeight: 580),
        child: JrpgWindow(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  PixelIcon(PixelIconType.search, size: 18, color: p.emerald),
                  const SizedBox(width: 8),
                  Expanded(child: Text('RPG GLOBAL SEARCH', style: p.pixel(12.5))),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => Navigator.of(context, rootNavigator: true).maybePop(),
                    child: Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      child: PixelIcon(PixelIconType.close, size: 18, color: p.inkMuted),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _ctrl,
                autofocus: true,
                onChanged: (v) => setState(() => _query = v),
                decoration: const InputDecoration(
                  hintText: 'Search scrolls, triggers, milestones, codex, spells, gear...',
                  isDense: true,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final c in _SearchCat.values)
                    GestureDetector(
                      onTap: () => setState(() => _cat = c),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                        decoration: BoxDecoration(
                          color: _cat == c ? p.emerald : p.panelInset,
                          border: Border.all(color: p.borderInk, width: 1.6),
                        ),
                        child: Text(
                          c.name.toUpperCase(),
                          style: p.pixel(
                            8.5,
                            color: _cat == c
                                ? (p.isNight ? const Color(0xFF0A1014) : Colors.white)
                                : p.ink,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Text(
                          'No matching RPG records found for "$_query".',
                          style: p.body(13, color: p.inkMuted),
                        ),
                      )
                    : ListView.separated(
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (ctx, i) {
                          final item = filtered[i];
                          return GestureDetector(
                            onTap: () {
                              Navigator.of(context).pop();
                              context.go(item.route);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: p.panelInset,
                                border: Border.all(color: p.borderMuted, width: 1.6),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${item.category.name.toUpperCase()} | ${item.title}',
                                          style: p.body(12.5, weight: FontWeight.w700),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          item.subtitle,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: p.body(11.5, color: p.inkMuted),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  PixelIcon(PixelIconType.chevronRight, size: 15, color: p.inkMuted),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    ),
    );
  }
}
