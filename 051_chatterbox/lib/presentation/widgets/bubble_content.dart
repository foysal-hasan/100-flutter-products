import 'package:chatterbox/core/core.dart';

import '../../domain/contact.dart';
import '../../domain/message.dart';
import '../../domain/poll.dart';
import '../cubits/messenger_cubit.dart';
import '../pages/contact_page.dart';
import '../pages/photo_page.dart';
import 'names.dart';
import 'photo_art.dart';

class AttachmentView extends StatelessWidget {
  const AttachmentView({
    super.key,
    required this.attachment,
    required this.ink,
  });

  final Attachment attachment;
  final Color ink;

  @override
  Widget build(BuildContext context) => switch (attachment.kind) {
    AttachmentKind.photo => GestureDetector(
      onTap: () => context.push<void>(PhotoPage(attachment: attachment)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              width: 236,
              height: 156,
              child: PhotoArt(
                int.tryParse(attachment.ref) ?? 0,
                label: attachment.label,
              ),
            ),
          ),
          if (attachment.label.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(attachment.label, style: TextStyle(color: ink)),
            ),
        ],
      ),
    ),
    AttachmentKind.place => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(
            width: 236,
            height: 112,
            child: MapArt(attachment.label.length),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          attachment.label,
          style: context.text.titleSmall?.copyWith(color: ink),
        ),
        Text(
          attachment.ref,
          style: context.text.bodySmall?.copyWith(
            color: ink.withValues(alpha: 0.8),
          ),
        ),
      ],
    ),
    AttachmentKind.contact => InkWell(
      onTap: () => context.push<void>(ContactPage(id: attachment.ref)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 10,
        children: [
          Avatar(attachment.label, size: 40),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  attachment.label,
                  style: context.text.titleSmall?.copyWith(color: ink),
                ),
                Text(
                  'View contact',
                  style: context.text.bodySmall?.copyWith(color: ink),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  };
}

class PollView extends StatelessWidget {
  const PollView({
    super.key,
    required this.chatId,
    required this.message,
    required this.ink,
  });

  final String chatId;
  final Message message;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final poll = message.poll!;
    final cubit = context.read<MessengerCubit>();
    final count = poll.voters.length;
    return SizedBox(
      width: 250,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            poll.question,
            style: context.text.titleMedium?.copyWith(color: ink),
          ),
          Text(
            poll.isClosed
                ? 'Final result'
                : poll.allowsMultiple
                ? 'Choose any'
                : 'Choose one',
            style: context.text.bodySmall?.copyWith(
              color: ink.withValues(alpha: 0.75),
            ),
          ),
          const SizedBox(height: 6),
          for (final (i, option) in poll.options.indexed)
            _Option(
              option: option,
              share: poll.share(i),
              ink: ink,
              onTap: poll.isClosed
                  ? null
                  : () => cubit.vote(chatId, message.id, i),
            ),
          Row(
            children: [
              Expanded(
                child: Text(
                  count == 1 ? '1 vote' : '$count votes',
                  style: context.text.bodySmall?.copyWith(color: ink),
                ),
              ),
              if (message.isMine && !poll.isClosed)
                TextButton(
                  style: TextButton.styleFrom(foregroundColor: ink),
                  onPressed: () => cubit.closePoll(chatId, message.id),
                  child: const Text('Close poll'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({
    required this.option,
    required this.share,
    required this.ink,
    required this.onTap,
  });

  final PollOption option;
  final double share;
  final Color ink;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final picked = option.voters.contains(me);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          spacing: 10,
          children: [
            Icon(
              picked
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_off_rounded,
              semanticLabel: picked ? 'Your vote' : null,
              size: 20,
              color: ink.withValues(alpha: picked ? 1 : 0.55),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 5,
                children: [
                  Text(option.label, style: TextStyle(color: ink)),
                  LinearProgressIndicator(
                    value: share,
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(6),
                    color: context.colors.tertiary,
                    backgroundColor: ink.withValues(alpha: 0.14),
                  ),
                ],
              ),
            ),
            Text(
              '${option.voters.length}',
              style: context.text.labelMedium?.copyWith(color: ink),
            ),
          ],
        ),
      ),
    );
  }
}

/// Excerpt of the message being answered.
class QuoteView extends StatelessWidget {
  const QuoteView({super.key, required this.message, required this.ink});

  final Message? message;
  final Color ink;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
    decoration: BoxDecoration(
      color: ink.withValues(alpha: 0.09),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (message case final quoted?)
          Text(
            context.nameOf(quoted.authorId),
            style: context.text.labelMedium?.copyWith(color: ink),
          ),
        Text(
          message?.preview ?? 'Original message is gone',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: context.text.bodySmall?.copyWith(
            color: ink.withValues(alpha: 0.85),
          ),
        ),
      ],
    ),
  );
}
