import 'package:flutter/material.dart';

import '../gen/githeft/v1/githeft.pbgrpc.dart';
import '../platform/platform.dart';
import 'note_views.dart' show formatDateTime;

String _two(int v) => v.toString().padLeft(2, '0');

/// How often a reminder repeats, as its front matter says it after the
/// date: "every week", "every 2 days", "every weekday"; '' for once.
String repeatText(Reminder r) {
  if (r.every <= 0 || r.unit.isEmpty) return '';
  if (r.weekdays) return 'every weekday';
  return r.every == 1 ? 'every ${r.unit}' : 'every ${r.every} ${r.unit}s';
}

/// "Thu 24 Dec 2026, 09:00, every week"
String reminderLabel(Reminder r) {
  final repeat = repeatText(r);
  final at = formatDateTime(DateTime(r.year, r.month, r.day, r.hour, r.minute));
  return [at, if (r.hasZone) 'UTC${_offset(r.utcOffset)}', if (repeat.isNotEmpty) repeat].join(', ');
}

String _offset(int seconds) {
  final sign = seconds < 0 ? '−' : '+';
  final m = seconds.abs() ~/ 60;
  return '$sign${_two(m ~/ 60)}:${_two(m % 60)}';
}

/// The repeats the dialog offers: the front matter text after the date,
/// and the label.
const _repeats = [
  ('', 'Once'),
  ('every day', 'Every day'),
  ('every weekday', 'Every weekday (Monday to Friday)'),
  ('every week', 'Every week'),
  ('every 2 weeks', 'Every 2 weeks'),
  ('every month', 'Every month'),
  ('every year', 'Every year'),
];

/// Asks when a note reminds: a date, a time and how often it repeats.
/// Returns the front matter value ("2026-12-24 09:00 every week"), '' to
/// remove the reminder, or null when nothing changes.
Future<String?> pickReminder(BuildContext context, Reminder? current) =>
    showDialog<String>(context: context, builder: (_) => _ReminderDialog(current));

class _ReminderDialog extends StatefulWidget {
  const _ReminderDialog(this.current);

  final Reminder? current;

  @override
  State<_ReminderDialog> createState() => _ReminderDialogState();
}

class _ReminderDialogState extends State<_ReminderDialog> {
  late DateTime _date;
  late TimeOfDay _time;
  late String _repeat;

  @override
  void initState() {
    super.initState();
    final r = widget.current;
    if (r != null) {
      _date = DateTime(r.year, r.month, r.day);
      _time = TimeOfDay(hour: r.hour, minute: r.minute);
      _repeat = repeatText(r);
    } else {
      // The next full hour.
      final next = DateTime.now().add(const Duration(hours: 1));
      _date = DateTime(next.year, next.month, next.day);
      _time = TimeOfDay(hour: next.hour, minute: 0);
      _repeat = '';
    }
  }

  String get _value {
    final d = _date;
    final at = '${d.year}-${_two(d.month)}-${_two(d.day)} ${_two(_time.hour)}:${_two(_time.minute)}';
    return _repeat.isEmpty ? at : '$at $_repeat';
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final first = _date.isBefore(now) ? _date : DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: first,
      lastDate: DateTime(now.year + 100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) setState(() => _time = picked);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final at = DateTime(_date.year, _date.month, _date.day, _time.hour, _time.minute);
    final past = _repeat.isEmpty && at.isBefore(DateTime.now());
    final label = formatDateTime(at);
    final repeats = [
      ..._repeats,
      // A repeat written by hand, like "every 3 days", stays on offer.
      if (!_repeats.any((r) => r.$1 == _repeat)) (_repeat, _repeat[0].toUpperCase() + _repeat.substring(1)),
    ];
    return AlertDialog(
      title: const Text('Reminder'),
      contentPadding: const EdgeInsets.fromLTRB(12, 16, 12, 0),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            leading: const Icon(Icons.event_outlined),
            title: Text(label.substring(0, label.lastIndexOf(','))),
            onTap: _pickDate,
          ),
          ListTile(leading: const Icon(Icons.schedule), title: Text(_time.format(context)), onTap: _pickTime),
          ListTile(
            leading: const Icon(Icons.repeat),
            title: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _repeat,
                isExpanded: true,
                items: [for (final (value, text) in repeats) DropdownMenuItem(value: value, child: Text(text))],
                onChanged: (v) => setState(() => _repeat = v ?? ''),
              ),
            ),
          ),
          if (past)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: Text(
                'This time has passed; the reminder will not ring.',
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
              ),
            ),
          if (!Device.remindersSupported)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: Text(
                'Reminders ring on the Android devices this notebook syncs with.',
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ),
        ],
      ),
      actions: [
        if (widget.current != null)
          TextButton(onPressed: () => Navigator.pop(context, ''), child: const Text('Remove')),
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(context, _value), child: const Text('Save')),
      ],
    );
  }
}
