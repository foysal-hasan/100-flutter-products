import 'package:showtime/core/core.dart';

import '../../domain/box_office.dart';
import '../cubits/booking_cubit.dart';
import '../pages/seats_page.dart';
import 'office_view.dart';

/// Bookable start time with format, discount and availability.
class ShowtimeChip extends StatelessWidget {
  const ShowtimeChip({
    super.key,
    required this.office,
    required this.screening,
  });

  final BoxOffice office;
  final Screening screening;

  @override
  Widget build(BuildContext context) {
    final map = office.seatMap(screening);
    final isOpen = screening.isOnSale(DateTime.now()) && map.free > 0;
    final offer = Pricing.offerFor(screening.startsAt);
    final isFilling = map.free < map.rows.length * map.columns * 0.35;
    return Opacity(
      opacity: isOpen ? 1 : 0.4,
      child: SizedBox(
        width: 104,
        child: Material(
          color: context.colors.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: context.colors.outlineVariant),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: ValueKey('screening-${screening.id}'),
            onTap: isOpen ? () => _open(context) : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    Fmt.time(screening.startsAt),
                    style: context.text.titleMedium,
                  ),
                  Text(
                    screening.format.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    offer != null
                        ? '-${offer.percent}%'
                        : isFilling
                        ? 'Filling up'
                        : '${map.free} seats',
                    style: context.text.labelSmall?.copyWith(
                      color: offer != null
                          ? context.amber
                          : isFilling
                          ? context.colors.error
                          : context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _open(BuildContext context) {
    final movie = office.movie(screening.movieId)!;
    final tier = office.loyalty.tier(DateTime.now());
    context.push<void>(
      BlocProvider<BookingCubit>(
        create: (_) => BookingCubit(movie, screening, tier),
        child: const SeatsPage(),
      ),
    );
  }
}

/// Horizontal strip of the next seven days.
class DayStrip extends StatelessWidget {
  const DayStrip({super.key, required this.selected, required this.onSelected});

  final DateTime selected;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return SizedBox(
      height: 72,
      child: Row(
        spacing: 6,
        children: [
          for (var i = 0; i < 7; i++)
            Expanded(
              child: _Day(
                day: DateTime(now.year, now.month, now.day + i),
                isToday: i == 0,
                isSelected: DateTime(
                  now.year,
                  now.month,
                  now.day + i,
                ).isSameDay(selected),
                onSelected: onSelected,
              ),
            ),
        ],
      ),
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({
    required this.day,
    required this.isToday,
    required this.isSelected,
    required this.onSelected,
  });

  final DateTime day;
  final bool isToday;
  final bool isSelected;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) {
    final foreground = isSelected
        ? context.colors.onPrimary
        : context.colors.onSurface;
    return Semantics(
      button: true,
      selected: isSelected,
      label: Fmt.weekday(day),
      excludeSemantics: true,
      child: Material(
        color: isSelected
            ? context.colors.primary
            : context.colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => onSelected(day),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FittedBox(
                child: Text(
                  isToday ? 'Today' : Fmt.pattern('EEE', day),
                  style: context.text.labelSmall?.copyWith(color: foreground),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${day.day}',
                style: context.text.titleLarge?.copyWith(color: foreground),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
