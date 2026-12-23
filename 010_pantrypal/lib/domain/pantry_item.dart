import 'dart:math' as math;

import 'package:pantrypal/core/core.dart' show DateOnly, Entity, Equatable;

enum Freshness { expired, soon, fresh }

enum FoodGroup {
  dairy('Dairy and eggs'),
  meat('Meat and fish'),
  produce('Fruit and veg'),
  bakery('Bakery'),
  dryGoods('Dry goods'),
  tins('Tins and jars'),
  frozen('Frozen'),
  spices('Herbs and spices'),
  drinks('Drinks'),
  household('Household');

  const FoodGroup(this.label);

  final String label;
}

/// Units bought together, with their own date.
class Batch extends Equatable {
  const Batch({
    required this.id,
    required this.quantity,
    required this.expiresOn,
    required this.addedOn,
    this.openedOn,
  });

  final String id;
  final int quantity;

  /// Printed date.
  final DateTime expiresOn;
  final DateTime addedOn;
  final DateTime? openedOn;

  Batch copyWith({int? quantity, DateTime? expiresOn, DateTime? openedOn}) =>
      Batch(
        id: id,
        quantity: quantity ?? this.quantity,
        expiresOn: expiresOn ?? this.expiresOn,
        addedOn: addedOn,
        openedOn: openedOn ?? this.openedOn,
      );

  @override
  List<Object?> get props => [id, quantity, expiresOn, addedOn, openedOn];
}

class PantryItem extends Entity {
  const PantryItem({
    required this.id,
    required this.name,
    required this.group,
    required this.art,
    required this.spotId,
    required this.unit,
    required this.minimum,
    required this.target,
    required this.shelfDays,
    required this.price,
    required this.batches,
    this.openDays,
    this.note = '',
  });

  @override
  final String id;
  final String name;
  final FoodGroup group;

  /// Illustration key.
  final String art;
  final String spotId;
  final String unit;

  /// At or below this the item joins the shopping list.
  final int minimum;

  /// Stock to buy up to.
  final int target;

  /// Usual life of a new batch.
  final int shelfDays;

  /// Life once opened, null when opening does not matter.
  final int? openDays;

  /// Cents per unit.
  final int price;
  final List<Batch> batches;
  final String note;

  int get quantity => batches.fold(0, (sum, b) => sum + b.quantity);
  int get value => quantity * price;
  bool get isLow => quantity <= minimum;

  /// Amount to buy to reach the target, at least one.
  int get restockAmount => math.max(1, target - quantity);

  /// The printed date, or earlier once the package is open.
  DateTime expiryOf(Batch batch) {
    final opened = batch.openedOn;
    if (opened == null || openDays == null) return batch.expiresOn;
    final end = DateTime(opened.year, opened.month, opened.day + openDays!);
    return end.isBefore(batch.expiresOn) ? end : batch.expiresOn;
  }

  /// Batches in the order they should be used.
  List<Batch> get byExpiry =>
      [...batches]..sort((a, b) => expiryOf(a).compareTo(expiryOf(b)));

  DateTime? get nextExpiry => batches.isEmpty ? null : expiryOf(byExpiry.first);

  Freshness? freshness(DateTime now, int soonDays) {
    final next = nextExpiry;
    return next == null ? null : freshnessOf(next, now, soonDays);
  }

  /// Takes [amount] units, oldest first. Never goes below zero.
  PantryItem use(int amount) {
    var left = amount;
    final next = <Batch>[];
    for (final batch in byExpiry) {
      final taken = math.min(left, batch.quantity);
      left -= taken;
      if (batch.quantity > taken) {
        next.add(batch.copyWith(quantity: batch.quantity - taken));
      }
    }
    return copyWith(batches: next);
  }

  /// Takes [amount] units out of one batch.
  PantryItem takeFrom(String batchId, int amount) => copyWith(
    batches: [
      for (final b in batches)
        if (b.id != batchId)
          b
        else if (b.quantity > amount)
          b.copyWith(quantity: b.quantity - amount),
    ],
  );

  /// Adds a batch, merging with a sealed one that has the same date.
  PantryItem add(Batch batch) {
    if (batch.quantity <= 0) return this;
    final index = batches.indexWhere(
      (b) => b.openedOn == null && b.expiresOn.isSameDay(batch.expiresOn),
    );
    return copyWith(
      batches: index < 0
          ? [...batches, batch]
          : ([...batches]
              ..[index] = batches[index].copyWith(
                quantity: batches[index].quantity + batch.quantity,
              )),
    );
  }

  /// Marks one unit of a batch as open, splitting the batch when it has more.
  PantryItem open(String batchId, DateTime day, String Function() newId) {
    final batch = batches.firstWhere((b) => b.id == batchId);
    if (batch.openedOn != null) return this;
    final opened = Batch(
      id: batch.quantity == 1 ? batch.id : newId(),
      quantity: 1,
      expiresOn: batch.expiresOn,
      addedOn: batch.addedOn,
      openedOn: day.dateOnly,
    );
    return copyWith(
      batches: [
        for (final b in batches)
          if (b.id != batchId)
            b
          else if (b.quantity > 1)
            b.copyWith(quantity: b.quantity - 1),
        opened,
      ],
    );
  }

  PantryItem setExpiry(String batchId, DateTime date) => copyWith(
    batches: [
      for (final b in batches)
        b.id == batchId ? b.copyWith(expiresOn: date.dateOnly) : b,
    ],
  );

  PantryItem copyWith({String? spotId, int? price, List<Batch>? batches}) =>
      PantryItem(
        id: id,
        name: name,
        group: group,
        art: art,
        spotId: spotId ?? this.spotId,
        unit: unit,
        minimum: minimum,
        target: target,
        shelfDays: shelfDays,
        openDays: openDays,
        price: price ?? this.price,
        batches: batches ?? this.batches,
        note: note,
      );

  @override
  List<Object?> get props => [
    id,
    name,
    group,
    art,
    spotId,
    unit,
    minimum,
    target,
    shelfDays,
    openDays,
    price,
    batches,
    note,
  ];
}

/// Whole calendar days until [date]; negative once it has passed.
int daysUntil(DateTime date, DateTime now) => DateTime.utc(
  date.year,
  date.month,
  date.day,
).difference(DateTime.utc(now.year, now.month, now.day)).inDays;

/// Food is still good on its last day.
Freshness freshnessOf(DateTime expiry, DateTime now, int soonDays) =>
    switch (daysUntil(expiry, now)) {
      < 0 => Freshness.expired,
      final days when days <= soonDays => Freshness.soon,
      _ => Freshness.fresh,
    };
