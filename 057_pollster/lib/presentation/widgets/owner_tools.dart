import 'package:pollster/core/core.dart';

import '../../domain/ballot.dart';
import '../../domain/poll.dart';
import '../pages/compose_poll_page.dart';
import '../poll_actions.dart';

/// Edit, extend and close buttons for the author of a poll.
class OwnerTools extends StatelessWidget {
  const OwnerTools({super.key, required this.poll});

  final Poll poll;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    if (!poll.isOpen(now)) return const SizedBox.shrink();
    final canEdit = canEditContent(poll, now);
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Your poll', style: context.text.titleSmall),
          const SizedBox(height: 2),
          Text(
            canEdit
                ? 'You can edit everything until the first person votes.'
                : 'People have voted, so the question and answers are fixed.',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.md),
          Wrap(
            spacing: Gap.sm,
            runSpacing: Gap.sm,
            children: [
              if (canEdit)
                ActionChip(
                  avatar: const Icon(Icons.edit_rounded, size: 18),
                  label: const Text('Edit'),
                  onPressed: () =>
                      context.push<void>(ComposePollPage(editing: poll)),
                ),
              ActionChip(
                avatar: const Icon(Icons.more_time_rounded, size: 18),
                label: const Text('Add 3 days'),
                onPressed: () => context.extend(poll, 3),
              ),
              ActionChip(
                avatar: const Icon(Icons.flag_rounded, size: 18),
                label: const Text('Close now'),
                onPressed: () => context.closeNow(poll),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
