import 'dart:math' as math;

import 'package:parkspot/core/core.dart';

import 'vehicle.dart';

enum Amenity {
  covered('Covered'),
  charging('EV charging'),
  accessible('Step-free'),
  cctv('CCTV'),
  lift('Lift'),
  toilets('Toilets'),
  staffed('Staffed');

  const Amenity(this.label);

  final String label;
}

/// A car park with one or more identical levels of 24 bays.
class ParkingLot extends Entity {
  const ParkingLot({
    required this.id,
    required this.name,
    required this.address,
    required this.hourlyCents,
    required this.dailyCapCents,
    required this.monthlyPassCents,
    required this.levels,
    required this.occupied,
    required this.evBays,
    required this.accessibleBays,
    required this.x,
    required this.y,
    required this.opensAt,
    required this.closesAt,
    required this.amenities,
    required this.busyByHour,
    this.maxHeightCm = 210,
  });

  static const baysPerLevel = 24;

  @override
  final String id;
  final String name;
  final String address;
  final int hourlyCents;
  final int dailyCapCents;
  final int monthlyPassCents;
  final int levels;

  /// Bays taken by other drivers.
  final Set<int> occupied;
  final Set<int> evBays;
  final Set<int> accessibleBays;

  /// Metres on the city plan.
  final double x;
  final double y;

  /// Minutes after midnight. Equal values mean open around the clock.
  final int opensAt;
  final int closesAt;
  final List<Amenity> amenities;

  /// Typical share of taken bays for each hour, 0 to 100.
  final List<int> busyByHour;
  final int maxHeightCm;

  int get bayCount => levels * baysPerLevel;
  int get freeCount => bayCount - occupied.length;
  bool get isAlwaysOpen => opensAt == closesAt;

  bool isOpenAt(DateTime at) {
    if (isAlwaysOpen) return true;
    final minute = at.hour * 60 + at.minute;
    return opensAt < closesAt
        ? minute >= opensAt && minute <= closesAt
        : minute >= opensAt || minute <= closesAt;
  }

  double distanceFrom(double px, double py) =>
      math.sqrt(math.pow(x - px, 2) + math.pow(y - py, 2));

  /// Why [vehicle] may not use [bay], or null when it may.
  String? bayRestriction(int bay, Vehicle vehicle) {
    if (evBays.contains(bay) && !vehicle.isElectric) {
      return 'Bay ${bayLabel(bay)} is for charging electric vehicles.';
    }
    if (accessibleBays.contains(bay) && !vehicle.hasBadge) {
      return 'Bay ${bayLabel(bay)} needs an accessibility badge.';
    }
    return null;
  }

  /// First free bay [vehicle] may use, charging bays first for electric cars.
  int? suggestBay(Vehicle vehicle, {Set<int> alsoTaken = const {}}) {
    final free = [
      for (var bay = 0; bay < bayCount; bay++)
        if (!occupied.contains(bay) &&
            !alsoTaken.contains(bay) &&
            bayRestriction(bay, vehicle) == null)
          bay,
    ];
    if (free.isEmpty) return null;
    int rank(int bay) => evBays.contains(bay) && vehicle.isElectric
        ? 0
        : accessibleBays.contains(bay) && vehicle.hasBadge
        ? 1
        : 2;
    return free.reduce((a, b) => rank(b) < rank(a) ? b : a);
  }

  /// `B3` on the ground level, `L2-B3` above it.
  static String bayLabel(int bay) {
    final level = bay ~/ baysPerLevel;
    final spot = bay % baysPerLevel;
    final row = '${String.fromCharCode(65 + spot ~/ 6)}${spot % 6 + 1}';
    return level == 0 ? row : 'L${level + 1}-$row';
  }

  @override
  List<Object?> get props => [
    id,
    name,
    address,
    hourlyCents,
    dailyCapCents,
    monthlyPassCents,
    levels,
    occupied,
    evBays,
    accessibleBays,
    x,
    y,
    opensAt,
    closesAt,
    amenities,
    busyByHour,
    maxHeightCm,
  ];
}

class Review extends Entity {
  const Review({
    required this.id,
    required this.lotId,
    required this.author,
    required this.rating,
    required this.text,
    required this.at,
  });

  @override
  final String id;
  final String lotId;
  final String author;
  final int rating;
  final String text;
  final DateTime at;

  @override
  List<Object?> get props => [id, lotId, author, rating, text, at];
}

/// Mean rating, or null without reviews.
double? averageRating(Iterable<Review> reviews) => reviews.isEmpty
    ? null
    : reviews.fold(0, (sum, r) => sum + r.rating) / reviews.length;
