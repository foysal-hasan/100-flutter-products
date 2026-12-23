import 'package:stayza/core/core.dart';

import '../../domain/booking.dart';
import '../../domain/date_span.dart';
import '../stay_context.dart';
import '../widgets/home_art.dart';
import '../widgets/listing_card.dart';
import 'trip_page.dart';

class TripsPage extends StatelessWidget {
  const TripsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Trips')),
    body: CollectionView<Booking>(
      empty: EmptyState(
        icon: Icons.key_outlined,
        title: 'No trips booked',
        message: 'Your keys, dates and door codes will live here.',
        actionLabel: 'Find a home',
        onAction: () => AppShell.goTo(context, 0),
      ),
      builder: (context, bookings) {
        final now = DateTime.now();
        List<Booking> of(StayPhase phase) =>
            bookings.where((b) => b.phase(now) == phase).toList()
              ..sort((a, b) => a.checkIn.compareTo(b.checkIn));
        final current = [...of(StayPhase.current), ...of(StayPhase.upcoming)];
        final past = of(StayPhase.past).reversed.toList();
        final cancelled = of(StayPhase.cancelled).reversed.toList();
        final nights = past.fold(0, (sum, b) => sum + b.span.nights);
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            if (current.isEmpty)
              AppCard(
                onTap: () => AppShell.goTo(context, 0),
                child: const Text('Nothing planned. Where to next?'),
              ),
            if (current.isNotEmpty) _NextStay(current.first),
            for (final b in current.skip(1)) _StayRow(b),
            if (past.isNotEmpty) ...[
              SectionHeader('Past stays, ${plural(nights, 'night')}'),
              for (final b in past) _StayRow(b),
            ],
            if (cancelled.isNotEmpty) ...[
              const SectionHeader('Cancelled'),
              for (final b in cancelled) _StayRow(b),
            ],
          ],
        );
      },
    ),
  );
}

class _NextStay extends StatelessWidget {
  const _NextStay(this.booking);

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final home = context.watchListing(booking.listingId);
    if (home == null) return const SizedBox.shrink();
    final now = DateTime.now();
    final wait = DateSpan(now, booking.checkIn).nights;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: AppCard(
        padding: EdgeInsets.zero,
        onTap: () => context.push<void>(TripPage(bookingId: booking.id)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: 190, child: HomeArt(home)),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Pill(
                    booking.phase(now) == StayPhase.current
                        ? 'You are here'
                        : wait == 1
                        ? 'Tomorrow'
                        : 'In $wait days',
                  ),
                  const SizedBox(height: 10),
                  Text(home.city, style: context.text.headlineSmall),
                  Text(home.title, style: context.text.bodyLarge),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _Fact('Check-in', Fmt.weekday(booking.checkIn)),
                      ),
                      Expanded(
                        child: _Fact(
                          'Check-out',
                          Fmt.weekday(booking.checkOut),
                        ),
                      ),
                      Expanded(
                        child: _Fact(
                          'Door code',
                          booking.showsAccess(now) ? booking.doorCode : 'Soon',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: context.text.bodySmall?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
      Text(value, maxLines: 1, style: context.text.titleSmall),
    ],
  );
}

class _StayRow extends StatelessWidget {
  const _StayRow(this.booking);

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final home = context.watchListing(booking.listingId);
    if (home == null) return const SizedBox.shrink();
    final now = DateTime.now();
    final canReview =
        booking.canReview(now) &&
        context.watch<ReviewCubit>().items.every(
          (r) => r.bookingId != booking.id,
        );
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        padding: const EdgeInsets.all(10),
        onTap: () => context.push<void>(TripPage(bookingId: booking.id)),
        child: Row(
          children: [
            SizedBox(width: 92, height: 78, child: HomeArt(home, radius: 12)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(home.city, style: context.text.titleMedium),
                  Text(
                    '${spanLabel(booking.span)}, ${booking.checkIn.year}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  if (canReview || booking.dueCents > 0) ...[
                    const SizedBox(height: 6),
                    Pill(
                      canReview
                          ? 'Leave a review'
                          : '${exact(booking.dueCents / 100)} due',
                      color: canReview ? null : const Color(0xFFD97706),
                    ),
                  ],
                ],
              ),
            ),
            if (booking.phase(now) == StayPhase.past && !canReview)
              RatingLabel(home.id)
            else
              const Icon(Icons.chevron_right_rounded),
          ],
        ),
      ),
    );
  }
}
