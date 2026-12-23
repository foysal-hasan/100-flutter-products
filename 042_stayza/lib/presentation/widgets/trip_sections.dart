import 'package:stayza/core/core.dart';

import '../../domain/booking.dart';
import '../../domain/listing.dart';
import 'package:flutter/services.dart';
import '../stay_context.dart';

class TripBanner extends StatelessWidget {
  const TripBanner({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => AppCard(
    color: context.colors.primary.withValues(alpha: 0.08),
    child: Row(
      children: [
        Icon(icon, color: context.colors.primary),
        const SizedBox(width: 12),
        Expanded(child: Text(text, style: context.text.titleSmall)),
      ],
    ),
  );
}

class TripDates extends StatelessWidget {
  const TripDates(this.booking, {super.key});

  final Booking booking;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Row(
      children: [
        for (final (label, at) in [
          ('Check-in', booking.checkIn),
          ('Check-out', booking.checkOut),
        ])
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: context.text.bodySmall),
                Text(Fmt.weekday(at), style: context.text.titleMedium),
                Text(
                  label == 'Check-in'
                      ? 'after ${Fmt.time(at)}'
                      : 'before ${Fmt.time(at)}',
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

class TripAccess extends StatelessWidget {
  const TripAccess({
    super.key,
    required this.booking,
    required this.home,
    required this.now,
  });

  final Booking booking;
  final Listing home;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    if (!booking.showsAccess(now)) {
      return TripBanner(
        icon: Icons.lock_clock_rounded,
        text:
            'Address and door code unlock '
            '${Fmt.weekday(booking.checkIn.subtract(const Duration(days: 2)))}',
      );
    }
    return AppCard(
      color: context.colors.primary.withValues(alpha: 0.08),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Door code', style: context.text.bodySmall),
          Row(
            children: [
              Expanded(
                child: Text(
                  booking.doorCode,
                  style: context.text.headlineMedium?.copyWith(
                    letterSpacing: 6,
                    color: context.colors.primary,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Copy address',
                onPressed: () async {
                  await Clipboard.setData(
                    ClipboardData(text: '${home.address}, ${home.place}'),
                  );
                  if (context.mounted) context.toast('Address copied');
                },
                icon: const Icon(Icons.copy_rounded),
              ),
            ],
          ),
          Text(
            '${home.address}, ${home.place}',
            style: context.text.titleSmall,
          ),
        ],
      ),
    );
  }
}

class TripReceipt extends StatelessWidget {
  const TripReceipt(this.booking, {super.key});

  final Booking booking;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      spacing: 10,
      children: [
        for (final (label, value) in [
          ('Booking code', booking.code),
          if (booking.bookedAt != null) ('Booked', Fmt.date(booking.bookedAt!)),
          if (booking.promo.isNotEmpty) ('Promo', booking.promo),
          (
            plural(booking.span.nights, 'night'),
            exact(booking.totalCents / 100),
          ),
          ('Paid', exact((booking.paidCents ?? booking.totalCents) / 100)),
          if (booking.isCancelled)
            ('Refunded', exact(booking.refundCents! / 100)),
        ])
          Row(
            children: [
              Expanded(child: Text(label)),
              Text(value, style: context.text.titleSmall),
            ],
          ),
      ],
    ),
  );
}
