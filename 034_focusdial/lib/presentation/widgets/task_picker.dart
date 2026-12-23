import 'package:focusdial/core/core.dart';

import '../../domain/focus.dart';
import 'visuals.dart';

/// Opens a list of open tasks. Resolves to a record with the chosen id, or a
/// null id for "no task"; null when dismissed.
Future<(String?,)?> pickTask(BuildContext context, {bool allowNone = true}) =>
    context.sheet<(String?,)>((_) => _TaskPicker(allowNone: allowNone));

class _TaskPicker extends StatelessWidget {
  const _TaskPicker({required this.allowNone});

  final bool allowNone;

  @override
  Widget build(BuildContext context) {
    final tasks = context.watch<CollectionCubit<FocusTask>>().state.items.where(
      (t) => !t.done,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Focus on', style: context.text.titleLarge),
        const SizedBox(height: Gap.sm),
        if (allowNone)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.remove_circle_outline, color: context.muted),
            title: const Text('No task'),
            onTap: () => context.pop<(String?,)>((null,)),
          ),
        for (final task in tasks) _TaskOption(task: task),
      ],
    );
  }
}

class _TaskOption extends StatelessWidget {
  const _TaskOption({required this.task});

  final FocusTask task;

  @override
  Widget build(BuildContext context) {
    final project = context.projectOf(task.id);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        Icons.adjust_rounded,
        color: Color(project?.color ?? 0xFF94A3B8),
      ),
      title: Text(task.title),
      subtitle: Text(project?.name ?? 'No project'),
      onTap: () => context.pop<(String?,)>((task.id,)),
    );
  }
}
