import 'package:nutrilog/core/core.dart';

import 'profile.dart';

enum EnergyUnit {
  kcal(1),
  kJ(4.184);

  const EnergyUnit(this.perKcal);

  final double perKcal;

  int from(num kcal) => (kcal * perKcal).round();

  String format(num kcal) => '${Fmt.number(from(kcal))} $name';
}

enum MassUnit {
  kg(1),
  lb(2.2046226218);

  const MassUnit(this.perKg);

  final double perKg;

  String format(double kg) => '${(kg * perKg).toStringAsFixed(1)} $name';
}

class UserPrefs extends Equatable {
  const UserPrefs({
    this.energy = EnergyUnit.kcal,
    this.mass = MassUnit.kg,
    this.countExercise = true,
    this.profile = const BodyProfile(),
    this.goalWeight = 64,
    this.highlightsSeen,
  });

  final EnergyUnit energy;
  final MassUnit mass;

  /// Adds burned calories to the budget.
  final bool countExercise;
  final BodyProfile profile;

  /// Kilograms.
  final double goalWeight;
  final DateTime? highlightsSeen;

  UserPrefs copyWith({
    EnergyUnit? energy,
    MassUnit? mass,
    bool? countExercise,
    BodyProfile? profile,
    double? goalWeight,
    DateTime? highlightsSeen,
  }) => UserPrefs(
    energy: energy ?? this.energy,
    mass: mass ?? this.mass,
    countExercise: countExercise ?? this.countExercise,
    profile: profile ?? this.profile,
    goalWeight: goalWeight ?? this.goalWeight,
    highlightsSeen: highlightsSeen ?? this.highlightsSeen,
  );

  @override
  List<Object?> get props => [
    energy,
    mass,
    countExercise,
    profile,
    goalWeight,
    highlightsSeen,
  ];
}
