import 'package:meetly/core/core.dart' show DateOnly, Entity;

class AgendaItem extends Entity {
  const AgendaItem({
    required this.id,
    required this.text,
    this.done = false,
    this.minutes = 10,
    this.ownerId = '',
    this.notes = '',
    this.secondsSpent = 0,
  });

  @override
  final String id;
  final String text;
  final bool done;

  /// Planned length.
  final int minutes;
  final String ownerId;
  final String notes;

  /// Measured while the meeting runs.
  final int secondsSpent;

  AgendaItem toggled() => copyWith(done: !done);

  AgendaItem copyWith({
    String? id,
    String? text,
    bool? done,
    int? minutes,
    String? ownerId,
    String? notes,
    int? secondsSpent,
  }) => AgendaItem(
    id: id ?? this.id,
    text: text ?? this.text,
    done: done ?? this.done,
    minutes: minutes ?? this.minutes,
    ownerId: ownerId ?? this.ownerId,
    notes: notes ?? this.notes,
    secondsSpent: secondsSpent ?? this.secondsSpent,
  );

  @override
  List<Object?> get props => [
    id,
    text,
    done,
    minutes,
    ownerId,
    notes,
    secondsSpent,
  ];
}

class ActionItem extends Entity {
  const ActionItem({
    required this.id,
    required this.text,
    required this.ownerId,
    required this.due,
    this.completedAt,
    this.urgent = false,
  });

  @override
  final String id;
  final String text;
  final String ownerId;
  final DateTime due;

  /// Null while the action is open.
  final DateTime? completedAt;
  final bool urgent;

  bool get done => completedAt != null;

  /// Due today is not yet overdue.
  bool isOverdue(DateTime now) => !done && due.dateOnly.isBefore(now.dateOnly);

  bool get finishedLate => done && completedAt!.dateOnly.isAfter(due.dateOnly);

  ActionItem toggled(DateTime now) => ActionItem(
    id: id,
    text: text,
    ownerId: ownerId,
    due: due,
    completedAt: done ? null : now,
    urgent: urgent,
  );

  ActionItem copyWith({
    String? text,
    String? ownerId,
    DateTime? due,
    bool? urgent,
  }) => ActionItem(
    id: id,
    text: text ?? this.text,
    ownerId: ownerId ?? this.ownerId,
    due: due ?? this.due,
    completedAt: completedAt,
    urgent: urgent ?? this.urgent,
  );

  @override
  List<Object?> get props => [id, text, ownerId, due, completedAt, urgent];
}

class Decision extends Entity {
  const Decision({
    required this.id,
    required this.text,
    this.reason = '',
    this.ownerId = '',
    this.replacedBy = '',
  });

  @override
  final String id;
  final String text;
  final String reason;
  final String ownerId;

  /// Id of the newer decision that overrules this one.
  final String replacedBy;

  bool get isActive => replacedBy.isEmpty;

  Decision copyWith({
    String? text,
    String? reason,
    String? ownerId,
    String? replacedBy,
  }) => Decision(
    id: id,
    text: text ?? this.text,
    reason: reason ?? this.reason,
    ownerId: ownerId ?? this.ownerId,
    replacedBy: replacedBy ?? this.replacedBy,
  );

  @override
  List<Object?> get props => [id, text, reason, ownerId, replacedBy];
}

class Meeting extends Entity {
  const Meeting({
    required this.id,
    required this.title,
    required this.start,
    required this.attendees,
    this.minutes = 45,
    this.place = '',
    this.purpose = '',
    this.agenda = const [],
    this.decisions = const [],
    this.actions = const [],
    this.parked = const [],
    this.notes = '',
    this.seriesId = '',
    this.startedAt,
    this.endedAt,
    this.rating = 0,
  });

  @override
  final String id;
  final String title;
  final DateTime start;

  /// Planned length.
  final int minutes;

  /// Person ids.
  final List<String> attendees;
  final String place;
  final String purpose;
  final List<AgendaItem> agenda;
  final List<Decision> decisions;
  final List<ActionItem> actions;

  /// Topics set aside for another time.
  final List<String> parked;
  final String notes;

  /// Id of the first meeting in a chain of follow-ups.
  final String seriesId;
  final DateTime? startedAt;
  final DateTime? endedAt;

  /// 1 to 5, or 0 when the meeting was not rated.
  final int rating;

  DateTime get end => start.add(Duration(minutes: minutes));
  bool get isRunning => startedAt != null && endedAt == null;
  bool get isClosed => endedAt != null;
  String get series => seriesId.isEmpty ? id : seriesId;

  int get plannedMinutes => agenda.fold(0, (sum, a) => sum + a.minutes);

  /// Real length once closed, otherwise the plan.
  int get actualMinutes => isClosed && startedAt != null
      ? endedAt!.difference(startedAt!).inMinutes
      : minutes;

  double get agendaProgress =>
      agenda.isEmpty ? 0 : agenda.where((a) => a.done).length / agenda.length;

  /// Took place in the past but was never closed.
  bool needsClosing(DateTime now) => !isClosed && end.isBefore(now);

  Meeting toggleAction(String actionId, DateTime now) => copyWith(
    actions: [for (final a in actions) a.id == actionId ? a.toggled(now) : a],
  );

  Meeting toggleAgenda(String itemId) => copyWith(
    agenda: [for (final a in agenda) a.id == itemId ? a.toggled() : a],
  );

  /// Adds [item], or replaces the topic with the same id.
  Meeting withTopic(AgendaItem item) => copyWith(agenda: _put(agenda, item));
  Meeting withAction(ActionItem item) => copyWith(actions: _put(actions, item));
  Meeting withDecision(Decision item) =>
      copyWith(decisions: _put(decisions, item));

  static List<T> _put<T extends Entity>(List<T> items, T item) =>
      items.any((i) => i.id == item.id)
      ? [for (final i in items) i.id == item.id ? item : i]
      : [...items, item];

  Meeting copyWith({
    String? title,
    DateTime? start,
    int? minutes,
    List<String>? attendees,
    String? place,
    String? purpose,
    List<AgendaItem>? agenda,
    List<Decision>? decisions,
    List<ActionItem>? actions,
    List<String>? parked,
    String? notes,
    DateTime? Function()? startedAt,
    DateTime? Function()? endedAt,
    int? rating,
  }) => Meeting(
    id: id,
    title: title ?? this.title,
    start: start ?? this.start,
    minutes: minutes ?? this.minutes,
    attendees: attendees ?? this.attendees,
    place: place ?? this.place,
    purpose: purpose ?? this.purpose,
    agenda: agenda ?? this.agenda,
    decisions: decisions ?? this.decisions,
    actions: actions ?? this.actions,
    parked: parked ?? this.parked,
    notes: notes ?? this.notes,
    seriesId: seriesId,
    startedAt: startedAt == null ? this.startedAt : startedAt(),
    endedAt: endedAt == null ? this.endedAt : endedAt(),
    rating: rating ?? this.rating,
  );

  @override
  List<Object?> get props => [
    id,
    title,
    start,
    minutes,
    attendees,
    place,
    purpose,
    agenda,
    decisions,
    actions,
    parked,
    notes,
    seriesId,
    startedAt,
    endedAt,
    rating,
  ];
}
