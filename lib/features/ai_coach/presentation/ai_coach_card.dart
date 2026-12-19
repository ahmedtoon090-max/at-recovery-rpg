import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/engine/recovery_algorithm.dart';
import '../../../core/platform/ai_bridge_service.dart';
import '../../../core/security/app_lock_service.dart';
import '../../../core/theme/app_theme_engine.dart';
import '../../../core/theme/rpg_sigils.dart';
import '../../../core/theme/rpg_widgets.dart';
import '../../sanctuary/application/app_providers.dart';
import '../../sanctuary/application/recovery_controller.dart';

/// Dual-Mode AI Recovery Coach (100% Free Offline CBT/ACT + Optional BYOK LLM)
/// + 1-Tap AI Context Snapshot + Opt-in Desktop Local AI Bridge + Ally Card.
class AiCoachAndBridgeCard extends ConsumerStatefulWidget {
  const AiCoachAndBridgeCard({super.key});

  @override
  ConsumerState<AiCoachAndBridgeCard> createState() => _AiCoachAndBridgeCardState();
}

class _AiCoachAndBridgeCardState extends ConsumerState<AiCoachAndBridgeCard> {
  final _promptCtrl = TextEditingController();
  final _urlCtrl = TextEditingController();
  final _keyCtrl = TextEditingController();
  final _modelCtrl = TextEditingController();
  String _coachReply = '';
  bool _busy = false;
  bool _showByok = false;

  @override
  void initState() {
    super.initState();
    _loadByok();
  }

  Future<void> _loadByok() async {
    final vault = ref.read(vaultProvider);
    _urlCtrl.text = await vault.read(SecretKeys.llmBaseUrl) ?? '';
    _keyCtrl.text = await vault.read(SecretKeys.llmApiKey) ?? '';
    _modelCtrl.text = await vault.read(SecretKeys.llmModel) ?? 'gpt-4o-mini';
  }

  @override
  void dispose() {
    _promptCtrl.dispose();
    _urlCtrl.dispose();
    _keyCtrl.dispose();
    _modelCtrl.dispose();
    super.dispose();
  }

  String _offlineCbtActReply(AppViewState app, String userPrompt) {
    final nowUtc = ref.read(clockProvider).now().toUtc();
    final s = app.streakState;
    final risk = PersonalRecoveryAlgorithm.assessRisk(
      state: s,
      logs: app.urgeLogs,
      nowUtc: nowUtc,
    );
    final activeHalt = s.haltFlags.entries.where((e) => e.value).map((e) => e.key).toList();
    final spell = s.activeCounterSpells.isNotEmpty
        ? 'IF ${s.activeCounterSpells.first.triggerCue} -> THEN ${s.activeCounterSpells.first.actionPlan}'
        : 'Stand up, splash cold water, and walk away from screens for 3 minutes.';
    final q = userPrompt.toLowerCase();

    if (q.contains('urge') || q.contains('tempt') || q.contains('night')) {
      return 'ACT Defusion Check (Risk ${risk.score}/100): Say aloud "I am noticing a temporary urge wave, not a command." '
          'Your strongest pre-forged spell right now: $spell. Ride 90 seconds of breath-wave first.';
    }
    if (q.contains('slip') || q.contains('relapse') || q.contains('shame')) {
      return 'Anti-AVE Check: Your Sovereignty Ratio is still ${s.sovereigntyRatioPercent(nowUtc)}%. '
          'One slip never erases your Citadel or neural progress. Log the exact cue chain, activate the 72h Chaser Shield, and step forward calmly.';
    }
    if (activeHalt.isNotEmpty) {
      return 'HALT-B Signal Detected (${activeHalt.join(', ')}): Before debating thoughts, fix your physical state first. '
          'Hydrate, move for 2 minutes, and revisit your Guiding Vow (${s.guidingVow.title}): "${s.guidingVow.mantra}"';
    }
    return 'Socratic Coach (Day ${s.currentDays(nowUtc)} · ${s.sovereigntyRatioPercent(nowUtc)}% Sovereignty): '
        'What is the smallest 5-minute action aligned with "${s.guidingVow.title}" right now? '
        'Remember why you started: "${s.whyIStarted}"';
  }

