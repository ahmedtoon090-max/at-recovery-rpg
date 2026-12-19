import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/theme/retro_icons.dart';
import '../../../core/theme/retro_theme.dart';
import '../../home/application/guild_controller.dart';
import '../../home/domain/quit_porn_models.dart';
import '../../sync/guild_sync_service.dart';
import 'safe_3d_orb_viewport.dart';

/// TAB 5: REWARDS & ORB — 3-pill sub-nav:
/// 0. Retro Shop & Pets (pixel pets, hero titles, health potions, custom rewards)
/// 1. 3D Rewiring Orb (interactive 3D orb + 7-stage previewer + 90-day timeline)
/// 2. Sync, Themes & Privacy (Theme Switcher, Encrypted GitHub Gist + QR Pairing,
///    JSON backup/restore, Copy AI Summary, Profile, PIN/Biometrics, Discreet Mode)
class RewardsOrbScreen extends ConsumerStatefulWidget {
  const RewardsOrbScreen({super.key});

  @override
  ConsumerState<RewardsOrbScreen> createState() => _RewardsOrbScreenState();
}

class _RewardsOrbScreenState extends ConsumerState<RewardsOrbScreen> {
  int _subTab = 0;
  int? _previewStageIdx;
  String? _statusMsg;
  String? _qrPayload;

  final _rewardTitleCtrl = TextEditingController();
  final _rewardCostCtrl = TextEditingController(text: '60');
  final _patCtrl = TextEditingController();
  final _gistIdCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _pairPasteCtrl = TextEditingController();
  final _importJsonCtrl = TextEditingController();
  final _pinCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _whyCtrl = TextEditingController();
  bool _loadedSyncFields = false;

  @override
  void dispose() {
    _rewardTitleCtrl.dispose();
    _rewardCostCtrl.dispose();
    _patCtrl.dispose();
    _gistIdCtrl.dispose();
    _passCtrl.dispose();
    _pairPasteCtrl.dispose();
    _importJsonCtrl.dispose();
    _pinCtrl.dispose();
    _nameCtrl.dispose();
    _whyCtrl.dispose();
    super.dispose();
  }

  Future<void> _ensureSyncFieldsLoaded(GuildHeroState hero) async {
    if (_loadedSyncFields) return;
    _loadedSyncFields = true;
    _nameCtrl.text = hero.heroName;
    _whyCtrl.text = hero.whyQuitting;
    final cfg = await ref.read(guildControllerProvider.notifier).loadSyncConfig();
    if (!mounted) return;
    _patCtrl.text = cfg.pat;
    _gistIdCtrl.text = cfg.gistId;
    _passCtrl.text = cfg.passphrase;
  }

  void _setMsg(String msg) => setState(() => _statusMsg = msg);

