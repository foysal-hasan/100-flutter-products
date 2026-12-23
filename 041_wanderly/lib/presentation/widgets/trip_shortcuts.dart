import 'package:wanderly/core/core.dart';

import '../../domain/trip.dart';
import '../pages/bookings_page.dart';
import '../pages/journal_page.dart';
import '../pages/packing_page.dart';
import '../pages/spending_page.dart';
import '../pages/travellers_page.dart';
import '../travel_context.dart';

/// Entry points to every part of the trip, each with its live status.
class TripShortcuts extends StatelessWidget {
  const TripShortcuts(this.trip, {super.key});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final bookings = context
        .watchBookings()
        .where((b) => b.tripId == trip.id && !b.cancelled)
        .toList();
    final unpaid = bookings.where((b) => !b.paid).length;
    final ledger = context.watchLedger(trip);
    final open = ledger.settlements.length;
    final isPast = trip.isPast(DateTime.now());
    final tiles = [
      _Shortcut(
        icon: Icons.confirmation_number_outlined,
        label: 'Bookings',
        value: bookings.isEmpty
            ? 'None yet'
            : unpaid == 0
            ? '${bookings.length} paid'
            : '$unpaid to pay',
        warn: unpaid > 0,
        page: BookingsPage(tripId: trip.id),
      ),
      _Shortcut(
        icon: Icons.account_balance_wallet_outlined,
        label: 'Spending',
        value: ledger.leftCents < 0
            ? 'Over budget'
            : '${cents(ledger.leftCents, trip.currency, exact: false)} left',
        warn: ledger.leftCents < 0,
        page: SpendingPage(tripId: trip.id),
      ),
      _Shortcut(
        icon: Icons.backpack_outlined,
        label: 'Packing',
        value: '${trip.packedCount}/${trip.packing.length}',
        page: PackingPage(tripId: trip.id),
      ),
      _Shortcut(
        icon: Icons.group_outlined,
        label: 'Travellers',
        value: open == 0 ? 'All settled' : '$open to settle',
        page: TravellersPage(tripId: trip.id),
      ),
      _Shortcut(
        icon: Icons.auto_stories_outlined,
        label: 'Journal',
        value: trip.journal.isEmpty
            ? isPast
                  ? 'Write it down'
                  : 'Empty'
            : '${trip.journal.length} entries',
        page: JournalPage(tripId: trip.id),
      ),
    ];
    return SizedBox(
      height: 112,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: tiles.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (_, i) => tiles[i],
      ),
    );
  }
}

class _Shortcut extends StatelessWidget {
  const _Shortcut({
    required this.icon,
    required this.label,
    required this.value,
    required this.page,
    this.warn = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final Widget page;
  final bool warn;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 118,
    child: AppCard(
      padding: const EdgeInsets.all(12),
      onTap: () => context.push<void>(page),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: context.colors.primary),
          const Spacer(),
          Text(label, maxLines: 1, style: context.text.titleSmall),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.bodySmall?.copyWith(
              color: warn
                  ? context.colors.error
                  : context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    ),
  );
}
