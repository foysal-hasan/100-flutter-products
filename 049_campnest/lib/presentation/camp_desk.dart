import 'package:campnest/core/core.dart';

import '../domain/booking.dart';
import '../domain/packing.dart';
import '../domain/site.dart';
import '../domain/stay.dart';
import 'cubits/settings_cubit.dart';

/// Use cases that touch several collections.
extension CampDesk on BuildContext {
  /// Plots taken by others plus the user's own active bookings.
  List<Occupancy> watchOccupied({String? ignoreBookingId}) => [
    ...watch<CollectionCubit<Occupancy>>().items,
    for (final b in watch<CollectionCubit<Booking>>().items)
      if (!b.cancelled && b.id != ignoreBookingId)
        Occupancy(
          id: b.id,
          siteId: b.siteId,
          plot: b.plot.number,
          dates: b.dates,
        ),
  ];

  double watchRating(String siteId) => averageStars(
    watch<CollectionCubit<SiteReview>>().items.where((r) => r.siteId == siteId),
  );

  /// Stores the booking and, when enabled, its packing list.
  Future<Booking?> book(Campsite site, StayDraft draft, String note) async {
    final autoPack = read<SettingsCubit>().state.autoPack;
    final booking = Booking(
      id: newId(),
      siteId: site.id,
      siteName: site.name,
      plot: draft.plot!,
      dates: draft.dates,
      guests: draft.guests,
      pets: draft.pets,
      extras: draft.extras,
      paidCents: StayQuote.of(site, draft).total,
      code: '${1000 + DateTime.now().millisecondsSinceEpoch % 9000}#',
      note: note,
    );
    final gear = read<CollectionCubit<GearItem>>();
    if (!await read<CollectionCubit<Booking>>().add(booking)) return null;
    if (autoPack) await _pack(gear, booking, site);
    return booking;
  }

  Future<void> createPackingList(Booking booking, Campsite site) =>
      _pack(read<CollectionCubit<GearItem>>(), booking, site);

  static Future<void> _pack(
    CollectionCubit<GearItem> gear,
    Booking booking,
    Campsite site,
  ) async {
    for (final item in buildPackingList(booking, site, gear.items, newId)) {
      await gear.add(item);
    }
  }

  void toggleSaved(Campsite site) {
    final saved = read<CollectionCubit<SavedSite>>();
    if (saved.byId(site.id) == null) {
      saved.add(SavedSite(id: site.id));
    } else {
      saved.remove(site.id);
    }
  }
}
