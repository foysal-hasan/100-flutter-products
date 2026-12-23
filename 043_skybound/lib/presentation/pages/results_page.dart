import 'package:skybound/core/core.dart';

import '../../domain/fares.dart';
import '../../domain/flight.dart';
import '../cubits/draft_cubit.dart';
import '../flyer_context.dart';
import '../widgets/flight_card.dart';
import 'fare_page.dart';
import 'flight_filter_sheet.dart';

/// Flights of one direction. Choosing leads to the return, then to the fares.
class ResultsPage extends StatefulWidget {
  const ResultsPage({super.key, this.isReturn = false});

  final bool isReturn;

  @override
  State<ResultsPage> createState() => _ResultsPageState();
}

class _ResultsPageState extends State<ResultsPage> {
  FlightSort _sort = FlightSort.cheapest;
  FlightFilter _filter = const FlightFilter();

  Future<void> _openFilter(List<Flight> route) async {
    final next = await context.sheet<FlightFilter>(
      (_) => FlightFilterSheet(filter: _filter, flights: route),
    );
    if (next != null && mounted) setState(() => _filter = next);
  }

  void _choose(Flight flight) {
    final cubit = context.read<DraftCubit>();
    if (widget.isReturn) {
      cubit.change((d) => d.copyWith(inbound: flight));
      context.push<void>(const FarePage());
      return;
    }
    cubit.change((d) => d.copyWith(outbound: flight));
    context.push<void>(
      cubit.draft.query.isRoundTrip
          ? const ResultsPage(isReturn: true)
          : const FarePage(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final query = context.watch<DraftCubit>().state!.query;
    final from = widget.isReturn ? query.to : query.from;
    final to = widget.isReturn ? query.from : query.to;
    final date = widget.isReturn ? query.back! : query.depart;
    final today = DateTime.now();
    int fare(Flight f) => fareOn(f, date, today: today, cabin: query.cabin);
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$from to $to', style: context.text.titleLarge),
            Text(
              '${widget.isReturn ? 'Return' : 'Depart'} '
              '${Fmt.weekday(date)}, ${query.cabin.label}',
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      body: CollectionView<Flight>(
        builder: (context, all) {
          final route = findFlights(all, from: from, to: to);
          final flights = findFlights(
            all,
            from: from,
            to: to,
            sort: _sort,
            filter: _filter,
            priceOf: fare,
          );
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              Row(
                children: [
                  Expanded(
                    child: ChoiceChips<FlightSort>(
                      values: FlightSort.values,
                      selected: _sort,
                      labelOf: (s) => switch (s) {
                        FlightSort.cheapest => 'Cheapest',
                        FlightSort.fastest => 'Fastest',
                        FlightSort.earliest => 'Earliest',
                      },
                      onSelected: (s) => setState(() => _sort = s),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Filters',
                    onPressed: () => _openFilter(route),
                    icon: Badge.count(
                      count: _filter.activeCount,
                      isLabelVisible: _filter.activeCount > 0,
                      child: const Icon(Icons.tune_rounded),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (flights.isEmpty)
                EmptyState(
                  icon: Icons.airplanemode_inactive_rounded,
                  title: 'No flights match',
                  message: 'This route has ${plural(route.length, 'flight')}.',
                  actionLabel: 'Clear filters',
                  onAction: () =>
                      setState(() => _filter = const FlightFilter()),
                ),
              for (final (i, flight) in flights.indexed)
                FlightCard(
                  flight: flight,
                  price: dollars(fare(flight)),
                  badge: i == 0
                      ? switch (_sort) {
                          FlightSort.cheapest => 'Best price',
                          FlightSort.fastest => 'Quickest',
                          FlightSort.earliest => 'First out',
                        }
                      : null,
                  onTap: () => _choose(flight),
                ),
              if (flights.isNotEmpty)
                Text(
                  'Light fare per adult. Times are local.',
                  textAlign: TextAlign.center,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
