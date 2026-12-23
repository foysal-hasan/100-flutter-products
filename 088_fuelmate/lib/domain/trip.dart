import 'package:fuelmate/core/core.dart';

enum TripPurpose {
  business('Business'),
  commute('Commute'),
  private('Private');

  const TripPurpose(this.label);

  final String label;
}

class Trip extends Entity {
  const Trip({
    required this.id,
    required this.vehicleId,
    required this.date,
    required this.from,
    required this.to,
    required this.startOdometer,
    required this.endOdometer,
    required this.purpose,
    this.notes = '',
  });

  @override
  final String id;
  final String vehicleId;
  final DateTime date;
  final String from;
  final String to;
  final int startOdometer;
  final int endOdometer;
  final TripPurpose purpose;
  final String notes;

  int get km => endOdometer - startOdometer;

  @override
  List<Object?> get props => [
    id,
    vehicleId,
    date,
    from,
    to,
    startOdometer,
    endOdometer,
    purpose,
    notes,
  ];
}

/// Trip whose odometer range overlaps `[start, end)`, or null.
Trip? overlappingTrip(Iterable<Trip> others, int start, int end) => others
    .where((t) => t.startOdometer < end && t.endOdometer > start)
    .firstOrNull;

/// Money owed for business trips at [centsPerKm].
int claimCents(Iterable<Trip> trips, int centsPerKm) => trips
    .where((t) => t.purpose == TripPurpose.business)
    .fold(0, (sum, t) => sum + t.km * centsPerKm);

/// Quotes cells that contain separators, quotes or line breaks.
String csvRow(List<Object> cells) => cells
    .map((cell) {
      final text = '$cell';
      return text.contains(RegExp('[",\n]'))
          ? '"${text.replaceAll('"', '""')}"'
          : text;
    })
    .join(',');

String tripsCsv(Iterable<Trip> trips) => [
  csvRow(['date', 'from', 'to', 'purpose', 'start_km', 'end_km', 'km']),
  for (final t in trips)
    csvRow([
      Fmt.pattern('yyyy-MM-dd', t.date),
      t.from,
      t.to,
      t.purpose.name,
      t.startOdometer,
      t.endOdometer,
      t.km,
    ]),
].join('\n');
