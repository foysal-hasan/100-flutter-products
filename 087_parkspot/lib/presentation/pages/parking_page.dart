import 'package:parkspot/core/core.dart';

import '../../domain/booking.dart';
import '../../domain/lot.dart';
import '../../domain/pricing.dart';
import '../../domain/session.dart';
import '../widgets/common.dart';
import '../widgets/ticking.dart';
import 'booking_page.dart';
import 'session_page.dart';

/// Live sessions and bookings.
class ParkingPage extends StatelessWidget {
  const ParkingPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Parking')),
    body: Ticking(
      builder: (context, now) => CollectionView<ParkingSession>(
        builder: (context, sessions) {
          final live = sessions.where((s) => s.isActive).toList();
          final bookings = context.watch<CollectionCubit<Booking>>().items;
          final upcoming = bookings.where((b) => b.isUpcomingAt(now)).toList()
            ..sort((a, b) => a.start.compareTo(b.start));
          final past = bookings.where((b) => !b.isUpcomingAt(now)).toList()
            ..sort((a, b) => b.start.compareTo(a.start));
          if (live.isEmpty && bookings.isEmpty) {
            return EmptyState(
              icon: Icons.local_parking_rounded,
              title: 'Not parked',
              message: 'Find a car park to start a session or book a bay.',
              actionLabel: 'Open map',
              onAction: () => AppShell.goTo(context, 0),
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              for (final session in live)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _LiveCard(session: session, now: now),
                ),
              if (live.isEmpty)
                AppCard(
                  onTap: () => AppShell.goTo(context, 0),
                  child: Row(
                    children: [
                      Icon(
                        Icons.no_crash_outlined,
                        color: context.colors.onSurfaceVariant,
                      ),
                      const SizedBox(width: 14),
                      const Expanded(child: Text('Nothing parked right now')),
                      Text(
                        'Open map',
                        style: context.text.labelLarge?.copyWith(
                          color: context.colors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              if (upcoming.isNotEmpty) const SectionHeader('Upcoming bookings'),
              for (final booking in upcoming)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _BookingCard(booking: booking, now: now),
                ),
              if (past.isNotEmpty) const SectionHeader('Earlier bookings'),
              for (final booking in past)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _BookingCard(booking: booking, now: now),
                ),
            ],
          );
        },
      ),
    ),
  );
}

class _LiveCard extends StatelessWidget {
  const _LiveCard({required this.session, required this.now});

  final ParkingSession session;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    const ink = Colors.white;
    final isOverdue = session.isOverdueAt(now);
    final planned = session.plannedEnd;
    final progress = planned == null
        ? 0.0
        : session.durationAt(now).inSeconds /
              planned.difference(session.start).inSeconds;
    return AppCard(
      color: isOverdue ? const Color(0xFF9F1D1D) : const Color(0xFF16295C),
      padding: const EdgeInsets.all(18),
      onTap: () => context.push<void>(SessionPage(sessionId: session.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  session.lotName,
                  style: context.text.titleLarge?.copyWith(color: ink),
                ),
              ),
              PlateTag(session.plate),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    Fmt.clock(session.durationAt(now)),
                    style: context.text.displayMedium?.copyWith(
                      color: ink,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                money(session.priceAt(now)),
                style: context.text.headlineSmall?.copyWith(
                  color: context.colors.tertiary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          LinearProgressIndicator(
            value: progress.clamp(0.0, 1.0),
            minHeight: 6,
            borderRadius: BorderRadius.circular(6),
            color: context.colors.tertiary,
            backgroundColor: ink.withValues(alpha: 0.2),
          ),
          const SizedBox(height: 10),
          Text(
            [
              'Bay ${ParkingLot.bayLabel(session.bay)}',
              if (planned != null)
                isOverdue
                    ? '${spanLabel(now.difference(planned))} over your plan'
                    : 'back by ${Fmt.time(planned)}',
            ].join(', '),
            style: context.text.bodyMedium?.copyWith(
              color: ink.withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({required this.booking, required this.now});

  final Booking booking;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final isUpcoming = booking.isUpcomingAt(now);
    final muted = context.colors.onSurfaceVariant;
    return AppCard(
      padding: const EdgeInsets.all(14),
      onTap: () => context.push<void>(BookingPage(bookingId: booking.id)),
      child: Row(
        children: [
          SizedBox(
            width: 46,
            child: Column(
              children: [
                Text('${booking.start.day}', style: context.text.titleLarge),
                Text(
                  Fmt.pattern('MMM', booking.start),
                  style: context.text.labelMedium?.copyWith(color: muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(booking.lotName, style: context.text.titleMedium),
                Text(
                  '${Fmt.time(booking.start)} to ${Fmt.time(booking.end)}, '
                  'bay ${ParkingLot.bayLabel(booking.bay)}',
                  style: context.text.bodySmall?.copyWith(color: muted),
                ),
                const SizedBox(height: 6),
                Pill(
                  bookingStatusLabel(booking, now),
                  color: isUpcoming ? context.colors.primary : muted,
                ),
              ],
            ),
          ),
          Text(
            money(booking.paidCents - booking.refundedCents),
            style: context.text.titleMedium,
          ),
        ],
      ),
    );
  }
}
