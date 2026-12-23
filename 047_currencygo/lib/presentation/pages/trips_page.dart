import 'package:currencygo/core/core.dart';

import '../../domain/currency.dart';
import '../../domain/trip.dart';
import '../travel_context.dart';
import '../widgets/bits.dart';
import '../widgets/currency_badge.dart';
import 'trip_form_page.dart';
import 'trip_page.dart';

String tripDates(Trip trip) =>
    '${Fmt.dayMonth(trip.start)} to ${Fmt.dayMonth(trip.end)}';

class TripsPage extends StatelessWidget {
  const TripsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Trips')),
    floatingActionButton: FloatingActionButton.extended(
      heroTag: 'new_trip',
      backgroundColor: context.colors.primary,
      foregroundColor: context.colors.onPrimary,
      onPressed: () => context.push<void>(const TripFormPage()),
      icon: const Icon(Icons.add_rounded),
      label: const Text('New trip'),
    ),
    body: CollectionView<Trip>(
      empty: const EmptyState(
        icon: Icons.luggage_outlined,
        title: 'No trips yet',
        message: 'Create one to track a budget in your own currency.',
      ),
      builder: (context, trips) {
        final now = DateTime.now();
        final home = context.watchHome();
        final spends = context.watch<CollectionCubit<Spend>>().items;
        final sorted = [...trips]..sort((a, b) => a.start.compareTo(b.start));
        List<TripReport> of(TripStatus status) => [
          for (final t in sorted)
            if (t.status(now) == status) TripReport(t, spends, now),
        ];
        final past = of(TripStatus.past).reversed.toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
          children: [
            for (final report in of(TripStatus.active))
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _ActiveTripCard(report: report, home: home),
              ),
            for (final (title, reports) in [
              ('Coming up', of(TripStatus.upcoming)),
              ('Past trips', past),
            ])
              if (reports.isNotEmpty) ...[
                SectionHeader(
                  title,
                  padding: const EdgeInsets.only(top: 16, bottom: 10),
                ),
                for (final report in reports)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _TripRow(report: report, home: home),
                  ),
              ],
          ],
        );
      },
    ),
  );
}

class _ActiveTripCard extends StatelessWidget {
  const _ActiveTripCard({required this.report, required this.home});

  final TripReport report;
  final Currency home;

  @override
  Widget build(BuildContext context) {
    final trip = report.trip;
    final day = trip.days - trip.daysLeft(report.now) + 1;
    final white = context.text.bodyMedium?.copyWith(color: Colors.white70);
    return Material(
      borderRadius: BorderRadius.circular(26),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF047857), Color(0xFF064E3B)],
          ),
        ),
        child: InkWell(
          onTap: () => context.push<void>(TripPage(tripId: trip.id)),
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        trip.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleLarge?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
                    Text('Day $day of ${trip.days}', style: white),
                  ],
                ),
                const SizedBox(height: 26),
                Text(
                  home.ofUsd(report.safeToday),
                  style: context.text.displayMedium?.copyWith(
                    color: Colors.white,
                  ),
                ),
                Text('left to spend today', style: white),
                const SizedBox(height: 22),
                LinearProgressIndicator(
                  value: report.ratio.clamp(0, 1),
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(8),
                  color: const Color(0xFFFBBF24),
                  backgroundColor: Colors.white24,
                ),
                const SizedBox(height: 10),
                Text(
                  '${home.ofUsd(report.spent)} of '
                  '${home.ofUsd(trip.budgetUsd)} spent',
                  style: white,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TripRow extends StatelessWidget {
  const _TripRow({required this.report, required this.home});

  final TripReport report;
  final Currency home;

  @override
  Widget build(BuildContext context) {
    final trip = report.trip;
    final currency = context.currency(trip.code);
    final wait = trip.start.difference(report.now.dateOnly).inDays;
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      onTap: () => context.push<void>(TripPage(tripId: trip.id)),
      child: RowTile(
        leading: currency == null
            ? const IconBadge(Icons.luggage_outlined)
            : CurrencyBadge(currency),
        title: trip.name,
        subtitle: tripDates(trip),
        trailing: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(home.ofUsd(report.spent), style: context.text.titleMedium),
            Text(
              wait > 0
                  ? 'in $wait days'
                  : report.trip.budgetUsd == 0
                  ? '${trip.days} days'
                  : report.left < 0
                  ? 'over budget'
                  : '${Fmt.percent(report.ratio)} of budget',
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
