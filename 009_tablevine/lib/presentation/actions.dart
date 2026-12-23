import 'package:tablevine/core/core.dart';

import '../domain/booking.dart';
import '../domain/clock.dart';
import '../domain/venue.dart';
import 'formatting.dart';

/// User actions shared by several screens.
extension TableVineActions on BuildContext {
  void undoBar(String message, VoidCallback undo) => ScaffoldMessenger.of(this)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        action: SnackBarAction(label: 'Undo', onPressed: undo),
      ),
    );

  /// Removes [item] and offers to put it back.
  void removeWithUndo<T extends Entity>(T item, String label) {
    final collection = read<CollectionCubit<T>>()..remove(item.id);
    undoBar('$label removed', () => collection.add(item));
  }

  void toggleSaved(Venue venue) => read<CollectionCubit<Venue>>().update(
    venue.copyWith(isSaved: !venue.isSaved),
  );

  /// Confirms, explains any fee and cancels.
  Future<void> cancelBooking(Booking booking) async {
    final cubit = read<CollectionCubit<Booking>>();
    final fee = booking.feeAt(Clock.now());
    final refund = booking.prepaid - fee;
    final confirmed = await confirm(
      title: 'Cancel this booking?',
      message: [
        '${booking.venueName}, ${dateTimeLabel(booking.at)}.',
        if (fee > 0)
          'The free period ended ${dateTimeLabel(booking.freeUntil)}. '
              'Cancelling now costs ${usd(fee)}.',
        if (booking.prepaid > 0) '${usd(refund)} will be refunded.',
        if (fee == 0 && booking.prepaid == 0) 'There is no charge.',
      ].join(' '),
      action: fee > 0 ? 'Cancel for ${usd(fee)}' : 'Cancel booking',
    );
    if (!confirmed) return;
    final saved = await cubit.update(booking.cancel(Clock.now()));
    if (saved && mounted) toast('Booking cancelled');
  }
}

/// Next free booking reference.
String nextReference(Iterable<Booking> bookings) {
  final highest = bookings.fold(4900, (max, b) {
    final n = int.tryParse(b.reference.replaceFirst('TV-', '')) ?? 0;
    return n > max ? n : max;
  });
  return 'TV-${highest + 7}';
}
