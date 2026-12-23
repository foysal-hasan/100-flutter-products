import 'package:pipeline_crm/core/core.dart';

enum ActivityType {
  call('Call', Icons.call_outlined),
  meeting('Meeting', Icons.groups_outlined),
  email('Email', Icons.mail_outline),
  task('Task', Icons.check_circle_outline);

  const ActivityType(this.label, this.icon);

  final String label;
  final IconData icon;
}

class Activity extends Entity {
  const Activity({
    required this.id,
    required this.dealId,
    required this.ownerId,
    required this.type,
    required this.subject,
    required this.due,
    this.completedAt,
    this.outcome = '',
  });

  @override
  final String id;
  final String dealId;
  final String ownerId;
  final ActivityType type;
  final String subject;
  final DateTime due;
  final DateTime? completedAt;

  /// What happened, recorded on completion.
  final String outcome;

  bool get done => completedAt != null;

  bool isOverdue(DateTime now) => !done && due.dateOnly.isBefore(now.dateOnly);

  Activity complete(DateTime now, {String outcome = ''}) =>
      _with(completedAt: now, outcome: outcome.trim());

  Activity reopen() => _with(completedAt: null, outcome: '');

  Activity _with({required DateTime? completedAt, required String outcome}) =>
      Activity(
        id: id,
        dealId: dealId,
        ownerId: ownerId,
        type: type,
        subject: subject,
        due: due,
        completedAt: completedAt,
        outcome: outcome,
      );

  @override
  List<Object?> get props => [
    id,
    dealId,
    ownerId,
    type,
    subject,
    due,
    completedAt,
    outcome,
  ];
}

enum AgendaGroup {
  overdue('Overdue'),
  today('Today'),
  upcoming('Upcoming'),
  done('Done');

  const AgendaGroup(this.label);

  final String label;
}

/// Splits activities by urgency. Finished ones come newest first.
Map<AgendaGroup, List<Activity>> agenda(
  Iterable<Activity> items,
  DateTime now,
) {
  final sorted = [...items]..sort((a, b) => a.due.compareTo(b.due));
  final open = sorted.where((a) => !a.done);
  return {
    AgendaGroup.overdue: open.where((a) => a.isOverdue(now)).toList(),
    AgendaGroup.today: open.where((a) => a.due.isSameDay(now)).toList(),
    AgendaGroup.upcoming: open
        .where((a) => a.due.dateOnly.isAfter(now.dateOnly))
        .toList(),
    AgendaGroup.done: sorted.where((a) => a.done).toList()
      ..sort((a, b) => b.completedAt!.compareTo(a.completedAt!)),
  };
}
