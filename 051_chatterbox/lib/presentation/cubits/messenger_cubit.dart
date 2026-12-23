import 'dart:async';

import 'package:chatterbox/core/core.dart';

import '../../domain/auto_reply.dart';
import '../../domain/contact.dart';
import '../../domain/conversation.dart';
import '../../domain/message.dart';
import '../../domain/poll.dart';
import '../../domain/reaction.dart';
import '../safety/safety_cubit.dart';
import 'chat_settings_cubit.dart';

/// Conversations plus the simulated remote participants.
class MessengerCubit extends CollectionCubit<Conversation> {
  MessengerCubit(
    super.repository, {
    required this.settings,
    required this.safety,
  });

  final ChatSettingsCubit settings;
  final SafetyCubit safety;
  final Set<Timer> _timers = {};

  /// Whether the signed-in user may write in [chat].
  bool canWrite(Conversation chat) =>
      !chat.hasLeft &&
      !chat.isRequest &&
      (chat.isGroup || !safety.isBlocked(chat.memberIds.first));

  Future<void> send(
    String id, {
    String text = '',
    Attachment? attachment,
    Poll? poll,
    String? replyToId,
    bool isForwarded = false,
  }) async {
    final body = text.trim();
    final chat = byId(id);
    if (chat == null || !canWrite(chat)) return;
    if (body.isEmpty && attachment == null && poll == null) return;
    final now = DateTime.now();
    final lifetime = chat.disappearAfter;
    final message = Message(
      id: newId(),
      authorId: me,
      text: body,
      sentAt: now,
      status: ReceiptStatus.sent,
      replyToId: replyToId,
      attachment: attachment,
      poll: poll,
      isForwarded: isForwarded,
      expiresAt: lifetime == null ? null : now.add(lifetime),
    );
    _simulateRemote(chat, message);
    await update(chat.append(message).copyWith(draft: ''));
  }

  void _simulateRemote(Conversation chat, Message sent) {
    final authors = chat.memberIds.where((m) => !safety.isBlocked(m)).toList();
    if (authors.isEmpty) return;
    final author = authors[chat.messages.length % authors.length];
    final id = chat.id;
    _after(
      500,
      () => _change(id, (c) => c.withReceipts(ReceiptStatus.delivered)),
    );
    _after(1100, () {
      _change(
        id,
        (c) =>
            (settings.state.sendsReadReceipts
                    ? c.withReceipts(ReceiptStatus.read)
                    : c)
                .copyWith(typingId: () => author),
      );
    });
    _after(2400, () {
      _change(id, (c) {
        final idle = c.copyWith(typingId: () => null);
        if (safety.isBlocked(author)) return idle;
        if (sent.poll != null) {
          return idle.withMessage(
            sent.id,
            (m) => m.copyWith(poll: m.poll!.vote(author, 0)),
          );
        }
        final now = DateTime.now();
        return idle.append(
          Message(
            id: newId(),
            authorId: author,
            text: sent.attachment == null
                ? replyTo(sent.text, c.messages.length)
                : 'Got it, thanks for sharing.',
            sentAt: now,
            status: ReceiptStatus.delivered,
            expiresAt: c.disappearAfter == null
                ? null
                : now.add(c.disappearAfter!),
          ),
        );
      });
    });
  }

  void edit(String id, String messageId, String text) => _changeMessage(
    id,
    messageId,
    (m) => text.trim().isEmpty || !m.canEdit(DateTime.now())
        ? m
        : m.copyWith(text: text.trim(), editedAt: DateTime.now()),
  );

  void react(String id, String messageId, Reaction reaction) =>
      _changeMessage(id, messageId, (m) => m.toggleReaction(me, reaction));

  void toggleStar(String id, String messageId) =>
      _changeMessage(id, messageId, (m) => m.copyWith(isStarred: !m.isStarred));

  void vote(String id, String messageId, int option) => _changeMessage(
    id,
    messageId,
    (m) => m.copyWith(poll: m.poll?.vote(me, option)),
  );

  void closePoll(String id, String messageId) => _changeMessage(
    id,
    messageId,
    (m) => m.isMine ? m.copyWith(poll: m.poll?.close()) : m,
  );

