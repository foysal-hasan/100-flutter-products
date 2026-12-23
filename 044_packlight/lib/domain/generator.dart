import 'dart:math' as math;

import 'package:packlight/core/core.dart';

import 'gear.dart';
import 'trip.dart';

/// Answers that shape a generated list.
class TripPlan extends Equatable {
  const TripPlan({
    required this.type,
    required this.nights,
    required this.low,
    required this.high,
    this.laundryEvery = 7,
    this.expectsRain = false,
    this.activities = const {},
  });

  static const allActivities = ['Swimming', 'Running', 'Dinner out', 'Working'];

  final String type;
  final int nights;
  final int low;
  final int high;

  /// Days one set of clothes must last before a wash.
  final int laundryEvery;
  final bool expectsRain;
  final Set<String> activities;

  /// Sets of everyday clothes: one per day plus a spare, or until laundry.
  int get sets => math.min(nights, laundryEvery) + 1;

  @override
  List<Object?> get props => [
    type, nights, low, high, laundryEvery, expectsRain, activities, //
  ];
}

typedef _Idea = ({
  String name,
  ItemCategory category,
  int grams,
  int quantity,
  int ml,
  Restriction rule,
  bool lastMinute,
});

_Idea _idea(
  String name,
  ItemCategory category,
  int grams, {
  int quantity = 1,
  int ml = 0,
  Restriction rule = Restriction.none,
  bool lastMinute = false,
}) => (
  name: name,
  category: category,
  grams: grams,
  quantity: quantity,
  ml: ml,
  rule: rule,
  lastMinute: lastMinute,
);

List<_Idea> _ideas(TripPlan p) {
  const clothing = ItemCategory.clothing;
  const gear = ItemCategory.gear;
  const cabin = Restriction.cabinOnly;
  final isActive = p.type == 'Hiking' || p.activities.contains('Running');
  return [
    _idea('Passport', ItemCategory.documents, 45, rule: cabin),
    _idea('Wallet and cards', ItemCategory.documents, 130, rule: cabin),
    _idea('Medication', ItemCategory.health, 80, rule: cabin),
    _idea('Toothbrush', ItemCategory.toiletries, 25, lastMinute: true),
    _idea('Toothpaste', ItemCategory.toiletries, 95, ml: 75, lastMinute: true),
    _idea('Shampoo', ItemCategory.toiletries, 110, ml: 100),
    _idea('Deodorant', ItemCategory.toiletries, 70, ml: 50),
    _idea('Phone charger', ItemCategory.tech, 90, lastMinute: true),
    _idea('Power bank', ItemCategory.tech, 230, rule: cabin),
    _idea('Underwear', clothing, 60, quantity: p.sets),
    _idea('Socks', clothing, 50, quantity: p.sets),
    _idea('Sleepwear', clothing, 220),
    if (p.high >= 15) _idea('T-shirts', clothing, 150, quantity: p.sets),
    if (p.low < 15)
      _idea('Long sleeves', clothing, 210, quantity: (p.sets / 2).ceil()),
    _idea(
      p.high >= 24 ? 'Shorts' : 'Trousers',
      clothing,
      p.high >= 24 ? 240 : 480,
      quantity: (p.sets / 3).ceil(),
    ),
    if (p.low < 12) _idea('Fleece', clothing, 380),
    if (p.low < 3) ...[
      _idea('Down jacket', clothing, 520),
      _idea('Gloves and hat', clothing, 160),
      _idea('Thermal layers', clothing, 230, quantity: 2),
    ],
    if (p.expectsRain || p.type == 'Hiking') _idea('Rain shell', clothing, 330),
    if (p.type == 'Beach' || p.activities.contains('Swimming')) ...[
      _idea('Swimwear', clothing, 150, quantity: p.nights > 3 ? 2 : 1),
      _idea('Quick-dry towel', gear, 210),
    ],
    if (p.type == 'Beach' || p.high >= 26) ...[
      _idea('Sunscreen', ItemCategory.toiletries, 220, ml: 200),
      _idea('Sunglasses', gear, 60),
    ],
    if (p.type == 'Beach') _idea('Sandals', clothing, 420),
    if (p.type == 'City break') _idea('Day bag', gear, 310),
    if (p.type == 'City break') _idea('Walking shoes', clothing, 640),
    if (p.type == 'Business') ...[
      _idea('Blazer', clothing, 850),
      _idea('Dress shirts', clothing, 240, quantity: math.min(p.nights, 4)),
      _idea('Leather shoes', clothing, 980),
    ],
    if (p.type == 'Business' || p.activities.contains('Working'))
      _idea('Laptop and charger', ItemCategory.tech, 1550, rule: cabin),
    if (p.type == 'Hiking') ...[
      _idea('Trail boots', clothing, 1150),
      _idea('Head torch', gear, 95),
      _idea('First aid kit', ItemCategory.health, 260),
      _idea('Pocket knife', gear, 90, rule: Restriction.holdOnly),
      _idea('Water bottle', gear, 180),
    ],
    if (p.type == 'Winter') ...[
      _idea('Snow boots', clothing, 1600),
      _idea('Goggles', gear, 190),
      _idea('Lip balm', ItemCategory.health, 15),
    ],
    if (p.activities.contains('Running')) _idea('Running shoes', clothing, 560),
    if (isActive) _idea('Sports kit', clothing, 340, quantity: 2),
    if (p.activities.contains('Dinner out'))
      _idea('Smart outfit', clothing, 620),
  ];
}

