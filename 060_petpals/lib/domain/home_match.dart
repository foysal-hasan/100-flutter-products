import 'package:petpals/core/core.dart';

import 'pet.dart';

enum HomeType {
  flat('Flat', Icons.apartment_rounded),
  house('House', Icons.house_rounded),
  farm('Farm', Icons.agriculture_rounded);

  const HomeType(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// The user's household. There is one record per account.
class HomeProfile extends Entity {
  const HomeProfile({
    this.type = HomeType.flat,
    this.hasGarden = false,
    this.hasKids = false,
    this.hasDogs = false,
    this.hasCats = false,
    this.hoursAlone = 6,
    this.activity = Energy.playful,
    this.isExperienced = false,
    this.phone = '',
    this.isComplete = false,
  });

  @override
  String get id => 'me';

  final HomeType type;
  final bool hasGarden;
  final bool hasKids;
  final bool hasDogs;
  final bool hasCats;

  /// Longest time a pet would be home alone on a normal day.
  final int hoursAlone;
  final Energy activity;
  final bool isExperienced;
  final String phone;

  /// False until the user answered the questions once.
  final bool isComplete;

  HomeProfile copyWith({
    HomeType? type,
    bool? hasGarden,
    bool? hasKids,
    bool? hasDogs,
    bool? hasCats,
    int? hoursAlone,
    Energy? activity,
    bool? isExperienced,
    String? phone,
    bool? isComplete,
  }) => HomeProfile(
    type: type ?? this.type,
    hasGarden: hasGarden ?? this.hasGarden,
    hasKids: hasKids ?? this.hasKids,
    hasDogs: hasDogs ?? this.hasDogs,
    hasCats: hasCats ?? this.hasCats,
    hoursAlone: hoursAlone ?? this.hoursAlone,
    activity: activity ?? this.activity,
    isExperienced: isExperienced ?? this.isExperienced,
    phone: phone ?? this.phone,
    isComplete: isComplete ?? this.isComplete,
  );

  @override
  List<Object?> get props => [
    type,
    hasGarden,
    hasKids,
    hasDogs,
    hasCats,
    hoursAlone,
    activity,
    isExperienced,
    phone,
    isComplete,
  ];
}

class HomeMatch {
  const HomeMatch(this.score, this.pros, this.concerns, this.blockers);

  /// 0 to 100. Blockers cap it at 30.
  final int score;
  final List<String> pros;
  final List<String> concerns;

  /// Reasons a shelter would say no.
  final List<String> blockers;

  bool get isPossible => blockers.isEmpty;

  String get label => !isPossible
      ? 'Not a fit'
      : score >= 85
      ? 'Great fit'
      : score >= 60
      ? 'Good fit'
      : 'Needs a talk';
}

/// Compares what [pet] needs with what [home] offers.
HomeMatch matchHome(Pet pet, HomeProfile home) {
  final pros = <String>[];
  final concerns = <String>[];
  final blockers = <String>[];
  var score = 100;

  if (home.hasKids) {
    if (pet.goodWithKids) {
      pros.add('Good with children');
    } else {
      blockers.add('${pet.name} needs a home without children');
    }
  }
  if (home.hasDogs && !pet.goodWithDogs) {
    blockers.add('${pet.name} does not get along with dogs');
  }
  if (home.hasCats && !pet.goodWithCats) {
    blockers.add('${pet.name} does not get along with cats');
  }
  if ((home.hasDogs && pet.goodWithDogs) ||
      (home.hasCats && pet.goodWithCats)) {
    pros.add('Friendly with other pets');
  }
  if (pet.needsGarden) {
    if (home.hasGarden) {
      pros.add('You have the garden ${pet.name} needs');
    } else {
      score -= 30;
      concerns.add('A garden would help a lot');
    }
  }
  final extra = home.hoursAlone - pet.maxHoursAlone;
  if (extra > 0) {
    score -= (extra * 10).clamp(0, 40);
    concerns.add(
      'Alone $extra ${extra == 1 ? 'hour' : 'hours'} longer than is good',
    );
  } else {
    pros.add('Never alone for too long');
  }
  final gap = (home.activity.index - pet.energy.index).abs();
  if (gap == 0) {
    pros.add('Same energy as you');
  } else {
    score -= gap * 12;
    concerns.add(
      home.activity.index < pet.energy.index
          ? 'More exercise than you are used to'
          : 'Calmer than your days',
    );
  }
  if (pet.specialNeeds.isNotEmpty && !home.isExperienced) {
    score -= 15;
    concerns.add('Special care: ${pet.specialNeeds.toLowerCase()}');
  }
  score = score.clamp(0, 100);
  return HomeMatch(
    blockers.isEmpty ? score : score.clamp(0, 30),
    pros,
    concerns,
    blockers,
  );
}

List<Pet> sortPets(
  Iterable<Pet> pets,
  PetSort sort,
  HomeProfile home,
  double Function(Pet pet) distance,
) => pets.toList()
  ..sort((a, b) {
    final order = switch (sort) {
      PetSort.match => matchHome(
        b,
        home,
      ).score.compareTo(matchHome(a, home).score),
      PetSort.waiting => 0,
      PetSort.youngest => b.born.compareTo(a.born),
      PetSort.nearest => distance(a).compareTo(distance(b)),
    };
    if (order != 0) return order;
    return (a.since ?? DateTime(9999)).compareTo(b.since ?? DateTime(9999));
  });
