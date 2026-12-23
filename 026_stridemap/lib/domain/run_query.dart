import 'package:stridemap/core/core.dart';

import 'run.dart';

enum RunSort {
  newest('Newest first'),
  longest('Longest'),
  fastest('Fastest pace'),
  hardest('Highest effort');

  const RunSort(this.label);

  final String label;
}

/// Search, filters and ordering of the activity list.
class RunQuery extends Equatable {
  const RunQuery({
    this.text = '',
    this.type,
    this.shoeId,
    this.minKm = 0,
    this.sort = RunSort.newest,
  });

  final String text;
  final RunType? type;
  final String? shoeId;
  final double minKm;
  final RunSort sort;

  int get filterCount =>
      [type != null, shoeId != null, minKm > 0].where((on) => on).length;

  RunQuery withText(String text) => RunQuery(
    text: text,
    type: type,
    shoeId: shoeId,
    minKm: minKm,
    sort: sort,
  );

  List<Run> apply(Iterable<Run> runs) {
    final needle = text.trim().toLowerCase();
    return runs
        .where(
          (r) =>
              (needle.isEmpty ||
                  r.title.toLowerCase().contains(needle) ||
                  r.notes.toLowerCase().contains(needle)) &&
              (type == null || r.type == type) &&
              (shoeId == null || r.shoeId == shoeId) &&
              r.distanceKm >= minKm,
        )
        .toList()
      ..sort(
        (a, b) => switch (sort) {
          RunSort.newest => 0,
          RunSort.longest => b.distanceKm.compareTo(a.distanceKm),
          RunSort.fastest => a.paceSeconds.compareTo(b.paceSeconds),
          RunSort.hardest => b.effort.compareTo(a.effort),
        }.then(() => b.startedAt.compareTo(a.startedAt)),
      );
  }

  @override
  List<Object?> get props => [text, type, shoeId, minKm, sort];
}

extension on int {
  int then(int Function() next) => this == 0 ? next() : this;
}

/// Spreadsheet export, newest first.
String runsToCsv(Iterable<Run> runs) {
  String cell(Object? value) {
    var text = '${value ?? ''}';
    // A leading formula character would be executed by spreadsheet software.
    if (text.startsWith(RegExp('[=+@-]'))) text = "'$text";
    return text.contains(RegExp('[",\n]'))
        ? '"${text.replaceAll('"', '""')}"'
        : text;
  }

  return [
    'date,title,type,distance_km,seconds,pace_s_per_km,elevation_gain_m,effort,notes',
    for (final r in const RunQuery().apply(runs))
      [
        r.startedAt.toIso8601String(),
        r.title,
        r.type.label,
        r.distanceKm.toStringAsFixed(2),
        r.seconds,
        r.paceSeconds.round(),
        r.elevationGain,
        r.effort,
        r.notes,
      ].map(cell).join(','),
  ].join('\n');
}
