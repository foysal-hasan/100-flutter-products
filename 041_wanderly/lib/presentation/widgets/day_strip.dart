import 'package:wanderly/core/core.dart';

import '../../domain/trip.dart';

/// Horizontal calendar of the trip days; a dot marks days with plans.
class DayStrip extends StatelessWidget {
  const DayStrip({
    super.key,
    required this.trip,
    required this.selected,
    required this.onSelected,
  });

  final Trip trip;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 78,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      itemCount: trip.days,
      separatorBuilder: (_, _) => const SizedBox(width: 8),
      itemBuilder: (context, day) {
        final isSelected = day == selected;
        final date = trip.dateOf(day);
        final tone = isSelected
            ? context.colors.onPrimary
            : context.colors.onSurface;
        return Semantics(
          selected: isSelected,
          label: 'Day ${day + 1}, ${Fmt.weekday(date)}',
          excludeSemantics: true,
          button: true,
          child: SizedBox(
            width: 58,
            child: AppCard(
              padding: const EdgeInsets.symmetric(vertical: 10),
              color: isSelected ? context.colors.primary : null,
              onTap: () => onSelected(day),
              child: Column(
                children: [
                  Text(
                    Fmt.pattern('EEE', date),
                    style: context.text.labelSmall?.copyWith(color: tone),
                  ),
                  Text(
                    '${date.day}',
                    style: context.text.titleLarge?.copyWith(color: tone),
                  ),
                  const Spacer(),
                  if (trip.agenda(day).isNotEmpty)
                    CircleAvatar(
                      radius: 2.5,
                      backgroundColor: isSelected
                          ? tone
                          : context.colors.tertiary,
                    ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}
