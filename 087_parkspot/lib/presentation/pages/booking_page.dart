import 'package:parkspot/core/core.dart';

import '../../domain/booking.dart';
import '../../domain/lot.dart';
import '../../domain/pricing.dart';
import '../cubits/parking_desk.dart';
import '../widgets/common.dart';
import '../widgets/level_plan.dart';
import '../widgets/ticking.dart';
import 'lot_page.dart';
import 'session_page.dart';

class BookingPage extends StatelessWidget {
  const BookingPage({super.key, required this.bookingId});

  final String bookingId;

  Future<void> _cancel(BuildContext context, Booking booking) async {
    final refund = refundCents(
      paidCents: booking.paidCents,
      start: booking.start,
      now: DateTime.now(),
    );
    final confirmed = await context.confirm(
      title: 'Cancel this booking?',
      message: refund == booking.paidCents
          ? 'The full ${money(refund)} goes back to your wallet.'
          : refund > 0
          ? 'It starts within the hour, so ${money(refund)} of '
                '${money(booking.paidCents)} goes back to your wallet.'
          : 'It has already started, so there is no refund.',
      action: 'Cancel booking',
    );
    if (!confirmed || !context.mounted) return;
    final refunded = await ParkingDesk.of(context).cancel(booking);
    if (refunded != null && context.mounted) {
      context.toast('Cancelled. ${money(refunded)} refunded.');
    }
  }

  Future<void> _checkIn(
    BuildContext context,
    Booking booking,
    ParkingLot lot,
  ) async {
    final desk = ParkingDesk.of(context);
    final active = desk.activeFor(booking.plate);
    if (active != null) {
      context.toast('${booking.plate} is still parked at ${active.lotName}');
      return;
    }
    final navigator = Navigator.of(context);
    if (!await desk.checkIn(booking, lot)) return;
    final session = desk.activeFor(booking.plate);
    if (session == null) return;
    await navigator.pushReplacement<void, void>(
      MaterialPageRoute(builder: (_) => SessionPage(sessionId: session.id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final booking = context.select(
      (CollectionCubit<Booking> c) =>
          c.state.items.where((b) => b.id == bookingId).firstOrNull,
    );
    final lot = context.select(
      (CollectionCubit<ParkingLot> c) =>
          c.state.items.where((l) => l.id == booking?.lotId).firstOrNull,
    );
    if (booking == null || lot == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.event_busy_outlined,
          title: 'Booking not found',
        ),
      );
    }
    return Ticking(
      builder: (context, now) {
        final isUpcoming = booking.isUpcomingAt(now);
        final canCheckIn = booking.canCheckInAt(now);
        return Scaffold(
          appBar: AppBar(title: const Text('Booking')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              _Ticket(booking: booking, now: now),
              const SizedBox(height: 16),
              AppCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 9,
                ),
                child: Column(
                  children: [
                    FactRow('Paid', money(booking.paidCents)),
                    if (booking.refundedCents > 0)
                      FactRow('Refunded', money(booking.refundedCents)),
                    if (isUpcoming)
                      FactRow(
                        'Refund if you cancel now',
                        money(
                          refundCents(
                            paidCents: booking.paidCents,
                            start: booking.start,
                            now: now,
                          ),
                        ),
                      ),
                    if (isUpcoming)
                      FactRow(
                        'Check in from',
                        Fmt.time(booking.start.subtract(Booking.earlyArrival)),
                      ),
                  ],
                ),
              ),
              SectionHeader(
                'Your bay',
                actionLabel: 'Car park details',
                onAction: () => context.push<void>(LotPage(lotId: lot.id)),
              ),
              LevelPlan(lot: lot, selected: booking.bay),
            ],
          ),
          bottomNavigationBar: SafeArea(
            minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: isUpcoming
                ? Row(
                    spacing: 12,
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _cancel(context, booking),
                          child: const Text('Cancel'),
                        ),
                      ),
                      Expanded(
                        child: FilledButton(
                          onPressed: canCheckIn
                              ? () => _checkIn(context, booking, lot)
                              : null,
                          child: const Text('Check in'),
                        ),
                      ),
                    ],
                  )
                : FilledButton(
                    onPressed: () => context.push<void>(LotPage(lotId: lot.id)),
                    child: const Text('Book again'),
                  ),
          ),
        );
      },
    );
  }
}

class _Ticket extends StatelessWidget {
  const _Ticket({required this.booking, required this.now});

  final Booking booking;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final ink = context.colors.onPrimary;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.colors.primary,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  booking.lotName,
                  style: context.text.titleLarge?.copyWith(color: ink),
                ),
              ),
              PlateTag(booking.plate),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            bookingStatusLabel(booking, now),
            style: context.text.bodyMedium?.copyWith(
              color: ink.withValues(alpha: 0.85),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(child: _Moment('Arrive', booking.start, ink)),
              Icon(Icons.arrow_forward_rounded, color: ink),
              const SizedBox(width: 16),
              Expanded(child: _Moment('Leave', booking.end, ink)),
              Text(
                ParkingLot.bayLabel(booking.bay),
                style: context.text.headlineMedium?.copyWith(color: ink),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Moment extends StatelessWidget {
  const _Moment(this.label, this.at, this.ink);

  final String label;
  final DateTime at;
  final Color ink;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: context.text.labelMedium?.copyWith(
          color: ink.withValues(alpha: 0.8),
        ),
      ),
      Text(Fmt.time(at), style: context.text.titleLarge?.copyWith(color: ink)),
      Text(
        Fmt.dayMonth(at),
        style: context.text.bodySmall?.copyWith(color: ink),
      ),
    ],
  );
}

String bookingStatusLabel(Booking booking, DateTime now) {
  if (booking.status == BookingStatus.cancelled) return 'Cancelled';
  if (booking.status == BookingStatus.used) return 'Checked in';
  if (booking.isMissedAt(now)) return 'Not used';
  if (booking.canCheckInAt(now)) return 'Ready to check in';
  final wait = booking.start.difference(now);
  return wait.inHours < 24
      ? 'Starts in ${spanLabel(wait)}'
      : 'Starts in ${(wait.inHours / 24).round()} '
            '${(wait.inHours / 24).round() == 1 ? 'day' : 'days'}';
}
