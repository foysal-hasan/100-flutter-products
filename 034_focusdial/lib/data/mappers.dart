import 'package:focusdial/core/core.dart';

import '../domain/focus.dart';
import '../domain/plan.dart';
import '../domain/timer.dart';

int _int(Object? value) => (value! as num).toInt();

DateTime? _date(Object? value) =>
    value == null ? null : DateTime.parse(value as String);

List<DistractionReason> _reasons(Object? value) => [
  for (final name in (value as List<dynamic>? ?? const []).cast<String>())
    DistractionReason.values.byName(name),
];

FocusTask taskFromJson(Json json) => FocusTask(
  id: json['id'] as String,
  title: json['title'] as String,
  estimate: _int(json['estimate']),
  projectId: json['projectId'] as String?,
  notes: json['notes'] as String? ?? '',
  done: json['done'] as bool,
);

Json taskToJson(FocusTask task) => {
  'id': task.id,
  'title': task.title,
  'estimate': task.estimate,
  'projectId': task.projectId,
  'notes': task.notes,
  'done': task.done,
};

Project projectFromJson(Json json) => Project(
  id: json['id'] as String,
  name: json['name'] as String,
  color: _int(json['color']),
  weeklyGoal: _int(json['weeklyGoal']),
);

Json projectToJson(Project project) => {
  'id': project.id,
  'name': project.name,
  'color': project.color,
  'weeklyGoal': project.weeklyGoal,
};

FocusSession sessionFromJson(Json json) => FocusSession(
  id: json['id'] as String,
  startedAt: DateTime.parse(json['startedAt'] as String),
  minutes: _int(json['minutes']),
  taskId: json['taskId'] as String?,
  completed: json['completed'] as bool? ?? true,
  rating: _int(json['rating'] ?? 0),
  note: json['note'] as String? ?? '',
  distractions: _reasons(json['distractions']),
);

Json sessionToJson(FocusSession session) => {
  'id': session.id,
  'startedAt': session.startedAt.toIso8601String(),
  'minutes': session.minutes,
  'taskId': session.taskId,
  'completed': session.completed,
  'rating': session.rating,
  'note': session.note,
  'distractions': [for (final d in session.distractions) d.name],
};

TimerPreset presetFromJson(Json json) => TimerPreset(
  id: json['id'] as String,
  name: json['name'] as String,
  focus: _int(json['focus']),
  shortBreak: _int(json['shortBreak']),
  longBreak: _int(json['longBreak']),
  rounds: _int(json['rounds']),
  openEnded: json['openEnded'] as bool? ?? false,
);

Json presetToJson(TimerPreset preset) => {
  'id': preset.id,
  'name': preset.name,
  'focus': preset.focus,
  'shortBreak': preset.shortBreak,
  'longBreak': preset.longBreak,
  'rounds': preset.rounds,
  'openEnded': preset.openEnded,
};

PlanBlock blockFromJson(Json json) => PlanBlock(
  id: json['id'] as String,
  day: DateTime.parse(json['day'] as String),
  start: _int(json['start']),
  rounds: _int(json['rounds']),
  length: _int(json['length']),
  taskId: json['taskId'] as String,
  presetId: json['presetId'] as String,
);

Json blockToJson(PlanBlock block) => {
  'id': block.id,
  'day': block.day.toIso8601String(),
  'start': block.start,
  'rounds': block.rounds,
  'length': block.length,
  'taskId': block.taskId,
  'presetId': block.presetId,
};

TimerState timerFromJson(Json json) => TimerState(
  preset: presetFromJson(json['preset'] as Json),
  phase: Phase.values.byName(json['phase'] as String),
  elapsed: Duration(milliseconds: _int(json['elapsed'])),
  length: json['length'] == null
      ? null
      : Duration(milliseconds: _int(json['length'])),
  anchor: _date(json['anchor']),
  startedAt: _date(json['startedAt']),
  completedRounds: _int(json['completedRounds']),
  taskId: json['taskId'] as String?,
  distractions: _reasons(json['distractions']),
);

Json timerToJson(TimerState state) => {
  'preset': presetToJson(state.preset),
  'phase': state.phase.name,
  'elapsed': state.elapsed.inMilliseconds,
  'length': state.length?.inMilliseconds,
  'anchor': state.anchor?.toIso8601String(),
  'startedAt': state.startedAt?.toIso8601String(),
  'completedRounds': state.completedRounds,
  'taskId': state.taskId,
  'distractions': [for (final d in state.distractions) d.name],
};
