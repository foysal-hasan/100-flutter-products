import 'package:chatterbox/core/core.dart';

import '../../domain/conversation.dart';
import '../../domain/message.dart';
import '../cubits/messenger_cubit.dart';
import '../widgets/chat_avatar.dart';
import '../widgets/names.dart';

/// Sends a copy of [message] to up to [maxTargets] chats.
class ForwardPage extends StatefulWidget {
  const ForwardPage({super.key, required this.message});

  static const maxTargets = 5;

  final Message message;

  @override
  State<ForwardPage> createState() => _ForwardPageState();
}

class _ForwardPageState extends State<ForwardPage> {
  final _picked = <String>{};
  var _query = '';

  void _send() {
    final cubit = context.read<MessengerCubit>();
    for (final id in _picked) {
      cubit.send(
        id,
        text: widget.message.text,
        attachment: widget.message.attachment,
        isForwarded: true,
      );
    }
    context
      ..pop()
      ..toast(
        _picked.length == 1
            ? 'Forwarded to 1 chat'
            : 'Forwarded to ${_picked.length} chats',
      );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<MessengerCubit>();
    final chats = sortConversations(
      cubit.items.where(
        (c) =>
            cubit.canWrite(c) &&
            context.titleOf(c).toLowerCase().contains(_query.toLowerCase()),
      ),
    );
    final full = _picked.length >= ForwardPage.maxTargets;
    return Scaffold(
      appBar: AppBar(title: const Text('Forward to')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: FilledButton(
            onPressed: _picked.isEmpty ? null : _send,
            child: Text(
              _picked.isEmpty ? 'Forward' : 'Forward to ${_picked.length}',
            ),
          ),
        ),
      ),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                AppCard(
                  child: Row(
                    spacing: 12,
                    children: [
                      Icon(
                        Icons.shortcut_rounded,
                        color: context.colors.primary,
                      ),
                      Expanded(
                        child: Text(
                          widget.message.preview,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                SearchField(
                  hint: 'Find a chat',
                  onChanged: (v) => setState(() => _query = v),
                ),
                Text(
                  'Up to ${ForwardPage.maxTargets} chats at a time',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (chats.isEmpty)
            const EmptyState(
              icon: Icons.search_off_rounded,
              title: 'No chat found',
            ),
          for (final chat in chats)
            CheckboxListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20),
              secondary: ChatAvatar(chat, size: 44),
              title: Text(context.titleOf(chat)),
              value: _picked.contains(chat.id),
              onChanged: full && !_picked.contains(chat.id)
                  ? null
                  : (on) => setState(
                      () => on ?? false
                          ? _picked.add(chat.id)
                          : _picked.remove(chat.id),
                    ),
            ),
        ],
      ),
    );
  }
}
