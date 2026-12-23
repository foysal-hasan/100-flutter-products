import 'package:velour/core/core.dart';

import '../../domain/appointment.dart';

/// Two weeks of days and the free times on the chosen one.
class SlotPicker extends StatefulWidget {
  const SlotPicker({
    super.key,
    required this.stylist,
    required this.service,
    required this.selected,
    required this.onSelected,
    this.movingId,
  });

  final Stylist stylist;
  final StylingService service;
  final DateTime? selected;
  final ValueChanged<DateTime> onSelected;

  /// Appointment being moved; its own time does not block.
  final String? movingId;

  @override
  State<SlotPicker> createState() => _SlotPickerState();
}

class _SlotPickerState extends State<SlotPicker> {
  DateTime? _day;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final booked = context.watch<CollectionCubit<Appointment>>().items;
    List<DateTime> slotsOn(DateTime day) => freeSlots(
      stylist: widget.stylist,
      day: day,
      service: widget.service,
      booked: booked,
      now: now,
      movingId: widget.movingId,
    );
    final days = [
      for (var i = 0; i < 14; i++) DateTime(now.year, now.month, now.day + i),
    ].where((day) => slotsOn(day).isNotEmpty).toList();
    if (days.isEmpty) {
      return const Text('Fully booked for two weeks. Try another stylist.');
    }
    final day = _day ?? days.first;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 70,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: days.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final isSelected = days[index] == day;
              final color = isSelected
                  ? context.colors.onPrimary
                  : context.colors.onSurface;
              return InkWell(
                onTap: () => setState(() => _day = days[index]),
                child: Container(
                  width: 58,
                  decoration: BoxDecoration(
                    color: isSelected ? context.colors.primary : null,
                    border: Border.all(color: context.colors.outlineVariant),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        Fmt.pattern('EEE', days[index]),
                        style: context.text.bodySmall?.copyWith(color: color),
                      ),
                      Text(
                        '${days[index].day}',
                        style: context.text.titleLarge?.copyWith(color: color),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: Gap.md),
        Wrap(
          spacing: Gap.sm,
          runSpacing: Gap.sm,
          children: [
            for (final slot in slotsOn(day))
              ChoiceChip(
                label: Text(
                  Fmt.time(slot),
                  style: TextStyle(
                    color: slot == widget.selected
                        ? context.colors.onPrimary
                        : context.colors.onSurface,
                  ),
                ),
                selected: slot == widget.selected,
                onSelected: (_) => widget.onSelected(slot),
              ),
          ],
        ),
      ],
    );
  }
}
