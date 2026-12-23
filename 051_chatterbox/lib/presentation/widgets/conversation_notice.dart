import 'package:chatterbox/core/core.dart';

import '../../domain/conversation.dart';
import '../cubits/messenger_cubit.dart';
import '../safety/report_page.dart';
import '../safety/safety_actions.dart';
import '../safety/safety_cubit.dart';
import 'names.dart';

/// Replaces the composer in requests, blocked chats and groups that were left.
class ConversationNotice extends StatelessWidget {
  const ConversationNotice({super.key, required this.chat});

  final Conversation chat;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<MessengerCubit>();
    final person = chat.memberIds.first;
    final name = context.titleOf(chat);
    final (message, actions) = chat.isRequest
        ? (
            '$name is not in your contacts. They cannot see that you read '
                'this until you accept.',
            <Widget>[
              _button(context, 'Block', () async {
                if (await confirmBlock(context, person, name)) {
                  await cubit.remove(chat.id);
                  if (context.mounted) context.pop();
                }
              }),
              _button(
                context,
                'Report',
                () => context.push<void>(
                  ReportPage(
                    targetId: person,
                    targetName: name,
                    quote: chat.messages.lastOrNull?.preview,
                    blockId: person,
                    blockName: name,
                  ),
                ),
              ),
              _button(
                context,
                'Accept',
                () => cubit.acceptRequest(chat.id),
                isPrimary: true,
              ),
            ],
          )
        : chat.hasLeft
        ? (
            'You left this group. You can still read the history.',
            <Widget>[
              _button(context, 'Delete chat', () {
                context.pop();
                cubit.remove(chat.id);
              }),
            ],
          )
        : (
            'You blocked $name.',
            <Widget>[
              _button(
                context,
                'Unblock',
                () => context.read<SafetyCubit>().unblock(person),
                isPrimary: true,
              ),
            ],
          );
    return Material(
      color: context.colors.surfaceContainerLowest,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Column(
            spacing: 12,
            children: [
              Text(
                message,
                textAlign: TextAlign.center,
                style: context.text.bodyMedium,
              ),
              Row(spacing: 10, children: actions),
            ],
          ),
        ),
      ),
    );
  }

  Widget _button(
    BuildContext context,
    String label,
    VoidCallback onPressed, {
    bool isPrimary = false,
  }) => Expanded(
    child: isPrimary
        ? FilledButton(onPressed: onPressed, child: Text(label))
        : OutlinedButton(onPressed: onPressed, child: Text(label)),
  );
}
