import 'film.dart';
import 'viewing.dart';

/// Aggregates over a set of diary entries.
class FilmStats {
  FilmStats(List<Viewing> viewings, List<Film> films)
    : _films = {for (final f in films) f.id: f} {
    entries = viewings.where((v) => _films.containsKey(v.filmId)).toList();
  }

  final Map<String, Film> _films;
  late final List<Viewing> entries;

  Film filmOf(Viewing v) => _films[v.filmId]!;

  int get minutes => entries.fold(0, (sum, v) => sum + filmOf(v).minutes);

  double get averageStars => _average(entries);

  static double _average(List<Viewing> list) => list.isEmpty
      ? 0
      : list.fold<double>(0, (sum, v) => sum + v.stars) / list.length;

  Map<T, List<Viewing>> _group<T>(T Function(Viewing) keyOf) {
    final groups = <T, List<Viewing>>{};
    for (final v in entries) {
      groups.putIfAbsent(keyOf(v), () => []).add(v);
    }
    return groups;
  }

  Map<Genre, int> get countByGenre {
    final groups = _group((v) => filmOf(v).genre);
    return {
      for (final genre in Genre.values)
        if (groups[genre] != null) genre: groups[genre]!.length,
    };
  }

  double averageFor(Genre genre) =>
      _average(entries.where((v) => filmOf(v).genre == genre).toList());

  /// Entries per month, January first.
  List<int> get byMonth {
    final months = List.filled(12, 0);
    for (final v in entries) {
      months[v.on.month - 1]++;
    }
    return months;
  }

  /// Entries per half-star step, from 0.5 to 5.
  List<int> get byStars {
    final steps = List.filled(10, 0);
    for (final v in entries) {
      steps[(v.stars * 2).round() - 1]++;
    }
    return steps;
  }

  /// Directors by number of entries, then by average rating.
  List<(String, int, double)> get topDirectors =>
      [
        for (final MapEntry(:key, :value) in _group(
          (v) => filmOf(v).director,
        ).entries)
          (key, value.length, _average(value)),
      ]..sort((a, b) {
        final byCount = b.$2.compareTo(a.$2);
        return byCount != 0 ? byCount : b.$3.compareTo(a.$3);
      });
}

/// Progress towards a yearly number of films.
class YearGoal {
  const YearGoal({
    required this.target,
    required this.watched,
    required this.on,
  });

  final int target;
  final int watched;
  final DateTime on;

  double get progress => target == 0 ? 0 : watched / target;

  int get _daysInYear =>
      DateTime(on.year + 1).difference(DateTime(on.year)).inDays;

  int get _dayOfYear => DateTime(
    on.year,
    on.month,
    on.day + 1,
  ).difference(DateTime(on.year)).inDays;

  /// Films ahead of (positive) or behind (negative) an even pace.
  int get ahead => watched - (target * _dayOfYear / _daysInYear).floor();

  String get summary => watched >= target
      ? 'Goal reached'
      : ahead == 0
      ? 'Right on pace'
      : ahead > 0
      ? '$ahead ahead of pace'
      : '${-ahead} behind pace';
}
