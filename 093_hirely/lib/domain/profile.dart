import 'package:hirely/core/core.dart';

class Experience extends Equatable {
  const Experience({
    required this.id,
    required this.title,
    required this.company,
    required this.start,
    this.end,
    this.summary = '',
  });

  final String id;
  final String title;
  final String company;
  final DateTime start;

  /// Null while this is the current job.
  final DateTime? end;
  final String summary;

  @override
  List<Object?> get props => [id, title, company, start, end, summary];
}

/// The candidate. Name and email live in the account.
class Profile extends Entity {
  const Profile({
    required this.id,
    this.headline = '',
    this.location = '',
    this.about = '',
    this.skills = const [],
    this.experience = const [],
    this.education = '',
    this.desiredSalary = 0,
    this.openToRemote = true,
  });

  @override
  final String id;
  final String headline;
  final String location;
  final String about;
  final List<String> skills;
  final List<Experience> experience;
  final String education;

  /// Annual, in thousands. Zero when not set.
  final int desiredSalary;
  final bool openToRemote;

  /// Working years with overlapping jobs counted once.
  double yearsOfExperience(DateTime now) {
    final spans = [for (final e in experience) (e.start, e.end ?? now)]
      ..sort((a, b) => a.$1.compareTo(b.$1));
    var days = 0;
    DateTime? covered;
    for (final (start, end) in spans) {
      final from = covered != null && covered.isAfter(start) ? covered : start;
      if (end.isAfter(from)) {
        days += end.difference(from).inDays;
        covered = end;
      }
    }
    return days / 365.25;
  }

  Profile copyWith({
    String? headline,
    String? location,
    String? about,
    List<String>? skills,
    List<Experience>? experience,
    String? education,
    int? desiredSalary,
    bool? openToRemote,
  }) => Profile(
    id: id,
    headline: headline ?? this.headline,
    location: location ?? this.location,
    about: about ?? this.about,
    skills: skills ?? this.skills,
    experience: experience ?? this.experience,
    education: education ?? this.education,
    desiredSalary: desiredSalary ?? this.desiredSalary,
    openToRemote: openToRemote ?? this.openToRemote,
  );

  @override
  List<Object?> get props => [
    id,
    headline,
    location,
    about,
    skills,
    experience,
    education,
    desiredSalary,
    openToRemote,
  ];
}

/// Steps that make a profile useful, with their share of the total.
enum ProfileStep {
  headline('Add a headline', 15),
  about('Write a short introduction', 15),
  skills('List at least five skills', 25),
  experience('Add your work experience', 25),
  education('Add your education', 10),
  salary('Set your salary goal', 10);

  const ProfileStep(this.label, this.weight);

  final String label;
  final int weight;

  bool isDone(Profile p) => switch (this) {
    headline => p.headline.isNotEmpty,
    about => p.about.length >= 40,
    skills => p.skills.length >= 5,
    experience => p.experience.isNotEmpty,
    education => p.education.isNotEmpty,
    salary => p.desiredSalary > 0,
  };
}

/// Profile completeness, 0 to 100.
int profileStrength(Profile p) => ProfileStep.values
    .where((s) => s.isDone(p))
    .fold(0, (sum, s) => sum + s.weight);
