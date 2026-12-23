import 'package:calendo/core/core.dart';

import '../domain/event.dart';
import '../domain/series.dart';
import 'calendar_context.dart';

/// Writes [change] to the events collection.
Future<void> commitChange(
  CollectionCubit<CalendarEvent> cubit,
  EventChange change,
) async {
  for (final event in change.deleted.toList()) {
    await cubit.remove(event.id);
  }
  for (final event in change.updated.toList()) {
    await cubit.update(event);
  }
  for (final event in change.created.toList()) {
    await cubit.add(event);
  }
}

/// Asks how far a change to a repeating event reaches. Null means cancelled.
Future<EditScope?> askScope(BuildContext context, {required String verb}) =>
    context.sheet<EditScope>(
      (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$verb repeating event', style: context.text.titleLarge),
          const SizedBox(height: 8),
          for (final scope in EditScope.values)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(switch (scope) {
                EditScope.one => Icons.event_rounded,
                EditScope.future => Icons.keyboard_double_arrow_right_rounded,
                EditScope.all => Icons.event_repeat_rounded,
              }),
              title: Text(scope.label),
              onTap: () => context.pop(scope),
            ),
        ],
      ),
    );

/// Deletes the occurrence at [occurrence] with an undo option. Returns whether
/// anything was deleted.
Future<bool> deleteEvent(
  BuildContext context,
  CalendarEvent series,
  DateTime occurrence,
) async {
  final cubit = context.read<CollectionCubit<CalendarEvent>>();
  var scope = EditScope.all;
  if (series.recurrence.repeats) {
    final choice = await askScope(context, verb: 'Delete');
    if (choice == null || !context.mounted) return false;
    scope = choice;
  }
  final change = deleteOccurrence(
    series: series,
    occurrence: occurrence,
    scope: scope,
  );
  context.undoable(
    '${series.title} deleted',
    () => commitChange(cubit, change.inverse),
  );
  await commitChange(cubit, change);
  return true;
}
