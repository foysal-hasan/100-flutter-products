import 'package:flutter_test/flutter_test.dart';
import 'package:hirely/domain/application.dart';
import 'package:hirely/domain/company.dart';
import 'package:hirely/domain/document.dart';
import 'package:hirely/domain/interview.dart';
import 'package:hirely/domain/job.dart';
import 'package:hirely/domain/job_filter.dart';
import 'package:hirely/domain/match.dart';
import 'package:hirely/domain/notice.dart';
import 'package:hirely/domain/profile.dart';

final _now = DateTime(2026, 12, 20, 12);

Job job({
  String id = 'j',
  List<String> skills = const ['Flutter', 'Dart'],
  int min = 80,
  int max = 100,
  bool remote = false,
  Level level = Level.mid,
  DateTime? posted,
  DateTime? closes,
}) => Job(
  id: id,
  title: 'Mobile Engineer',
  companyId: 'o',
  company: 'Kestrel',
  location: 'Lisbon',
  remote: remote,
  type: JobType.fullTime,
  field: JobField.engineering,
  level: level,
  salaryMin: min,
  salaryMax: max,
  posted: posted ?? _now,
  closes: closes ?? DateTime(2027),
  about: '',
  requirements: const [],
  skills: skills,
);

final _profile = Profile(
  id: 'me',
  location: 'lisbon',
  skills: const ['flutter'],
  desiredSalary: 90,
  experience: [
    Experience(id: '1', title: 't', company: 'c', start: DateTime(2022, 12)),
  ],
);

Application application(
  ApplicationStatus status, {
  DateTime? at,
  Offer? offer,
}) {
  final date = at ?? _now;
  return Application(
    id: 'a',
    jobId: 'j',
    date: date,
    status: status,
    events: [ApplicationEvent(date, status.label)],
    offer: offer,
  );
}

Interview interview(String id, DateTime start, [int minutes = 60]) => Interview(
  id: id,
  applicationId: 'a',
  kind: InterviewKind.video,
  start: start,
  minutes: minutes,
  place: 'x',
);

