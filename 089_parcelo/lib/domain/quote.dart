import 'dart:math' as math;

import 'package:parcelo/core/core.dart';

import 'carrier.dart';
import 'town.dart';

/// Weight in grams and sides in centimetres.
class ParcelSize extends Equatable {
  const ParcelSize({
    required this.grams,
    required this.length,
    required this.width,
    required this.height,
  });

  static const maxGrams = 30000;
  static const maxLength = 120;

  /// Longest side plus the distance around the other two.
  static const maxGirth = 300;

  final int grams;
  final int length;
  final int width;
  final int height;

  List<int> get _sides => [length, width, height]..sort();

  int get girth => _sides[2] + 2 * (_sides[0] + _sides[1]);

  /// Bulky parcels are billed by volume, at 5000 cubic cm per kilogram.
  int get volumetricGrams => (length * width * height / 5).ceil();

  /// The larger of real and volumetric weight, rounded up to half a kilogram.
  int get billedGrams => (math.max(grams, volumetricGrams) / 500).ceil() * 500;

  bool get isBilledByVolume => volumetricGrams > grams;

  /// Why no carrier takes this parcel, or null when it is fine.
  String? get problem {
    if (grams > maxGrams) return 'Parcels can weigh at most 30 kg.';
    if (_sides[2] > maxLength) return 'The longest side can be 120 cm.';
    if (girth > maxGirth) {
      return 'Length plus girth is $girth cm. The limit is $maxGirth cm.';
    }
    return null;
  }

  @override
  List<Object?> get props => [grams, length, width, height];
}

/// A product a carrier sells.
enum PostService {
  economy('Economy', Carrier.kestrel, 390, 110, 5),
  standard('Standard', Carrier.roadrunner, 520, 145, 3),
  express('Express', Carrier.swiftline, 890, 230, 1);

  const PostService(
    this.label,
    this.carrier,
    this.baseCents,
    this.centsPerKg,
    this.workingDays,
  );

  final String label;
  final Carrier carrier;
  final int baseCents;
  final int centsPerKg;
  final int workingDays;
}

class Quote {
  const Quote({
    required this.service,
    required this.cents,
    required this.arrives,
  });

  final PostService service;
  final int cents;
  final DateTime arrives;
}

/// Prices for every service, cheapest first. Remote towns take a day longer.
/// Insurance adds one percent of the declared value above 50.00.
List<Quote> quotesFor({
  required ParcelSize size,
  required Town from,
  required Town to,
  required int valueCents,
  required DateTime now,
}) {
  final zone = zoneBetween(from, to);
  final insurance = (math.max(0, valueCents - 5000) / 100).round();
  return [
    for (final service in PostService.values)
      Quote(
        service: service,
        cents:
            service.baseCents +
            (service.centsPerKg * size.billedGrams / 1000 * zone.factor)
                .round() +
            insurance,
        arrives: addWorkingDays(
          now,
          service.workingDays + (zone == Zone.remote ? 1 : 0),
        ),
      ),
  ]..sort((a, b) => a.cents.compareTo(b.cents));
}

/// Skips Saturdays and Sundays.
DateTime addWorkingDays(DateTime from, int days) {
  var date = from.dateOnly;
  for (var left = days; left > 0;) {
    date = DateTime(date.year, date.month, date.day + 1);
    if (date.weekday <= DateTime.friday) left--;
  }
  return date;
}
