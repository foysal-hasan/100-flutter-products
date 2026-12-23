import 'dart:math' as math;

/// Map position, both axes from 0 to 1.
typedef Point = ({double x, double y});

/// Roads of the district. Every place sits on a crossing.
const roadsX = [0.08, 0.22, 0.38, 0.54, 0.70, 0.90];
const roadsY = [0.08, 0.24, 0.42, 0.58, 0.76, 0.92];

/// Edge length of the map in kilometres.
const districtKm = 130.0;

/// Average speed including stops.
const averageKmh = 48.0;

class Place {
  const Place(this.id, this.name, this._column, this._row);

  final String id;
  final String name;
  final int _column;
  final int _row;

  Point get at => (x: roadsX[_column], y: roadsY[_row]);
}

const places = [
  Place('depot', 'Central depot', 2, 2),
  Place('port', 'Eastgate port', 5, 1),
  Place('cold', 'Frostline store', 1, 4),
  Place('mill', 'Aldermill plant', 0, 1),
  Place('mart', 'Harrow market', 3, 0),
  Place('air', 'Skyway cargo', 5, 4),
  Place('yard', 'Stonebridge yard', 3, 5),
  Place('clinic', 'Linden hospital', 4, 3),
  Place('farm', 'Greenacre farms', 0, 5),
];

Place place(String id) =>
    places.firstWhere((p) => p.id == id, orElse: () => places.first);

/// Drives along one road, then along the crossing one.
List<Point> route(Place from, Place to) {
  final a = from.at;
  final b = to.at;
  return [a, if (a.x != b.x && a.y != b.y) (x: b.x, y: a.y), b];
}

double _length(Point a, Point b) =>
    math.sqrt(math.pow(a.x - b.x, 2) + math.pow(a.y - b.y, 2));

double routeKm(List<Point> path) {
  var total = 0.0;
  for (var i = 1; i < path.length; i++) {
    total += _length(path[i - 1], path[i]);
  }
  return total * districtKm;
}

Duration drivingTime(double km) =>
    Duration(minutes: (km / averageKmh * 60).round());

/// Position after [share] of the route, from 0 to 1.
Point pointAlong(List<Point> path, double share) {
  if (share >= 1) return path.last;
  var left = math.max(0, share) * routeKm(path) / districtKm;
  for (var i = 1; i < path.length; i++) {
    final step = _length(path[i - 1], path[i]);
    if (left <= step) {
      final t = step == 0 ? 0.0 : left / step;
      return (
        x: path[i - 1].x + (path[i].x - path[i - 1].x) * t,
        y: path[i - 1].y + (path[i].y - path[i - 1].y) * t,
      );
    }
    left -= step;
  }
  return path.last;
}
