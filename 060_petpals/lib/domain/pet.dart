import 'package:petpals/core/core.dart';

enum Species {
  dog('Dog', 'Dogs'),
  cat('Cat', 'Cats'),
  rabbit('Rabbit', 'Rabbits');

  const Species(this.label, this.plural);

  final String label;
  final String plural;
}

enum PetSize {
  small('Small'),
  medium('Medium'),
  large('Large');

  const PetSize(this.label);

  final String label;
}

/// How much exercise and attention a pet asks for.
enum Energy {
  calm('Calm'),
  playful('Playful'),
  athletic('Athletic');

  const Energy(this.label);

  final String label;
}

class Shelter extends Entity {
  const Shelter({
    required this.id,
    required this.name,
    required this.about,
    required this.address,
    required this.phone,
    required this.distanceKm,
    required this.hours,
  });

  @override
  final String id;
  final String name;
  final String about;
  final String address;
  final String phone;
  final double distanceKm;
  final String hours;

  @override
  List<Object?> get props => [
    id,
    name,
    about,
    address,
    phone,
    distanceKm,
    hours,
  ];
}

/// A pet in a shelter, or in the user's family when [owned].
class Pet extends Entity {
  const Pet({
    required this.id,
    required this.name,
    required this.species,
    required this.breed,
    required this.born,
    required this.size,
    required this.about,
    required this.color,
    this.shelterId,
    this.energy = Energy.playful,
    this.goodWithKids = false,
    this.goodWithDogs = true,
    this.goodWithCats = true,
    this.needsGarden = false,
    this.maxHoursAlone = 8,
    this.specialNeeds = '',
    this.fee = 0,
    this.favourite = false,
    this.owned = false,
    this.since,
    this.chip = '',
    this.allergies = '',
    this.vet = '',
    this.targetWeight,
  });

  @override
  final String id;
  final String name;
  final Species species;
  final String breed;
  final DateTime born;
  final PetSize size;
  final String about;
  final Color color;

  /// Where the pet lives now; null once it is part of the family.
  final String? shelterId;
  final Energy energy;
  final bool goodWithKids;
  final bool goodWithDogs;
  final bool goodWithCats;
  final bool needsGarden;
  final int maxHoursAlone;
  final String specialNeeds;

  /// Adoption fee in whole currency units.
  final int fee;
  final bool favourite;
  final bool owned;

  /// In the shelter since, or part of the family since.
  final DateTime? since;
  final String chip;
  final String allergies;
  final String vet;
  final double? targetWeight;

  Pet copyWith({
    String? name,
    Species? species,
    String? breed,
    DateTime? born,
    PetSize? size,
    Color? color,
    bool? favourite,
    bool? owned,
    DateTime? since,
    String? chip,
    String? allergies,
    String? vet,
    double? Function()? targetWeight,
  }) => Pet(
    id: id,
    name: name ?? this.name,
    species: species ?? this.species,
    breed: breed ?? this.breed,
    born: born ?? this.born,
    size: size ?? this.size,
    about: about,
    color: color ?? this.color,
    shelterId: shelterId,
    energy: energy,
    goodWithKids: goodWithKids,
    goodWithDogs: goodWithDogs,
    goodWithCats: goodWithCats,
    needsGarden: needsGarden,
    maxHoursAlone: maxHoursAlone,
    specialNeeds: specialNeeds,
    fee: fee,
    favourite: favourite ?? this.favourite,
    owned: owned ?? this.owned,
    since: since ?? this.since,
    chip: chip ?? this.chip,
    allergies: allergies ?? this.allergies,
    vet: vet ?? this.vet,
    targetWeight: targetWeight == null ? this.targetWeight : targetWeight(),
  );

  @override
  List<Object?> get props => [
    id,
    name,
    species,
    breed,
    born,
    size,
    about,
    color,
    shelterId,
    energy,
    goodWithKids,
    goodWithDogs,
    goodWithCats,
    needsGarden,
    maxHoursAlone,
    specialNeeds,
    fee,
    favourite,
    owned,
    since,
    chip,
    allergies,
    vet,
    targetWeight,
  ];
}

/// Full months between [born] and [now].
int ageInMonths(DateTime born, DateTime now) {
  final months = (now.year - born.year) * 12 + now.month - born.month;
  return now.day < born.day ? months - 1 : months;
}

String ageLabel(DateTime born, DateTime now) {
  final months = ageInMonths(born, now);
  if (months < 1) return 'Under 1 month';
  if (months < 12) return '$months ${months == 1 ? 'month' : 'months'}';
  final years = months ~/ 12;
  return '$years ${years == 1 ? 'year' : 'years'}';
}

enum PetSort {
  match('Best match'),
  waiting('Waiting longest'),
  youngest('Youngest'),
  nearest('Nearest');

  const PetSort(this.label);

  final String label;
}

class PetFilter extends Equatable {
  const PetFilter({
    this.species,
    this.size,
    this.energy,
    this.kidsOnly = false,
    this.favouritesOnly = false,
    this.seniorsOnly = false,
    this.text = '',
  });

  final Species? species;
  final PetSize? size;
  final Energy? energy;
  final bool kidsOnly;
  final bool favouritesOnly;

  /// Seven years and older; they wait longest.
  final bool seniorsOnly;
  final String text;

  /// Filters set in the sheet. Species, text and favourites have their own
  /// controls on the page.
  int get count => [
    size != null,
    energy != null,
    kidsOnly,
    seniorsOnly,
  ].where((on) => on).length;

  PetFilter copyWith({
    Species? Function()? species,
    PetSize? Function()? size,
    Energy? Function()? energy,
    bool? kidsOnly,
    bool? favouritesOnly,
    bool? seniorsOnly,
    String? text,
  }) => PetFilter(
    species: species == null ? this.species : species(),
    size: size == null ? this.size : size(),
    energy: energy == null ? this.energy : energy(),
    kidsOnly: kidsOnly ?? this.kidsOnly,
    favouritesOnly: favouritesOnly ?? this.favouritesOnly,
    seniorsOnly: seniorsOnly ?? this.seniorsOnly,
    text: text ?? this.text,
  );

  bool matches(Pet pet, DateTime now) =>
      !pet.owned &&
      '${pet.name} ${pet.breed} ${pet.about}'.toLowerCase().contains(
        text.trim().toLowerCase(),
      ) &&
      (species == null || pet.species == species) &&
      (size == null || pet.size == size) &&
      (energy == null || pet.energy == energy) &&
      (!kidsOnly || pet.goodWithKids) &&
      (!favouritesOnly || pet.favourite) &&
      (!seniorsOnly || ageInMonths(pet.born, now) >= 84);

  @override
  List<Object?> get props => [
    species,
    size,
    energy,
    kidsOnly,
    favouritesOnly,
    seniorsOnly,
    text,
  ];
}
