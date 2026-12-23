import 'package:stridemap/core/core.dart';

import 'run.dart';
import 'run_stats.dart';

class Shoe extends Entity {
  const Shoe({
    required this.id,
    required this.name,
    required this.brand,
    required this.color,
    this.startKm = 0,
    this.limitKm = 700,
    this.retired = false,
  });

  @override
  final String id;
  final String name;
  final String brand;

  /// ARGB value.
  final int color;

  /// Distance already covered before the shoe was added.
  final double startKm;
  final double limitKm;
  final bool retired;

  Shoe copyWith({bool? retired}) => Shoe(
    id: id,
    name: name,
    brand: brand,
    color: color,
    startKm: startKm,
    limitKm: limitKm,
    retired: retired ?? this.retired,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    brand,
    color,
    startKm,
    limitKm,
    retired,
  ];
}

enum ShoeWear {
  fresh('Good'),
  worn('Nearly worn'),
  replace('Replace');

  const ShoeWear(this.label);

  final String label;
}

double shoeKm(Shoe shoe, Iterable<Run> runs) =>
    shoe.startKm + totalKm(runs.where((r) => r.shoeId == shoe.id));

ShoeWear shoeWear(Shoe shoe, double km) {
  final used = km / shoe.limitKm;
  return used >= 1
      ? ShoeWear.replace
      : used >= 0.85
      ? ShoeWear.worn
      : ShoeWear.fresh;
}

/// A route the runner saved to repeat.
class SavedRoute extends Entity {
  const SavedRoute({
    required this.id,
    required this.name,
    required this.area,
    required this.distanceKm,
    required this.elevationGain,
    required this.surface,
    required this.seed,
    this.favorite = false,
  });

  @override
  final String id;
  final String name;
  final String area;
  final double distanceKm;
  final int elevationGain;
  final String surface;

  /// Selects the drawn route shape.
  final int seed;
  final bool favorite;

  SavedRoute copyWith({String? name, String? surface, bool? favorite}) =>
      SavedRoute(
        id: id,
        name: name ?? this.name,
        area: area,
        distanceKm: distanceKm,
        elevationGain: elevationGain,
        surface: surface ?? this.surface,
        seed: seed,
        favorite: favorite ?? this.favorite,
      );

  @override
  List<Object?> get props => [
    id,
    name,
    area,
    distanceKm,
    elevationGain,
    surface,
    seed,
    favorite,
  ];
}

/// Runs that covered at least 95% of [route], fastest pace first.
List<Run> routeLeaderboard(SavedRoute route, Iterable<Run> runs) =>
    runs
        .where(
          (r) =>
              r.routeId == route.id && r.distanceKm >= route.distanceKm * 0.95,
        )
        .toList()
      ..sort((a, b) => a.paceSeconds.compareTo(b.paceSeconds));