  Future<void> _askCoach(AppViewState app) async {
    final prompt = _promptCtrl.text.trim();
    if (prompt.isEmpty) return;
    setState(() => _busy = true);
    final url = _urlCtrl.text.trim();
    final apiKey = _keyCtrl.text.trim();
    final model = _modelCtrl.text.trim().isEmpty ? 'gpt-4o-mini' : _modelCtrl.text.trim();

    if (url.isNotEmpty && apiKey.isNotEmpty) {
      try {
        final ctx = ref.read(recoveryProvider.notifier).buildAiContextSnapshot(app);
        final resp = await ref.read(httpClientProvider).post(
              Uri.parse(url),
              headers: {
                'Authorization': 'Bearer $apiKey',
                'Content-Type': 'application/json',
              },
              body: jsonEncode({
                'model': model,
                'messages': [
                  {
                    'role': 'system',
                    'content': 'You are a concise, zero-shame CBT/ACT recovery coach. Context:\n$ctx',
                  },
                  {'role': 'user', 'content': prompt},
                ],
              }),
            );
        if (resp.statusCode >= 200 && resp.statusCode < 300) {
          final map = jsonDecode(resp.body) as Map<String, dynamic>;
          final choices = map['choices'] as List<dynamic>?;
          final msg = choices != null && choices.isNotEmpty
              ? ((choices.first as Map)['message'] as Map)['content']?.toString()
              : null;
          if (msg != null && msg.isNotEmpty) {
            if (mounted) setState(() { _coachReply = msg; _busy = false; });
            return;
          }
        }
      } catch (_) {
        // Fall back seamlessly to offline coach.
      }
    }

    if (mounted) {
      setState(() {
        _coachReply = _offlineCbtActReply(app, prompt);
        _busy = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = ref.watch(recoveryProvider).value;
    final theme = ref.watch(activeThemeSpecProvider);
    if (app == null) return const SizedBox.shrink();

    final nowUtc = ref.read(clockProvider).now().toUtc();
    final s = app.streakState;

    return OrnateRpgFrame(
      accentColor: theme.secondary,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              RpgSigil(RpgSigilType.aiOracle, size: 18, color: theme.secondary, glow: true),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  theme.formatSystemTitle('AI ORACLE & BRIDGE'),
                  style: theme.displayStyle(size: 14, color: theme.textPrimary),
                ),
              ),
              TextButton(
                onPressed: () => setState(() => _showByok = !_showByok),
                child: Text(_showByok ? 'Hide BYOK' : 'BYOK LLM', style: TextStyle(fontSize: 11, color: theme.gold)),
              ),
            ],
          ),
          Text(
            '100% free offline CBT/ACT coach (plus optional BYOK OpenAI/Claude/Gemini/Ollama endpoint).',
            style: TextStyle(fontSize: 11.5, color: theme.textSecondary),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _promptCtrl,
                  decoration: const InputDecoration(
                    hintText: 'Ask about an urge, flatline, late night, or strategy...',
                    isDense: true,
                  ),
                  onSubmitted: (_) => _askCoach(app),
                ),
              ),
              const SizedBox(width: 8),
              RpgBevelButton(
                compact: true,
                variant: RpgButtonVariant.emerald,
                sigil: RpgSigilType.aiOracle,
                label: _busy ? '...' : 'Ask',
                onPressed: _busy ? null : () => _askCoach(app),
              ),
            ],
          ),
          if (_coachReply.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.bgVoid.withValues(alpha: 0.78),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: theme.secondary.withValues(alpha: 0.45)),
              ),
              child: Text(_coachReply, style: TextStyle(fontSize: 12.5, color: theme.textPrimary, height: 1.4)),
            ),
          ],
          if (_showByok) ...[
            const SizedBox(height: 10),
            TextField(
              controller: _urlCtrl,
              decoration: const InputDecoration(labelText: 'OpenAI-Compatible Endpoint URL', isDense: true),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _keyCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'API Key (stored in Secure Vault)', isDense: true),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _modelCtrl,
              decoration: const InputDecoration(labelText: 'Model Name (e.g. gpt-4o-mini / llama3)', isDense: true),
            ),
            const SizedBox(height: 8),
            RpgBevelButton(
              compact: true,
              variant: RpgButtonVariant.gold,
              label: 'Save BYOK Credentials',
              onPressed: () async {
                final vault = ref.read(vaultProvider);
                await vault.write(SecretKeys.llmBaseUrl, _urlCtrl.text.trim());
                await vault.write(SecretKeys.llmApiKey, _keyCtrl.text.trim());
                await vault.write(SecretKeys.llmModel, _modelCtrl.text.trim());
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('BYOK LLM settings saved securely.')),
                  );
                }
              },
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              RpgBevelButton(
                compact: true,
                variant: RpgButtonVariant.gold,
                sigil: RpgSigilType.copyScroll,
                label: 'Copy AI Snapshot',
                onPressed: () async {
                  final md = ref.read(recoveryProvider.notifier).buildAiContextSnapshot(app);
                  await Clipboard.setData(ClipboardData(text: md));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Full AI Context Snapshot copied (paste into any AI chat).')),
                    );
                  }
                },
              ),
              RpgBevelButton(
                compact: true,
                variant: RpgButtonVariant.twilight,
                sigil: RpgSigilType.heartShield,
                label: 'Copy Ally Card',
                onPressed: () async {
                  final card = 'ATP Focus Weekly Check-In · '
                      '${s.currentDays(nowUtc)}d Active Streak | '
                      '${s.sovereigntyRatioPercent(nowUtc)}% Sovereignty | '
                      '${s.bossKills} Challenges Overcome | '
                      '${s.hoursReclaimed(nowUtc).toStringAsFixed(1)}h Focus Reclaimed';
                  await Clipboard.setData(ClipboardData(text: card));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Discreet Accountability Ally card copied.')),
                    );
                  }
                },
              ),
            ],
          ),
          if (AiBridgePlatform.supportsLocalFolder) ...[
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Local AI Bridge Folder (Desktop)', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
              subtitle: Text(
                'Auto-exports recovery_state.json, milestone_journal.md & ai_coach_briefing.md to Documents\\ATP-Chronicle-AI-Bridge\\',
                style: TextStyle(fontSize: 11, color: theme.textSecondary),
              ),
              value: s.localAiBridgeEnabled,
              onChanged: (v) async {
                final path = await ref.read(recoveryProvider.notifier).setLocalAiBridgeEnabled(v);
                if (context.mounted && path != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('AI Bridge synced to $path')),
                  );
                }
              },
            ),
          ],
        ],
      ),
    );
  }
}
