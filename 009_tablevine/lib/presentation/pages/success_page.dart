import 'package:tablevine/core/core.dart';

import '../../domain/booking.dart';
import '../../domain/venue.dart';
import '../widgets/booking_ticket.dart';
import '../widgets/venue_art.dart';
import 'booking_page.dart';

/// Shown right after booking or changing a table.
class SuccessPage extends StatelessWidget {
  const SuccessPage({
    super.key,
    required this.bookingId,
    this.isUpdate = false,
  });

  final String bookingId;
  final bool isUpdate;

  @override
  Widget build(BuildContext context) {
    final booking = context.select(
      (CollectionCubit<Booking> c) => c.byId(bookingId),
    );
    if (booking == null) return Scaffold(appBar: AppBar());
    final venue = context.select(
      (CollectionCubit<Venue> c) => c.byId(booking.venueId),
    );
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            tooltip: 'Close',
            onPressed: () => context.pop<void>(),
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        children: [
          if (venue != null) SizedBox(height: 180, child: VenueArt(venue)),
          const SizedBox(height: Gap.xl),
          Text(
            isUpdate ? 'All changed.' : 'The table is yours.',
            style: context.text.displaySmall,
          ),
          const SizedBox(height: Gap.sm),
          Text(
            'It is on your bookings page, with a reminder before you go. '
            'Your reference is ${booking.reference}.',
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.xl),
          BookingTicket(booking: booking),
          const SizedBox(height: Gap.lg),
          FilledButton(
            onPressed: () => Navigator.of(context).pushReplacement<void, void>(
              MaterialPageRoute(builder: (_) => BookingPage(id: booking.id)),
            ),
            child: const Text('See booking'),
          ),
          TextButton(
            onPressed: () => context.pop<void>(),
            child: const Text('Back to restaurants'),
          ),
        ],
      ),
    );
  }
}
