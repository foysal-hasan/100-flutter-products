import 'package:volunteerly/core/core.dart';

enum Cause {
  nature('Nature', Icons.forest_rounded, Color(0xFF15803D)),
  food('Food', Icons.soup_kitchen_rounded, Color(0xFFC2410C)),
  learning('Learning', Icons.menu_book_rounded, Color(0xFF1D4ED8)),
  animals('Animals', Icons.pets_rounded, Color(0xFFA16207)),
  elders('Elders', Icons.elderly_rounded, Color(0xFF9333EA));

  const Cause(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}

enum Skill {
  outdoors('Outdoor work'),
  cooking('Cooking'),
  teaching('Teaching'),
  listening('Listening'),
  driving('Driving'),
  tech('Tech help'),
  lifting('Heavy lifting'),
  animals('Animal handling'),
  languages('Languages'),
  firstAid('First aid');

  const Skill(this.label);

  final String label;
}

class Organisation extends Entity {
  const Organisation({
    required this.id,
    required this.name,
    required this.about,
    required this.cause,
    required this.place,
    required this.coordinator,
    required this.since,
    this.isVerified = false,
    this.otherFollowers = 0,
    this.followed = false,
  });

  @override
  final String id;
  final String name;
  final String about;
  final Cause cause;
  final String place;
  final String coordinator;
  final int since;
  final bool isVerified;
  final int otherFollowers;
  final bool followed;

  int get followers => otherFollowers + (followed ? 1 : 0);

  Organisation toggleFollow() => Organisation(
    id: id,
    name: name,
    about: about,
    cause: cause,
    place: place,
    coordinator: coordinator,
    since: since,
    isVerified: isVerified,
    otherFollowers: otherFollowers,
    followed: !followed,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    about,
    cause,
    place,
    coordinator,
    since,
    isVerified,
    otherFollowers,
    followed,
  ];
}

class Shift extends Equatable {
  const Shift({
    required this.id,
    required this.start,
    required this.hours,
    required this.capacity,
    this.taken = 0,
    this.waiting = 0,
  });

  final String id;
  final DateTime start;
  final double hours;
  final int capacity;

  /// Places and waiting list entries of everyone except the signed-in user.
  final int taken;
  final int waiting;

  DateTime get end => start.add(Duration(minutes: (hours * 60).round()));

  /// Places open to the signed-in user.
  int get free => (capacity - taken).clamp(0, capacity);

  @override
  List<Object?> get props => [id, start, hours, capacity, taken, waiting];
}

class Opportunity extends Entity {
  const Opportunity({
    required this.id,
    required this.title,
    required this.cause,
    required this.about,
    required this.place,
    required this.shifts,
    this.organisationId,
    this.hostId,
    this.distanceKm = 0,
    this.minAge = 16,
    this.skills = const [],
    this.bring = const [],
    this.impactUnit = '',
    this.impactPerHour = 0,
    this.saved = false,
  });

  @override
  final String id;
  final String title;

  /// Null when a member organises it privately; see [hostId].
  final String? organisationId;
  final String? hostId;
  final Cause cause;
  final String about;
  final String place;
  final double distanceKm;
  final int minAge;
  final List<Skill> skills;
  final List<String> bring;

  /// What one hour achieves, for example 6 `trees planted`.
  final String impactUnit;
  final double impactPerHour;
  final List<Shift> shifts;
  final bool saved;

  List<Shift> upcoming(DateTime now) =>
      shifts.where((s) => s.start.isAfter(now)).toList()
        ..sort((a, b) => a.start.compareTo(b.start));

  Opportunity copyWith({
    String? title,
    Cause? cause,
    String? about,
    String? place,
    List<Skill>? skills,
    List<String>? bring,
    List<Shift>? shifts,
    bool? saved,
  }) => Opportunity(
    id: id,
    title: title ?? this.title,
    organisationId: organisationId,
    hostId: hostId,
    cause: cause ?? this.cause,
    about: about ?? this.about,
    place: place ?? this.place,
    distanceKm: distanceKm,
    minAge: minAge,
    skills: skills ?? this.skills,
    bring: bring ?? this.bring,
    impactUnit: impactUnit,
    impactPerHour: impactPerHour,
    shifts: shifts ?? this.shifts,
    saved: saved ?? this.saved,
  );

  @override
  List<Object?> get props => [
    id,
    title,
    organisationId,
    hostId,
    cause,
    about,
    place,
    distanceKm,
    minAge,
    skills,
    bring,
    impactUnit,
    impactPerHour,
    shifts,
    saved,
  ];
}
