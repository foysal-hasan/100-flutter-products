import 'package:taskflow/core/core.dart';

import 'project.dart';
import 'recurrence.dart';
import 'task.dart';

/// Fields recognised in a line such as
/// `Call Lena tomorrow 14:30 #website @calls !high ~30m`.
class QuickAdd extends Equatable {
  const QuickAdd({
    required this.title,
    this.due,
    this.hasTime = false,
    this.priority = TaskPriority.none,
    this.project,
    this.labels = const [],
    this.recurrence,
    this.estimate = 0,
  });

  factory QuickAdd.parse(
    String input, {
    required DateTime now,
    required List<Project> projects,
    required List<Label> labels,
  }) => _Parser(input, now, projects, labels).run();

  final String title;
  final DateTime? due;
  final bool hasTime;
  final TaskPriority priority;
  final Project? project;
  final List<Label> labels;
  final Recurrence? recurrence;
  final int estimate;

  Task toTask({required String id, required DateTime now}) => Task(
    id: id,
    title: title,
    createdAt: now,
    due: due,
    hasTime: hasTime,
    priority: priority,
    projectId: project?.id,
    labelIds: [for (final label in labels) label.id],
    recurrence: recurrence,
    estimate: estimate,
  );

  @override
  List<Object?> get props => [
    title,
    due,
    hasTime,
    priority,
    project,
    labels,
    recurrence,
    estimate,
  ];
}

class _Parser {
  _Parser(this._text, this._now, this._projects, this._labels);

  static const _weekdays = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];
  static const _weekdayPattern =
      r'(mon|tue|wed|thu|fri|sat|sun)(?:day|sday|nesday|rsday|urday)?';

  /// Short names need "on" or "next", so that "sun cream" stays a title.
  static const _weekdayDatePattern =
      r'(?:on |next )?(mon|tue|wed|thu|fri|sat|sun)(?:day|sday|nesday|rsday|urday)'
      r'|(?:on |next )(mon|tue|wed|thu|fri|sat|sun)';

  final DateTime _now;
  final List<Project> _projects;
  final List<Label> _labels;
  String _text;

  /// Removes the first whole-word match of [pattern] and returns it.
  Match? _take(String pattern) {
    final match = RegExp(
      '(?<=^|\\s)(?:$pattern)(?=\\s|\$)',
      caseSensitive: false,
    ).firstMatch(_text);
    if (match != null) {
      _text = '${_text.substring(0, match.start)}${_text.substring(match.end)}';
    }
    return match;
  }

  QuickAdd run() {
    final project = _project();
    final labels = _labelMatches();
    final priority = _priority();
    final estimate = _estimate();
    final time = _time();
    final (rule, first) = _recurrence();
    var due = _date() ?? first;
    if (time != null) {
      due ??= _day(time.isBefore(_now) ? 1 : 0);
      due = DateTime(due.year, due.month, due.day, time.hour, time.minute);
    }
    return QuickAdd(
      title: _text.trim().replaceAll(RegExp(r'\s+'), ' '),
      due: due,
      hasTime: time != null,
      priority: priority,
      project: project,
      labels: labels,
      recurrence: rule?.unit == RecurrenceUnit.month
          ? Recurrence(rule!.unit, every: rule.every, anchorDay: due?.day)
          : rule,
      estimate: estimate,
    );
  }

  DateTime _day(int offset) =>
      DateTime(_now.year, _now.month, _now.day + offset);

  static String _slug(String name) =>
      name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

  Project? _project() {
    for (final match in RegExp(r'(?<=^|\s)#(\S+)').allMatches(_text)) {
      final slug = _slug(match[1]!);
      if (slug.isEmpty) continue;
      for (final project in _projects) {
        if (!project.archived && _slug(project.name).startsWith(slug)) {
          _take(RegExp.escape(match[0]!));
          return project;
        }
      }
    }
    return null;
  }

  List<Label> _labelMatches() {
    final found = <Label>[];
    for (final match in RegExp(r'(?<=^|\s)@(\S+)').allMatches(_text).toList()) {
      final slug = _slug(match[1]!);
      if (slug.isEmpty) continue;
      final label = _labels
          .where((l) => _slug(l.name).startsWith(slug))
          .firstOrNull;
      if (label == null) continue;
      _take(RegExp.escape(match[0]!));
      if (!found.contains(label)) found.add(label);
    }
    return found;
  }

  TaskPriority _priority() {
    final match = _take(r'!(high|medium|med|low|1|2|3)');
    return switch (match?[1]?.toLowerCase()) {
      'high' || '1' => TaskPriority.high,
      'medium' || 'med' || '2' => TaskPriority.medium,
      'low' || '3' => TaskPriority.low,
      _ => TaskPriority.none,
    };
  }

  int _estimate() {
    final match = _take(r'~(?:(\d{1,2})h)?(?:(\d{1,3})m)?');
    if (match == null) return 0;
    return int.parse(match[1] ?? '0') * 60 + int.parse(match[2] ?? '0');
  }

  DateTime? _time() {
    final clock = _take(r'(?:at\s+)?([01]?\d|2[0-3]):([0-5]\d)');
    if (clock != null) {
      return _day(0).add(
        Duration(hours: int.parse(clock[1]!), minutes: int.parse(clock[2]!)),
      );
    }
    final half = _take(r'(?:at\s+)?(1[0-2]|[1-9])\s?(am|pm)');
    if (half == null) return null;
    final hour = int.parse(half[1]!) % 12;
    return _day(
      0,
    ).add(Duration(hours: half[2]!.toLowerCase() == 'pm' ? hour + 12 : hour));
  }

  (Recurrence?, DateTime?) _recurrence() {
    final weekday = _take('every $_weekdayPattern');
    if (weekday != null) {
      return (const Recurrence(RecurrenceUnit.week), _nextWeekday(weekday[1]!));
    }
    final match = _take(
      r'every (?:(\d{1,2}) )?(day|weekday|week|month)s?|(daily|weekly|monthly)',
    );
    if (match == null) return (null, null);
    final word = (match[2] ?? match[3])!.toLowerCase();
    final unit = switch (word) {
      'day' || 'daily' => RecurrenceUnit.day,
      'weekday' => RecurrenceUnit.weekday,
      'week' || 'weekly' => RecurrenceUnit.week,
      _ => RecurrenceUnit.month,
    };
    final every = int.parse(match[1] ?? '1');
    var first = _day(0);
    while (unit == RecurrenceUnit.weekday && first.weekday > DateTime.friday) {
      first = DateTime(first.year, first.month, first.day + 1);
    }
    return (Recurrence(unit, every: every == 0 ? 1 : every), first);
  }

  DateTime? _date() {
    if (_take('today|tonight') != null) return _day(0);
    if (_take('tomorrow|tmr') != null) return _day(1);
    final offset = _take(r'in (\d{1,3}) (day|week)s?');
    if (offset != null) {
      final unit = offset[2]!.toLowerCase() == 'week' ? 7 : 1;
      return _day(int.parse(offset[1]!) * unit);
    }
    if (_take('next week') != null) return _nextWeekday('mon');
    final weekday = _take(_weekdayDatePattern);
    return weekday == null ? null : _nextWeekday((weekday[1] ?? weekday[2])!);
  }

  /// The coming [name], never today.
  DateTime _nextWeekday(String name) {
    final target = _weekdays.indexOf(name.toLowerCase()) + 1;
    final ahead = (target - _now.weekday) % 7;
    return _day(ahead == 0 ? 7 : ahead);
  }
}
