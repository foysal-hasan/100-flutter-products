import 'package:skybound/core/core.dart';

import '../../domain/fares.dart';
import '../../domain/flight.dart';
import '../flyer_context.dart';

/// Date picker that shows the cheapest fare of every day. Pops with the date.
class FareCalendarPage extends StatelessWidget {
  const FareCalendarPage({
    super.key,
    required this.from,
    required this.to,
    this.cabin = CabinClass.economy,
    this.selected,
    this.earliest,
  });

  static const _months = 9;

  final String from;
  final String to;
  final CabinClass cabin;
  final DateTime? selected;
  final DateTime? earliest;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final flights = context
        .watch<FlightCubit>()
        .items
        .where((f) => f.from == from && f.to == to)
        .toList();
    return Scaffold(
      appBar: AppBar(title: Text('$from to $to')),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: _Legend(),
          ),
          const Divider(),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
              itemCount: _months,
              itemBuilder: (context, i) => _Month(
                month: DateTime(now.year, now.month + i),
                flights: flights,
                cabin: cabin,
                selected: selected,
                earliest: earliest ?? now.dateOnly.add(const Duration(days: 1)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Color _levelColor(BuildContext context, FareLevel level) => switch (level) {
  FareLevel.low => const Color(0xFF16A34A),
  FareLevel.typical => context.colors.onSurfaceVariant,
  FareLevel.high => const Color(0xFFDC2626),
};

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final (level, label) in const [
        (FareLevel.low, 'Low'),
        (FareLevel.typical, 'Typical'),
        (FareLevel.high, 'High'),
      ])
        Padding(
          padding: const EdgeInsets.only(right: 18),
          child: Row(
            spacing: 6,
            children: [
              CircleAvatar(
                radius: 4,
                backgroundColor: _levelColor(context, level),
              ),
              Text(label, style: context.text.bodySmall),
            ],
          ),
        ),
    ],
  );
}

class _Month extends StatelessWidget {
  const _Month({
    required this.month,
    required this.flights,
    required this.cabin,
    required this.selected,
    required this.earliest,
  });

  final DateTime month;
  final List<Flight> flights;
  final CabinClass cabin;
  final DateTime? selected;
  final DateTime earliest;

  int? _fare(DateTime date) => date.isBefore(earliest.dateOnly)
      ? null
      : cheapestOn(
          flights,
          from: flights.first.from,
          to: flights.first.to,
          date: date,
          today: DateTime.now(),
          cabin: cabin,
        );

  @override
  Widget build(BuildContext context) {
    if (flights.isEmpty) return const SizedBox.shrink();
    final offset = month.weekday - 1;
    final days = DateTime(month.year, month.month + 1, 0).day;
    final fares = [
      for (var d = 1; d <= days; d++)
        _fare(DateTime(month.year, month.month, d)),
    ];
    final known = fares.whereType<int>().toList();
    if (known.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 16, 8, 10),
          child: Text(
            Fmt.pattern('MMMM y', month),
            style: context.text.titleMedium,
          ),
        ),
        for (var week = 0; week * 7 < offset + days; week++)
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: switch (week * 7 + i - offset) {
                    final d when d < 0 || d >= days => const SizedBox(),
                    final d => _DayCell(
                      date: DateTime(month.year, month.month, d + 1),
                      fare: fares[d],
                      level: fares[d] == null
                          ? FareLevel.typical
                          : fareLevel(fares[d]!, known),
                      isSelected:
                          selected?.isSameDay(
                            DateTime(month.year, month.month, d + 1),
                          ) ??
                          false,
                    ),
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
    required this.date,
    required this.fare,
    required this.level,
    required this.isSelected,
  });

  final DateTime date;
  final int? fare;
  final FareLevel level;
  final bool isSelected;

  @override
  Widget build(BuildContext context) => Semantics(
    button: fare != null,
    selected: isSelected,
    label:
        '${Fmt.date(date)}, ${fare == null ? 'unavailable' : dollars(fare!)}',
    excludeSemantics: true,
    child: InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: fare == null ? null : () => context.pop(date),
      child: Container(
        height: 54,
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: isSelected
              ? context.colors.primary
              : level == FareLevel.low && fare != null
              ? const Color(0xFF16A34A).withValues(alpha: 0.10)
              : null,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${date.day}',
              style: context.text.titleSmall?.copyWith(
                color: isSelected
                    ? context.colors.onPrimary
                    : fare == null
                    ? context.colors.onSurfaceVariant.withValues(alpha: 0.4)
                    : null,
              ),
            ),
            if (fare != null)
              FittedBox(
                child: Text(
                  Fmt.number(fare!),
                  style: context.text.labelSmall?.copyWith(
                    color: isSelected
                        ? context.colors.onPrimary
                        : _levelColor(context, level),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
