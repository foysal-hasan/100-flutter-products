import 'package:skybound/core/core.dart';

import '../../domain/airport.dart';
import '../../domain/fares.dart';
import '../flyer_context.dart';

/// Cheapest upcoming fares from the chosen airport.
class FareIdeas extends StatelessWidget {
  const FareIdeas({super.key, required this.home, required this.onSelected});

  final String home;
  final void Function(String from, String to) onSelected;

  @override
  Widget build(BuildContext context) {
    final flights = context.watch<FlightCubit>().items;
    if (flights.isEmpty) return const SizedBox.shrink();
    final today = DateTime.now().dateOnly;
    final deals = <(Airport, int, DateTime)>[];
    for (final airport in Airport.all.where((a) => a.code != home)) {
      (int, DateTime)? best;
      for (var day = 21; day < 81; day += 3) {
        final date = DateTime(today.year, today.month, today.day + day);
        final fare = cheapestOn(
          flights,
          from: home,
          to: airport.code,
          date: date,
          today: today,
        );
        if (fare != null && (best == null || fare < best.$1)) {
          best = (fare, date);
        }
      }
      if (best != null) deals.add((airport, best.$1, best.$2));
    }
    deals.sort((a, b) => a.$2.compareTo(b.$2));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader('Low fares from ${Airport.of(home).city}'),
        for (final (airport, fare, date) in deals.take(4))
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              onTap: () => onSelected(home, airport.code),
              child: Row(
                children: [
                  SizedBox(
                    width: 52,
                    child: Text(
                      airport.code,
                      style: context.text.titleMedium?.copyWith(
                        color: context.colors.primary,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(airport.city, style: context.text.titleSmall),
                        Text(
                          'around ${Fmt.dayMonth(date)}',
                          style: context.text.bodySmall?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    'from ${dollars(fare)}',
                    style: context.text.titleMedium,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
