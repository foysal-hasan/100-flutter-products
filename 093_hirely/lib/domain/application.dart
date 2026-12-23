import 'package:hirely/core/core.dart';

import 'job.dart';

enum ApplicationStatus {
  applied('Applied'),
  reviewing('In review'),
  interview('Interview'),
  offer('Offer'),
  accepted('Accepted'),
  rejected('Not selected'),
  withdrawn('Withdrawn');

  const ApplicationStatus(this.label);

  final String label;

  /// Stages of a successful application, in order.
  static const track = [applied, reviewing, interview, offer];

  bool get isActive => track.contains(this);

  ApplicationStatus? get next {
    final index = track.indexOf(this);
    return index < 0 || index == track.length - 1 ? null : track[index + 1];
  }
}

class ApplicationEvent extends Equatable {
  const ApplicationEvent(this.at, this.text, {this.isNote = false});

  final DateTime at;
  final String text;
  final bool isNote;

  @override
  List<Object?> get props => [at, text, isNote];
}

/// Annual amounts in thousands.
class Offer extends Equatable {
  const Offer({
    required this.base,
    required this.bonusPercent,
    required this.holidays,
    required this.officeDays,
    required this.replyBy,
  });

  final int base;
  final int bonusPercent;
  final int holidays;

  /// Days per week in the office.
  final int officeDays;
  final DateTime replyBy;

  double get total => base * (1 + bonusPercent / 100);

  /// Pay per day actually worked, which makes offers with different holidays
  /// comparable. In whole currency units.
  int get perWorkingDay => (total * 1000 / (260 - holidays)).round();

  bool isExpired(DateTime now) => replyBy.dateOnly.isBefore(now.dateOnly);

  @override
  List<Object?> get props => [
    base,
    bonusPercent,
    holidays,
    officeDays,
    replyBy,
  ];
}

class Application extends Entity {
  const Application({
    required this.id,
    required this.jobId,
    required this.date,
    this.status = ApplicationStatus.applied,
    this.documentId,
    this.letter = '',
    this.answers = const {},
    this.events = const [],
    this.offer,
  });

  @override
  final String id;
  final String jobId;
  final DateTime date;
  final ApplicationStatus status;
  final String? documentId;
  final String letter;
  final Map<String, String> answers;

  /// History, oldest first.
  final List<ApplicationEvent> events;
  final Offer? offer;

  DateTime get lastActivity =>
      events.where((e) => !e.isNote).lastOrNull?.at ?? date;

  /// Days without news once that is longer than [limit] and still waiting for
  /// the employer; otherwise null.
  int? silentDays(DateTime now, {int limit = 7}) {
    if (status != ApplicationStatus.applied &&
        status != ApplicationStatus.reviewing) {
      return null;
    }
    final days = now.dateOnly.difference(lastActivity.dateOnly).inDays;
    return days >= limit ? days : null;
  }

  Application moveTo(ApplicationStatus status, DateTime now) => _with(
    status: status,
    events: [...events, ApplicationEvent(now, status.label)],
  );

  Application withOffer(Offer offer, DateTime now) => Application(
    id: id,
    jobId: jobId,
    date: date,
    status: ApplicationStatus.offer,
    documentId: documentId,
    letter: letter,
    answers: answers,
    offer: offer,
    events: [
      ...events,
      ApplicationEvent(
        now,
        this.offer == null ? 'Offer received' : 'Offer updated',
      ),
    ],
  );

  Application addEvent(String text, DateTime now, {bool isNote = false}) =>
      _with(
        events: [
          ...events,
          ApplicationEvent(now, text, isNote: isNote),
        ],
      );

  Application _with({
    ApplicationStatus? status,
    List<ApplicationEvent>? events,
  }) => Application(
    id: id,
    jobId: jobId,
    date: date,
    status: status ?? this.status,
    documentId: documentId,
    letter: letter,
    answers: answers,
    events: events ?? this.events,
    offer: offer,
  );

  @override
  List<Object?> get props => [
    id,
    jobId,
    date,
    status,
    documentId,
    letter,
    answers,
    events,
    offer,
  ];
}

/// Days to wait after a rejection or withdrawal before applying again.
const reapplyDays = 90;

/// Why someone cannot apply, or null when they can.
String? applyBlocker(
  Job job,
  Iterable<Application> applications,
  DateTime now,
) {
  final last =
      (applications.where((a) => a.jobId == job.id).toList()
            ..sort((a, b) => b.date.compareTo(a.date)))
          .firstOrNull;
  if (last != null && last.status.isActive) return 'You already applied';
  if (last != null && last.status == ApplicationStatus.accepted) {
    return 'You accepted this job';
  }
  if (job.isClosed(now)) return 'Applications are closed';
  if (last != null) {
    final again = DateTime(
      last.lastActivity.year,
      last.lastActivity.month,
      last.lastActivity.day + reapplyDays,
    );
    if (now.isBefore(again)) return 'Apply again from ${Fmt.date(again)}';
  }
  return null;
}
