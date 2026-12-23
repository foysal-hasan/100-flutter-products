import 'dart:math' as math;

/// A served airport.
class Airport {
  const Airport(
    this.code,
    this.city,
    this.country,
    this.lat,
    this.lon,
    this.utcOffset,
  );

  final String code;
  final String city;
  final String country;
  final double lat;
  final double lon;

  /// Minutes ahead of UTC. Standard time all year, for simplicity.
  final int utcOffset;

  static const all = [
    Airport('DAC', 'Dhaka', 'Bangladesh', 23.8, 90.4, 360),
    Airport('SIN', 'Singapore', 'Singapore', 1.4, 104.0, 480),
    Airport('DXB', 'Dubai', 'United Arab Emirates', 25.3, 55.4, 240),
    Airport('LHR', 'London', 'United Kingdom', 51.5, -0.5, 0),
    Airport('IST', 'Istanbul', 'Turkey', 41.3, 28.7, 180),
    Airport('NRT', 'Tokyo', 'Japan', 35.8, 140.4, 540),
    Airport('JFK', 'New York', 'United States', 40.6, -73.8, -300),
    Airport('CDG', 'Paris', 'France', 49.0, 2.6, 60),
    Airport('SYD', 'Sydney', 'Australia', -33.9, 151.2, 600),
    Airport('DEL', 'Delhi', 'India', 28.6, 77.1, 330),
  ];

  static Airport of(String code) => all.firstWhere((a) => a.code == code);

  static List<Airport> search(String query) {
    final q = query.trim().toLowerCase();
    return all
        .where(
          (a) => '${a.code} ${a.city} ${a.country}'.toLowerCase().contains(q),
        )
        .toList();
  }

  /// Great-circle distance in kilometres.
  double distanceTo(Airport other) {
    double rad(double degrees) => degrees * math.pi / 180;
    final dLat = rad(other.lat - lat);
    final dLon = rad(other.lon - lon);
    final a =
        math.pow(math.sin(dLat / 2), 2) +
        math.cos(rad(lat)) *
            math.cos(rad(other.lat)) *
            math.pow(math.sin(dLon / 2), 2);
    return 12742 * math.asin(math.sqrt(a));
  }
}
