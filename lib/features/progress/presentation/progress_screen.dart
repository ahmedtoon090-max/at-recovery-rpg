import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/security/app_lock_service.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/seed_theme.dart';
import '../../home/application/seed_controller.dart';
import '../../home/domain/seed_models.dart';
import '../../orb/orb_stages.dart';
import '../../orb/seed_orb_3d.dart';
import '../../sync/seed_sync_service.dart';

/// TAB 4 — PROGRESS: 90-Day Brain Rewiring Timeline, 30-Day Calendar Grid,
/// Top Triggers, Preview All 7 3D Orb Stages, Encrypted Gist/QR Sync,
/// JSON Backup, Copy AI Summary, and Privacy Settings.
class ProgressScreen extends ConsumerStatefulWidget {
  const ProgressScreen({super.key});

  @override
  ConsumerState<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends ConsumerState<ProgressScreen> {
  final _patCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _secretsLoaded = false;

  @override
  void dispose() {
    _patCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadSecrets() async {
    if (_secretsLoaded) return;
    _secretsLoaded = true;
    final vault = ref.read(vaultProvider);
    _patCtrl.text = await vault.read(SecretKeys.githubPat) ?? '';
    _passCtrl.text = await vault.read(SecretKeys.syncPassphrase) ?? '';
    if (mounted) setState(() {});
  }

  Future<void> _showPreviewStagesSheet() async {
    var idx = 0;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: SeedColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) {
          final stage = kSeedOrbStages[idx];
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('7 Evolution Stages', style: SeedType.display(20)),
                const SizedBox(height: 12),
                Safe3DOrbViewport(stage: stage, size: 196),
                const SizedBox(height: 8),
                Text(
                  'Stage ${stage.stageNumber}: ${stage.name} (Day ${stage.minDays}+)',
                  style: SeedType.display(16, color: stage.coreColor),
                ),
                const SizedBox(height: 4),
                Text(stage.subtitle, style: SeedType.body(13), textAlign: TextAlign.center),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  alignment: WrapAlignment.center,
                  children: [
                    for (var i = 0; i < kSeedOrbStages.length; i++)
                      ChoiceChip(
                        label: Text('Day ${kSeedOrbStages[i].minDays}'),
                        selected: idx == i,
                        onSelected: (_) => setModal(() => idx = i),
                      ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _showQrPairingDialog() async {
    try {
      final payload = await ref.read(syncServiceProvider).createQrPairingPayload();
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: SeedColors.surface,
          title: Text('Pair Another Device', style: SeedType.display(18)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: QrImageView(data: payload, size: 190),
              ),
              const SizedBox(height: 10),
              Text(
                'Scan or copy this encrypted code on your second device.',
                style: SeedType.body(12.5),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: payload));
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: const Text('Copy Code'),
            ),
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Close')),
          ],
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
      }
    }
  }

  Future<void> _showImportDialog() async {
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: SeedColors.surface,
        title: Text('Restore JSON Backup', style: SeedType.display(18)),
        content: TextField(
          controller: ctrl,
          maxLines: 6,
          decoration: const InputDecoration(hintText: 'Paste exported .json backup...'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
          SeedPillButton(compact: true, label: 'Restore', onTap: () => Navigator.of(ctx).pop(true)),
        ],
      ),
    );
    if (ok == true && ctrl.text.trim().isNotEmpty) {
      try {
        await ref.read(seedControllerProvider.notifier).importBackupJson(ctrl.text.trim());
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Backup merged cleanly.')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Import failed: $e')));
        }
      }
    }
    ctrl.dispose();
  }

  Future<void> _editWhyDialog(String currentWhy) async {
    final ctrl = TextEditingController(text: currentWhy);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: SeedColors.surface,
        title: Text("Edit Why I'm Quitting", style: SeedType.display(18)),
        content: TextField(controller: ctrl, maxLines: 3),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
          SeedPillButton(compact: true, label: 'Save', onTap: () => Navigator.of(ctx).pop(true)),
        ],
      ),
    );
    if (ok == true && ctrl.text.trim().isNotEmpty) {
      await ref.read(seedControllerProvider.notifier).updateWhyQuitting(ctrl.text.trim());
    }
    ctrl.dispose();
  }

  Future<void> _setPinDialog() async {
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: SeedColors.surface,
        title: Text('Set 4-Digit PIN', style: SeedType.display(18)),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          maxLength: 4,
          obscureText: true,
          decoration: const InputDecoration(hintText: '4 digits'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
          SeedPillButton(compact: true, label: 'Save PIN', onTap: () => Navigator.of(ctx).pop(true)),
        ],
      ),
    );
    if (ok == true && ctrl.text.trim().length == 4) {
      await ref.read(seedControllerProvider.notifier).configurePin(ctrl.text.trim());
    }
    ctrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _loadSecrets();
    final app = ref.watch(seedControllerProvider).value;
    final nowUtc = ref.read(clockProvider).now().toUtc();
    if (app == null) return const Center(child: CircularProgressIndicator());

    final user = app.user;
    final currentDays = user.currentDays(nowUtc);
    final triggerMap = <String, int>{};
    for (final ev in user.activeEvents) {
      triggerMap[ev.trigger] = (triggerMap[ev.trigger] ?? 0) + 1;
    }
    final topTriggers = triggerMap.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 112),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Text('Progress', style: SeedType.display(24)),
                    SeedPillButton(
                      compact: true,
                      outlined: true,
                      color: SeedColors.emerald,
                      leading: const SeedIcon(SeedIconType.orb, size: 15, color: SeedColors.emerald),
                      label: 'Preview 7 Stages',
                      onTap: _showPreviewStagesSheet,
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // 90-Day Brain Rewiring Timeline
                SeedCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text('90-Day Rewiring Timeline', style: SeedType.display(17), overflow: TextOverflow.ellipsis)),
                          const SizedBox(width: 8),
                          Text(
                            '${((currentDays / 90.0).clamp(0.0, 1.0) * 100).round()}%',
                            style: SeedType.mono(13, color: SeedColors.emerald),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      for (final m in kRewiringTimeline) ...[
                        _TimelineRow(milestone: m, reached: currentDays >= m.day),
                        const SizedBox(height: 10),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // 30-Day Calendar Grid + Triggers + Urges Defeated
                SeedCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text('Last 30 Days', style: SeedType.display(16), overflow: TextOverflow.ellipsis)),
                          const SizedBox(width: 8),
                          Text(
                            'Urges Passed: ${user.urgesDefeated}',
                            style: SeedType.mono(12, color: SeedColors.emerald),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: List.generate(30, (i) {
                          final day = nowUtc.toLocal().subtract(Duration(days: 29 - i));
                          final key = formatDateKey(day);
                          final isSlip = user.slipDates.contains(key);
                          final isClean = !isSlip && !day.isBefore(user.startTimeUtc.toLocal());
                          return Container(
                            width: 24,
                            height: 24,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(7),
                              color: isSlip
                                  ? SeedColors.amber.withValues(alpha: 0.75)
                                  : (isClean
                                      ? SeedColors.emerald.withValues(alpha: 0.65)
                                      : SeedColors.surfaceElevated),
                            ),
                            child: Text(
                              '${day.day}',
                              style: SeedType.mono(
                                10,
                                color: (isSlip || isClean) ? SeedColors.bg : SeedColors.textMuted,
                              ),
                            ),
                          );
                        }),
                      ),
                      if (topTriggers.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        Text('TOP TRIGGERS', style: SeedType.label(10.5)),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            for (final t in topTriggers.take(5))
                              Chip(
                                backgroundColor: SeedColors.surfaceElevated,
                                side: const BorderSide(color: SeedColors.border),
                                label: Text('${t.key} (${t.value})', style: const TextStyle(fontSize: 12)),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Cross-Device Encrypted Sync, Backup & AI Summary
                SeedCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const SeedIcon(SeedIconType.sync, size: 18, color: SeedColors.emerald),
                          const SizedBox(width: 8),
                          Expanded(child: Text('Encrypted Sync & Backup', style: SeedType.display(16), overflow: TextOverflow.ellipsis)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'AES-256-GCM Private GitHub Gist sync across Android, Windows & Web.',
                        style: SeedType.body(12.5),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _patCtrl,
                        obscureText: true,
                        decoration: const InputDecoration(labelText: 'GitHub PAT (gist scope)', isDense: true),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _passCtrl,
                        obscureText: true,
                        decoration: const InputDecoration(labelText: 'Sync Encryption Passphrase', isDense: true),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          SeedPillButton(
                            compact: true,
                            label: 'Save & Sync',
                            onTap: () async {
                              final vault = ref.read(vaultProvider);
                              await vault.write(SecretKeys.githubPat, _patCtrl.text.trim());
                              await vault.write(SecretKeys.syncPassphrase, _passCtrl.text.trim());
                              await ref.read(seedControllerProvider.notifier).syncNow();
                            },
                          ),
                          SeedPillButton(
                            compact: true,
                            outlined: true,
                            color: SeedColors.textSecondary,
                            leading: const SeedIcon(SeedIconType.qr, size: 14, color: SeedColors.textSecondary),
                            label: 'QR Pair',
                            onTap: _showQrPairingDialog,
                          ),
                          SeedPillButton(
                            compact: true,
                            outlined: true,
                            color: SeedColors.textSecondary,
                            label: 'Copy JSON',
                            onTap: () async {
                              final json = ref.read(seedControllerProvider.notifier).exportBackupJson();
                              await Clipboard.setData(ClipboardData(text: json));
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('JSON backup copied to clipboard.')),
                                );
                              }
                            },
                          ),
                          SeedPillButton(
                            compact: true,
                            outlined: true,
                            color: SeedColors.textSecondary,
                            label: 'Restore JSON',
                            onTap: _showImportDialog,
                          ),
                          SeedPillButton(
                            compact: true,
                            outlined: true,
                            color: SeedColors.emerald,
                            leading: const SeedIcon(SeedIconType.copy, size: 14, color: SeedColors.emerald),
                            label: 'Copy AI Summary',
                            onTap: () async {
                              final md = SeedSyncService.buildAiSummaryMarkdown(user, nowUtc);
                              await Clipboard.setData(ClipboardData(text: md));
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('AI Summary Markdown copied.')),
                                );
                              }
                            },
                          ),
                        ],
                      ),
                      if (app.syncNote != null) ...[
                        const SizedBox(height: 8),
                        Text(app.syncNote!, style: SeedType.body(12, color: SeedColors.emerald)),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Privacy & Settings
                SeedCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Privacy & Settings', style: SeedType.display(16)),
                      const SizedBox(height: 10),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text("Why I'm Quitting", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                        subtitle: Text(user.whyQuitting, style: SeedType.body(12.5)),
                        trailing: const SeedIcon(SeedIconType.chevronRight, size: 18, color: SeedColors.textSecondary),
                        onTap: () => _editWhyDialog(user.whyQuitting),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Discreet Mode (ATP Pomodoro)', style: TextStyle(fontSize: 14)),
                        value: app.discreetMode,
                        onChanged: (_) => ref.read(seedControllerProvider.notifier).toggleDiscreetMode(),
                      ),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(app.hasPin ? '4-Digit PIN Active' : 'Enable 4-Digit PIN Lock', style: const TextStyle(fontSize: 14)),
                        trailing: SeedPillButton(
                          compact: true,
                          outlined: app.hasPin,
                          color: app.hasPin ? SeedColors.panicCoral : SeedColors.emerald,
                          label: app.hasPin ? 'Disable' : 'Set PIN',
                          onTap: app.hasPin
                              ? () => ref.read(seedControllerProvider.notifier).disablePin()
                              : _setPinDialog,
                        ),
                      ),
                      if (app.hasPin)
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Unlock with Biometrics', style: TextStyle(fontSize: 14)),
                          value: app.biometricsEnabled,
                          onChanged: (v) => ref.read(seedControllerProvider.notifier).setBiometrics(v),
                        ),
                    ],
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

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({required this.milestone, required this.reached});
  final RewiringMilestone milestone;
  final bool reached;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 24,
          height: 24,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: reached ? SeedColors.emerald : SeedColors.surfaceElevated,
            border: Border.all(color: reached ? SeedColors.emerald : SeedColors.borderStrong),
          ),
          child: reached
              ? const SeedIcon(SeedIconType.check, size: 13, color: SeedColors.bg)
              : Text('${milestone.day}', style: SeedType.mono(9.5, color: SeedColors.textMuted)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Day ${milestone.day} · ${milestone.title}',
                style: SeedType.display(
                  14,
                  color: reached ? SeedColors.textPrimary : SeedColors.textSecondary,
                ),
              ),
              Text(milestone.detail, style: SeedType.body(12.5)),
            ],
          ),
        ),
      ],
    );
  }
}
