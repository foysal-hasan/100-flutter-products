import 'package:amora/core/core.dart';

import 'profile.dart';

/// The signed-in user's side: what others see, plus private quiz answers.
class OwnProfile extends Entity {
  const OwnProfile({
    required this.ownerId,
    required this.birthDate,
    this.gender = Gender.woman,
    this.job = '',
    this.home = '',
    this.intention = Intention.openToSee,
    this.interests = const [],
    this.prompts = const [],
    this.quiz = const {},
    this.portrait = const Portrait(),
    this.isPaused = false,
  });

  static const maxInterests = 5;
  static const maxPrompts = 3;

  @override
  String get id => ownerId;

  /// Account this profile belongs to.
  final String ownerId;
  final DateTime birthDate;
  final Gender gender;
  final String job;
  final String home;
  final Intention intention;
  final List<String> interests;
  final List<PromptAnswer> prompts;
  final Map<String, int> quiz;
  final Portrait portrait;

  /// Hidden from new people; matches stay.
  final bool isPaused;

  /// What is still missing, most useful first.
  List<String> get missing => [
    if (prompts.length < maxPrompts)
      'Answer ${maxPrompts - prompts.length} more '
          '${maxPrompts - prompts.length == 1 ? 'prompt' : 'prompts'}',
    if (interests.length < 3) 'Pick at least 3 interests',
    if (quiz.length < 4) 'Take the quiz',
    if (job.isEmpty) 'Add what you do',
    if (home.isEmpty) 'Add where you live',
  ];

  /// Share of the profile that is filled in, from 0 to 1.
  double get completeness {
    final parts = [
      prompts.length.clamp(0, maxPrompts) / maxPrompts,
      interests.length.clamp(0, 3) / 3,
      quiz.length.clamp(0, 4) / 4,
      if (job.isEmpty) 0.0 else 1.0,
      if (home.isEmpty) 0.0 else 1.0,
    ];
    return parts.fold<double>(0, (a, b) => a + b) / parts.length;
  }

  OwnProfile copyWith({
    Gender? gender,
    String? job,
    String? home,
    Intention? intention,
    List<String>? interests,
    List<PromptAnswer>? prompts,
    Map<String, int>? quiz,
    Portrait? portrait,
    bool? isPaused,
  }) => OwnProfile(
    ownerId: ownerId,
    birthDate: birthDate,
    gender: gender ?? this.gender,
    job: job ?? this.job,
    home: home ?? this.home,
    intention: intention ?? this.intention,
    interests: interests ?? this.interests,
    prompts: prompts ?? this.prompts,
    quiz: quiz ?? this.quiz,
    portrait: portrait ?? this.portrait,
    isPaused: isPaused ?? this.isPaused,
  );

  /// How others see this profile.
  Profile preview(String name, DateTime now) => Profile(
    id: id,
    name: name,
    age: ageOn(birthDate, now),
    gender: gender,
    job: job,
    home: home,
    distanceKm: 0,
    intention: intention,
    interests: interests,
    prompts: prompts,
    portrait: portrait,
    quiz: quiz,
  );

  @override
  List<Object?> get props => [
    ownerId,
    birthDate,
    gender,
    job,
    home,
    intention,
    interests,
    prompts,
    quiz,
    portrait,
    isPaused,
  ];
}

/// Full years between [birthDate] and [day].
int ageOn(DateTime birthDate, DateTime day) {
  final hadBirthday =
      day.month > birthDate.month ||
      (day.month == birthDate.month && day.day >= birthDate.day);
  return day.year - birthDate.year - (hadBirthday ? 0 : 1);
}

/// Explains why somebody cannot join, or null when they can.
String? validateBirthDate(DateTime? birthDate, DateTime now) {
  if (birthDate == null) return 'Choose your date of birth';
  final age = ageOn(birthDate, now);
  if (age < minimumAge) return 'Amora is for people aged $minimumAge and over';
  if (age > 110) return 'Check the year';
  return null;
}