void main() {
  test('match score adds up its visible parts', () {
    final result = matchJob(job(), _profile, now: _now);
    expect(result.matched, ['Flutter']);
    expect(result.missing, ['Dart']);
    expect(result.score, 30 + 15 + 15 + 10);
    final hard = matchJob(
      job(max: 85, level: Level.senior, remote: true, skills: const ['Go']),
      _profile.copyWith(openToRemote: false),
      now: _now,
    );
    expect(hard.score, 0);
  });

  test('overlapping jobs count once towards experience', () {
    final profile = Profile(
      id: 'p',
      experience: [
        Experience(
          id: '1',
          title: 'a',
          company: 'a',
          start: DateTime(2020),
          end: DateTime(2023),
        ),
        Experience(
          id: '2',
          title: 'b',
          company: 'b',
          start: DateTime(2021),
          end: DateTime(2022),
        ),
        Experience(
          id: '3',
          title: 'c',
          company: 'c',
          start: DateTime(2022, 7),
          end: DateTime(2024),
        ),
      ],
    );
    expect(profile.yearsOfExperience(_now), closeTo(4, 0.02));
  });

  test('profile steps add up to one hundred', () {
    expect(ProfileStep.values.fold(0, (s, p) => s + p.weight), 100);
    expect(profileStrength(const Profile(id: 'p')), 0);
  });

  test('filters combine words, salary and skip closed jobs', () {
    const filter = JobFilter(query: 'lisbon flutter', minSalary: 100);
    expect(filter.matches(job()), isTrue);
    expect(filter.matches(job(max: 99)), isFalse);
    final closed = job(closes: DateTime(2026, 12, 19));
    final lastDay = job(id: 'k', closes: DateTime(2026, 12, 20));
    expect(const JobFilter().apply([closed, lastDay], _profile, _now), [
      lastDay,
    ]);
  });

  test('a saved search counts jobs posted since the last visit', () {
    final search = SavedSearch(
      id: 's',
      name: 's',
      filter: const JobFilter(query: 'mobile'),
      lastSeen: DateTime(2026, 12, 19),
    );
    final jobs = [job(), job(id: 'old', posted: DateTime(2026, 12, 18))];
    expect(search.newMatches(jobs, _now), 1);
    expect(search.copyWith(lastSeen: _now).newMatches(jobs, _now), 0);
  });

  test('applying is blocked while active, closed or too soon', () {
    expect(applyBlocker(job(), const [], _now), isNull);
    expect(
      applyBlocker(job(), [application(ApplicationStatus.reviewing)], _now),
      'You already applied',
    );
    expect(
      applyBlocker(job(closes: DateTime(2026, 12, 19)), const [], _now),
      'Applications are closed',
    );
    final rejected = application(
      ApplicationStatus.rejected,
      at: DateTime(2026, 9, 21),
    );
    expect(applyBlocker(job(), [rejected], DateTime(2026, 12, 19)), isNotNull);
    expect(applyBlocker(job(), [rejected], _now), isNull);
  });

  test('silence is reported only while waiting for the employer', () {
    final old = DateTime(2026, 12, 10);
    expect(
      application(ApplicationStatus.applied, at: old).silentDays(_now),
      10,
    );
    expect(
      application(ApplicationStatus.interview, at: old).silentDays(_now),
      isNull,
    );
    final followed = application(
      ApplicationStatus.applied,
      at: old,
    ).addEvent('You followed up', _now);
    expect(followed.silentDays(_now), isNull);
    final noted = application(
      ApplicationStatus.applied,
      at: old,
    ).addEvent('note', _now, isNote: true);
    expect(noted.silentDays(_now), 10);
  });

  test('interviews overlap but may touch', () {
    final first = interview('1', DateTime(2027, 1, 1, 10));
    expect(
      first.overlaps(interview('2', DateTime(2027, 1, 1, 10, 30))),
      isTrue,
    );
    expect(first.overlaps(interview('2', DateTime(2027, 1, 1, 11))), isFalse);
    expect(first.overlaps(first), isFalse);
  });

  test('offers compare by total and pay per working day', () {
    final offer = Offer(
      base: 100,
      bonusPercent: 10,
      holidays: 40,
      officeDays: 0,
      replyBy: DateTime(2026, 12, 20),
    );
    expect(offer.total, closeTo(110, 1e-9));
    expect(offer.perWorkingDay, 500);
    expect(offer.isExpired(_now), isFalse);
    expect(offer.isExpired(DateTime(2026, 12, 21)), isTrue);
  });

  test('salary insight needs three roles and uses the median', () {
    final jobs = [
      job(id: '1', min: 60, max: 80),
      job(id: '2', min: 80, max: 100),
    ];
    expect(salaryInsight(jobs.first, jobs), isNull);
    final insight = salaryInsight(jobs.first, [
      ...jobs,
      job(id: '3', min: 190, max: 210),
    ])!;
    expect(insight.median, 90);
    expect(insight.difference(99), closeTo(0.1, 1e-9));
  });

  test('inbox lists offers and closing jobs that were not applied for', () {
    final closing = job(id: 'k', closes: DateTime(2026, 12, 22));
    List<NoticeKind> kinds(List<Application> applications) => [
      for (final n in notices(
        jobs: [job(), closing],
        applications: applications,
        interviews: [interview('1', DateTime(2026, 12, 21))],
        saved: [SavedJob(id: 'k', at: _now)],
        searches: const [],
        now: _now,
      ))
        n.kind,
    ];
    final offer = Offer(
      base: 1,
      bonusPercent: 0,
      holidays: 0,
      officeDays: 0,
      replyBy: DateTime(2027),
    );
    expect(kinds([application(ApplicationStatus.offer, offer: offer)]), [
      NoticeKind.interview,
      NoticeKind.offer,
      NoticeKind.closing,
    ]);
    expect(kinds(const []), [NoticeKind.closing]);
  });

  test('letters fill every placeholder', () {
    expect(
      fillLetter(
        '{role} at {company}. {company}! {name}',
        company: 'K',
        role: 'R',
        name: 'N',
      ),
      'R at K. K! N',
    );
    expect(averageRating(const []), isNull);
  });
}
