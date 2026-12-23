import 'package:stayza/core/core.dart';

import '../domain/booking.dart';
import '../domain/conversation.dart';
import '../domain/listing.dart';
import '../domain/notices.dart';
import '../domain/review.dart';
import '../domain/wishlist.dart';

typedef ListingCubit = CollectionCubit<Listing>;
typedef BookingCubit = CollectionCubit<Booking>;
typedef ReviewCubit = CollectionCubit<Review>;
typedef WishlistCubit = CollectionCubit<Wishlist>;
typedef ConversationCubit = CollectionCubit<Conversation>;

String whole(num amount) => Fmt.money(amount, decimals: 0);
String exact(num amount) => Fmt.money(amount);
String spanLabel(DateSpan s) =>
    '${Fmt.dayMonth(s.from)} to ${Fmt.dayMonth(s.to)}';
String plural(int count, String noun) => '$count $noun${count == 1 ? '' : 's'}';

String partyLabel({required int guests, int infants = 0, int pets = 0}) => [
  plural(guests, 'guest'),
  if (infants > 0) plural(infants, 'infant'),
  if (pets > 0) plural(pets, 'pet'),
].join(', ');

/// Reads and use cases that touch more than one collection.
extension StayActions on BuildContext {
  Listing? watchListing(String id) => select((ListingCubit c) => c.byId(id));

  Booking? watchBooking(String id) => select((BookingCubit c) => c.byId(id));

  RatingSummary watchRating(String listingId) =>
      RatingSummary.of(listingId, watch<ReviewCubit>().items);

  bool watchSaved(String listingId) =>
      select((WishlistCubit c) => c.items.any((w) => w.contains(listingId)));

  List<Notice> watchNotices() => noticesFor(
    bookings: watch<BookingCubit>().items,
    listings: watch<ListingCubit>().items,
    conversations: watch<ConversationCubit>().items,
    reviews: watch<ReviewCubit>().items,
    now: DateTime.now(),
  );

  void undoable(String message, Future<void> Function() undo) =>
      ScaffoldMessenger.of(this)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(message),
            duration: const Duration(seconds: 4),
            persist: false,
            action: SnackBarAction(label: 'Undo', onPressed: undo),
          ),
        );

  /// Takes the home out of every wishlist that holds it.
  Future<void> unsave(Listing listing) async {
    final cubit = read<WishlistCubit>();
    final holding = cubit.items.where((w) => w.contains(listing.id)).toList();
    undoable('Removed from ${plural(holding.length, 'wishlist')}', () async {
      for (final before in holding) {
        await cubit.update(before);
      }
    });
    for (final w in holding) {
      await cubit.update(w.toggled(listing.id));
    }
  }

  /// Cancels [booking] and returns the refund in cents, or null on failure.
  Future<int?> cancelStay(Booking booking, Listing listing) async {
    final refund = booking.refundIfCancelled(listing.policy, DateTime.now());
    final done = await read<BookingCubit>().update(
      booking.copyWith(refundCents: refund),
    );
    return done ? refund : null;
  }

  /// The chat with the host of [listing], created on first use.
  Future<Conversation> conversationFor(Listing listing) async {
    final cubit = read<ConversationCubit>();
    final existing = cubit.items
        .where((c) => c.listingId == listing.id)
        .firstOrNull;
    if (existing != null) return existing;
    final created = Conversation(id: newId(), listingId: listing.id);
    await cubit.add(created);
    return created;
  }

  /// Sends [text]. Questions the listing itself can answer are answered at once.
  Future<void> sendMessage(
    String conversationId,
    Listing listing,
    String text,
  ) async {
    final cubit = read<ConversationCubit>();
    final chat = cubit.byId(conversationId);
    if (chat == null || text.trim().isEmpty) return;
    final answer = instantAnswer(listing, text);
    await cubit.update(
      chat.adding([
        Message(id: newId(), text: text.trim(), at: DateTime.now()),
        if (answer != null)
          Message(
            id: newId(),
            text: answer,
            at: DateTime.now(),
            fromHost: true,
            isAutomatic: true,
          ),
      ]),
    );
  }
}
