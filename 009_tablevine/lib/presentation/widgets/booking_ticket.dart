import 'package:tablevine/core/core.dart';

import '../../domain/booking.dart';
import '../../domain/clock.dart';
import '../formatting.dart';

/// Reservation card with the date as a large stub.
class BookingTicket extends StatelessWidget {
  const BookingTicket({super.key, required this.booking, this.onTap});

  final Booking booking;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final now = Clock.now();
    final upcoming = booking.isUpcoming(now);
    final tone = upcoming
        ? context.colors.primary
        : context.colors.onSurfaceVariant;
    final muted = context.text.bodyMedium?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return AppCard(
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 78,
              color: tone.withValues(alpha: 0.09),
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    Fmt.pattern('MMM', booking.at),
                    style: context.text.labelLarge?.copyWith(color: tone),
                  ),
                  Text(
                    '${booking.at.day}',
                    style: context.text.headlineLarge?.copyWith(
                      color: tone,
                      height: 1.1,
                    ),
                  ),
                  Text(
                    Fmt.pattern('EEE', booking.at),
                    style: context.text.labelMedium?.copyWith(color: tone),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      booking.eventTitle ?? booking.venueName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleLarge,
                    ),
                    Text(
                      '${Fmt.time(booking.at)}, '
                      '${countLabel(booking.party, 'guest')}, '
                      '${booking.isEvent ? booking.venueName : booking.area.toLowerCase()}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: muted,
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        if (booking.isCancelled)
                          Pill(
                            booking.fee > 0
                                ? 'Cancelled, ${usd(booking.fee)} fee'
                                : 'Cancelled',
                            color: context.colors.error,
                          )
                        else if (upcoming)
                          Pill(untilLabel(booking.at)),
                        if (booking.occasion != Occasion.none)
                          Pill(
                            booking.occasion.label,
                            color: const Color(0xFF9A7238),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
