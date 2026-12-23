import 'box_office.dart';

/// Totals of the films watched in one calendar year.
class FilmYear {
  FilmYear(BoxOffice office, this.year, DateTime now)
    : _office = office,
      visits = office
          .watched(now)
          .where((t) => t.startsAt.year == year)
          .toList();

  final BoxOffice _office;
  final int year;
  final List<Ticket> visits;

  int get films => {for (final t in visits) t.movieId}.length;
  int get minutes => visits.fold(0, (sum, t) => sum + t.minutes);
  int get spentCents => visits.fold(0, (sum, t) => sum + t.totalCents);

  /// Visits per month, January first.
  List<int> get perMonth => [
    for (var month = 1; month <= 12; month++)
      visits.where((t) => t.startsAt.month == month).length,
  ];

  /// Genres by number of visits, most watched first.
  List<MapEntry<String, int>> get genres =>
      _count((t) => _office.movie(t.movieId)?.genre);

  String? get favouriteCinemaId => _count((t) => t.cinemaId).firstOrNull?.key;

  List<MapEntry<String, int>> _count(String? Function(Ticket ticket) keyOf) {
    final counts = <String, int>{};
    for (final ticket in visits) {
      final key = keyOf(ticket);
      if (key != null) counts.update(key, (n) => n + 1, ifAbsent: () => 1);
    }
    return counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
  }
}
