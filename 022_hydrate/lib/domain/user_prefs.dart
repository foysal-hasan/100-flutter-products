import 'package:hydrate/core/core.dart';

import 'rhythm.dart';

/// Volumes are stored in millilitres and converted for display.
enum VolumeUnit {
  ml('Millilitres'),
  oz('Fluid ounces');

  const VolumeUnit(this.label);

  final String label;

  static const _mlPerOz = 29.5735;

  /// Exact amount, for example `350 ml` or `12 oz`.
  String format(int ml) =>
      this == VolumeUnit.ml ? '$ml ml' : '${(ml / _mlPerOz).round()} oz';

  /// Day-sized amount, for example `1.85 L` or `63 oz`.
  String large(int ml) => this == VolumeUnit.ml
      ? '${(ml / 1000).toStringAsFixed(2)} L'
      : '${(ml / _mlPerOz).round()} oz';

  /// Short chart label.
  String axis(double ml) => this == VolumeUnit.ml
      ? (ml / 1000).toStringAsFixed(1)
      : '${(ml / _mlPerOz).round()}';
}

class UserPrefs extends Equatable {
  const UserPrefs({
    this.unit = VolumeUnit.ml,
    this.rhythm = const Rhythm(wake: 7 * 60, sleep: 23 * 60),
    this.reminders = true,
    this.everyMinutes = 90,
    this.skipWhenAhead = true,
    this.caffeineLimit = 400,
    this.weightKg = 70,
    this.activeMinutes = 0,
  });

  final VolumeUnit unit;
  final Rhythm rhythm;
  final bool reminders;
  final int everyMinutes;
  final bool skipWhenAhead;

  /// Milligrams per day.
  final int caffeineLimit;
  final int weightKg;

  /// Usual exercise per day, used by the goal planner.
  final int activeMinutes;

  UserPrefs copyWith({
    VolumeUnit? unit,
    Rhythm? rhythm,
    bool? reminders,
    int? everyMinutes,
    bool? skipWhenAhead,
    int? caffeineLimit,
    int? weightKg,
    int? activeMinutes,
  }) => UserPrefs(
    unit: unit ?? this.unit,
    rhythm: rhythm ?? this.rhythm,
    reminders: reminders ?? this.reminders,
    everyMinutes: everyMinutes ?? this.everyMinutes,
    skipWhenAhead: skipWhenAhead ?? this.skipWhenAhead,
    caffeineLimit: caffeineLimit ?? this.caffeineLimit,
    weightKg: weightKg ?? this.weightKg,
    activeMinutes: activeMinutes ?? this.activeMinutes,
  );

  @override
  List<Object?> get props => [
    unit,
    rhythm,
    reminders,
    everyMinutes,
    skipWhenAhead,
    caffeineLimit,
    weightKg,
    activeMinutes,
  ];
}
