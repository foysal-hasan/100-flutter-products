import 'package:solemate/core/core.dart';

/// A wishlisted product, identified by the product id. Remembers the price at
/// the time of saving, so later markdowns can be announced.
class SavedItem extends Entity {
  const SavedItem(this.id, {this.priceWhenSaved});

  @override
  final String id;
  final double? priceWhenSaved;

  @override
  List<Object?> get props => [id, priceWhenSaved];
}

/// A request to be told when a drop opens, identified by the drop id.
class DropReminder extends Entity {
  const DropReminder(this.id);

  @override
  final String id;

  @override
  List<Object?> get props => [id];
}
