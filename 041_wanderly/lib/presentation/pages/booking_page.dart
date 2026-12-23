import 'package:flutter/services.dart';
import 'package:wanderly/core/core.dart';

import '../../domain/booking.dart';
import '../../domain/trip.dart';
import '../travel_context.dart';
import '../widgets/info_row.dart';
import '../widgets/kinds.dart';
import 'booking_form_page.dart';
import 'bookings_page.dart';
import 'trip_detail_page.dart';

class BookingPage extends StatelessWidget {
  const BookingPage({super.key, required this.bookingId});

  final String bookingId;

  Future<void> _cancel(BuildContext context, Booking booking) async {
    final refundable = booking.isRefundable(DateTime.now());
    final confirmed = await context.confirm(
      title: 'Cancel ${booking.title}?',
      message: refundable
          ? 'You are inside the free cancellation window. The full price is '
                'refunded.'
          : 'This booking is past free cancellation. Nothing is refunded and '
                'the cost stays in your spending.',
      action: 'Cancel booking',
    );
    if (!confirmed || !context.mounted) return;
    await context.cancelBooking(booking);
    if (context.mounted) context.toast('Booking cancelled');
  }

  Future<void> _delete(BuildContext context, Booking booking) async {
    final cubit = context.read<BookingCubit>();
    context
      ..undoable('${booking.title} deleted', () => cubit.add(booking))
      ..pop<void>();
    await cubit.remove(booking.id);
  }

  @override
  Widget build(BuildContext context) {
    final booking = context.select((BookingCubit c) => c.byId(bookingId));
    final trip = booking == null ? null : context.watchTrip(booking.tripId);
    if (booking == null || trip == null) return const Scaffold();
    final now = DateTime.now();
    final canChange = booking.phase(now) == BookingPhase.upcoming;
    return Scaffold(
      appBar: AppBar(
        title: Text(booking.kind.label),
        actions: [
          if (canChange)
            IconButton(
              tooltip: 'Edit booking',
              onPressed: () =>
                  context.push<void>(BookingFormPage(booking: booking)),
              icon: const Icon(Icons.edit_outlined),
            ),
          IconButton(
            tooltip: 'Delete booking',
            onPressed: () => _delete(context, booking),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          _Voucher(booking),
          if (booking.isOutside(trip))
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Text(
                'These dates fall outside ${trip.title} '
                '(${Fmt.dayMonth(trip.start)} to ${Fmt.dayMonth(trip.end)}).',
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.error,
                ),
              ),
            ),
          const SizedBox(height: 16),
          InfoCard(
            rows: [
              InfoRow(
                Icons.payments_outlined,
                'Total',
                money(booking.cost, trip.currency, exact: true),
              ),
              if (booking.nights > 0)
                InfoRow(
                  Icons.nights_stay_outlined,
                  'Per night, ${booking.nights} nights',
                  money(booking.cost / booking.nights, trip.currency),
                ),
              if (booking.address.isNotEmpty)
                InfoRow(Icons.place_outlined, 'Where', booking.address),
              InfoRow(
                Icons.event_busy_outlined,
                'Free cancellation',
                booking.cancelBy == null
                    ? 'Not offered'
                    : booking.isRefundable(now)
                    ? 'Until ${Fmt.weekday(booking.cancelBy!)}'
                    : 'Ended ${Fmt.dayMonth(booking.cancelBy!)}',
              ),
            ],
          ),
          if (booking.note.isNotEmpty) ...[
            const SectionHeader('Note'),
            Text(booking.note, style: context.text.bodyLarge),
          ],
          const SizedBox(height: 12),
          AppCard(
            onTap: () => context.push<void>(TripDetailPage(tripId: trip.id)),
            child: Row(
              children: [
                Icon(Icons.map_outlined, color: context.colors.primary),
                const SizedBox(width: 12),
                Expanded(child: Text('Part of ${trip.title}', maxLines: 1)),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
          const SizedBox(height: 24),
          if (!booking.cancelled)
            _Actions(
              booking: booking,
              trip: trip,
              onCancel: canChange ? () => _cancel(context, booking) : null,
            ),
        ],
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({required this.booking, required this.trip, this.onCancel});

  final Booking booking;
  final Trip trip;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 10,
    children: [
      if (booking.paid)
        OutlinedButton.icon(
          onPressed: () => context.setPaid(booking, trip, paid: false),
          icon: const Icon(Icons.undo_rounded),
          label: const Text('Mark as unpaid'),
        )
      else
        FilledButton.icon(
          onPressed: () async {
            await context.setPaid(booking, trip, paid: true);
            if (context.mounted) context.toast('Added to trip spending');
          },
          icon: const Icon(Icons.check_rounded),
          label: const Text('Mark as paid'),
        ),
      if (onCancel != null)
        TextButton(
          style: TextButton.styleFrom(
            foregroundColor: context.colors.error,
            minimumSize: const Size.fromHeight(46),
          ),
          onPressed: onCancel,
          child: const Text('Cancel booking'),
        ),
    ],
  );
}

/// Ticket-style header with times and the confirmation code.
class _Voucher extends StatelessWidget {
  const _Voucher(this.booking);

  final Booking booking;

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: booking.code));
    if (context.mounted) context.toast('Code copied');
  }

  @override
  Widget build(BuildContext context) => AppCard(
    padding: EdgeInsets.zero,
    child: Column(
      children: [
        ColoredBox(
          color: booking.kind.color.withValues(alpha: 0.12),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                KindBadge(
                  icon: booking.kind.icon,
                  color: booking.kind.color,
                  size: 52,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(booking.title, style: context.text.titleLarge),
                      Text(booking.provider),
                    ],
                  ),
                ),
                BookingStatusPill(booking),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Expanded(child: _Moment(booking.start)),
              Icon(
                Icons.arrow_forward_rounded,
                color: context.colors.onSurfaceVariant,
              ),
              Expanded(child: _Moment(booking.end, alignEnd: true)),
            ],
          ),
        ),
        const Divider(),
        InkWell(
          onTap: () => _copy(context),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Confirmation', style: context.text.bodySmall),
                      Text(
                        booking.code,
                        style: context.text.titleLarge?.copyWith(
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.copy_rounded, color: context.colors.primary),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class _Moment extends StatelessWidget {
  const _Moment(this.at, {this.alignEnd = false});

  final DateTime at;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: alignEnd
        ? CrossAxisAlignment.end
        : CrossAxisAlignment.start,
    children: [
      Text(Fmt.time(at), style: context.text.headlineSmall),
      Text(
        Fmt.weekday(at),
        style: context.text.bodySmall?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
    ],
  );
}
