import 'package:tablevine/core/core.dart';

import '../../domain/booking.dart';
import '../../domain/clock.dart';
import '../../domain/table_alert.dart';
import '../../domain/venue.dart';
import '../actions.dart';
import '../formatting.dart';
import '../widgets/slot_chips.dart';
import 'confirm_page.dart';
import 'venue_page.dart';

class AlertsPage extends StatelessWidget {
  const AlertsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Table alerts')),
    body: CollectionView<TableAlert>(
      empty: const EmptyState(
        icon: Icons.notifications_none_rounded,
        title: 'No alerts',
        message:
            'When an evening is fully booked, tap "Notify me" and we keep '
            'looking.',
      ),
      builder: (context, alerts) {
        final now = Clock.now();
        final sorted = [...alerts]
          ..sort((a, b) {
            final expired =
                (a.isExpiredAt(now) ? 1 : 0) - (b.isExpiredAt(now) ? 1 : 0);
            return expired != 0 ? expired : a.day.compareTo(b.day);
          });
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          itemCount: sorted.length,
          separatorBuilder: (_, _) => const SizedBox(height: Gap.md),
          itemBuilder: (context, i) => _AlertCard(sorted[i]),
        );
      },
    ),
  );
}

class _AlertCard extends StatelessWidget {
  const _AlertCard(this.alert);

  final TableAlert alert;

  @override
  Widget build(BuildContext context) {
    final venue = context.select(
      (CollectionCubit<Venue> c) => c.byId(alert.venueId),
    );
    if (venue == null) return const SizedBox.shrink();
    final now = Clock.now();
    final expired = alert.isExpiredAt(now);
    final matches = expired
        ? const <Never>[]
        : alert.matches(
            venue,
            context.watch<CollectionCubit<Booking>>().items,
            now,
          );
    return Opacity(
      opacity: expired ? 0.55 : 1,
      child: AppCard(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
        onTap: () => context.push<void>(VenuePage(id: venue.id)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(venue.name, style: context.text.titleLarge),
                ),
                IconButton(
                  tooltip: 'Delete alert for ${venue.name}',
                  onPressed: () =>
                      context.removeWithUndo<TableAlert>(alert, 'Alert'),
                  icon: const Icon(Icons.close_rounded, size: 20),
                ),
              ],
            ),
            Text(
              '${dayLabel(alert.day)}, ${alert.fromHour}:00 to '
              '${alert.toHour}:00, ${countLabel(alert.party, 'guest')}',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: Gap.md),
            if (matches.isEmpty)
              Text(
                expired ? 'This evening has passed' : 'Still looking',
                style: context.text.titleSmall,
              )
            else ...[
              Text(
                'Tables just opened',
                style: context.text.titleSmall?.copyWith(
                  color: context.colors.primary,
                ),
              ),
              const SizedBox(height: Gap.sm),
              SlotChips(
                slots: matches,
                onSelected: (slot) => context.push<void>(
                  ConfirmPage(venue: venue, slot: slot, party: alert.party),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
