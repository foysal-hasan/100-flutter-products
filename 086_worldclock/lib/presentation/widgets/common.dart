import 'package:worldclock/core/core.dart';

import '../../domain/alarm.dart';
import '../../domain/person.dart';
import '../cubits/prefs_cubit.dart';

extension UndoContext on BuildContext {
  /// Deletes [item] and offers to put it back.
  void removeWithUndo<T extends Entity>(T item, String message) {
    final cubit = read<CollectionCubit<T>>()..remove(item.id);
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          persist: false,
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => cubit.add(item),
          ),
        ),
      );
  }
}

Color availabilityColor(Availability availability) => switch (availability) {
  Availability.working => const Color(0xFF12945F),
  Availability.offHours => const Color(0xFFD98207),
  Availability.dayOff => const Color(0xFF7C6BD6),
  Availability.asleep => const Color(0xFF64748B),
};

/// Seven toggles in the user's week order.
class WeekdayPicker extends StatelessWidget {
  const WeekdayPicker({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final List<int> selected;
  final ValueChanged<List<int>> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 6,
    children: [
      for (final day in context.prefs.weekdayOrder)
        Expanded(
          child: Semantics(
            button: true,
            selected: selected.contains(day),
            label: weekdayName(day),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => onChanged(
                selected.contains(day)
                    ? selected.where((d) => d != day).toList()
                    : ([...selected, day]..sort()),
              ),
              child: Ink(
                height: 44,
                decoration: BoxDecoration(
                  color: selected.contains(day)
                      ? context.colors.primary
                      : context.colors.surfaceContainerLow,
                  border: Border.all(color: context.colors.outlineVariant),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: Text(
                    weekdayName(day).substring(0, 2),
                    style: context.text.labelLarge?.copyWith(
                      color: selected.contains(day)
                          ? context.colors.onPrimary
                          : context.colors.onSurface,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
    ],
  );
}

/// Labelled value that opens a picker when tapped.
class PickerField extends StatelessWidget {
  const PickerField({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
    this.icon = Icons.expand_more_rounded,
  });

  final String label;
  final String value;
  final VoidCallback onTap;
  final IconData icon;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(18),
    child: InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: Icon(icon, size: 20),
      ),
      child: Text(value, maxLines: 1, overflow: TextOverflow.ellipsis),
    ),
  );
}

/// Picks a time as minutes after midnight, honouring the 24-hour preference.
Future<int?> pickMinute(BuildContext context, int initial) async {
  final use24Hour = context.read<PrefsCubit>().state.use24Hour;
  final time = await showTimePicker(
    context: context,
    initialTime: TimeOfDay(hour: initial ~/ 60, minute: initial % 60),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: use24Hour),
      child: child!,
    ),
  );
  return time == null ? null : time.hour * 60 + time.minute;
}

/// Label on the left, value on the right.
class FactRow extends StatelessWidget {
  const FactRow(this.label, this.value, {super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: context.colors.onSurfaceVariant)),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: context.text.titleSmall,
          ),
        ),
      ],
    ),
  );
}
