import 'package:kidscount/core/core.dart';

/// A picture that can be bought with stars.
typedef Sticker = ({String id, String name, int price});

const stickers = <Sticker>[
  (id: 'flower', name: 'Flower', price: 3),
  (id: 'sun', name: 'Sun', price: 3),
  (id: 'cloud', name: 'Cloud', price: 3),
  (id: 'bee', name: 'Bee', price: 5),
  (id: 'tree', name: 'Tree', price: 5),
  (id: 'bunny', name: 'Bunny', price: 5),
  (id: 'balloon', name: 'Balloon', price: 6),
  (id: 'cake', name: 'Cake', price: 6),
  (id: 'boat', name: 'Boat', price: 6),
  (id: 'umbrella', name: 'Umbrella', price: 6),
  (id: 'icecream', name: 'Ice cream', price: 8),
  (id: 'car', name: 'Car', price: 8),
  (id: 'bike', name: 'Bike', price: 8),
  (id: 'castle', name: 'Castle', price: 10),
  (id: 'train', name: 'Train', price: 10),
  (id: 'plane', name: 'Plane', price: 10),
  (id: 'rocket', name: 'Rocket', price: 12),
  (id: 'crown', name: 'Crown', price: 15),
];

/// A sticker a player owns, and where it is on the picture. Positions are
/// fractions of the picture; null means it is still in the box.
class OwnedSticker extends Entity {
  const OwnedSticker({
    required this.id,
    required this.playerId,
    required this.stickerId,
    this.x,
    this.y,
    this.scale = 1,
  });

  @override
  final String id;
  final String playerId;
  final String stickerId;
  final double? x;
  final double? y;
  final double scale;

  bool get isPlaced => x != null && y != null;

  OwnedSticker placedAt(double x, double y) => OwnedSticker(
    id: id,
    playerId: playerId,
    stickerId: stickerId,
    x: x.clamp(0.06, 0.94),
    y: y.clamp(0.06, 0.94),
    scale: scale,
  );

  OwnedSticker scaled(double scale) => OwnedSticker(
    id: id,
    playerId: playerId,
    stickerId: stickerId,
    x: x,
    y: y,
    scale: scale,
  );

  OwnedSticker get inBox => OwnedSticker(
    id: id,
    playerId: playerId,
    stickerId: stickerId,
    scale: scale,
  );

  @override
  List<Object?> get props => [id, playerId, stickerId, x, y, scale];
}

/// Stars left after buying [owned].
int starsLeft(int earned, Iterable<OwnedSticker> owned) {
  final prices = {for (final s in stickers) s.id: s.price};
  return earned - owned.fold(0, (sum, o) => sum + (prices[o.stickerId] ?? 0));
}
