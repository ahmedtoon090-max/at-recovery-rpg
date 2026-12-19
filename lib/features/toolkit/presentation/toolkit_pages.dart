import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/theme/app_icons.dart';
import '../../../core/theme/v10_theme.dart';
import '../../home/application/recovery_controller.dart';
import '../../home/domain/recovery_models.dart';
import '../../sync/recovery_sync_service.dart';

/// Shared clean back-header scaffold for all 7 focused Toolkit sub-pages.
class _ToolkitSubScaffold extends ConsumerWidget {
  const _ToolkitSubScaffold({
    required this.title,
    required this.child,
    this.trailing,
  });

  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette p = ref.watch<AppPalette>(appPaletteProvider);
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                      decoration: BoxDecoration(
                        color: p.surface,
                        borderRadius: BorderRadius.circular(p.radius),
                        border: Border.all(color: p.borderSoft),
                      ),
                      child: Text('BACK', style: p.mono(11, color: p.textPrimary)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: p.heading(16),
                    ),
                  ),
                  ?trailing,
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 680),
                    child: child,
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

/// 1. HERO ARMORY & PIXEL PETS
class ArmoryPage extends ConsumerStatefulWidget {
  const ArmoryPage({super.key});
  @override
  ConsumerState<ArmoryPage> createState() => _ArmoryPageState();
}

class _ArmoryPageState extends ConsumerState<ArmoryPage> {
  final _rwTitle = TextEditingController();
  final _rwCost = TextEditingController(text: '60');
  String? _msg;

