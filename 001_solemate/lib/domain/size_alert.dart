import 'package:solemate/core/core.dart';

import 'sneaker.dart';

/// Watches one sold-out size of one sneaker.
class SizeAlert extends Entity {
  const SizeAlert({
    required this.sneakerId,
    required this.size,
    required this.createdAt,
  });

  static String idFor(String sneakerId, int size) => '$sneakerId-$size';

  final String sneakerId;
  final int size;
  final DateTime createdAt;

  @override
  String get id => idFor(sneakerId, size);

  bool isReady(Sneaker shoe, DateTime now) => shoe.availableAt(size, now) > 0;

  /// When the watched size arrived, when known.
  DateTime? restockedAt(Sneaker shoe, DateTime now) {
    final arrivals =
        shoe.restocks
            .where((r) => r.size == size && !r.at.isAfter(now))
            .map((r) => r.at)
            .toList()
          ..sort();
    return arrivals.lastOrNull;
  }

  @override
  List<Object?> get props => [sneakerId, size, createdAt];
}
