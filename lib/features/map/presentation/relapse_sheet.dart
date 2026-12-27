import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/pixel_icons.dart';
import '../../../core/theme/snes_rpg_theme.dart';
import '../../home/application/rpg_controller.dart';
import '../../home/domain/rpg_models.dart';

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
    final ctrl = ref.read(rpgControllerProvider.notifier);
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
      if (mounted) Navigator.of(context).pop('Relapse record updated.');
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
            ? 'Relapse logged calmly. 72h Chaser Shield active. Level, Gold, Pets, Gear, and Journal preserved.'
            : 'Close Call logged (+15 XP). Streak kept intact!',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final SnesPalette p = ref.watch<SnesPalette>(snesPaletteProvider);
    final fmt = DateFormat('MMM d, y | h:mm a');

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
        decoration: BoxDecoration(
          color: p.panel,
          border: Border(top: BorderSide(color: p.borderInk, width: 3)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.editing != null ? 'EDIT RECORD' : 'LOG SLIP OR CLOSE CALL',
                        style: p.pixel(12.5),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: PixelIcon(PixelIconType.close, size: 20, color: p.inkMuted),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Zero-shame logging: you never lose Level, Gold, Pets, Gear, Best Streak, or Journal.',
                  style: p.body(12, color: p.inkMuted),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: JrpgButton(
                        label: 'FULL RELAPSE',
                        compact: true,
                        color: _isFullRelapse ? p.crimson : p.panelInset,
                        textColor: _isFullRelapse ? Colors.white : p.inkMuted,
                        onTap: () => setState(() => _isFullRelapse = true),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: JrpgButton(
                        label: 'CLOSE CALL',
                        compact: true,
                        color: !_isFullRelapse ? p.amber : p.panelInset,
                        textColor: !_isFullRelapse ? const Color(0xFF231810) : p.inkMuted,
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
                      color: p.panelInset,
                      border: Border.all(color: p.borderMuted, width: 2),
                    ),
                    child: Row(
                      children: [
                        PixelIcon(PixelIconType.calendar, size: 16, color: p.emerald),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(fmt.format(_selectedDateTime), style: p.body(13, weight: FontWeight.w600)),
                        ),
                        Text('EDIT', style: p.pixel(9, color: p.emerald)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text('TRIGGERS', style: p.pixel(9.5, color: p.inkMuted)),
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
                            color: _triggers.contains(t) ? p.emerald : p.panelInset,
                            border: Border.all(color: p.borderInk, width: 1.6),
                          ),
                          child: Text(
                            t,
                            style: p.body(
                              12,
                              color: _triggers.contains(t)
                                  ? (p.isNight ? const Color(0xFF0A1014) : Colors.white)
                                  : p.ink,
                              weight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text('DEVICE / CONTEXT', style: p.pixel(9.5, color: p.inkMuted)),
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
                            color: _contextDevice == c ? p.gold : p.panelInset,
                            border: Border.all(color: p.borderInk, width: 1.6),
                          ),
                          child: Text(
                            c,
                            style: p.body(
                              12,
                              color: _contextDevice == c ? const Color(0xFF231810) : p.ink,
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
                    labelText: "What I will change next time",
                  ),
                ),
                const SizedBox(height: 14),
                JrpgButton(
                  label: widget.editing != null
                      ? 'SAVE CHANGES'
                      : _isFullRelapse
                          ? 'SAVE AND ACTIVATE 72H SHIELD'
                          : 'SAVE CLOSE CALL',
                  color: _isFullRelapse ? p.crimson : p.amber,
                  textColor: _isFullRelapse ? Colors.white : const Color(0xFF231810),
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