  @override
  void dispose() {
    _rwTitle.dispose();
    _rwCost.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette p = ref.watch<AppPalette>(appPaletteProvider);
    final data = ref.watch(recoveryControllerProvider).value?.data;
    if (data == null) return const SizedBox.shrink();
    final ctrl = ref.read(recoveryControllerProvider.notifier);

    return _ToolkitSubScaffold(
      title: 'HERO ARMORY & PETS',
      trailing: Text('${data.gold} G', style: p.mono(13, color: p.gold)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_msg != null) ...[
            AppCard(
              color: p.emerald.withValues(alpha: 0.14),
              borderColor: p.emerald,
              padding: const EdgeInsets.all(12),
              child: Text(_msg!, style: p.body(12.5, weight: FontWeight.w600)),
            ),
            const SizedBox(height: 14),
          ],
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('PIXEL PETS', style: p.heading(13)),
                const SizedBox(height: 12),
                for (final pet in kPixelPets)
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: p.surfaceAlt,
                      borderRadius: BorderRadius.circular(p.radius),
                      border: Border.all(
                        color: data.activePetId == pet.id ? p.emerald : p.borderSoft,
                      ),
                    ),
                    child: Row(
                      children: [
                        Image.asset(pet.asset, width: 46, height: 46, filterQuality: FilterQuality.none),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(pet.name, style: p.heading(12.5)),
                              Text(pet.tagline, style: p.body(11.5, color: p.textSecondary)),
                            ],
                          ),
                        ),
                        AppButton(
                          label: data.activePetId == pet.id
                              ? 'ACTIVE'
                              : data.ownedPets.contains(pet.id)
                                  ? 'EQUIP'
                                  : '${pet.costGold} G',
                          compact: true,
                          color: data.activePetId == pet.id ? p.emerald : p.accent,
                          textColor: data.activePetId == pet.id ? const Color(0xFF070A12) : null,
                          onTap: () async {
                            final r = await ctrl.buyOrEquipPet(pet);
                            if (mounted) setState(() => _msg = r);
                          },
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            child: Row(
              children: [
                AppIcon(AppIconType.potion, size: 26, color: p.ruby),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('HEALTH POTION (+15 HP)', style: p.heading(12.5)),
                      Text('Current HP: ${data.hp}/100', style: p.body(12, color: p.textSecondary)),
                    ],
                  ),
                ),
                AppButton(
                  label: '25 G',
                  compact: true,
                  color: p.ruby,
                  textColor: Colors.white,
                  onTap: () async {
                    final r = await ctrl.buyHealthPotion();
                    if (mounted) setState(() => _msg = r);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('HERO TITLES', style: p.heading(13)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final t in kHeroTitles)
                      AppButton(
                        label: data.equippedTitle == t.title
                            ? '${t.title} ✓'
                            : data.ownedTitles.contains(t.id)
                                ? t.title
                                : '${t.title} (${t.costGold}G)',
                        compact: true,
                        color: data.equippedTitle == t.title ? p.emerald : p.surfaceAlt,
                        textColor: data.equippedTitle == t.title
                            ? const Color(0xFF070A12)
                            : p.textPrimary,
                        onTap: () async {
                          final r = await ctrl.buyOrEquipTitle(t);
                          if (mounted) setState(() => _msg = r);
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('CUSTOM REAL-LIFE REWARDS', style: p.heading(13)),
                const SizedBox(height: 10),
                for (final rw in data.activeRewards)
                  Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: p.surfaceAlt,
                      borderRadius: BorderRadius.circular(p.radius),
                      border: Border.all(color: p.borderSoft),
                    ),
                    child: Row(
                      children: [
                        Expanded(child: Text(rw.title, style: p.body(13, weight: FontWeight.w600))),
                        AppButton(
                          label: 'CLAIM ${rw.costGold}G',
                          compact: true,
                          color: p.gold,
                          textColor: const Color(0xFF1F1633),
                          onTap: () async {
                            final r = await ctrl.claimCustomReward(rw);
                            if (mounted) setState(() => _msg = r);
                          },
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: TextField(
                        controller: _rwTitle,
                        decoration: const InputDecoration(labelText: 'Reward title', isDense: true),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _rwCost,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Gold', isDense: true),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                AppButton(
                  label: 'ADD CUSTOM REWARD',
                  onTap: () async {
                    await ctrl.addCustomReward(_rwTitle.text, int.tryParse(_rwCost.text) ?? 50);
                    _rwTitle.clear();
                    if (mounted) setState(() => _msg = 'Custom reward added!');
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 2. IF -> THEN COUNTER-SPELLS
class SpellsPage extends ConsumerStatefulWidget {
  const SpellsPage({super.key});
  @override
  ConsumerState<SpellsPage> createState() => _SpellsPageState();
}

class _SpellsPageState extends ConsumerState<SpellsPage> {
  final _ifCtrl = TextEditingController();
  final _thenCtrl = TextEditingController();

  @override
  void dispose() {
    _ifCtrl.dispose();
    _thenCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette p = ref.watch<AppPalette>(appPaletteProvider);
    final data = ref.watch(recoveryControllerProvider).value?.data;
    if (data == null) return const SizedBox.shrink();
    final ctrl = ref.read(recoveryControllerProvider.notifier);

    return _ToolkitSubScaffold(
      title: 'IF → THEN COUNTER-SPELLS',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final s in data.activeSpells) ...[
            AppCard(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('IF ${s.triggerCue}', style: p.body(13, weight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text('THEN ${s.actionPlan}', style: p.body(12.5, color: p.textSecondary)),
                      ],
                    ),
                  ),
                  Text('x${s.casts}', style: p.mono(11, color: p.gold)),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: () => ctrl.deleteSpell(s.id),
                    child: AppIcon(AppIconType.trash, size: 16, color: p.panicCoral),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 6),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('ADD NEW COUNTER-SPELL', style: p.heading(13)),
                const SizedBox(height: 10),
                TextField(controller: _ifCtrl, decoration: const InputDecoration(labelText: 'IF (trigger)...')),
                const SizedBox(height: 10),
                TextField(controller: _thenCtrl, decoration: const InputDecoration(labelText: 'THEN (immediate action)...')),
                const SizedBox(height: 12),
                AppButton(
                  label: 'SAVE COUNTER-SPELL',
                  color: p.emerald,
                  textColor: const Color(0xFF070A12),
                  onTap: () async {
                    await ctrl.addSpell(_ifCtrl.text, _thenCtrl.text);
                    _ifCtrl.clear();
                    _thenCtrl.clear();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 3. SCIENCE LIBRARY (15 NEUROSCIENCE LESSONS, +15 XP EACH)
class ScienceLibraryPage extends ConsumerWidget {
  const ScienceLibraryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette p = ref.watch<AppPalette>(appPaletteProvider);
    final data = ref.watch(recoveryControllerProvider).value?.data;
    if (data == null) return const SizedBox.shrink();
    final done = data.completedLessonIds.toSet();

    return _ToolkitSubScaffold(
      title: 'SCIENCE LIBRARY',
      trailing: Text('${done.length}/${kScienceLessons.length}', style: p.mono(12, color: p.emerald)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final l in kScienceLessons) ...[
            AppCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(l.title, style: p.heading(13.5))),
                      Text(
                        done.contains(l.id) ? 'DONE ✓' : '+15 XP',
                        style: p.mono(10.5, color: done.contains(l.id) ? p.emerald : p.gold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(l.tag.toUpperCase(), style: p.mono(9.5, color: p.accent)),
                  const SizedBox(height: 8),
                  Text(l.summary, style: p.body(13)),
                  const SizedBox(height: 6),
                  Text('Action: ${l.actionTip}', style: p.body(12, color: p.emerald, weight: FontWeight.w600)),
                  if (!done.contains(l.id)) ...[
                    const SizedBox(height: 10),
                    AppButton(
                      label: 'MARK COMPLETE (+15 XP)',
                      compact: true,
                      onTap: () => ref
                          .read(recoveryControllerProvider.notifier)
                          .completeScienceLesson(l.id),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

/// 4. CALM AUDIO PLAYER (OFFLINE WAV LOOPS + SLEEP TIMER)
class CalmAudioPage extends ConsumerStatefulWidget {
  const CalmAudioPage({super.key});
  @override
  ConsumerState<CalmAudioPage> createState() => _CalmAudioPageState();
}

class _CalmAudioPageState extends ConsumerState<CalmAudioPage> {
  int _sleepMins = 20;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = ref.watch<AppPalette>(appPaletteProvider);
    final audio = ref.watch(calmAudioProvider);

    return _ToolkitSubScaffold(
      title: 'CALM AUDIO PLAYER',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('SLEEP TIMER', style: p.mono(11, color: p.textSecondary)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final m in [10, 20, 30])
                      AppButton(
                        label: '$m MIN',
                        compact: true,
                        color: _sleepMins == m ? p.accent : p.surfaceAlt,
                        textColor: _sleepMins == m ? Colors.white : p.textPrimary,
                        onTap: () => setState(() => _sleepMins = m),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          for (final t in kAudioTracks) ...[
            AppCard(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  AppIcon(AppIconType.audio, size: 24, color: p.emerald),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(t.title, style: p.heading(13.5)),
                        Text(t.subtitle, style: p.body(12, color: p.textSecondary)),
                      ],
                    ),
                  ),
                  AppButton(
                    label: audio.isPlaying && audio.activeTrackId == t.id ? 'STOP' : 'PLAY',
                    compact: true,
                    color: audio.isPlaying && audio.activeTrackId == t.id ? p.panicCoral : p.emerald,
                    textColor: audio.isPlaying && audio.activeTrackId == t.id
                        ? Colors.white
                        : const Color(0xFF070A12),
                    onTap: () async {
                      if (audio.isPlaying && audio.activeTrackId == t.id) {
                        await audio.stop();
                      } else {
                        await audio.playTrack(t.id, t.asset, sleepMinutes: _sleepMins);
                      }
                      if (mounted) setState(() {});
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

/// 5. AI RECOVERY COACH & AI BRIDGE
class AiCoachPage extends ConsumerStatefulWidget {
  const AiCoachPage({super.key});
  @override
  ConsumerState<AiCoachPage> createState() => _AiCoachPageState();
}

class _AiCoachPageState extends ConsumerState<AiCoachPage> {
  final _promptCtrl = TextEditingController();
  final _urlCtrl = TextEditingController();
  final _keyCtrl = TextEditingController();
  final _modelCtrl = TextEditingController();
  final List<({bool isUser, String text})> _messages = [];
  bool _loading = false;
  bool _loadedVault = false;
  String? _status;

  @override
  void dispose() {
    _promptCtrl.dispose();
    _urlCtrl.dispose();
    _keyCtrl.dispose();
    _modelCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadVault() async {
    if (_loadedVault) return;
    _loadedVault = true;
    final cfg = await ref.read(recoveryControllerProvider.notifier).loadVaultConfig();
    if (!mounted) return;
    _urlCtrl.text = cfg.llmUrl;
    _keyCtrl.text = cfg.llmKey;
    _modelCtrl.text = cfg.llmModel;
  }

  Future<void> _send(RecoveryState data) async {
    final text = _promptCtrl.text.trim();
    if (text.isEmpty) return;
    _promptCtrl.clear();
    setState(() {
      _messages.add((isUser: true, text: text));
      _loading = true;
    });
    final nowUtc = clock.now().toUtc();
    String reply;
    if (_urlCtrl.text.trim().isNotEmpty && _keyCtrl.text.trim().isNotEmpty) {
      try {
        reply = await ref.read(recoverySyncProvider).askByokLlm(
              baseUrl: _urlCtrl.text,
              apiKey: _keyCtrl.text,
              model: _modelCtrl.text,
              state: data,
              userMessage: text,
              nowUtc: nowUtc,
            );
      } catch (_) {
        reply = RecoverySyncService.offlineCoachReply(data, text, nowUtc);
      }
    } else {
      reply = RecoverySyncService.offlineCoachReply(data, text, nowUtc);
    }
    if (!mounted) return;
    setState(() {
      _messages.add((isUser: false, text: reply));
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette p = ref.watch<AppPalette>(appPaletteProvider);
    final data = ref.watch(recoveryControllerProvider).value?.data;
    if (data == null) return const SizedBox.shrink();
    _loadVault();

    return _ToolkitSubScaffold(
      title: 'AI COACH & BRIDGE',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppButton(
            label: 'COPY FULL AI CONTEXT (MARKDOWN)',
            outlined: true,
            icon: AppIcon(AppIconType.copy, size: 15, color: p.textPrimary),
            onTap: () async {
              final md = RecoverySyncService.buildAiContextMarkdown(data, clock.now().toUtc());
              await Clipboard.setData(ClipboardData(text: md));
              setState(() => _status = 'Copied full recovery context for any external AI!');
            },
          ),
          if (_status != null) ...[
            const SizedBox(height: 10),
            Text(_status!, style: p.body(12, color: p.emerald, weight: FontWeight.w600)),
          ],
          const SizedBox(height: 14),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('OFFLINE CBT/ACT COACH', style: p.heading(13)),
                const SizedBox(height: 6),
                Text(
                  '100% free & private offline Socratic coach (or connect your own OpenAI-compatible key below).',
                  style: p.body(12, color: p.textSecondary),
                ),
                const SizedBox(height: 12),
                if (_messages.isEmpty)
                  Text(
                    'Ask about an urge, flatline, late-night routine, or relapse recovery.',
                    style: p.body(12.5, color: p.textSecondary),
                  )
                else
                  for (final m in _messages)
                    Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: m.isUser ? p.accent.withValues(alpha: 0.16) : p.surfaceAlt,
                        borderRadius: BorderRadius.circular(p.radius),
                      ),
                      child: Text(m.text, style: p.body(13)),
                    ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _promptCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Ask your coach...',
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    AppButton(
                      label: _loading ? '...' : 'SEND',
                      compact: true,
                      onTap: _loading ? null : () => _send(data),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('OPTIONAL BYOK LLM (ENCRYPTED VAULT)', style: p.heading(12)),
                const SizedBox(height: 10),
                TextField(controller: _urlCtrl, decoration: const InputDecoration(labelText: 'Base URL (e.g. https://api.openai.com/v1)', isDense: true)),
                const SizedBox(height: 8),
                TextField(controller: _keyCtrl, obscureText: true, decoration: const InputDecoration(labelText: 'API Key', isDense: true)),
                const SizedBox(height: 8),
                TextField(controller: _modelCtrl, decoration: const InputDecoration(labelText: 'Model (optional)', isDense: true)),
                const SizedBox(height: 10),
                AppButton(
                  label: 'SAVE BYOK CONFIG',
                  compact: true,
                  onTap: () async {
                    await ref.read(recoveryControllerProvider.notifier).saveLlmConfig(
                          baseUrl: _urlCtrl.text,
                          apiKey: _keyCtrl.text,
                          model: _modelCtrl.text,
                        );
                    setState(() => _status = 'BYOK LLM config saved to secure vault.');
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 6. CROSS-DEVICE SYNC & BACKUP (AES-256-GCM GIST + QR PAIRING + JSON)
class SyncBackupPage extends ConsumerStatefulWidget {
  const SyncBackupPage({super.key});
  @override
  ConsumerState<SyncBackupPage> createState() => _SyncBackupPageState();
}

class _SyncBackupPageState extends ConsumerState<SyncBackupPage> {
  final _patCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _gistCtrl = TextEditingController();
  final _pairCtrl = TextEditingController();
  final _jsonCtrl = TextEditingController();
  String? _qrData;
  String? _msg;
  bool _loaded = false;

  @override
  void dispose() {
    _patCtrl.dispose();
    _passCtrl.dispose();
    _gistCtrl.dispose();
    _pairCtrl.dispose();
    _jsonCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (_loaded) return;
    _loaded = true;
    final cfg = await ref.read(recoveryControllerProvider.notifier).loadVaultConfig();
    if (!mounted) return;
    _patCtrl.text = cfg.pat;
    _passCtrl.text = cfg.passphrase;
    _gistCtrl.text = cfg.gistId;
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette p = ref.watch<AppPalette>(appPaletteProvider);
    final ctrl = ref.read(recoveryControllerProvider.notifier);
    _load();

    return _ToolkitSubScaffold(
      title: 'SYNC & BACKUP',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_msg != null) ...[
            AppCard(
              color: p.emerald.withValues(alpha: 0.14),
              borderColor: p.emerald,
              padding: const EdgeInsets.all(12),
              child: Text(_msg!, style: p.body(12.5, weight: FontWeight.w600)),
            ),
            const SizedBox(height: 14),
          ],
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('ENCRYPTED GITHUB PRIVATE GIST', style: p.heading(13)),
                const SizedBox(height: 6),
                Text(
                  'PBKDF2 + AES-256-GCM encrypted sync with UUID merge across Android, Windows & Web.',
                  style: p.body(12, color: p.textSecondary),
                ),
                const SizedBox(height: 10),
                TextField(controller: _patCtrl, obscureText: true, decoration: const InputDecoration(labelText: 'GitHub PAT (gist scope)', isDense: true)),
                const SizedBox(height: 8),
                TextField(controller: _passCtrl, obscureText: true, decoration: const InputDecoration(labelText: 'Encryption Passphrase', isDense: true)),
                const SizedBox(height: 8),
                TextField(controller: _gistCtrl, decoration: const InputDecoration(labelText: 'Gist ID (auto-created if blank)', isDense: true)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: 'SYNC NOW',
                        color: p.emerald,
                        textColor: const Color(0xFF070A12),
                        onTap: () async {
                          final res = await ctrl.syncNow(
                            pat: _patCtrl.text,
                            passphrase: _passCtrl.text,
                            gistId: _gistCtrl.text,
                          );
                          if (res.gistId != null) _gistCtrl.text = res.gistId!;
                          setState(() => _msg = res.message);
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: AppButton(
                        label: 'QR PAIR',
                        onTap: () async {
                          if (_gistCtrl.text.isEmpty || _patCtrl.text.isEmpty || _passCtrl.text.isEmpty) {
                            setState(() => _msg = 'Sync once first to generate a QR code.');
                            return;
                          }
                          final code = await ref.read(recoverySyncProvider).encodeQrPairing(
                                gistId: _gistCtrl.text,
                                pat: _patCtrl.text,
                                passphrase: _passCtrl.text,
                              );
                          setState(() => _qrData = code);
                        },
                      ),
                    ),
                  ],
                ),
                if (_qrData != null) ...[
                  const SizedBox(height: 14),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      color: Colors.white,
                      child: QrImageView(data: _qrData!, size: 160),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(controller: _pairCtrl, decoration: const InputDecoration(labelText: 'Paste QR Pairing Code', isDense: true)),
                    ),
                    const SizedBox(width: 8),
                    AppButton(
                      label: 'PAIR',
                      compact: true,
                      onTap: () async {
                        try {
                          final d = await ref.read(recoverySyncProvider).decodeQrPairing(
                                payload: _pairCtrl.text,
                                passphrase: _passCtrl.text,
                              );
                          _gistCtrl.text = d.gistId;
                          _patCtrl.text = d.pat;
                          setState(() => _msg = 'Paired! Tap SYNC NOW to merge.');
                        } catch (e) {
                          setState(() => _msg = 'Pairing failed: $e');
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('LOCAL JSON BACKUP', style: p.heading(13)),
                const SizedBox(height: 10),
                AppButton(
                  label: 'COPY JSON BACKUP',
                  outlined: true,
                  onTap: () async {
                    await Clipboard.setData(ClipboardData(text: ctrl.exportBackupJson()));
                    setState(() => _msg = 'JSON backup copied to clipboard.');
                  },
                ),
                const SizedBox(height: 10),
                TextField(controller: _jsonCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Paste JSON to restore & merge', isDense: true)),
                const SizedBox(height: 10),
                AppButton(
                  label: 'RESTORE & MERGE JSON',
                  color: p.emerald,
                  textColor: const Color(0xFF070A12),
                  onTap: () async {
                    if (_jsonCtrl.text.trim().isEmpty) return;
                    final r = await ctrl.importBackupJson(_jsonCtrl.text);
                    _jsonCtrl.clear();
                    setState(() => _msg = r);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 7. APPEARANCE, SECURITY & STEALTH
class AppearanceSecurityPage extends ConsumerStatefulWidget {
  const AppearanceSecurityPage({super.key});
  @override
  ConsumerState<AppearanceSecurityPage> createState() => _AppearanceSecurityPageState();
}

class _AppearanceSecurityPageState extends ConsumerState<AppearanceSecurityPage> {
  final _nameCtrl = TextEditingController();
  final _whyCtrl = TextEditingController();
  final _pinCtrl = TextEditingController();
  bool _init = false;
  String? _msg;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _whyCtrl.dispose();
    _pinCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette p = ref.watch<AppPalette>(appPaletteProvider);
    final session = ref.watch(recoveryControllerProvider).value;
    if (session == null) return const SizedBox.shrink();
    final ctrl = ref.read(recoveryControllerProvider.notifier);

    if (!_init) {
      _init = true;
      _nameCtrl.text = session.data.heroName;
      _whyCtrl.text = session.data.whyQuitting;
    }

    return _ToolkitSubScaffold(
      title: 'APPEARANCE & SECURITY',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_msg != null) ...[
            AppCard(
              color: p.emerald.withValues(alpha: 0.14),
              borderColor: p.emerald,
              padding: const EdgeInsets.all(12),
              child: Text(_msg!, style: p.body(12.5, weight: FontWeight.w600)),
            ),
            const SizedBox(height: 14),
          ],
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('VISUAL THEME', style: p.heading(13)),
                const SizedBox(height: 10),
                for (final m in AppThemeMode.values)
                  GestureDetector(
                    onTap: () async {
                      await ctrl.setTheme(m);
                      setState(() => _msg = 'Theme switched to ${m.label}.');
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: p.mode == m ? p.accent.withValues(alpha: 0.14) : p.surfaceAlt,
                        borderRadius: BorderRadius.circular(p.radius),
                        border: Border.all(color: p.mode == m ? p.accent : p.borderSoft),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(m.label, style: p.heading(12.5)),
                                Text(m.subtitle, style: p.body(11.5, color: p.textSecondary)),
                              ],
                            ),
                          ),
                          if (p.mode == m) AppIcon(AppIconType.check, size: 18, color: p.emerald),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('PROFILE & PERSONAL VOW', style: p.heading(13)),
                const SizedBox(height: 10),
                TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Hero Name', isDense: true)),
                const SizedBox(height: 8),
                TextField(controller: _whyCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Why I Am Quitting', isDense: true)),
                const SizedBox(height: 10),
                AppButton(
                  label: 'SAVE PROFILE',
                  compact: true,
                  onTap: () async {
                    await ctrl.updateProfile(heroName: _nameCtrl.text, whyQuitting: _whyCtrl.text);
                    setState(() => _msg = 'Profile updated!');
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('PIN LOCK & DISCREET MODE', style: p.heading(13)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _pinCtrl,
                        maxLength: 4,
                        obscureText: true,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: '4-Digit PIN', counterText: '', isDense: true),
                      ),
                    ),
                    const SizedBox(width: 8),
                    AppButton(
                      label: session.hasPin ? 'UPDATE' : 'SET PIN',
                      compact: true,
                      color: p.emerald,
                      textColor: const Color(0xFF070A12),
                      onTap: () async {
                        if (_pinCtrl.text.length != 4) {
                          setState(() => _msg = 'Enter 4 digits.');
                          return;
                        }
                        await ctrl.setPin(_pinCtrl.text);
                        _pinCtrl.clear();
                        setState(() => _msg = '4-digit PIN lock enabled.');
                      },
                    ),
                    if (session.hasPin) ...[
                      const SizedBox(width: 6),
                      AppButton(
                        label: 'CLEAR',
                        compact: true,
                        color: p.panicCoral,
                        textColor: Colors.white,
                        onTap: () async {
                          await ctrl.clearPin();
                          setState(() => _msg = 'PIN lock removed.');
                        },
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 12),
                AppButton(
                  label: 'ACTIVATE DISCREET MODE (ATP POMODORO)',
                  color: p.banner,
                  textColor: Colors.white,
                  icon: AppIcon(AppIconType.eyeOff, size: 16, color: Colors.white),
                  onTap: () {
                    Navigator.of(context).pop();
                    ctrl.toggleDiscreetMode();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
