import 'package:stayza/core/core.dart';

import '../../domain/booking.dart';
import '../../domain/listing.dart';
import '../stay_context.dart';
import '../widgets/home_art.dart';
import 'trip_page.dart';

class ConfirmedPage extends StatelessWidget {
  const ConfirmedPage({
    super.key,
    required this.booking,
    required this.listing,
  });

  final Booking booking;
  final Listing listing;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
        children: [
          SizedBox(
            height: 240,
            child: HomeArt(
              listing,
              radius: 28,
              child: Align(
                alignment: Alignment.bottomRight,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: CircleAvatar(
                    radius: 30,
                    backgroundColor: context.colors.primary,
                    child: Icon(
                      Icons.key_rounded,
                      size: 30,
                      color: context.colors.onPrimary,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 28),
          Text('${listing.city} is yours', style: context.text.headlineLarge),
          const SizedBox(height: 8),
          Text(
            '${listing.host.split(' ').first} is expecting you on '
            '${Fmt.weekday(booking.checkIn)} from '
            '${Fmt.time(booking.checkIn)}. '
            '${booking.showsAccess(DateTime.now()) ? 'Your door code is ready in the trip.' : 'Your door code appears two days before.'}',
            style: context.text.bodyLarge?.copyWith(height: 1.5),
          ),
          const SizedBox(height: 24),
          AppCard(
            child: Column(
              spacing: 12,
              children: [
                for (final (label, value) in [
                  ('Booking code', booking.code),
                  ('Stay', spanLabel(booking.span)),
                  (
                    'Party',
                    partyLabel(
                      guests: booking.guests,
                      infants: booking.infants,
                      pets: booking.pets,
                    ),
                  ),
                  (
                    'Paid',
                    exact((booking.paidCents ?? booking.totalCents) / 100),
                  ),
                  if (booking.dueCents > 0)
                    (
                      'Due ${Fmt.dayMonth(booking.balanceDue)}',
                      exact(booking.dueCents / 100),
                    ),
                ])
                  Row(
                    children: [
                      Text(
                        label,
                        style: context.text.bodyMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          value,
                          textAlign: TextAlign.end,
                          style: context.text.titleSmall,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          FilledButton(
            onPressed: () => Navigator.of(context).pushReplacement(
              MaterialPageRoute<void>(
                builder: (_) => TripPage(bookingId: booking.id),
              ),
            ),
            child: const Text('View trip'),
          ),
          TextButton(
            onPressed: context.pop,
            child: const Text('Keep exploring'),
          ),
        ],
      ),
    ),
  );
}
