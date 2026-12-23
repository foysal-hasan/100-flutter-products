import 'package:railmate/core/core.dart';

import '../../domain/network.dart';
import '../rail_context.dart';
import 'rail_bits.dart';

/// Search input of the journey planner.
class PlanQuery extends Equatable {
  const PlanQuery({
    required this.from,
    required this.to,
    required this.date,
    required this.minutes,
    this.adults = 1,
    this.children = 0,
  });

  final String from;
  final String to;
  final DateTime date;

  /// Earliest departure in minutes after midnight.
  final int minutes;
  final int adults;
  final int children;

  PlanQuery copyWith({
    String? from,
    String? to,
    DateTime? date,
    int? minutes,
    int? adults,
    int? children,
  }) => PlanQuery(
    from: from ?? this.from,
    to: to ?? this.to,
    date: date ?? this.date,
    minutes: minutes ?? this.minutes,
    adults: adults ?? this.adults,
    children: children ?? this.children,
  );

  @override
  List<Object?> get props => [from, to, date, minutes, adults, children];
}

class PlanForm extends StatelessWidget {
  const PlanForm({
    super.key,
    required this.query,
    required this.onFrom,
    required this.onTo,
    required this.onSwap,
    required this.onDate,
    required this.onTime,
    required this.onChanged,
    required this.onSearch,
  });

  final PlanQuery query;
  final VoidCallback onFrom;
  final VoidCallback onTo;
  final VoidCallback onSwap;
  final VoidCallback onDate;
  final VoidCallback onTime;
  final ValueChanged<PlanQuery> onChanged;
  final VoidCallback onSearch;

  Future<void> _pickParty(BuildContext context) async {
    final result = await context.sheet<PlanQuery>((_) => _PartySheet(query));
    if (result != null) onChanged(result);
  }

  @override
  Widget build(BuildContext context) => AppCard(
    padding: EdgeInsets.zero,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(height: 6, color: context.colors.primary),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Stack(
                alignment: Alignment.centerRight,
                children: [
                  Column(
                    children: [
                      PickerTile(
                        icon: Icons.trip_origin_rounded,
                        label: 'From',
                        value: context.stationName(query.from),
                        onTap: onFrom,
                      ),
                      const Divider(indent: 40, endIndent: 60),
                      PickerTile(
                        icon: Icons.place_rounded,
                        label: 'To',
                        value: context.stationName(query.to),
                        onTap: onTo,
                      ),
                    ],
                  ),
                  IconButton.filledTonal(
                    tooltip: 'Swap stations',
                    onPressed: onSwap,
                    icon: const Icon(Icons.swap_vert_rounded),
                  ),
                ],
              ),
              const Divider(),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: PickerTile(
                      icon: Icons.event_rounded,
                      label: 'Date',
                      value: Fmt.weekday(query.date),
                      onTap: onDate,
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: PickerTile(
                      icon: Icons.schedule_rounded,
                      label: 'Leave after',
                      value: clockOf(query.minutes),
                      onTap: onTime,
                    ),
                  ),
                ],
              ),
              const Divider(),
              PickerTile(
                icon: Icons.group_outlined,
                label: 'Travellers',
                value: [
                  plural(query.adults, 'adult'),
                  if (query.children == 1) '1 child',
                  if (query.children > 1) '${query.children} children',
                ].join(', '),
                onTap: () => _pickParty(context),
              ),
              const SizedBox(height: 10),
              FilledButton(
                onPressed: onSearch,
                child: const Text('Find trains'),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _PartySheet extends StatefulWidget {
  const _PartySheet(this.query);

  final PlanQuery query;

  @override
  State<_PartySheet> createState() => _PartySheetState();
}

class _PartySheetState extends State<_PartySheet> {
  late PlanQuery _query = widget.query;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('Who is travelling?', style: context.text.titleLarge),
      const SizedBox(height: 8),
      for (final (label, hint, value, min, change) in [
        (
          'Adults',
          'Age 16 or older',
          _query.adults,
          1,
          (int v) => _query.copyWith(adults: v),
        ),
        (
          'Children',
          'Ages 5 to 15, half price',
          _query.children,
          0,
          (int v) => _query.copyWith(children: v),
        ),
      ])
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(label),
          subtitle: Text(hint),
          trailing: QuantityStepper(
            value: value,
            min: min,
            max: 6,
            onChanged: (v) => setState(() => _query = change(v)),
          ),
        ),
      const SizedBox(height: 12),
      FilledButton(
        onPressed: () => context.pop(_query),
        child: const Text('Done'),
      ),
    ],
  );
}
