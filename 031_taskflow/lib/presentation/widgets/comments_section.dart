import 'package:taskflow/core/core.dart';

import '../../domain/task.dart';
import 'inline_input.dart';
import 'task_actions.dart';

class CommentsSection extends StatelessWidget {
  const CommentsSection({super.key, required this.task});

  final Task task;

  void _delete(BuildContext context, TaskComment comment) {
    final cubit = context.read<CollectionCubit<Task>>()
      ..update(
        task.copyWith(
          comments: task.comments.where((c) => c != comment).toList(),
        ),
      );
    context.undoToast('Comment deleted', () => cubit.update(task));
  }

  @override
  Widget build(BuildContext context) {
    final me = context.select((AccountCubit c) => c.state.user?.name) ?? 'You';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader('Comments'),
        for (final comment in task.comments)
          Padding(
            padding: const EdgeInsets.only(bottom: Gap.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Avatar(comment.author, size: 32),
                const SizedBox(width: Gap.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${comment.author}  ·  ${Fmt.ago(comment.at)}',
                        style: context.text.labelMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(comment.body, style: context.text.bodyMedium),
                    ],
                  ),
                ),
                if (comment.author == me)
                  IconButton(
                    tooltip: 'Delete comment',
                    onPressed: () => _delete(context, comment),
                    icon: const Icon(Icons.close_rounded, size: 18),
                  ),
              ],
            ),
          ),
        InlineInput(
          hint: 'Write a comment',
          tooltip: 'Send comment',
          icon: Icons.send_rounded,
          onSubmit: (body) => context.read<CollectionCubit<Task>>().update(
            task.copyWith(
              comments: [
                ...task.comments,
                TaskComment(author: me, body: body, at: DateTime.now()),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
