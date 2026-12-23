import 'package:meetly/core/core.dart';

import '../domain/meeting.dart';
import '../domain/person.dart';
import 'cubits/prefs_cubit.dart';

/// Build-time lookups; the `watch` ones subscribe the calling widget.
extension MeetingContext on BuildContext {
  MeetingPrefs get prefs => watch<PrefsCubit>().state;

  List<Meeting> watchMeetings() =>
      watch<CollectionCubit<Meeting>>().state.items;

  Meeting? watchMeeting(String id) =>
      watch<CollectionCubit<Meeting>>().byId(id);

  CollectionCubit<Meeting> get meetingsCubit =>
      read<CollectionCubit<Meeting>>();

  /// The signed-in user followed by everyone in the directory.
  List<Person> watchPeople() => [
    if (watch<AccountCubit>().state.user case final user?)
      Person(id: myId, name: user.name, role: 'You', email: user.email),
    ...watch<CollectionCubit<Person>>().state.items,
  ];

  String personName(String id) =>
      watchPeople().where((p) => p.id == id).firstOrNull?.name ??
      'Former colleague';

  /// `You` for the signed-in user.
  String shortName(String id) =>
      id == myId ? 'You' : personName(id).split(' ').first;

  /// Accent for warnings, lightened on dark backgrounds.
  Color get alert => Theme.of(this).brightness == Brightness.dark
      ? const Color(0xFFFB7185)
      : colors.tertiary;

  void undoable(String message, VoidCallback onUndo) =>
      ScaffoldMessenger.of(this)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(message),
            action: SnackBarAction(label: 'Undo', onPressed: onUndo),
          ),
        );

  /// Saves [next] and offers to return to [before].
  void updateWithUndo(Meeting before, Meeting next, String message) {
    final cubit = meetingsCubit..update(next);
    undoable(message, () => cubit.update(before));
  }
}

String countLabel(int count, String one, [String? many]) =>
    '$count ${count == 1 ? one : many ?? '${one}s'}';

String minutesLabel(int minutes) {
  if (minutes < 60) return '$minutes min';
  final rest = minutes % 60;
  return rest == 0 ? '${minutes ~/ 60} h' : '${minutes ~/ 60} h $rest min';
}

String dayLabel(DateTime day) {
  final today = DateTime.now().dateOnly;
  return switch ((day.dateOnly.difference(today).inHours / 24).round()) {
    0 => 'Today',
    1 => 'Tomorrow',
    -1 => 'Yesterday',
    _ => Fmt.weekday(day),
  };
}

String timeSpan(Meeting m) => '${Fmt.time(m.start)} – ${Fmt.time(m.end)}';
