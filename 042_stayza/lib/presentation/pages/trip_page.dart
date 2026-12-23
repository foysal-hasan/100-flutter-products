import 'package:stayza/core/core.dart';

import '../../domain/booking.dart';
import '../../domain/listing.dart';
import '../stay_context.dart';
import '../widgets/home_art.dart';
import '../widgets/listing_card.dart';
import 'cancel_page.dart';
import 'change_dates_page.dart';
import 'chat_page.dart';
import 'review_form_page.dart';
import '../widgets/trip_sections.dart';

class TripPage extends StatelessWidget {
  const TripPage({super.key, required this.bookingId});

  final String bookingId;

  Future<void> _message(BuildContext context, Listing home) async {
    final chat = await context.conversationFor(home);
    if (context.mounted) {
      await context.push<void>(ChatPage(conversationId: chat.id));
    }
  }

  Future<void> _payBalance(BuildContext context, Booking booking) async {
    final cubit = context.read<BookingCubit>();
    final confirmed = await context.confirm(
      title: 'Pay ${exact(booking.dueCents / 100)}?',
      message: 'This settles the balance of your stay.',
      action: 'Pay now',
    );
    if (!confirmed) return;
    final done = await cubit.update(
      booking.copyWith(paidCents: booking.totalCents),
    );
    if (done && context.mounted) context.toast('Paid in full');
  }

  @override
  Widget build(BuildContext context) {
    final booking = context.watchBooking(bookingId);
    final home = booking == null
        ? null
        : context.watchListing(booking.listingId);
    if (booking == null || home == null) return const Scaffold();
    final now = DateTime.now();
    final phase = booking.phase(now);
    final isUpcoming = phase == StayPhase.upcoming;
    final review = context
        .watch<ReviewCubit>()
        .items
        .where((r) => r.bookingId == bookingId)
        .firstOrNull;
    return Scaffold(
      appBar: AppBar(title: Text(home.city)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          SizedBox(height: 180, child: HomeArt(home, radius: 22)),
          const SizedBox(height: 16),
          Text(home.title, style: context.text.headlineSmall),
          Text(
            partyLabel(
              guests: booking.guests,
              infants: booking.infants,
              pets: booking.pets,
            ),
          ),
          const SizedBox(height: 16),
          TripDates(booking),
          if (booking.isCancelled) ...[
            const SizedBox(height: 12),
            TripBanner(
              icon: Icons.event_busy_rounded,
              text: booking.refundCents == 0
                  ? 'Cancelled without a refund'
                  : 'Cancelled, ${exact(booking.refundCents! / 100)} refunded',
            ),
          ],
          if (isUpcoming || phase == StayPhase.current) ...[
            const SizedBox(height: 12),
            TripAccess(booking: booking, home: home, now: now),
          ],
          if (booking.dueCents > 0) ...[
            const SizedBox(height: 12),
            AppCard(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${exact(booking.dueCents / 100)} to pay',
                          style: context.text.titleMedium,
                        ),
                        Text('Due ${Fmt.weekday(booking.balanceDue)}'),
                      ],
                    ),
                  ),
                  FilledButton(
                    onPressed: () => _payBalance(context, booking),
                    child: const Text('Pay now'),
                  ),
                ],
              ),
            ),
          ],
          if (review != null) ...[
            const SectionHeader('Your review'),
            AppCard(
              onTap: booking.canReview(now)
                  ? () => context.push<void>(
                      ReviewFormPage(
                        booking: booking,
                        listing: home,
                        review: review,
                      ),
                    )
                  : null,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  RatingStars(review.rating.toDouble(), size: 20),
                  Text(review.text),
                ],
              ),
            ),
          ] else if (booking.canReview(now)) ...[
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => context.push<void>(
                ReviewFormPage(booking: booking, listing: home),
              ),
              icon: const Icon(Icons.star_rounded),
              label: const Text('Write a review'),
            ),
          ],
          const SectionHeader('Receipt'),
          TripReceipt(booking),
          const SectionHeader('Manage'),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.chat_bubble_outline_rounded),
                  title: Text('Message ${home.host.split(' ').first}'),
                  onTap: () => _message(context, home),
                ),
                if (isUpcoming) ...[
                  const Divider(indent: 16),
                  ListTile(
                    enabled: booking.canChange(now),
                    leading: const Icon(Icons.edit_calendar_outlined),
                    title: const Text('Change dates'),
                    subtitle: booking.canChange(now)
                        ? null
                        : const Text('Closed 48 hours before check-in'),
                    onTap: () => context.push<void>(
                      ChangeDatesPage(booking: booking, listing: home),
                    ),
                  ),
                  const Divider(indent: 16),
                  ListTile(
                    leading: const Icon(Icons.event_busy_outlined),
                    title: const Text('Cancel stay'),
                    textColor: context.colors.error,
                    iconColor: context.colors.error,
                    onTap: () => context.push<void>(
                      CancelPage(booking: booking, listing: home),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SectionHeader('The home'),
          ListingRow(home),
        ],
      ),
    );
  }
}
