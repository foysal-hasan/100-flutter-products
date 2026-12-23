import 'package:fastwindow/core/core.dart';

class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key, this.top = 22});

  final String text;
  final double top;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: top, bottom: 10),
    child: Text(text, style: context.text.titleMedium),
  );
}

/// Primary action pinned under a form.
class BottomAction extends StatelessWidget {
  const BottomAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: FilledButton.icon(
        onPressed: onPressed,
        icon: icon == null ? null : Icon(icon),
        label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
    ),
  );
}

/// Single-choice chips that wrap onto several lines.
class WrapChoice<T> extends StatelessWidget {
  const WrapChoice({
    super.key,
    required this.values,
    required this.selected,
    required this.onSelected,
    required this.labelOf,
    this.iconOf,
  });

  final List<T> values;
  final T selected;
  final ValueChanged<T> onSelected;
  final String Function(T value) labelOf;
  final IconData Function(T value)? iconOf;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final value in values)
        ChoiceChip(
          avatar: iconOf == null
              ? null
              : Icon(
                  iconOf!(value),
                  size: 18,
                  color: value == selected
                      ? context.colors.onPrimary
                      : context.colors.primary,
                ),
          label: Text(
            labelOf(value),
            style: TextStyle(
              color: value == selected
                  ? context.colors.onPrimary
                  : context.colors.onSurface,
            ),
          ),
          selected: value == selected,
          onSelected: (_) => onSelected(value),
        ),
    ],
  );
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
    this.emptyText = 'Not set',
    this.onCleared,
    this.compact = false,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final bool withTime;
  final String emptyText;

  /// Shows a clear button while a value is set.
  final VoidCallback? onCleared;

  /// Shorter date and no icon, for two fields in a row.
  final bool compact;

  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    final first = firstDate ?? DateTime(2015);
    final last = lastDate ?? DateTime(now.year + 5);
    final current = value ?? now;
    final date = await showDatePicker(
      context: context,
      initialDate: current.isBefore(first)
          ? first
          : current.isAfter(last)
          ? last
          : current,
      firstDate: first,
      lastDate: last,
    );
    if (date == null || !context.mounted) return;
    if (!withTime) return onChanged(date);
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(current),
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
  Widget build(BuildContext context) {
    final current = value;
    return InkWell(
      onTap: () => _pick(context),
      borderRadius: BorderRadius.circular(14),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: onCleared != null && current != null
              ? IconButton(
                  tooltip: 'Clear ${label.toLowerCase()}',
                  onPressed: onCleared,
                  icon: const Icon(Icons.close_rounded, size: 20),
                )
              : compact
              ? null
              : const Icon(Icons.calendar_today_rounded, size: 20),
        ),
        child: Text(
          current == null
              ? emptyText
              : withTime
              ? '${Fmt.weekday(current)}, ${Fmt.time(current)}'
              : compact
              ? Fmt.date(current)
              : Fmt.pattern('EEE, d MMM y', current),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}

/// Labelled slider row for settings.
class SliderTile extends StatelessWidget {
  const SliderTile({
    super.key,
    required this.title,
    required this.value,
    required this.min,
    required this.max,
    required this.step,
    required this.label,
    required this.onChanged,
  });

  final String title;
  final double value;
  final double min;
  final double max;
  final double step;
  final String label;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
    child: Column(
      children: [
        Row(
          children: [
            Expanded(child: Text(title, style: context.text.bodyLarge)),
            Text(label, style: context.text.titleMedium),
          ],
        ),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          divisions: ((max - min) / step).round(),
          label: label,
          onChanged: onChanged,
        ),
      ],
    ),
  );
}
