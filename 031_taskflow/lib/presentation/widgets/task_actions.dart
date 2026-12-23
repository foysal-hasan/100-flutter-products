import 'package:taskflow/core/core.dart';

import '../../domain/task.dart';

extension TaskActions on BuildContext {
  /// Snack bar with an undo button that closes on its own.
  void undoToast(String message, VoidCallback onUndo) =>
      ScaffoldMessenger.of(this)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(message),
            duration: const Duration(seconds: 5),
            persist: false,
            action: SnackBarAction(label: 'Undo', onPressed: onUndo),
          ),
        );

  /// Completes [task], creating the next occurrence of a repeating one, or
  /// reopens it.
  void toggleTask(Task task) {
    final cubit = read<CollectionCubit<Task>>();
    if (task.isDone) {
      cubit.update(task.copyWith(completedAt: () => null));
      return toast('Task reopened');
    }
    final (:done, :next) = completeTask(task, DateTime.now(), newId: newId);
    cubit.update(done);
    if (next != null) cubit.add(next);
    undoToast(
      next == null
          ? 'Task completed'
          : 'Completed. Next on ${Fmt.weekday(next.due!)}',
      () {
        cubit.update(task);
        if (next != null) cubit.remove(next.id);
      },
    );
  }

  void deleteTask(Task task) {
    final cubit = read<CollectionCubit<Task>>()..remove(task.id);
    undoToast('Task deleted', () => cubit.add(task));
  }

  void rescheduleTask(Task task, DateTime? day) {
    final cubit = read<CollectionCubit<Task>>()..update(task.rescheduled(day));
    undoToast(
      day == null ? 'Date removed' : 'Moved to ${Fmt.weekday(day)}',
      () => cubit.update(task),
    );
  }

  /// Adds a copy of [task] that starts unfinished.
  Task duplicateTask(Task task) {
    final copy = task.copyWith(
      id: newId(),
      createdAt: DateTime.now(),
      completedAt: () => null,
      comments: const [],
      subtasks: [for (final s in task.subtasks) Subtask(title: s.title)],
    );
    read<CollectionCubit<Task>>().add(copy);
    toast('Task duplicated');
    return copy;
  }
}
