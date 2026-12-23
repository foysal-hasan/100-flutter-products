import 'package:starchart/core/core.dart';

/// A star with right ascension in hours and declination in degrees, J2000.
/// [color] is a spectral group: b, w, y, o or r. [of] names the constellation
/// when the star is shared.
Json star(
  String name,
  double raHours,
  double dec,
  double magnitude,
  String color, [
  double? lightYears,
  String? of,
]) => {
  'name': name,
  'constellation': of,
  'ra': raHours * 15,
  'dec': dec,
  'magnitude': magnitude,
  'color': const {
    'b': 'blue',
    'w': 'white',
    'y': 'yellow',
    'o': 'orange',
    'r': 'red',
  }[color],
  'lightYears': lightYears,
};

Json figure(
  String id,
  String name,
  String meaning,
  String season,
  String story,
  String tip,
  List<Json> stars,
  List<List<int>> lines,
) => {
  'id': id,
  'name': name,
  'meaning': meaning,
  'season': season,
  'story': story,
  'tip': tip,
  'stars': stars,
  'lines': lines,
};
