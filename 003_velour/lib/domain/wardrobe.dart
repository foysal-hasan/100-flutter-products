import 'package:velour/core/core.dart';

import 'bag.dart';
import 'look.dart';
import 'order.dart';

/// One day a piece was worn.
class Wear extends Entity {
  const Wear({required this.id, required this.itemId, required this.day});

  @override
  final String id;

  /// Garment and colour, see [WardrobeItem.idFor].
  final String itemId;
  final DateTime day;

  @override
  List<Object?> get props => [id, itemId, day];
}

/// A piece the client owns, derived from orders.
class WardrobeItem extends Equatable {
  const WardrobeItem({
    required this.line,
    required this.paid,
    required this.since,
    required this.wears,
  });

  static String idFor(String garmentId, String colour) => '$garmentId|$colour';

  final BagLine line;
  final double paid;
  final DateTime since;

  /// Newest first.
  final List<DateTime> wears;

  String get id => idFor(line.garmentId, line.colour);

  /// Price divided by wears; the full price until it is worn.
  double get costPerWear => toCents(paid / (wears.isEmpty ? 1 : wears.length));

  @override
  List<Object?> get props => [line, paid, since, wears];
}

/// Everything delivered and kept, newest first. Buying the same piece twice
/// counts once, at the latest price.
List<WardrobeItem> wardrobeOf(
  List<Order> orders,
  List<Wear> wears,
  DateTime now,
) {
  final items = <String, WardrobeItem>{};
  final sorted = [...orders]..sort((a, b) => b.placedAt.compareTo(a.placedAt));
  for (final order in sorted) {
    final isOwned =
        order.isDeliveredAt(now) &&
        (order.kind == OrderKind.purchase ||
            order.trialPhaseAt(now) == TrialPhase.settled);
    if (!isOwned) continue;
    for (final line in order.kept) {
      final id = WardrobeItem.idFor(line.garmentId, line.colour);
      items.putIfAbsent(
        id,
        () => WardrobeItem(
          line: line,
          paid: order.valueOf([line.id]),
          since: order.deliveredAt,
          wears: [
            for (final wear in wears)
              if (wear.itemId == id) wear.day,
          ]..sort((a, b) => b.compareTo(a)),
        ),
      );
    }
  }
  return items.values.toList();
}

/// Pieces of [look] missing from the wardrobe.
List<LookPiece> piecesToBuy(Look look, List<WardrobeItem> wardrobe) {
  final owned = {for (final item in wardrobe) item.id};
  return [
    for (final piece in look.pieces.values)
      if (!owned.contains(WardrobeItem.idFor(piece.garmentId, piece.colour)))
        piece,
  ];
}

/// Owned pieces not worn for [idle], longest rest first.
List<WardrobeItem> forgotten(
  List<WardrobeItem> wardrobe,
  DateTime now, {
  Duration idle = const Duration(days: 45),
}) {
  DateTime last(WardrobeItem item) => item.wears.firstOrNull ?? item.since;
  return wardrobe.where((i) => now.difference(last(i)) > idle).toList()
    ..sort((a, b) => last(a).compareTo(last(b)));
}
