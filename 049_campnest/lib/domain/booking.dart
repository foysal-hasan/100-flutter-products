import 'package:campnest/core/core.dart';

import 'site.dart';
import 'stay.dart';

enum BookingPhase { upcoming, staying, past, cancelled }

class Booking extends Entity {
  const Booking({
    required this.id,
    required this.siteId,
    required this.siteName,
    required this.plot,
    required this.dates,
    required this.guests,
    required this.paidCents,
    required this.code,
    this.pets = 0,
    this.extras = const {},
    this.note = '',
    this.cancelled = false,
    this.refundCents = 0,
  });

  @override
  final String id;
  final String siteId;
  final String siteName;
  final Plot plot;
  final StayDates dates;
  final int guests;
  final int pets;
  final Set<Extra> extras;
  final int paidCents;

  /// Gate code, shown shortly before arrival.
  final String code;
  final String note;
  final bool cancelled;
  final int refundCents;

  static const codeWindow = Duration(days: 2);

  BookingPhase phase(DateTime now) {
    final today = now.dateOnly;
    if (cancelled) return BookingPhase.cancelled;
    if (today.isBefore(dates.start)) return BookingPhase.upcoming;
    return today.isBefore(dates.end) || today == dates.end
        ? BookingPhase.staying
        : BookingPhase.past;
  }

  int daysUntil(DateTime now) =>
      (dates.start.difference(now.dateOnly).inHours / 24).round();

  bool codeVisible(DateTime now) =>
      !cancelled &&
      !now.isBefore(dates.start.subtract(codeWindow)) &&
      !now.dateOnly.isAfter(dates.end);

  int refund(CancellationPolicy policy, DateTime now) =>
      (paidCents * policy.refundShare(daysUntil(now))).round();

  StayDraft get draft => StayDraft(
    dates: dates,
    guests: guests,
    pets: pets,
    plot: plot,
    extras: extras,
  );

  Booking cancel(int refund) => _copy(cancelled: true, refundCents: refund);

  Booking change(StayDraft draft, int total) => Booking(
    id: id,
    siteId: siteId,
    siteName: siteName,
    plot: draft.plot ?? plot,
    dates: draft.dates,
    guests: draft.guests,
    pets: draft.pets,
    extras: draft.extras,
    paidCents: total,
    code: code,
    note: note,
  );

  Booking _copy({required bool cancelled, required int refundCents}) => Booking(
    id: id,
    siteId: siteId,
    siteName: siteName,
    plot: plot,
    dates: dates,
    guests: guests,
    pets: pets,
    extras: extras,
    paidCents: paidCents,
    code: code,
    note: note,
    cancelled: cancelled,
    refundCents: refundCents,
  );

  @override
  List<Object?> get props => [
    id,
    siteId,
    siteName,
    plot,
    dates,
    guests,
    pets,
    extras,
    paidCents,
    code,
    note,
    cancelled,
    refundCents,
  ];
}

/// Another active booking of the same guest during [dates], if any.
Booking? clashingBooking(
  Iterable<Booking> bookings,
  StayDates dates, {
  String? ignoreId,
}) => bookings
    .where((b) => b.id != ignoreId && !b.cancelled && b.dates.overlaps(dates))
    .firstOrNull;

/// Lifetime camping totals.
class CampStats {
  CampStats(Iterable<Booking> bookings, DateTime now)
    : stays = bookings.where((b) => b.phase(now) == BookingPhase.past).toList();

  final List<Booking> stays;

  int get nights => stays.fold(0, (sum, b) => sum + b.dates.nights);
  int get sites => {for (final b in stays) b.siteId}.length;
  int get spentCents => stays.fold(0, (sum, b) => sum + b.paidCents);
}
