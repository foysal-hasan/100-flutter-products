import 'package:stayza/core/core.dart';

import 'cancellation.dart';
import 'date_span.dart';

export 'cancellation.dart';
export 'date_span.dart';

class Listing extends Entity {
  const Listing({
    required this.id,
    required this.title,
    required this.city,
    required this.type,
    required this.host,
    required this.nightly,
    required this.cleaningFee,
    required this.guests,
    required this.bedrooms,
    required this.amenities,
    required this.color,
    this.country = '',
    this.beds = 1,
    this.baths = 1,
    this.about = '',
    this.neighbourhood = '',
    this.address = '',
    this.policy = CancelPolicy.flexible,
    this.minNights = 1,
    this.checkInHour = 15,
    this.checkOutHour = 11,
    this.petsAllowed = false,
    this.blocked = const [],
  });

  @override
  final String id;
  final String title;
  final String city;
  final String country;
  final String type;
  final String host;
  final double nightly;
  final double cleaningFee;

  /// Most adults and children allowed.
  final int guests;
  final int bedrooms;
  final int beds;
  final int baths;
  final List<String> amenities;
  final int color;
  final String about;
  final String neighbourhood;

  /// Shared with guests once a stay is booked.
  final String address;
  final CancelPolicy policy;
  final int minNights;
  final int checkInHour;
  final int checkOutHour;
  final bool petsAllowed;

  /// Dates taken by other guests or kept free by the host.
  final List<DateSpan> blocked;

  String get place => country.isEmpty ? city : '$city, $country';

  @override
  List<Object?> get props => [
    id, title, city, country, type, host, nightly, cleaningFee, //
    guests, bedrooms, beds, baths, amenities, color, about, neighbourhood,
    address, policy, minNights, checkInHour, checkOutHour, petsAllowed, blocked,
  ];
}
