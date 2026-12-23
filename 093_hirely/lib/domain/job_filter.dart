import 'package:hirely/core/core.dart';

import 'job.dart';
import 'match.dart';
import 'profile.dart';

enum JobSort {
  match('Best match'),
  newest('Newest'),
  salary('Highest salary');

  const JobSort(this.label);

  final String label;
}

class JobFilter extends Equatable {
  const JobFilter({
    this.query = '',
    this.type,
    this.field,
    this.level,
    this.remoteOnly = false,
    this.minSalary = 0,
    this.sort = JobSort.match,
  });

  final String query;
  final JobType? type;
  final JobField? field;
  final Level? level;
  final bool remoteOnly;

  /// Lowest acceptable top salary, in thousands.
  final int minSalary;
  final JobSort sort;

  int get activeCount => [
    type != null,
    field != null,
    level != null,
    remoteOnly,
    minSalary > 0,
  ].where((on) => on).length;

  bool get isEmpty => activeCount == 0 && query.trim().isEmpty;

  bool matches(Job job) {
    final text =
        '${job.title} ${job.company} ${job.location} ${job.skills.join(' ')}'
            .toLowerCase();
    return query
            .trim()
            .toLowerCase()
            .split(RegExp(r'\s+'))
            .every(text.contains) &&
        (type == null || job.type == type) &&
        (field == null || job.field == field) &&
        (level == null || job.level == level) &&
        (!remoteOnly || job.remote) &&
        job.salaryMax >= minSalary;
  }

  /// Open jobs that match, sorted.
  List<Job> apply(Iterable<Job> jobs, Profile profile, DateTime now) {
    final found = jobs.where((j) => !j.isClosed(now) && matches(j)).toList();
    final scores = {for (final j in found) j.id: matchJob(j, profile).score};
    return found..sort((a, b) {
      final order = switch (sort) {
        JobSort.match => scores[b.id]!.compareTo(scores[a.id]!),
        JobSort.newest => b.posted.compareTo(a.posted),
        JobSort.salary => b.salaryMax.compareTo(a.salaryMax),
      };
      return order == 0 ? b.posted.compareTo(a.posted) : order;
    });
  }

  JobFilter withQuery(String query) => JobFilter(
    query: query,
    type: type,
    field: field,
    level: level,
    remoteOnly: remoteOnly,
    minSalary: minSalary,
    sort: sort,
  );

  /// Short text such as `design, remote, from 60k`.
  String get summary {
    final parts = [
      if (query.trim().isNotEmpty) '"${query.trim()}"',
      ?field?.label,
      ?level?.label,
      ?type?.label,
      if (remoteOnly) 'Remote',
      if (minSalary > 0) 'from ${minSalary}k',
    ];
    return parts.isEmpty ? 'All jobs' : parts.join(', ');
  }

  @override
  List<Object?> get props => [
    query,
    type,
    field,
    level,
    remoteOnly,
    minSalary,
    sort,
  ];
}

/// A search the user wants to hear about again.
class SavedSearch extends Entity {
  const SavedSearch({
    required this.id,
    required this.name,
    required this.filter,
    required this.lastSeen,
    this.alerts = true,
  });

  @override
  final String id;
  final String name;
  final JobFilter filter;

  /// Jobs posted after this count as new.
  final DateTime lastSeen;
  final bool alerts;

  int newMatches(Iterable<Job> jobs, DateTime now) => jobs
      .where(
        (j) =>
            j.posted.isAfter(lastSeen) && !j.isClosed(now) && filter.matches(j),
      )
      .length;

  SavedSearch copyWith({DateTime? lastSeen, bool? alerts}) => SavedSearch(
    id: id,
    name: name,
    filter: filter,
    lastSeen: lastSeen ?? this.lastSeen,
    alerts: alerts ?? this.alerts,
  );

  @override
  List<Object?> get props => [id, name, filter, lastSeen, alerts];
}
