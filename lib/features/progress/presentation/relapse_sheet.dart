import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_icons.dart';
import '../../../core/theme/v10_theme.dart';
import '../../home/application/recovery_controller.dart';
import '../../home/domain/recovery_models.dart';

/// Opens the zero-shame Relapse / Close-Call Recorder bottom sheet from Home
/// or Progress in 1 tap.
Future<String?> showRelapseRecorderSheet(BuildContext context, {RelapseRecord? editing}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _RelapseRecorderSheet(editing: editing),
  );
}

class _RelapseRecorderSheet extends ConsumerStatefulWidget {
  const _RelapseRecorderSheet({this.editing});
  final RelapseRecord? editing;

  @override
  ConsumerState<_RelapseRecorderSheet> createState() => _RelapseRecorderSheetState();
}

class _RelapseRecorderSheetState extends ConsumerState<_RelapseRecorderSheet> {
  late bool _isFullRelapse;
  late DateTime _selectedDateTime;
  late Set<String> _triggers;
  late String _contextDevice;
  late final TextEditingController _noteCtrl;

  @override
  void initState() {
    super.initState();
    final e = widget.editing;
    _isFullRelapse = e?.isFullRelapse ?? true;
    _selectedDateTime = e?.timestampUtc.toLocal() ?? clock.now();
    _triggers = e != null ? Set<String>.from(e.triggers) : {'Late Night'};
    _contextDevice = e?.contextDevice ?? 'Bedroom';
    _noteCtrl = TextEditingController(text: e?.note ?? '');
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
    );
    if (!mounted) return;
    setState(() {
      _selectedDateTime = DateTime(
        date.year,
        date.month,
        date.day,
        time?.hour ?? _selectedDateTime.hour,
        time?.minute ?? _selectedDateTime.minute,
      );
    });
  }

  Future<void> _save() async {
    final ctrl = ref.read(recoveryControllerProvider.notifier);
    if (widget.editing != null) {
      await ctrl.updateRelapse(
        widget.editing!.copyWith(
          isFullRelapse: _isFullRelapse,
          timestampUtc: _selectedDateTime.toUtc(),
          triggers: _triggers.toList(),
          contextDevice: _contextDevice,
          note: _noteCtrl.text.trim().isEmpty ? widget.editing!.note : _noteCtrl.text.trim(),
        ),
      );
      if (mounted) Navigator.of(context).pop('Entry updated.');
      return;
    }

    await ctrl.recordRelapse(
      isFullRelapse: _isFullRelapse,
      timestampLocal: _selectedDateTime,
      triggers: _triggers.toList(),
      contextDevice: _contextDevice,
      note: _noteCtrl.text,
    );
    if (mounted) {
      Navigator.of(context).pop(
        _isFullRelapse
            ? 'Relapse logged calmly. 72h Chaser Shield active — Level, Gold, Pets & Journal preserved.'
            : 'Close Call logged (+15 XP). Streak kept intact!',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette p = ref.watch<AppPalette>(appPaletteProvider);
    final fmt = DateFormat('MMM d, y · h:mm a');

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(p.isRetro ? 8 : 24)),
          border: Border(top: BorderSide(color: p.border, width: p.borderWidth)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.editing != null ? 'EDIT ENTRY' : 'RECORD RELAPSE OR CLOSE CALL',
                        style: p.heading(15),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: AppIcon(AppIconType.close, size: 20, color: p.textSecondary),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Zero-shame logging: you NEVER lose your Level, Gold, Pets, Best Streak, or Journal.',
                  style: p.body(12, color: p.textSecondary),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: 'FULL RELAPSE',
                        compact: true,
                        color: _isFullRelapse ? p.panicCoral : p.surfaceAlt,
                        textColor: _isFullRelapse ? Colors.white : p.textSecondary,
                        onTap: () => setState(() => _isFullRelapse = true),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: AppButton(
                        label: 'CLOSE CALL',
                        compact: true,
                        color: !_isFullRelapse ? p.amber : p.surfaceAlt,
                        textColor: !_isFullRelapse ? const Color(0xFF1F1633) : p.textSecondary,
                        onTap: () => setState(() => _isFullRelapse = false),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: _pickDateTime,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                    decoration: BoxDecoration(
                      color: p.surfaceAlt,
                      borderRadius: BorderRadius.circular(p.radius),
                      border: Border.all(color: p.borderSoft),
                    ),
                    child: Row(
                      children: [
                        AppIcon(AppIconType.calendar, size: 16, color: p.accent),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            fmt.format(_selectedDateTime),
                            style: p.body(13, weight: FontWeight.w600),
                          ),
                        ),
                        Text('CHANGE', style: p.heading(10, color: p.accent)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text('TRIGGERS', style: p.mono(11, color: p.textSecondary)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final t in kRelapseTriggers)
                      GestureDetector(
                        onTap: () => setState(() {
                          if (_triggers.contains(t)) {
                            if (_triggers.length > 1) _triggers.remove(t);
                          } else {
                            _triggers.add(t);
                          }
                        }),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: _triggers.contains(t) ? p.accent : p.surfaceAlt,
                            borderRadius: BorderRadius.circular(p.radius),
                            border: Border.all(color: p.borderSoft),
                          ),
                          child: Text(
                            t,
                            style: p.body(
                              12,
                              color: _triggers.contains(t) ? Colors.white : p.textPrimary,
                              weight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text('DEVICE / CONTEXT', style: p.mono(11, color: p.textSecondary)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    for (final c in kRelapseContexts)
                      GestureDetector(
                        onTap: () => setState(() => _contextDevice = c),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: _contextDevice == c ? p.gold : p.surfaceAlt,
                            borderRadius: BorderRadius.circular(p.radius),
                            border: Border.all(color: p.borderSoft),
                          ),
                          child: Text(
                            c,
                            style: p.body(
                              12,
                              color: _contextDevice == c ? const Color(0xFF1F1633) : p.textPrimary,
                              weight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _noteCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: "What I'll do differently next time",
                  ),
                ),
                const SizedBox(height: 16),
                AppButton(
                  label: widget.editing != null
                      ? 'SAVE CHANGES'
                      : _isFullRelapse
                          ? 'SAVE & ACTIVATE 72H SHIELD'
                          : 'SAVE CLOSE CALL',
                  color: _isFullRelapse ? p.panicCoral : p.amber,
                  textColor: _isFullRelapse ? Colors.white : const Color(0xFF1F1633),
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
