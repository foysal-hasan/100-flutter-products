import 'package:solemate/core/core.dart';

enum DropKind {
  draw('Draw', 'Enter for free. Winners get 24 hours to buy.'),
  release('First come', 'One pair per person, until they are gone.');

  const DropKind(this.label, this.explanation);

  final String label;
  final String explanation;
}

enum DropPhase { upcoming, open, closed }

/// A limited release of one sneaker.
class Drop extends Entity {
  const Drop({
    required this.id,
    required this.sneakerId,
    required this.kind,
    required this.opensAt,
    required this.closesAt,
    required this.pairs,
    required this.story,
    this.winRate = 0,
  });

  /// Time between closing a draw and publishing its result.
  static const drawDelay = Duration(hours: 1);

  @override
  final String id;
  final String sneakerId;
  final DropKind kind;
  final DateTime opensAt;
  final DateTime closesAt;
  final int pairs;
  final String story;

  /// Winning tickets out of 100.
  final int winRate;

  DateTime get resultsAt => closesAt.add(drawDelay);

  DropPhase phaseAt(DateTime now) => now.isBefore(opensAt)
      ? DropPhase.upcoming
      : now.isBefore(closesAt)
      ? DropPhase.open
      : DropPhase.closed;

  /// Next moment worth counting down to, or null when the drop is over.
  DateTime? nextMoment(DateTime now) => switch (phaseAt(now)) {
    DropPhase.upcoming => opensAt,
    DropPhase.open => closesAt,
    DropPhase.closed => null,
  };

  @override
  List<Object?> get props => [
    id,
    sneakerId,
    kind,
    opensAt,
    closesAt,
    pairs,
    story,
    winRate,
  ];
}

enum EntryStatus {
  pending('In the draw'),
  won('You won'),
  missed('Not this time'),
  expired('Window missed'),
  purchased('Purchased');

  const EntryStatus(this.label);

  final String label;
}

/// One ticket in a draw. The drop id is the entry id: one entry per person.
class DropEntry extends Entity {
  const DropEntry({
    required this.id,
    required this.size,
    required this.enteredAt,
    required this.ticket,
    this.isPurchased = false,
  });

  static const purchaseWindow = Duration(hours: 24);

  @override
  final String id;
  final int size;
  final DateTime enteredAt;

  /// Number from 0 to 99 assigned by the backend.
  final int ticket;
  final bool isPurchased;

  DateTime buyBefore(Drop drop) => drop.resultsAt.add(purchaseWindow);

  EntryStatus statusAt(Drop drop, DateTime now) {
    if (isPurchased) return EntryStatus.purchased;
    if (now.isBefore(drop.resultsAt)) return EntryStatus.pending;
    if (ticket >= drop.winRate) return EntryStatus.missed;
    return now.isBefore(buyBefore(drop))
        ? EntryStatus.won
        : EntryStatus.expired;
  }

  /// Entries can change or leave until the draw closes.
  bool canEdit(Drop drop, DateTime now) =>
      !isPurchased && drop.phaseAt(now) == DropPhase.open;

  DropEntry copyWith({int? size, bool? isPurchased}) => DropEntry(
    id: id,
    size: size ?? this.size,
    enteredAt: enteredAt,
    ticket: ticket,
    isPurchased: isPurchased ?? this.isPurchased,
  );

  @override
  List<Object?> get props => [id, size, enteredAt, ticket, isPurchased];
}
