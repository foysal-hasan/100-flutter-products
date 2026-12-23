import 'package:clinicly/core/core.dart';

/// Day strip with free-slot counts and the times of the chosen day.
class SlotPicker extends StatefulWidget {
  const SlotPicker({
    super.key,
    required this.slotsOn,
    required this.horizon,
    required this.selected,
    required this.onSelected,
  });

  final List<DateTime> Function(DateTime day) slotsOn;
  final int horizon;
  final DateTime? selected;
  final ValueChanged<DateTime?> onSelected;

  @override
  State<SlotPicker> createState() => _SlotPickerState();
}

class _SlotPickerState extends State<SlotPicker> {
  DateTime? _day;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final days = [
      for (var i = 0; i <= widget.horizon; i++)
        DateTime(now.year, now.month, now.day + i),
    ];
    final slots = {for (final day in days) day: widget.slotsOn(day)};
    final open = days.where((d) => slots[d]!.isNotEmpty).toList();
    if (open.isEmpty) {
      return const AppCard(
        child: Text('No free time in the next three weeks for this visit.'),
      );
    }
    final day = _day ?? widget.selected?.dateOnly ?? open.first;
    final free = slots[day] ?? const <DateTime>[];
    final morning = free.where((s) => s.hour < 12).toList();
    final afternoon = free.where((s) => s.hour >= 12).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            spacing: 8,
            children: [
              for (final date in days)
                _DayTile(
                  day: date,
                  free: slots[date]!.length,
                  isSelected: date == day,
                  onTap: () {
                    setState(() => _day = date);
                    widget.onSelected(null);
                  },
                ),
            ],
          ),
        ),
        for (final (label, times) in [
          ('Morning', morning),
          ('Afternoon', afternoon),
        ])
          if (times.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.only(top: 16, bottom: 8),
              child: Text(
                label,
                style: context.text.labelLarge?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final time in times)
                  ChoiceChip(
                    label: Text(
                      Fmt.time(time),
                      style: TextStyle(
                        color: time == widget.selected
                            ? context.colors.onPrimary
                            : context.colors.onSurface,
                      ),
                    ),
                    selected: time == widget.selected,
                    onSelected: (_) => widget.onSelected(time),
                  ),
              ],
            ),
          ],
      ],
    );
  }
}

class _DayTile extends StatelessWidget {
  const _DayTile({
    required this.day,
    required this.free,
    required this.isSelected,
    required this.onTap,
  });

  final DateTime day;
  final int free;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isSelected
        ? context.colors.onPrimary
        : free == 0
        ? context.colors.outline
        : context.colors.onSurface;
    return InkWell(
      onTap: free == 0 ? null : onTap,
      borderRadius: BorderRadius.circular(16),
      child: Ink(
        width: 62,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? context.colors.primary
              : context.colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.colors.outlineVariant),
        ),
        child: Column(
          children: [
            Text(
              Fmt.pattern('EEE', day),
              style: context.text.labelMedium?.copyWith(color: color),
            ),
            Text(
              '${day.day}',
              style: context.text.titleLarge?.copyWith(color: color),
            ),
            Text(
              free == 0 ? 'Full' : '$free free',
              style: context.text.labelSmall?.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}
