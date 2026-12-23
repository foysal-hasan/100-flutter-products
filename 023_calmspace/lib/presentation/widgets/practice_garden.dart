import 'package:calmspace/core/core.dart';

import '../../domain/practice.dart';

/// Ten weeks of practice as growing dots, one column per week.
class PracticeGarden extends StatelessWidget {
  const PracticeGarden({super.key, required this.sittings});

  final List<Sitting> sittings;

  static const _weeks = 10;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now().dateOnly;
    final monday = daysBefore(today, today.weekday - 1);
    final minutes = <DateTime, int>{};
    for (final s in sittings) {
      final day = s.date.dateOnly;
      minutes[day] = (minutes[day] ?? 0) + s.minutes;
    }
    return AppCard(
      child: Row(
        children: [
          for (var week = _weeks - 1; week >= 0; week--)
            Expanded(
              child: Column(
                children: [
                  for (var day = 0; day < 7; day++)
                    _dot(
                      context,
                      daysBefore(monday, week * 7 - day),
                      minutes,
                      today,
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _dot(
    BuildContext context,
    DateTime day,
    Map<DateTime, int> minutes,
    DateTime today,
  ) {
    final value = minutes[day] ?? 0;
    final future = day.isAfter(today);
    final size = value == 0 ? 6.0 : (9 + value * 0.7).clamp(10.0, 20.0);
    return Tooltip(
      message: '${Fmt.weekday(day)}: $value min',
      child: SizedBox(
        height: 24,
        child: Center(
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: value > 0
                  ? context.colors.primary.withValues(
                      alpha: (0.45 + value / 30).clamp(0, 1),
                    )
                  : future
                  ? Colors.transparent
                  : context.colors.outlineVariant,
              border: day == today
                  ? Border.all(color: context.colors.tertiary, width: 2)
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
