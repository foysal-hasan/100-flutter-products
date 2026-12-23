import 'package:stridemap/core/core.dart';

import '../../domain/gear.dart';
import '../../domain/run.dart';
import 'run_context.dart';

class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 22, bottom: 10),
    child: Text(text, style: context.text.titleMedium),
  );
}

/// Primary action pinned under a form.
class BottomAction extends StatelessWidget {
  const BottomAction({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: FilledButton(onPressed: onPressed, child: Text(label)),
    ),
  );
}

class RunTypePicker extends StatelessWidget {
  const RunTypePicker({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final RunType value;
  final ValueChanged<RunType> onChanged;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final type in RunType.values)
        ChoiceChip(
          avatar: Icon(
            runTypeIcon(type),
            size: 18,
            color: type == value
                ? context.colors.onPrimary
                : runTypeColor(type),
          ),
          label: Text(
            type.label,
            style: TextStyle(
              color: type == value
                  ? context.colors.onPrimary
                  : context.colors.onSurface,
            ),
          ),
          selected: type == value,
          onSelected: (_) => onChanged(type),
        ),
    ],
  );
}

const effortLabels = ['Very easy', 'Easy', 'Steady', 'Hard', 'All out'];

class EffortPicker extends StatelessWidget {
  const EffortPicker({super.key, required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        spacing: 8,
        children: [
          for (var i = 1; i <= 5; i++)
            Expanded(
              child: Semantics(
                button: true,
                selected: i == value,
                label: effortLabels[i - 1],
                excludeSemantics: true,
                child: InkWell(
                  onTap: () => onChanged(i),
                  borderRadius: BorderRadius.circular(12),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    height: 46,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: i <= value
                          ? context.colors.primary.withValues(
                              alpha: 0.25 + i * 0.15,
                            )
                          : context.colors.surfaceContainerLow,
                      border: Border.all(color: context.colors.outlineVariant),
                    ),
                    child: Text('$i', style: context.text.titleMedium),
                  ),
                ),
              ),
            ),
        ],
      ),
      const SizedBox(height: 6),
      Text(
        effortLabels[value - 1],
        style: context.text.bodySmall?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
    ],
  );
}

/// Dropdown of active shoes, plus the current one when it is retired.
class ShoeField extends StatelessWidget {
  const ShoeField({super.key, required this.value, required this.onChanged});

  final String? value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final options = context.shoes
        .where((Shoe s) => !s.retired || s.id == value)
        .toList();
    return DropdownButtonFormField<String?>(
      key: ValueKey(options.length),
      initialValue: options.any((s) => s.id == value) ? value : null,
      isExpanded: true,
      decoration: const InputDecoration(labelText: 'Shoes'),
      items: [
        const DropdownMenuItem(child: Text('No shoes')),
        for (final shoe in options)
          DropdownMenuItem(
            value: shoe.id,
            child: Text(
              '${shoe.brand} ${shoe.name}',
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      onChanged: onChanged,
    );
  }
}

/// Read-only field that opens the date and, optionally, time pickers.
class DateTimeField extends StatelessWidget {
  const DateTimeField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.firstDate,
    this.lastDate,
    this.withTime = true,
  });

  final String label;
  final DateTime value;
  final ValueChanged<DateTime> onChanged;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final bool withTime;

  Future<void> _pick(BuildContext context) async {
    final first = firstDate ?? DateTime(2015);
    final last = lastDate ?? DateTime(value.year + 3);
    final date = await showDatePicker(
      context: context,
      initialDate: value.isBefore(first)
          ? first
          : value.isAfter(last)
          ? last
          : value,
      firstDate: first,
      lastDate: last,
    );
    if (date == null || !context.mounted) return;
    if (!withTime) return onChanged(date);
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(value),
    );
    if (time == null) return;
    final picked = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    onChanged(picked.isAfter(last) ? last : picked);
  }

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => _pick(context),
    borderRadius: BorderRadius.circular(16),
    child: InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: const Icon(Icons.calendar_today_rounded, size: 20),
      ),
      child: Text(
        withTime
            ? '${Fmt.weekday(value)}, ${Fmt.time(value)}'
            : Fmt.pattern('EEE, d MMM y', value),
      ),
    ),
  );
}
