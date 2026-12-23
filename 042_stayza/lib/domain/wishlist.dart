import 'package:stayza/core/core.dart';

class Wishlist extends Entity {
  const Wishlist({
    required this.id,
    required this.name,
    this.listingIds = const [],
  });

  @override
  final String id;
  final String name;
  final List<String> listingIds;

  bool contains(String listingId) => listingIds.contains(listingId);

  Wishlist renamed(String name) =>
      Wishlist(id: id, name: name, listingIds: listingIds);

  /// Adds the home at the front, or removes it when already present.
  Wishlist toggled(String listingId) => Wishlist(
    id: id,
    name: name,
    listingIds: contains(listingId)
        ? listingIds.where((id) => id != listingId).toList()
        : [listingId, ...listingIds],
  );

  @override
  List<Object?> get props => [id, name, listingIds];
}
