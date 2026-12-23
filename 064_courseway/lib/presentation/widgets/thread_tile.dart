import 'package:courseway/core/core.dart';

import '../../domain/community.dart';
import '../pages/thread_page.dart';

class ThreadTile extends StatelessWidget {
  const ThreadTile({super.key, required this.thread});

  final Thread thread;

  @override
  Widget build(BuildContext context) {
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    final count = thread.replies.length;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        onTap: () => context.push<void>(ThreadPage(threadId: thread.id)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 14,
          children: [
            Column(
              children: [
                Icon(
                  Icons.arrow_drop_up_rounded,
                  size: 26,
                  color: thread.hasVoted ? context.colors.primary : null,
                ),
                Text('${thread.votes}', style: context.text.titleSmall),
              ],
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text(thread.title, style: context.text.titleMedium),
                  Text(
                    thread.body,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodyMedium,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    spacing: 8,
                    children: [
                      Flexible(
                        child: Text(
                          '${thread.author}, ${Fmt.ago(thread.at)}, '
                          '$count ${count == 1 ? 'answer' : 'answers'}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: muted,
                        ),
                      ),
                      if (thread.isSolved)
                        Icon(
                          Icons.check_circle_rounded,
                          size: 16,
                          color: context.colors.primary,
                          semanticLabel: 'Solved',
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