/// A list for [plan], spread over [luggage]. Weights come from [closet] when
/// the thing is owned. Dead weight from earlier [trips] is left out.
List<PackItem> generateItems(
  TripPlan plan, {
  required List<Luggage> luggage,
  List<Gear> closet = const [],
  List<Trip> trips = const [],
}) => [
  for (final (i, idea) in _ideas(plan).indexed)
    if (!_isDropped(idea, trips)) _toItem(i, idea, luggage, closet),
];

/// Names the generator would suggest but leaves out as never used.
List<String> skippedItems(TripPlan plan, List<Trip> trips) => [
  for (final idea in _ideas(plan))
    if (_isDropped(idea, trips)) idea.name,
];

/// Documents and medicine are carried for the day they are needed, so they are
/// never dropped for lack of use.
bool _isDropped(_Idea idea, List<Trip> trips) =>
    idea.category != ItemCategory.documents &&
    idea.category != ItemCategory.health &&
    UsageRecord.of(idea.name, trips).isDeadWeight;

PackItem _toItem(
  int index,
  _Idea idea,
  List<Luggage> luggage,
  List<Gear> closet,
) {
  final owned = closet
      .where((g) => g.name.toLowerCase() == idea.name.toLowerCase())
      .firstOrNull;
  final item = PackItem(
    id: 'g$index',
    name: idea.name,
    category: idea.category,
    grams: owned?.grams ?? idea.grams,
    quantity: idea.quantity,
    isLastMinute: idea.lastMinute,
    millilitres: owned?.millilitres ?? idea.ml,
    restriction: owned?.restriction ?? idea.rule,
    gearId: owned?.id,
  );
  return item.copyWith(luggageId: bestBag(item, luggage)?.id);
}

/// The bag an item belongs in: valuables and small things in the cabin, clothes
/// and big liquids in the hold when there is one.
Luggage? bestBag(PackItem item, List<Luggage> luggage) {
  if (luggage.isEmpty) return null;
  final cabin = luggage.where((l) => l.kind.isCabin).firstOrNull;
  final hold = luggage.where((l) => !l.kind.isCabin).firstOrNull;
  final prefersCabin =
      item.restriction == Restriction.cabinOnly ||
      item.category == ItemCategory.documents ||
      item.category == ItemCategory.tech ||
      item.category == ItemCategory.health;
  if (item.restriction == Restriction.holdOnly) return hold ?? cabin;
  return prefersCabin ? cabin ?? hold : hold ?? cabin;
}
