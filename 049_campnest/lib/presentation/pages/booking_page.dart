import 'package:campnest/core/core.dart';

import '../../domain/booking.dart';
import '../../domain/packing.dart';
import '../../domain/site.dart';
import '../../domain/stay.dart';
import '../widgets/bits.dart';
import '../widgets/booking_sheets.dart';
import '../widgets/plot_map.dart';
import '../widgets/price_card.dart';
import 'book_page.dart';
import 'meals_page.dart';
import 'packing_page.dart';
import 'site_page.dart';
import 'trips_page.dart';

/// Everything about one stay: gate code, plot, packing, meals, price.
class BookingPage extends StatelessWidget {
  const BookingPage({
    super.key,
    required this.bookingId,
    this.celebrate = false,
  });

  final String bookingId;
  final bool celebrate;

  @override
  Widget build(BuildContext context) {
    final booking = context.watch<CollectionCubit<Booking>>().byId(bookingId);
    final site = booking == null
        ? null
        : context.watch<CollectionCubit<Campsite>>().byId(booking.siteId);
    if (booking == null || site == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.event_busy_rounded,
          title: 'Booking not found',
        ),
      );
    }
    final now = DateTime.now();
    final phase = booking.phase(now);
    final canChange = phase == BookingPhase.upcoming;
    final active = canChange || phase == BookingPhase.staying;
    return Scaffold(
      appBar: AppBar(title: Text(celebrate ? 'You are booked' : 'Your stay')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          Text(booking.siteName, style: context.text.headlineMedium),
          Text(
            stayDates(booking.dates),
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.lg),
          _StatusCard(booking: booking, now: now),
          if (active) ...[
            const SizedBox(height: Gap.md),
            _Preparation(booking: booking),
          ],
          const SectionHeader('Your plot'),
          PlotMap(taken: const {}, selected: booking.plot, onSelected: null),
          const SectionHeader('Details'),
          AppCard(
            child: Column(
              children: [
                InfoRow(
                  'Plot',
                  '${booking.plot.type.label} ${booking.plot.number}',
                ),
                InfoRow('Guests', '${booking.guests}'),
                if (booking.pets > 0) InfoRow('Pets', '${booking.pets}'),
                const InfoRow('Check-in', 'from 14:00'),
                InfoRow(
                  'Check-out',
                  booking.extras.contains(Extra.lateCheckout)
                      ? 'by 15:00'
                      : 'by 11:00',
                ),
                for (final e in booking.extras) InfoRow(e.label, 'Included'),
                if (booking.note.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Your note: ${booking.note}'),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: Gap.md),
          PriceCard(
            quote: StayQuote.of(site, booking.draft),
            nights: booking.dates.nights,
          ),
          const SizedBox(height: Gap.xl),
          if (phase == BookingPhase.past)
            ReviewAction(booking: booking)
          else if (canChange) ...[
            OutlinedButton(
              onPressed: () =>
                  context.push<void>(BookPage(site: site, existing: booking)),
              child: const Text('Change dates or plot'),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => context.sheet<void>(
                (_) => CancelSheet(booking: booking, site: site),
              ),
              child: Text(
                'Cancel booking',
                style: TextStyle(color: context.colors.error),
              ),
            ),
          ],
          TextButton(
            onPressed: () => context.push<void>(SitePage(siteId: site.id)),
            child: Text(
              phase == BookingPhase.past
                  ? 'Book ${site.name} again'
                  : 'About ${site.name}',
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.booking, required this.now});

  final Booking booking;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final days = booking.daysUntil(now);
    final visible = booking.codeVisible(now);
    if (booking.cancelled) {
      return AppCard(
        color: context.colors.error.withValues(alpha: 0.08),
        child: RowTile(
          padding: EdgeInsets.zero,
          leading: IconBadge(
            Icons.event_busy_rounded,
            color: context.colors.error,
          ),
          title: 'Cancelled',
          subtitle: booking.refundCents == 0
              ? 'No refund was due'
              : '${cents(booking.refundCents)} refunded',
        ),
      );
    }
    if (booking.phase(now) == BookingPhase.past) {
      return AppCard(
        child: RowTile(
          padding: EdgeInsets.zero,
          leading: IconBadge(
            Icons.check_rounded,
            color: context.colors.tertiary,
          ),
          title: 'Stay completed',
          subtitle: '${booking.dates.nights} nights under the stars',
        ),
      );
    }
    final white = context.text.bodyMedium?.copyWith(color: Colors.white70);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF3F2A0C), Color(0xFF854D0E)],
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(visible ? 'Gate code' : 'Arriving in', style: white),
                Text(
                  visible ? booking.code : '$days days',
                  style: context.text.displaySmall?.copyWith(
                    color: Colors.white,
                    letterSpacing: visible ? 3 : null,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  visible
                      ? 'Works from 14:00 on arrival day'
                      : 'Your gate code appears 2 days before',
                  style: white,
                ),
              ],
            ),
          ),
          Icon(
            visible ? Icons.key_rounded : Icons.lock_clock_rounded,
            size: 44,
            color: const Color(0xFFFBBF24),
          ),
        ],
      ),
    );
  }
}

class _Preparation extends StatelessWidget {
  const _Preparation({required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final gear = context.watch<CollectionCubit<GearItem>>().items.where(
      (g) => g.bookingId == booking.id,
    );
    final packed = gear.where((g) => g.packed).length;
    final meals = context
        .watch<CollectionCubit<Meal>>()
        .items
        .where((m) => m.bookingId == booking.id)
        .length;
    return Row(
      spacing: 10,
      children: [
        for (final (icon, title, label, page) in [
          (
            Icons.backpack_outlined,
            gear.isEmpty ? 'No list yet' : '$packed of ${gear.length}',
            'Packed',
            PackingPage(booking: booking) as Widget,
          ),
          (
            Icons.restaurant_outlined,
            meals == 0 ? 'Not planned' : '$meals meals',
            'Camp kitchen',
            MealsPage(booking: booking),
          ),
        ])
          Expanded(
            child: AppCard(
              padding: const EdgeInsets.all(14),
              onTap: () => context.push<void>(page),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, color: context.colors.primary),
                  const SizedBox(height: 10),
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleMedium,
                  ),
                  Text(
                    label,
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
