import 'package:solemate/core/core.dart';

import '../domain/bookmark.dart';
import '../domain/drop.dart';
import '../domain/fit_profile.dart';
import '../domain/review.dart';
import '../domain/shoe_size.dart';
import '../domain/size_alert.dart';
import '../domain/sneaker.dart';

DateTime? _date(Object? value) =>
    value == null ? null : DateTime.parse(value as String);

Sneaker sneakerFromJson(Json json) => Sneaker(
  id: json['id'] as String,
  name: json['name'] as String,
  brand: json['brand'] as String,
  category: json['category'] as String,
  colorway: json['colorway'] as String,
  price: (json['price'] as num).toDouble(),
  previousPrice: (json['previousPrice'] as num?)?.toDouble(),
  reducedAt: _date(json['reducedAt']),
  colorValue: (json['color'] as num).toInt(),
  accentValue: (json['accent'] as num).toInt(),
  stock: (json['stock'] as Json).map(
    (size, quantity) => MapEntry(int.parse(size), (quantity as num).toInt()),
  ),
  restocks: [
    for (final item in (json['restocks'] as List<dynamic>).cast<Json>())
      Restock(
        size: (item['size'] as num).toInt(),
        at: DateTime.parse(item['at'] as String),
        quantity: (item['quantity'] as num).toInt(),
      ),
  ],
  description: json['description'] as String,
  fit: ShoeFit.values.byName(json['fit'] as String),
  weightGrams: (json['weightGrams'] as num).toInt(),
  dropMm: (json['dropMm'] as num).toInt(),
  materials: json['materials'] as String,
  isDropOnly: json['dropOnly'] as bool,
);

Json sneakerToJson(Sneaker shoe) => {
  'id': shoe.id,
  'name': shoe.name,
  'brand': shoe.brand,
  'category': shoe.category,
  'colorway': shoe.colorway,
  'price': shoe.price,
  'previousPrice': shoe.previousPrice,
  'reducedAt': shoe.reducedAt?.toIso8601String(),
  'color': shoe.colorValue,
  'accent': shoe.accentValue,
  'stock': shoe.stock.map((size, quantity) => MapEntry('$size', quantity)),
  'restocks': [
    for (final item in shoe.restocks)
      {
        'size': item.size,
        'at': item.at.toIso8601String(),
        'quantity': item.quantity,
      },
  ],
  'description': shoe.description,
  'fit': shoe.fit.name,
  'weightGrams': shoe.weightGrams,
  'dropMm': shoe.dropMm,
  'materials': shoe.materials,
  'dropOnly': shoe.isDropOnly,
};

Drop dropFromJson(Json json) => Drop(
  id: json['id'] as String,
  sneakerId: json['sneakerId'] as String,
  kind: DropKind.values.byName(json['kind'] as String),
  opensAt: DateTime.parse(json['opensAt'] as String),
  closesAt: DateTime.parse(json['closesAt'] as String),
  pairs: (json['pairs'] as num).toInt(),
  winRate: (json['winRate'] as num).toInt(),
  story: json['story'] as String,
);

Json dropToJson(Drop drop) => {
  'id': drop.id,
  'sneakerId': drop.sneakerId,
  'kind': drop.kind.name,
  'opensAt': drop.opensAt.toIso8601String(),
  'closesAt': drop.closesAt.toIso8601String(),
  'pairs': drop.pairs,
  'winRate': drop.winRate,
  'story': drop.story,
};

DropEntry dropEntryFromJson(Json json) => DropEntry(
  id: json['id'] as String,
  size: (json['size'] as num).toInt(),
  enteredAt: DateTime.parse(json['enteredAt'] as String),
  ticket: (json['ticket'] as num).toInt(),
  isPurchased: json['purchased'] as bool,
);

Json dropEntryToJson(DropEntry entry) => {
  'id': entry.id,
  'size': entry.size,
  'enteredAt': entry.enteredAt.toIso8601String(),
  'ticket': entry.ticket,
  'purchased': entry.isPurchased,
};

SizeAlert sizeAlertFromJson(Json json) => SizeAlert(
  sneakerId: json['sneakerId'] as String,
  size: (json['size'] as num).toInt(),
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Json sizeAlertToJson(SizeAlert alert) => {
  'id': alert.id,
  'sneakerId': alert.sneakerId,
  'size': alert.size,
  'createdAt': alert.createdAt.toIso8601String(),
};

SavedItem savedItemFromJson(Json json) => SavedItem(
  json['id'] as String,
  priceWhenSaved: (json['priceWhenSaved'] as num?)?.toDouble(),
);

Json savedItemToJson(SavedItem item) => {
  'id': item.id,
  'priceWhenSaved': item.priceWhenSaved,
};

FitProfile fitProfileFromJson(Json json) => FitProfile(
  id: json['id'] as String,
  footLengthCm: (json['footLengthCm'] as num).toDouble(),
  width: FootWidth.values.byName(json['width'] as String),
);

Json fitProfileToJson(FitProfile profile) => {
  'id': profile.id,
  'footLengthCm': profile.footLengthCm,
  'width': profile.width.name,
};

Review reviewFromJson(Json json) => Review(
  id: json['id'] as String,
  sneakerId: json['sneakerId'] as String,
  authorId: json['authorId'] as String,
  author: json['author'] as String,
  rating: (json['rating'] as num).toInt(),
  body: json['body'] as String,
  fit: ShoeFit.values.byName(json['fit'] as String),
  size: (json['size'] as num).toInt(),
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Json reviewToJson(Review review) => {
  'id': review.id,
  'sneakerId': review.sneakerId,
  'authorId': review.authorId,
  'author': review.author,
  'rating': review.rating,
  'body': review.body,
  'fit': review.fit.name,
  'size': review.size,
  'createdAt': review.createdAt.toIso8601String(),
};
