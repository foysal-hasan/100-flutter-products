import 'package:railmate/core/core.dart';

import '../../domain/fares.dart';
import '../../domain/journey.dart';
import '../../domain/network.dart';
import '../cubits/preferences_cubit.dart';
import '../rail_context.dart';
import '../widgets/journey_legs.dart';
import '../widgets/network_map.dart';
import '../widgets/plan_form.dart';
import 'checkout_page.dart';

/// Trains, changes and map of a journey, with the choice of ticket.
class JourneyPage extends StatefulWidget {
  const JourneyPage({super.key, required this.journey, required this.query});

  final Journey journey;
  final PlanQuery query;

  @override
  State<JourneyPage> createState() => _JourneyPageState();
}

class _JourneyPageState extends State<JourneyPage> {
  CoachClass _coach = CoachClass.standard;
  late FareType _type = FareType.values.firstWhere((t) => _problem(t) == null);

  String? _problem(FareType type) =>
      fareProblem(type, widget.journey, widget.query.date, DateTime.now());

  @override
  Widget build(BuildContext context) {
    final journey = widget.journey;
    final q = widget.query;
    final stations = context.watchStations();
    final card = context.watch<PreferencesCubit>().state.card;
    final pass = _coach == CoachClass.first || q.adults + q.children > 1
        ? null
        : context
              .watch<PassCubit>()
              .items
              .where((p) => p.covers(journey.from, journey.to, q.date))
              .firstOrNull;
    final km = journeyKm(journey, stations);
    int fare(FareType type) => fareCents(
      km: km,
      type: type,
      coach: _coach,
      adults: q.adults,
      children: q.children,
      card: card,
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${clockOf(journey.departs)} to ${clockOf(journey.arrives)}',
        ),
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: context.colors.surfaceContainerLow,
          border: Border(top: BorderSide(color: context.colors.outlineVariant)),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pass == null ? _type.label : 'Covered by your pass',
                        style: context.text.bodySmall,
                      ),
                      Text(
                        price(pass == null ? fare(_type) : 0),
                        style: context.text.titleLarge,
                      ),
                    ],
                  ),
                ),
                FilledButton(
                  onPressed: () => context.push<void>(
                    CheckoutPage(
                      journey: journey,
                      query: q,
                      type: _type,
                      coach: _coach,
                      cents: pass == null ? fare(_type) : 0,
                      passId: pass?.id,
                    ),
                  ),
                  child: const Text('Choose seats'),
                ),
              ],
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Text(
            '${Fmt.pattern('EEEE, d MMMM', q.date)}, '
            '${durationOf(journey.duration)}, '
            '${changesLabel(journey.changes).toLowerCase()}, '
            '${km.round()} km',
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          JourneyLegs(journey: journey, date: q.date),
          if (pass == null) ...[
            const SectionHeader('Your ticket'),
            SegmentedButton<CoachClass>(
              showSelectedIcon: false,
              segments: [
                for (final c in CoachClass.values)
                  ButtonSegment(value: c, label: Text(c.label)),
              ],
              selected: {_coach},
              onSelectionChanged: (v) => setState(() => _coach = v.first),
            ),
            const SizedBox(height: 12),
            RadioGroup<FareType>(
              groupValue: _type,
              onChanged: (t) => setState(() => _type = t ?? _type),
              child: AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (final (i, type) in FareType.values.indexed) ...[
                      if (i > 0) const Divider(indent: 16),
                      RadioListTile<FareType>(
                        value: type,
                        enabled: _problem(type) == null,
                        title: Text(type.label),
                        subtitle: Text(_problem(type) ?? type.terms),
                        secondary: Text(
                          price(fare(type)),
                          style: context.text.titleSmall,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (card.appliesTo(q.adults))
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  '${card.label} applied: ${Fmt.percent(card.discount)} off '
                  'adult fares.',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.primary,
                  ),
                ),
              ),
          ],
          const SectionHeader('On the map'),
          AppCard(
            padding: const EdgeInsets.all(8),
            child: NetworkMap(
              stations: stations.values.toList(),
              lines: context.watch<LineCubit>().items,
              highlight: [
                journey.from,
                for (final leg in journey.legs)
                  ...leg.stops.skip(1).map((s) => s.stationId),
              ],
              highlightColors: [
                for (final leg in journey.legs)
                  for (var i = 1; i < leg.stops.length; i++)
                    context.lineColor(leg.train.lineId),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
