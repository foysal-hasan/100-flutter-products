import 'package:propertypro/core/core.dart';

enum PropertyType {
  house('House', Icons.house_rounded),
  apartment('Apartment', Icons.apartment_rounded),
  townhouse('Townhouse', Icons.holiday_village_rounded),
  loft('Loft', Icons.warehouse_rounded);

  const PropertyType(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// Districts the agency covers.
const areas = [
  'Ashford Hill',
  'Quayside',
  'Old Mill',
  'Meadow Vale',
  'Lakeside',
];

/// Amenities a listing can have and a search can require.
const features = [
  'Garden',
  'Balcony',
  'Parking',
  'Heat pump',
  'Solar panels',
  'Lift',
  'Home office',
  'Fireplace',
  'Pets welcome',
];

enum ListingStatus {
  active('For sale', Color(0xFF15803D)),
  underOffer('Under offer', Color(0xFFB45309)),
  sold('Sold', Color(0xFF64748B)),
  draft('Draft', Color(0xFF7C3AED));

  const ListingStatus(this.label, this.color);

  final String label;
  final Color color;
}

class PricePoint extends Equatable {
  const PricePoint(this.at, this.price);

  final DateTime at;
  final int price;

  @override
  List<Object?> get props => [at, price];
}

/// A change made by the agency.
class ListingEvent extends Equatable {
  const ListingEvent(this.at, this.actor, this.text);

  final DateTime at;
  final String actor;
  final String text;

  @override
  List<Object?> get props => [at, actor, text];
}

/// A home on the market. Prices are whole dollars.
class Property extends Entity {
  const Property({
    required this.id,
    required this.title,
    required this.area,
    required this.type,
    required this.beds,
    required this.baths,
    required this.sqft,
    required this.year,
    required this.description,
    required this.features,
    required this.agentId,
    required this.prices,
    this.monthlyFee = 0,
    this.status = ListingStatus.active,
    this.x = 0.5,
    this.y = 0.5,
    this.views = 0,
    this.events = const [],
  });

  @override
  final String id;
  final String title;
  final String area;
  final PropertyType type;
  final int beds;
  final int baths;
  final int sqft;
  final int year;
  final String description;
  final List<String> features;
  final String agentId;

  /// Asking prices, oldest first; never empty.
  final List<PricePoint> prices;

  /// Building or community fee.
  final int monthlyFee;
  final ListingStatus status;

  /// Position on the area map, from 0 to 1.
  final double x;
  final double y;
  final int views;
  final List<ListingEvent> events;

  int get price => prices.last.price;
  DateTime get listedAt => prices.first.at;
  double get pricePerSqft => sqft == 0 ? 0 : price / sqft;
  bool get isPublic => status != ListingStatus.draft;
  bool get isActive => status == ListingStatus.active;

  /// Dollars off since the last price; 0 when it rose or never changed.
  int get lastDrop {
    if (prices.length < 2) return 0;
    final drop = prices[prices.length - 2].price - price;
    return drop > 0 ? drop : 0;
  }

  int daysListed(DateTime now) => now.difference(listedAt).inDays;

  Property copyWith({
    String? title,
    String? area,
    PropertyType? type,
    int? beds,
    int? baths,
    int? sqft,
    int? year,
    String? description,
    List<String>? features,
    String? agentId,
    List<PricePoint>? prices,
    int? monthlyFee,
    ListingStatus? status,
    List<ListingEvent>? events,
  }) => Property(
    id: id,
    title: title ?? this.title,
    area: area ?? this.area,
    type: type ?? this.type,
    beds: beds ?? this.beds,
    baths: baths ?? this.baths,
    sqft: sqft ?? this.sqft,
    year: year ?? this.year,
    description: description ?? this.description,
    features: features ?? this.features,
    agentId: agentId ?? this.agentId,
    prices: prices ?? this.prices,
    monthlyFee: monthlyFee ?? this.monthlyFee,
    status: status ?? this.status,
    x: x,
    y: y,
    views: views,
    events: events ?? this.events,
  );

  Property logged(DateTime at, String actor, String text) =>
      copyWith(events: [...events, ListingEvent(at, actor, text)]);

  Property reprice(int next, String actor, DateTime now) => next == price
      ? this
      : copyWith(prices: [...prices, PricePoint(now, next)]).logged(
          now,
          actor,
          '${next < price ? 'reduced' : 'raised'} the price from '
          '${dollars(price)} to ${dollars(next)}',
        );

  Property changeStatus(ListingStatus next, String actor, DateTime now) =>
      next == status
      ? this
      : copyWith(
          status: next,
        ).logged(now, actor, 'set the listing to ${next.label.toLowerCase()}');

  @override
  List<Object?> get props => [
    id,
    title,
    area,
    type,
    beds,
    baths,
    sqft,
    year,
    description,
    features,
    agentId,
    prices,
    monthlyFee,
    status,
    x,
    y,
    views,
    events,
  ];
}

class Agent extends Entity {
  const Agent({
    required this.id,
    required this.name,
    required this.phone,
    required this.bio,
    required this.sales,
    required this.since,
  });

  @override
  final String id;
  final String name;
  final String phone;
  final String bio;
  final int sales;
  final int since;

  @override
  List<Object?> get props => [id, name, phone, bio, sales, since];
}

/// A saved home with the buyer's private notes. [id] is the property id.
class SavedHome extends Entity {
  const SavedHome({required this.id, required this.savedAt, this.note = ''});

  @override
  final String id;
  final DateTime savedAt;
  final String note;

  @override
  List<Object?> get props => [id, savedAt, note];
}

/// `$865,000`
String dollars(num value) => Fmt.money(value, decimals: 0);

/// `$865K` or `$1.24M`
String shortPrice(int value) => value >= 1000000
    ? '\$${(value / 1000000).toStringAsFixed(2)}M'
    : '\$${(value / 1000).round()}K';
