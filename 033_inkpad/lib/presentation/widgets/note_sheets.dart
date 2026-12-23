import 'package:inkpad/core/core.dart';

import '../../domain/note.dart';
import '../../domain/note_query.dart';

/// Pops with the chosen labels.
class LabelSheet extends StatefulWidget {
  const LabelSheet({super.key, required this.selected});

  final List<String> selected;

  @override
  State<LabelSheet> createState() => _LabelSheetState();
}

class _LabelSheetState extends State<LabelSheet> {
  final _input = TextEditingController();
  late final Set<String> _selected = {...widget.selected};
  late final Set<String> _all = {
    ...labelCounts(context.read<CollectionCubit<Note>>().items).keys,
    ...widget.selected,
  };

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _add() {
    final name = _input.text.trim();
    if (name.isEmpty) return;
    // Reuse an existing label that differs only in case.
    final known = _all.firstWhere(
      (l) => l.toLowerCase() == name.toLowerCase(),
      orElse: () => name,
    );
    setState(() {
      _all.add(known);
      _selected.add(known);
    });
    _input.clear();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('Labels', style: context.text.titleLarge),
      const SizedBox(height: Gap.md),
      TextField(
        controller: _input,
        maxLength: 24,
        onSubmitted: (_) => _add(),
        decoration: InputDecoration(
          hintText: 'New label',
          suffixIcon: IconButton(
            tooltip: 'Add label',
            onPressed: _add,
            icon: const Icon(Icons.add_rounded),
          ),
        ),
      ),
      for (final label in _all)
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(label),
          value: _selected.contains(label),
          onChanged: (on) => setState(
            () => on! ? _selected.add(label) : _selected.remove(label),
          ),
        ),
      const SizedBox(height: Gap.md),
      FilledButton(
        onPressed: () => context.pop(_selected.toList()),
        child: const Text('Apply'),
      ),
    ],
  );
}

/// Pops with a record holding the chosen notebook id, or null for none.
class NotebookSheet extends StatelessWidget {
  const NotebookSheet({super.key, this.current});

  final String? current;

  @override
  Widget build(BuildContext context) {
    final notebooks = context.watch<CollectionCubit<Notebook>>().state.items;
    Widget tile(String? id, String name, Color color) => ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: Icon(Icons.book_rounded, color: color),
      title: Text(name),
      trailing: id == current ? const Icon(Icons.check_rounded) : null,
      onTap: () => context.pop<(String?,)>((id,)),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Move to notebook', style: context.text.titleLarge),
        const SizedBox(height: Gap.sm),
        tile(null, 'No notebook', context.colors.outline),
        for (final notebook in notebooks)
          tile(notebook.id, notebook.name, Color(notebook.color)),
      ],
    );
  }
}

/// Pops with a record holding the reminder, or null to remove it.
class ReminderSheet extends StatefulWidget {
  const ReminderSheet({super.key, this.initial});

  final Reminder? initial;

  @override
  State<ReminderSheet> createState() => _ReminderSheetState();
}

class _ReminderSheetState extends State<ReminderSheet> {
  late DateTime _at = widget.initial?.at ?? _day(1, 9);
  late ReminderRepeat _repeat = widget.initial?.repeat ?? ReminderRepeat.never;

  static DateTime _day(int offset, int hour) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + offset, hour);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _at.isBefore(now) ? now : _at,
      firstDate: now,
      lastDate: DateTime(now.year + 5),
    );
    if (picked == null || !mounted) return;
    setState(
      () => _at = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _at.hour,
        _at.minute,
      ),
    );
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_at),
    );
    if (picked == null || !mounted) return;
    setState(
      () => _at = DateTime(
        _at.year,
        _at.month,
        _at.day,
        picked.hour,
        picked.minute,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final past = !_at.isAfter(now);
    final presets = [
      if (now.hour < 18) ('This evening', _day(0, 19)),
      ('Tomorrow, 9:00', _day(1, 9)),
      ('In a week', _day(7, 9)),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Remind me', style: context.text.titleLarge),
        const SizedBox(height: Gap.lg),
        Wrap(
          spacing: Gap.sm,
          runSpacing: Gap.sm,
          children: [
            for (final (label, at) in presets)
              ActionChip(
                label: Text(label),
                onPressed: () => setState(() => _at = at),
              ),
          ],
        ),
        const SizedBox(height: Gap.lg),
        Row(
          children: [
            Expanded(
              flex: 3,
              child: OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.event_rounded, size: 20),
                label: FittedBox(child: Text(Fmt.weekday(_at))),
              ),
            ),
            const SizedBox(width: Gap.sm),
            Expanded(
              flex: 2,
              child: OutlinedButton(
                onPressed: _pickTime,
                child: Text(Fmt.time(_at)),
              ),
            ),
          ],
        ),
        const SizedBox(height: Gap.lg),
        ChoiceChips<ReminderRepeat>(
          values: ReminderRepeat.values,
          selected: _repeat,
          labelOf: (r) => r.label,
          onSelected: (r) => setState(() => _repeat = r),
        ),
        if (past)
          Padding(
            padding: const EdgeInsets.only(top: Gap.md),
            child: Text(
              'Choose a time in the future.',
              style: context.text.bodySmall?.copyWith(
                color: context.colors.error,
              ),
            ),
          ),
        const SizedBox(height: Gap.xl),
        Row(
          children: [
            if (widget.initial != null) ...[
              Expanded(
                child: OutlinedButton(
                  onPressed: () => context.pop<(Reminder?,)>((null,)),
                  child: const Text('Remove'),
                ),
              ),
              const SizedBox(width: Gap.md),
            ],
            Expanded(
              child: FilledButton(
                onPressed: past
                    ? null
                    : () => context.pop<(Reminder?,)>((
                        Reminder(_at, repeat: _repeat),
                      )),
                child: const Text('Set reminder'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
