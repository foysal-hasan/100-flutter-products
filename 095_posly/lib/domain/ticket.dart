import 'package:posly/core/core.dart';

import 'item.dart';

class TicketLine extends Equatable {
  const TicketLine({
    required this.itemId,
    required this.name,
    required this.priceCents,
    required this.quantity,
    this.options = const [],
    this.note = '',
  });

  final String itemId;
  final String name;

  /// Base price without options.
  final int priceCents;
  final int quantity;
  final List<ItemOption> options;
  final String note;

  int get unitCents =>
      priceCents + options.fold<int>(0, (sum, o) => sum + o.priceCents);
  int get totalCents => unitCents * quantity;

  /// Lines with the same key are the same product and add up.
  String get key =>
      [itemId, priceCents, ...options.map((o) => o.name), note].join('|');

  String get details =>
      [...options.map((o) => o.name), if (note.isNotEmpty) note].join(', ');

  TicketLine copyWith({int? quantity, String? note}) => TicketLine(
    itemId: itemId,
    name: name,
    priceCents: priceCents,
    quantity: quantity ?? this.quantity,
    options: options,
    note: note ?? this.note,
  );

  @override
  List<Object?> get props => [
    itemId,
    name,
    priceCents,
    quantity,
    options,
    note,
  ];
}

/// Points a customer needs for one reward, and what it takes off.
const rewardPoints = 100;
const rewardCents = 500;

/// Items being sold. Discount and reward apply before tax; amounts are whole
/// cents. The tax rate is stored so old sales keep theirs.
class Ticket extends Equatable {
  const Ticket({
    this.lines = const [],
    this.discountPercent = 0,
    this.taxPercent = 8,
    this.customerId,
    this.hasReward = false,
    this.name = '',
  });

  final List<TicketLine> lines;
  final int discountPercent;
  final double taxPercent;
  final String? customerId;
  final bool hasReward;

  /// Table or guest name of an open ticket.
  final String name;

  bool get isEmpty => lines.isEmpty;
  int get itemCount => lines.fold(0, (sum, l) => sum + l.quantity);
  int get subtotalCents => lines.fold(0, (sum, l) => sum + l.totalCents);
  int get discountCents => (subtotalCents * discountPercent / 100).round();
  int get rewardDiscountCents =>
      hasReward ? rewardCents.clamp(0, subtotalCents - discountCents) : 0;
  int get netCents => subtotalCents - discountCents - rewardDiscountCents;
  int get taxCents => (netCents * taxPercent / 100).round();
  int get totalCents => netCents + taxCents;

  /// One point per whole currency unit before tax.
  int get earnedPoints => netCents ~/ 100;

  int unitsOf(String itemId) => lines
      .where((l) => l.itemId == itemId)
      .fold(0, (sum, l) => sum + l.quantity);

  /// Change for [tenderedCents], or null when it does not cover the total.
  int? changeFor(int tenderedCents) =>
      tenderedCents < totalCents ? null : tenderedCents - totalCents;

  /// Adds [line], merging it with an identical one.
  Ticket add(TicketLine line) {
    final index = lines.indexWhere((l) => l.key == line.key);
    if (index < 0) return copyWith(lines: [...lines, line]);
    return setQuantity(line.key, lines[index].quantity + line.quantity);
  }

  /// Zero removes the line.
  Ticket setQuantity(String key, int quantity) => copyWith(
    lines: [
      for (final l in lines)
        if (l.key != key)
          l
        else if (quantity > 0)
          l.copyWith(quantity: quantity.clamp(1, 999)),
    ],
  );

  /// Replaces the note and merges with a line that now is identical.
  Ticket setNote(String key, String note) {
    final line = lines.where((l) => l.key == key).firstOrNull;
    if (line == null) return this;
    final next = line.copyWith(note: note.trim());
    if (next.key == key) return this;
    if (lines.any((l) => l.key == next.key)) {
      return setQuantity(key, 0).add(next);
    }
    return copyWith(lines: [for (final l in lines) l.key == key ? next : l]);
  }

  Ticket withCustomer(String? customerId) => Ticket(
    lines: lines,
    discountPercent: discountPercent,
    taxPercent: taxPercent,
    customerId: customerId,
    name: name,
  );

  Ticket copyWith({
    List<TicketLine>? lines,
    int? discountPercent,
    bool? hasReward,
    String? name,
  }) => Ticket(
    lines: lines ?? this.lines,
    discountPercent: discountPercent ?? this.discountPercent,
    taxPercent: taxPercent,
    customerId: customerId,
    hasReward: hasReward ?? this.hasReward,
    name: name ?? this.name,
  );

  @override
  List<Object?> get props => [
    lines,
    discountPercent,
    taxPercent,
    customerId,
    hasReward,
    name,
  ];
}

/// A ticket put aside, for example for a table.
class OpenTicket extends Entity {
  const OpenTicket({
    required this.id,
    required this.ticket,
    required this.openedAt,
    required this.staff,
  });

  @override
  final String id;
  final Ticket ticket;
  final DateTime openedAt;
  final String staff;

  @override
  List<Object?> get props => [id, ticket, openedAt, staff];
}
