import 'package:museo/core/core.dart';

export 'code39.dart';
export 'museum_event.dart';

/// Opening hours: closed on Mondays, 10:00 to 17:30, Fridays until 21:00.
abstract final class Hours {
  static bool isClosed(DateTime day) => day.weekday == DateTime.monday;

  static DateTime opens(DateTime day) =>
      DateTime(day.year, day.month, day.day, 10);

  static DateTime closes(DateTime day) => day.weekday == DateTime.friday
      ? DateTime(day.year, day.month, day.day, 21)
      : DateTime(day.year, day.month, day.day, 17, 30);

  static bool isOpen(DateTime now) =>
      !isClosed(now) && !now.isBefore(opens(now)) && now.isBefore(closes(now));

  static String label(DateTime now) {
    if (isOpen(now)) return 'Open until ${Fmt.time(closes(now))}';
    if (!isClosed(now) && now.isBefore(opens(now))) {
      return 'Opens today at 10:00';
    }
    var next = DateTime(now.year, now.month, now.day + 1);
    if (isClosed(next)) next = DateTime(next.year, next.month, next.day + 1);
    return 'Opens ${Fmt.pattern('EEEE', next)} at 10:00';
  }

  /// Entry times every half hour until an hour before closing.
  static List<DateTime> slots(DateTime day) {
    if (isClosed(day)) return const [];
    final last = closes(day).subtract(const Duration(hours: 1));
    return [
      for (
        var t = opens(day);
        !t.isAfter(last);
        t = t.add(const Duration(minutes: 30))
      )
        t,
    ];
  }
}

/// Entries already sold for one slot.
class SlotSale extends Entity {
  const SlotSale({required this.id, required this.at, required this.sold});

  @override
  final String id;
  final DateTime at;
  final int sold;

  @override
  List<Object?> get props => [id, at, sold];
}

class Party extends Equatable {
  const Party({this.adults = 1, this.concessions = 0, this.children = 0});

  static const maxSize = 8;
  static const adultCents = 1600;
  static const concessionCents = 1000;

  /// Per paying visitor for a ticketed exhibition.
  static const showCents = 600;

  final int adults;
  final int concessions;

  /// Under 12, free with an adult.
  final int children;

  int get size => adults + concessions + children;

  int total({required bool withShow}) =>
      adults * adultCents +
      concessions * concessionCents +
      (withShow ? (adults + concessions) * showCents : 0);

  String get label => [
    if (adults > 0) '$adults adult${adults == 1 ? '' : 's'}',
    if (concessions > 0) '$concessions concession',
    if (children > 0) '$children child${children == 1 ? '' : 'ren'}',
  ].join(', ');

  Party copyWith({int? adults, int? concessions, int? children}) => Party(
    adults: adults ?? this.adults,
    concessions: concessions ?? this.concessions,
    children: children ?? this.children,
  );

  @override
  List<Object?> get props => [adults, concessions, children];
}

class Ticket extends Entity {
  const Ticket({
    required this.id,
    required this.code,
    required this.at,
    required this.party,
    required this.paidCents,
    this.exhibitionId = '',
    this.cancelled = false,
  });

  @override
  final String id;

  /// Printed as a Code 39 barcode.
  final String code;
  final DateTime at;
  final Party party;
  final int paidCents;
  final String exhibitionId;
  final bool cancelled;

  /// Valid from the slot until closing time of that day.
  bool isUpcoming(DateTime now) => !cancelled && now.isBefore(Hours.closes(at));

  /// Refundable until the end of the day before.
  bool canCancel(DateTime now) =>
      !cancelled && now.dateOnly.isBefore(at.dateOnly);

  Ticket cancel() => Ticket(
    id: id,
    code: code,
    at: at,
    party: party,
    paidCents: paidCents,
    exhibitionId: exhibitionId,
    cancelled: true,
  );

  @override
  List<Object?> get props => [
    id,
    code,
    at,
    party,
    paidCents,
    exhibitionId,
    cancelled,
  ];
}

const slotCapacity = 40;

/// Places left at [slot] after public sales and the visitor's own tickets.
int placesLeft(
  DateTime slot,
  Iterable<SlotSale> sales,
  Iterable<Ticket> tickets,
) {
  final sold = sales
      .where((s) => s.at == slot)
      .fold(0, (sum, s) => sum + s.sold);
  final own = tickets
      .where((t) => !t.cancelled && t.at == slot)
      .fold(0, (sum, t) => sum + t.party.size);
  return (slotCapacity - sold - own).clamp(0, slotCapacity);
}

/// Explains why the order cannot be placed, or returns null.
String? ticketProblem(Party party, DateTime? slot, int left, DateTime now) {
  if (party.size == 0) return 'Add at least one visitor';
  if (party.size > Party.maxSize) return 'Up to ${Party.maxSize} per order';
  if (party.children > 0 && party.adults + party.concessions == 0) {
    return 'Children need an adult with them';
  }
  if (slot == null) return 'Choose an entry time';
  if (slot.isBefore(now)) return 'That entry time has passed';
  if (left < party.size) {
    return left == 0 ? 'This time is sold out' : 'Only $left places left';
  }
  return null;
}

String cents(int value) => value == 0
    ? 'Free'
    : Fmt.money(value / 100, decimals: value % 100 == 0 ? 0 : 2);