  @override
  Widget build(BuildContext context) {
    final p = ref.watch(paletteProvider);
    final session = ref.watch(guildControllerProvider).value;
    if (session == null) return const SizedBox.shrink();
    final hero = session.hero;
    _ensureSyncFieldsLoaded(hero);

    return Scaffold(
      backgroundColor: p.scaffoldBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 880),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          p.isSystem ? '[REWARDS · ORB · SYSTEM]' : 'REWARDS & ORB',
                          style: p.heading(16),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: p.cardBg,
                          borderRadius: BorderRadius.circular(p.radius),
                          border: Border.all(color: p.border, width: 1.6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            RetroIcon(RetroIconType.coin, size: 15, color: p.coinGold),
                            const SizedBox(width: 5),
                            Text('${hero.gold} G', style: p.mono(13, color: p.textPrimary)),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // 3-PILL SUB-NAV
                  Row(
                    children: [
                      Expanded(
                        child: RetroButton(
                          label: 'SHOP & PETS',
                          compact: true,
                          color: _subTab == 0 ? p.accent : p.cardBg,
                          textColor: _subTab == 0 ? Colors.white : p.textPrimary,
                          onTap: () => setState(() => _subTab = 0),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: RetroButton(
                          label: '3D ORB',
                          compact: true,
                          color: _subTab == 1 ? p.cleanEmerald : p.cardBg,
                          textColor: _subTab == 1 ? Colors.white : p.textPrimary,
                          onTap: () => setState(() => _subTab = 1),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: RetroButton(
                          label: 'SYNC & THEME',
                          compact: true,
                          color: _subTab == 2 ? p.xpGold : p.cardBg,
                          textColor: _subTab == 2 ? const Color(0xFF1F1633) : p.textPrimary,
                          onTap: () => setState(() => _subTab = 2),
                        ),
                      ),
                    ],
                  ),

                  if (_statusMsg != null) ...[
                    const SizedBox(height: 10),
                    RetroCard(
                      color: p.cleanEmerald.withValues(alpha: 0.14),
                      padding: const EdgeInsets.all(12),
                      child: Text(_statusMsg!, style: p.body(13, weight: FontWeight.w600)),
                    ),
                  ],

                  const SizedBox(height: 14),

                  if (_subTab == 0) _buildShopTab(p, hero),
                  if (_subTab == 1) _buildOrbTab(p, hero),
                  if (_subTab == 2) _buildSyncThemeTab(p, session),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildShopTab(RetroPalette p, GuildHeroState hero) {
    final ctrl = ref.read(guildControllerProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // PIXEL PETS
        RetroCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('PIXEL COMPANION PETS', style: p.heading(13)),
              const SizedBox(height: 10),
              for (final pet in kPixelPets) ...[
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: p.cardSubBg,
                    borderRadius: BorderRadius.circular(p.radius),
                    border: Border.all(
                      color: hero.activePetId == pet.id ? p.cleanEmerald : p.borderSoft,
                      width: 1.6,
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
                            Text(pet.name, style: p.heading(12)),
                            Text(pet.tagline, style: p.body(11, color: p.textSecondary)),
                          ],
                        ),
                      ),
                      RetroButton(
                        label: hero.activePetId == pet.id
                            ? 'EQUIPPED'
                            : hero.ownedPets.contains(pet.id)
                                ? 'EQUIP'
                                : '${pet.costGold} G',
                        compact: true,
                        color: hero.activePetId == pet.id ? p.cleanEmerald : p.accent,
                        onTap: () async => _setMsg(await ctrl.buyOrEquipPet(pet)),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 12),

        // HEALTH POTION
        RetroCard(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              RetroIcon(RetroIconType.potion, size: 28, color: p.hpRuby),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('HEALTH POTION (+15 HP)', style: p.heading(12)),
                    Text(
                      'Restore HP after a rough week. Current HP: ${hero.hp}/100.',
                      style: p.body(12, color: p.textSecondary),
                    ),
                  ],
                ),
              ),
              RetroButton(
                label: '25 G',
                compact: true,
                color: p.hpRuby,
                onTap: () async => _setMsg(await ctrl.buyHealthPotion()),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // HERO TITLES
        RetroCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('GUILD HERO TITLES', style: p.heading(13)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final t in kHeroTitles)
                    RetroButton(
                      label: hero.equippedTitle == t.title
                          ? '${t.title} ✓'
                          : hero.ownedTitles.contains(t.id)
                              ? t.title
                              : '${t.title} (${t.costGold}G)',
                      compact: true,
                      color: hero.equippedTitle == t.title ? p.cleanEmerald : p.cardSubBg,
                      textColor: hero.equippedTitle == t.title ? Colors.white : p.textPrimary,
                      onTap: () async => _setMsg(await ctrl.buyOrEquipTitle(t)),
                    ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // CUSTOM REAL-LIFE REWARDS
        RetroCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('CUSTOM REAL-LIFE REWARDS', style: p.heading(13)),
              const SizedBox(height: 8),
              for (final rw in hero.activeRewards)
                Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: p.cardSubBg,
                    borderRadius: BorderRadius.circular(p.radius),
                    border: Border.all(color: p.borderSoft, width: 1.4),
                  ),
                  child: Row(
                    children: [
                      Expanded(child: Text(rw.title, style: p.body(13, weight: FontWeight.w600))),
                      RetroButton(
                        label: 'CLAIM ${rw.costGold}G',
                        compact: true,
                        color: p.xpGold,
                        textColor: const Color(0xFF1F1633),
                        onTap: () async => _setMsg(await ctrl.claimCustomReward(rw)),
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
                      controller: _rewardTitleCtrl,
                      decoration: const InputDecoration(labelText: 'New reward', isDense: true),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _rewardCostCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Gold', isDense: true),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              RetroButton(
                label: 'ADD CUSTOM REWARD',
                color: p.accent,
                onTap: () async {
                  final cost = int.tryParse(_rewardCostCtrl.text) ?? 50;
                  await ctrl.addCustomReward(_rewardTitleCtrl.text, cost);
                  _rewardTitleCtrl.clear();
                  _setMsg('Added custom reward!');
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOrbTab(RetroPalette p, GuildHeroState hero) {
    final days = hero.currentDays(clock.now().toUtc());
    final currentStage = orbStageForDays(days);
    final shownStage = _previewStageIdx != null
        ? kOrbStages[_previewStageIdx!.clamp(0, kOrbStages.length - 1)]
        : currentStage;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RetroCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'STAGE ${shownStage.stage}: ${shownStage.name.toUpperCase()}',
                      style: p.heading(14, color: shownStage.coreColor),
                    ),
                  ),
                  Text('Drag to spin', style: p.body(11, color: p.textSecondary)),
                ],
              ),
              const SizedBox(height: 4),
              Text(shownStage.subtitle, style: p.body(12, color: p.textSecondary)),
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF0E0B1A),
                  borderRadius: BorderRadius.circular(p.radius),
                  border: Border.all(color: p.border, width: 2),
                ),
                child: Safe3DOrbViewport(stage: shownStage, height: 220),
              ),
              const SizedBox(height: 12),
              Text('PREVIEW 7 EVOLUTION STAGES', style: p.heading(11, color: p.textSecondary)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (var i = 0; i < kOrbStages.length; i++)
                    GestureDetector(
                      onTap: () => setState(() => _previewStageIdx = i),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: shownStage.stage == kOrbStages[i].stage
                              ? kOrbStages[i].coreColor
                              : p.cardSubBg,
                          borderRadius: BorderRadius.circular(p.radius),
                          border: Border.all(color: p.borderSoft, width: 1.4),
                        ),
                        child: Text(
                          'Day ${kOrbStages[i].minDay}+',
                          style: p.body(
                            11,
                            color: shownStage.stage == kOrbStages[i].stage
                                ? Colors.white
                                : p.textPrimary,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // 90-DAY REWIRING TIMELINE
        RetroCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('90-DAY BRAIN REWIRING TIMELINE', style: p.heading(13)),
              const SizedBox(height: 10),
              for (final m in kRewiringMilestones)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 44,
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: days >= m.day ? p.cleanEmerald : p.cardSubBg,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: p.borderSoft),
                        ),
                        child: Text(
                          'D${m.day}',
                          style: p.mono(
                            11,
                            color: days >= m.day ? Colors.white : p.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(m.title, style: p.body(13, weight: FontWeight.w700)),
                            Text(m.detail, style: p.body(12, color: p.textSecondary)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSyncThemeTab(RetroPalette p, GuildSessionState session) {
    final ctrl = ref.read(guildControllerProvider.notifier);
    final hero = session.hero;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // THEME SWITCHER
        RetroCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('VISUAL THEME', style: p.heading(13)),
              const SizedBox(height: 10),
              for (final mode in AppThemeMode.values) ...[
                GestureDetector(
                  onTap: () async {
                    await ctrl.setTheme(mode);
                    _setMsg('Switched theme to ${mode.label}.');
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: p.mode == mode ? p.accent.withValues(alpha: 0.16) : p.cardSubBg,
                      borderRadius: BorderRadius.circular(p.radius),
                      border: Border.all(
                        color: p.mode == mode ? p.accent : p.borderSoft,
                        width: 1.8,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(mode.label, style: p.heading(12)),
                              Text(mode.subtitle, style: p.body(11, color: p.textSecondary)),
                            ],
                          ),
                        ),
                        if (p.mode == mode)
                          RetroIcon(RetroIconType.check, size: 18, color: p.cleanEmerald),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 12),

        // ENCRYPTED GITHUB GIST SYNC + 1-TAP QR PAIRING
        RetroCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('ENCRYPTED CROSS-DEVICE SYNC (AES-256-GCM)', style: p.heading(12)),
              const SizedBox(height: 6),
              Text(
                'Zero-cost Private GitHub Gist sync with PBKDF2 + AES-256-GCM encryption & UUID merge.',
                style: p.body(12, color: p.textSecondary),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _patCtrl,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'GitHub PAT (gist scope)', isDense: true),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _passCtrl,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Encryption Passphrase', isDense: true),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _gistIdCtrl,
                decoration: const InputDecoration(labelText: 'Gist ID (auto-created if blank)', isDense: true),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: RetroButton(
                      label: 'SYNC NOW',
                      color: p.cleanEmerald,
                      onTap: () async {
                        final res = await ctrl.syncNow(
                          pat: _patCtrl.text,
                          passphrase: _passCtrl.text,
                          gistId: _gistIdCtrl.text,
                        );
                        if (res.gistId != null) _gistIdCtrl.text = res.gistId!;
                        _setMsg(res.message);
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: RetroButton(
                      label: 'SHOW QR PAIR',
                      color: p.accent,
                      onTap: () async {
                        if (_gistIdCtrl.text.isEmpty ||
                            _patCtrl.text.isEmpty ||
                            _passCtrl.text.isEmpty) {
                          _setMsg('Sync once first to generate a QR pairing code.');
                          return;
                        }
                        final code = await ref
                            .read(guildSyncServiceProvider)
                            .encodeQrPairing(
                              gistId: _gistIdCtrl.text,
                              pat: _patCtrl.text,
                              passphrase: _passCtrl.text,
                            );
                        setState(() => _qrPayload = code);
                      },
                    ),
                  ),
                ],
              ),
              if (_qrPayload != null) ...[
                const SizedBox(height: 12),
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    color: Colors.white,
                    child: QrImageView(data: _qrPayload!, size: 160),
                  ),
                ),
                const SizedBox(height: 6),
                RetroButton(
                  label: 'COPY PAIRING CODE',
                  compact: true,
                  outlined: true,
                  onTap: () async {
                    await Clipboard.setData(ClipboardData(text: _qrPayload!));
                    _setMsg('Encrypted QR pairing code copied.');
                  },
                ),
              ],
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _pairPasteCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Paste QR Pairing Code',
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  RetroButton(
                    label: 'PAIR',
                    compact: true,
                    color: p.xpGold,
                    textColor: const Color(0xFF1F1633),
                    onTap: () async {
                      try {
                        final decoded = await ref
                            .read(guildSyncServiceProvider)
                            .decodeQrPairing(
                              payload: _pairPasteCtrl.text,
                              passphrase: _passCtrl.text,
                            );
                        _gistIdCtrl.text = decoded.gistId;
                        _patCtrl.text = decoded.pat;
                        _setMsg('Paired! Tap SYNC NOW to merge your devices.');
                      } catch (e) {
                        _setMsg('Pairing failed: $e');
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // BACKUP, AI SUMMARY & PROFILE
        RetroCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('AI SUMMARY & JSON BACKUP', style: p.heading(13)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  RetroButton(
                    label: 'COPY AI SUMMARY',
                    compact: true,
                    color: p.accent,
                    onTap: () async {
                      final md = GuildSyncService.buildAiSummaryMarkdown(
                        hero,
                        clock.now().toUtc(),
                      );
                      await Clipboard.setData(ClipboardData(text: md));
                      _setMsg('Copied full recovery summary for AI coaching!');
                    },
                  ),
                  RetroButton(
                    label: 'COPY JSON BACKUP',
                    compact: true,
                    outlined: true,
                    onTap: () async {
                      await Clipboard.setData(ClipboardData(text: ctrl.exportBackupJson()));
                      _setMsg('Full JSON backup copied to clipboard.');
                    },
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _importJsonCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Paste JSON backup to restore & merge',
                  isDense: true,
                ),
              ),
              const SizedBox(height: 8),
              RetroButton(
                label: 'RESTORE JSON BACKUP',
                compact: true,
                color: p.cleanEmerald,
                onTap: () async {
                  if (_importJsonCtrl.text.trim().isEmpty) return;
                  final msg = await ctrl.importBackupJson(_importJsonCtrl.text);
                  _importJsonCtrl.clear();
                  _setMsg(msg);
                },
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // HERO PROFILE & PRIVACY LOCK
        RetroCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('PROFILE, PIN & DISCREET MODE', style: p.heading(13)),
              const SizedBox(height: 10),
              TextField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Hero Name', isDense: true),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _whyCtrl,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Why I Am Quitting', isDense: true),
              ),
              const SizedBox(height: 8),
              RetroButton(
                label: 'SAVE PROFILE',
                compact: true,
                color: p.accent,
                onTap: () async {
                  await ctrl.updateProfile(
                    heroName: _nameCtrl.text,
                    whyQuitting: _whyCtrl.text,
                  );
                  _setMsg('Profile updated!');
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _pinCtrl,
                      maxLength: 4,
                      keyboardType: TextInputType.number,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: '4-Digit PIN',
                        counterText: '',
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  RetroButton(
                    label: session.hasPin ? 'UPDATE PIN' : 'SET PIN',
                    compact: true,
                    color: p.cleanEmerald,
                    onTap: () async {
                      if (_pinCtrl.text.length != 4) {
                        _setMsg('Enter a 4-digit PIN.');
                        return;
                      }
                      await ctrl.setPin(_pinCtrl.text);
                      _pinCtrl.clear();
                      _setMsg('4-digit PIN enabled.');
                    },
                  ),
                  if (session.hasPin) ...[
                    const SizedBox(width: 6),
                    RetroButton(
                      label: 'CLEAR',
                      compact: true,
                      color: p.danger,
                      onTap: () async {
                        await ctrl.clearPin();
                        _setMsg('PIN lock removed.');
                      },
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 10),
              RetroButton(
                label: 'ACTIVATE DISCREET MODE (ATP POMODORO)',
                color: p.bannerPlum,
                icon: RetroIcon(RetroIconType.eyeOff, size: 16, color: Colors.white),
                onTap: ctrl.toggleDiscreetMode,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
