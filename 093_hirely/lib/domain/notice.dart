import 'package:hirely/core/core.dart';

import 'application.dart';
import 'interview.dart';
import 'job.dart';
import 'job_filter.dart';

enum NoticeKind { interview, offer, followUp, closing, search }

/// Alert derived from live data.
class Notice extends Equatable {
  const Notice(this.id, this.kind, this.title, this.detail, this.targetId);

  final String id;
  final NoticeKind kind;
  final String title;
  final String detail;

  /// Application, job or saved search to open.
  final String targetId;

  @override
  List<Object?> get props => [id];
}

List<Notice> notices({
  required Iterable<Job> jobs,
  required Iterable<Application> applications,
  required Iterable<Interview> interviews,
  required Iterable<SavedJob> saved,
  required Iterable<SavedSearch> searches,
  required DateTime now,
  int followUpDays = 7,
}) {
  final byId = {for (final j in jobs) j.id: j};
  final apps = {for (final a in applications) a.id: a};
  String title(Application a) => byId[a.jobId]?.title ?? 'Removed job';
  String company(Application a) => byId[a.jobId]?.company ?? '';
  final applied = {for (final a in applications) a.jobId};
  return [
    for (final i in interviews)
      if (apps[i.applicationId] case final a?
          when !i.isPast(now) && i.start.difference(now).inHours < 48)
        Notice(
          'interview-${i.id}-${i.start.toIso8601String()}',
          NoticeKind.interview,
          'Interview with ${company(a)}',
          '${Fmt.weekday(i.start)}, ${Fmt.time(i.start)}. ${prepTasks.length - i.done.length} steps left to prepare.',
          a.id,
        ),
    for (final a in applications)
      if (a.offer != null &&
          a.status == ApplicationStatus.offer &&
          !a.offer!.isExpired(now))
        Notice(
          'offer-${a.id}',
          NoticeKind.offer,
          'Offer from ${company(a)}',
          'Reply by ${Fmt.date(a.offer!.replyBy)}',
          a.id,
        ),
    for (final s in searches)
      if (s.alerts && s.newMatches(jobs, now) > 0)
        Notice(
          'search-${s.id}-${s.newMatches(jobs, now)}',
          NoticeKind.search,
          '${s.newMatches(jobs, now)} new for "${s.name}"',
          s.filter.summary,
          s.id,
        ),
    for (final s in saved)
      if (byId[s.id] case final j?
          when !applied.contains(j.id) &&
              !j.isClosed(now) &&
              j.daysLeft(now) <= 3)
        Notice(
          'closing-${j.id}',
          NoticeKind.closing,
          '${j.title} closes soon',
          j.daysLeft(now) == 0
              ? 'Last day to apply at ${j.company}'
              : '${j.daysLeft(now)} days left at ${j.company}',
          j.id,
        ),
    for (final a in applications)
      if (a.silentDays(now, limit: followUpDays) case final days?)
        Notice(
          'follow-${a.id}-${a.lastActivity.toIso8601String()}',
          NoticeKind.followUp,
          'Follow up with ${company(a)}',
          '${title(a)}: no news for $days days',
          a.id,
        ),
  ];
}