  void unsend(String id, String messageId) => _changeMessage(
    id,
    messageId,
    (m) => m.canUnsend(DateTime.now()) ? m.unsend() : m,
  );

  void deleteForMe(String id, String messageId) =>
      _change(id, (c) => c.without(messageId));

  /// Puts back a message removed with [deleteForMe].
  void restore(String id, Message message) => _change(
    id,
    (c) => c.copyWith(
      messages: [...c.messages, message]
        ..sort((a, b) => a.sentAt.compareTo(b.sentAt)),
    ),
  );

  void togglePinnedMessage(String id, String messageId) => _change(
    id,
    (c) => c.copyWith(
      pinnedMessageId: () => c.pinnedMessageId == messageId ? null : messageId,
    ),
  );

  void markRead(String id) {
    final chat = byId(id);
    if (chat == null || chat.isRequest || !chat.needsAttention) return;
    _change(id, (c) => c.markRead());
  }

  void toggleUnread(String id) => _change(
    id,
    (c) => c.needsAttention ? c.markRead() : c.copyWith(isMarkedUnread: true),
  );

  void togglePin(String id) =>
      _change(id, (c) => c.copyWith(isPinned: !c.isPinned));

  void setArchived(String id, {required bool value}) =>
      _change(id, (c) => c.copyWith(isArchived: value, isPinned: false));

  void saveDraft(String id, String text) {
    if (byId(id) case final chat? when chat.draft != text.trim()) {
      _change(id, (c) => c.copyWith(draft: text.trim()));
    }
  }

  void setDisappearAfter(String id, Duration? value, String actor) => _change(
    id,
    (c) => c
        .copyWith(disappearAfter: () => value)
        .append(
          _event(
            value == null
                ? '$actor turned off disappearing messages'
                : '$actor set messages to disappear after '
                      '${lifetimeLabel(value)}',
          ),
        ),
  );

  void clearHistory(String id) => _change(
    id,
    (c) => c.copyWith(messages: const [], pinnedMessageId: () => null),
  );

  void acceptRequest(String id) =>
      _change(id, (c) => c.copyWith(isRequest: false).markRead());

  /// Returns the id of the direct chat with [contactId], creating it if needed.
  String openDirect(String contactId) {
    for (final c in items) {
      if (!c.isGroup && c.memberIds.first == contactId) return c.id;
    }
    return _create(Conversation(id: newId(), memberIds: [contactId]));
  }

  String createGroup({
    required String title,
    required List<String> memberIds,
    required String description,
    required String actor,
  }) => _create(
    Conversation(
      id: newId(),
      isGroup: true,
      title: title.trim(),
      description: description.trim(),
      memberIds: memberIds,
      adminIds: const [me],
      messages: [_event('$actor created the group')],
    ),
  );

  String _create(Conversation chat) {
    add(chat.copyWith(disappearAfter: () => settings.state.disappearAfter));
    return chat.id;
  }

  /// Applies a membership or detail change and records it in the chat.
  bool changeGroup(
    String id,
    Conversation? Function(Conversation chat) change,
    String event,
  ) {
    final chat = byId(id);
    final next = chat == null ? null : change(chat);
    if (next == null) return false;
    update(next.append(_event(event)));
    return true;
  }

  Message _event(String text) => Message(
    id: newId(),
    authorId: me,
    text: text,
    sentAt: DateTime.now(),
    isSystem: true,
  );

  void _change(String id, Conversation Function(Conversation) change) {
    final chat = byId(id);
    if (chat != null) update(change(chat));
  }

  void _changeMessage(
    String id,
    String messageId,
    Message Function(Message) change,
  ) => _change(id, (c) => c.withMessage(messageId, change));

  void _after(int milliseconds, void Function() action) {
    late final Timer timer;
    timer = Timer(Duration(milliseconds: milliseconds), () {
      _timers.remove(timer);
      if (!isClosed) action();
    });
    _timers.add(timer);
  }

  @override
  Future<void> close() {
    for (final timer in _timers) {
      timer.cancel();
    }
    return super.close();
  }
}
