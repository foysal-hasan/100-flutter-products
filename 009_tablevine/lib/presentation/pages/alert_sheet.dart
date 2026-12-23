import 'package:tablevine/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/table_alert.dart';
import '../../domain/venue.dart';
import '../formatting.dart';

/// Asks for a time window and creates an alert.
Future<void> showAlertSheet(
  BuildContext context, {
  required Venue venue,
  required DateTime day,
  required int party,
}) async {
  final cubit = context.read<CollectionCubit<TableAlert>>();
  final exists = cubit.items.any(
    (a) => a.venueId == venue.id && a.day == day && a.party == party,
  );
  if (exists) {
    context.toast('You already have an alert for this evening');
    return;
  }
  final alert = await context.sheet<TableAlert>(
    (_) => _AlertSheet(venue: venue, day: day, party: party),
  );
  if (alert == null || !context.mounted) return;
  context.toast('We will watch ${venue.name} for you');
  await cubit.add(alert);
}

class _AlertSheet extends StatefulWidget {
  const _AlertSheet({
    required this.venue,
    required this.day,
    required this.party,
  });

  final Venue venue;
  final DateTime day;
  final int party;

  @override
  State<_AlertSheet> createState() => _AlertSheetState();
}

class _AlertSheetState extends State<_AlertSheet> {
  RangeValues _hours = const RangeValues(18, 21);

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Tell me when a table opens', style: context.text.headlineSmall),
      const SizedBox(height: Gap.xs),
      Text(
        '${widget.venue.name}, ${dayLabel(widget.day)}, '
        '${countLabel(widget.party, 'guest')}',
        style: context.text.bodyLarge?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: Gap.xl),
      Text(
        'Arriving between ${_hours.start.round()}:00 and '
        '${_hours.end.round()}:00',
        style: context.text.titleMedium,
      ),
      RangeSlider(
        min: 12,
        max: 21,
        divisions: 9,
        values: _hours,
        labels: RangeLabels(
          '${_hours.start.round()}:00',
          '${_hours.end.round()}:00',
        ),
        onChanged: (v) => setState(() => _hours = v),
      ),
      Text(
        'Restaurants release held tables two days before. That is usually '
        'when an alert finds something.',
        style: context.text.bodyMedium?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: Gap.xl),
      SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: () => context.pop(
            TableAlert(
              id: newId(),
              venueId: widget.venue.id,
              day: widget.day,
              party: widget.party,
              fromHour: _hours.start.round(),
              toHour: _hours.end.round(),
              createdAt: Clock.now(),
            ),
          ),
          child: const Text('Create alert'),
        ),
      ),
    ],
  );
}
