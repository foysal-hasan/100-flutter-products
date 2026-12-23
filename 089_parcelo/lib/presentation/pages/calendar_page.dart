import 'package:parcelo/core/core.dart';

import '../../domain/shipment.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/common.dart';
import '../widgets/shipment_card.dart';

/// Month view of due dates and arrivals.
class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  late DateTime _selected = DateTime.now().dateOnly;
  late DateTime _month = DateTime(_selected.year, _selected.month);

  void _move(int months) =>
      setState(() => _month = DateTime(_month.year, _month.month + months));

  void _today() => setState(() {
    _selected = DateTime.now().dateOnly;
    _month = DateTime(_selected.year, _selected.month);
  });

  /// Finished parcels sit on the day they arrived, others on their due date.
  static DateTime _dayOf(Shipment s) => (s.finishedAt ?? s.eta).dateOnly;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(Fmt.pattern('MMMM y', _month)),
      actions: [
        IconButton(
          tooltip: 'Previous month',
          onPressed: () => _move(-1),
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        TextButton(onPressed: _today, child: const Text('Today')),
        IconButton(
          tooltip: 'Next month',
          onPressed: () => _move(1),
          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ],
    ),
    body: CollectionView<Shipment>(
      builder: (context, all) {
        final byDay = <DateTime, List<Shipment>>{};
        for (final s in all) {
          byDay.putIfAbsent(_dayOf(s), () => []).add(s);
        }
        final parcels = byDay[_selected] ?? const <Shipment>[];
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            AppCard(
              padding: const EdgeInsets.fromLTRB(8, 12, 8, 10),
              child: _MonthGrid(
                month: _month,
                selected: _selected,
                byDay: byDay,
                startsSunday: context.prefs.weekStartsSunday,
                onSelected: (day) => setState(() => _selected = day),
              ),
            ),
            SectionHeader(
              _selected == DateTime.now().dateOnly
                  ? 'Today'
                  : Fmt.pattern('EEEE, d MMMM', _selected),
            ),
            if (parcels.isEmpty)
              Text(
                'No parcels on this day.',
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              )
            else
              ShipmentList(shipments: parcels),
          ],
        );
      },
    ),
  );
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    required this.month,
    required this.selected,
    required this.byDay,
    required this.startsSunday,
    required this.onSelected,
  });

  final DateTime month;
  final DateTime selected;
  final Map<DateTime, List<Shipment>> byDay;
  final bool startsSunday;
  final ValueChanged<DateTime> onSelected;

  static const _names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    final offset = startsSunday ? month.weekday % 7 : month.weekday - 1;
    final days = DateTime(month.year, month.month + 1, 0).day;
    final names = startsSunday ? [_names.last, ..._names.take(6)] : _names;
    return Column(
      children: [
        Row(
          children: [
            for (final name in names)
              Expanded(
                child: Text(
                  name,
                  textAlign: TextAlign.center,
                  style: context.text.labelMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        for (var row = 0; row < ((offset + days) / 7).ceil(); row++)
          Row(
            children: [
              for (var column = 0; column < 7; column++)
                Expanded(
                  child: switch (row * 7 + column - offset + 1) {
                    final day when day >= 1 && day <= days => _DayCell(
                      day: DateTime(month.year, month.month, day),
                      parcels:
                          byDay[DateTime(month.year, month.month, day)] ??
                          const [],
                      isSelected:
                          DateTime(month.year, month.month, day) == selected,
                      onSelected: onSelected,
                    ),
                    _ => const SizedBox.shrink(),
                  },
                ),
            ],
          ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.parcels,
    required this.isSelected,
    required this.onSelected,
  });

  final DateTime day;
  final List<Shipment> parcels;
  final bool isSelected;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) {
    final isToday = day == DateTime.now().dateOnly;
    return Semantics(
      button: true,
      selected: isSelected,
      label: '${Fmt.weekday(day)}, ${parcels.length} parcels',
      excludeSemantics: true,
      child: InkWell(
        onTap: () => onSelected(day),
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          height: 48,
          child: Column(
            children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected ? context.colors.primary : null,
                  border: isToday
                      ? Border.all(color: context.colors.primary, width: 1.5)
                      : null,
                ),
                child: Text(
                  '${day.day}',
                  style: context.text.titleSmall?.copyWith(
                    color: isSelected ? context.colors.onPrimary : null,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 3,
                children: [
                  for (final parcel in parcels.take(3))
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: statusColor(context, parcel),
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
