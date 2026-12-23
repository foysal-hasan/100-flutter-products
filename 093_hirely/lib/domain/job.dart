import 'package:hirely/core/core.dart';

enum JobType {
  fullTime('Full-time'),
  partTime('Part-time'),
  contract('Contract');

  const JobType(this.label);

  final String label;
}

enum JobField {
  engineering('Engineering', Icons.code_rounded),
  design('Design', Icons.palette_outlined),
  data('Data', Icons.query_stats_rounded),
  product('Product', Icons.lightbulb_outline_rounded),
  support('Support', Icons.support_agent_rounded),
  marketing('Marketing', Icons.campaign_outlined);

  const JobField(this.label, this.icon);

  final String label;
  final IconData icon;
}

enum Level {
  junior('Junior', 0),
  mid('Mid-level', 3),
  senior('Senior', 6);

  const Level(this.label, this.years);

  final String label;

  /// Experience usually expected.
  final int years;
}

class Job extends Entity {
  const Job({
    required this.id,
    required this.title,
    required this.companyId,
    required this.company,
    required this.location,
    required this.remote,
    required this.type,
    required this.field,
    required this.level,
    required this.salaryMin,
    required this.salaryMax,
    required this.posted,
    required this.closes,
    required this.about,
    required this.requirements,
    required this.skills,
    this.benefits = const [],
    this.questions = const [],
  });

  @override
  final String id;
  final String title;
  final String companyId;
  final String company;
  final String location;
  final bool remote;
  final JobType type;
  final JobField field;
  final Level level;

  /// Annual salary in thousands.
  final int salaryMin;
  final int salaryMax;
  final DateTime posted;

  /// Last day to apply.
  final DateTime closes;
  final String about;
  final List<String> requirements;
  final List<String> skills;
  final List<String> benefits;

  /// Screening questions answered while applying.
  final List<String> questions;

  String get place => remote ? 'Remote' : location;
  double get salaryMiddle => (salaryMin + salaryMax) / 2;

  bool isClosed(DateTime now) => closes.dateOnly.isBefore(now.dateOnly);
  int daysLeft(DateTime now) => closes.dateOnly.difference(now.dateOnly).inDays;

  @override
  List<Object?> get props => [
    id,
    title,
    companyId,
    company,
    location,
    remote,
    type,
    field,
    level,
    salaryMin,
    salaryMax,
    posted,
    closes,
    about,
    requirements,
    skills,
    benefits,
    questions,
  ];
}

/// A bookmark; its id is the job id.
class SavedJob extends Entity {
  const SavedJob({required this.id, required this.at});

  @override
  final String id;
  final DateTime at;

  @override
  List<Object?> get props => [id, at];
}

/// Where a salary sits among comparable open roles.
class SalaryInsight extends Equatable {
  const SalaryInsight(this.low, this.median, this.high, this.sample);

  final double low;
  final double median;
  final double high;

  /// Roles compared.
  final int sample;

  /// Relative distance of [salary] from the median, 0.1 is 10% above.
  double difference(double salary) =>
      median == 0 ? 0 : (salary - median) / median;

  @override
  List<Object?> get props => [low, median, high, sample];
}

/// Compares roles in the same field and of the same level. Null with fewer
/// than three roles, because a median of two says nothing.
SalaryInsight? salaryInsight(Job job, Iterable<Job> jobs) {
  final salaries = [
    for (final j in jobs)
      if (j.field == job.field && j.level == job.level) j.salaryMiddle,
  ]..sort();
  if (salaries.length < 3) return null;
  final middle = salaries.length ~/ 2;
  final median = salaries.length.isOdd
      ? salaries[middle]
      : (salaries[middle - 1] + salaries[middle]) / 2;
  return SalaryInsight(salaries.first, median, salaries.last, salaries.length);
}

/// Open roles that resemble [job], the closest first.
List<Job> similarJobs(Job job, Iterable<Job> jobs, DateTime now) {
  int closeness(Job other) =>
      (other.field == job.field ? 3 : 0) +
      other.skills.where(job.skills.contains).length +
      (other.level == job.level ? 1 : 0);
  return jobs
      .where((j) => j.id != job.id && !j.isClosed(now) && closeness(j) >= 3)
      .toList()
    ..sort((a, b) => closeness(b).compareTo(closeness(a)));
}
