import 'package:chatterbox/core/core.dart';

import 'contact.dart';
import 'message.dart';

class Conversation extends Entity {
  const Conversation({
    required this.id,
    required this.memberIds,
    this.title = '',
    this.description = '',
    this.adminIds = const [],
    this.messages = const [],
    this.isGroup = false,
    this.isPinned = false,
    this.isArchived = false,
    this.isRequest = false,
    this.isMarkedUnread = false,
    this.hasLeft = false,
    this.draft = '',
    this.disappearAfter,
    this.pinnedMessageId,
    this.typingId,
  });

  static const maxMembers = 32;

  @override
  final String id;

  /// Everyone except the signed-in user.
  final List<String> memberIds;

  /// Group name; empty for direct chats.
  final String title;
  final String description;
  final List<String> adminIds;

  /// Oldest first.
  final List<Message> messages;
  final bool isGroup;
  final bool isPinned;
  final bool isArchived;

  /// First contact from a stranger, waiting for a decision.
  final bool isRequest;
  final bool isMarkedUnread;
  final bool hasLeft;
  final String draft;

  /// Lifetime of new messages; null keeps them.
  final Duration? disappearAfter;
  final String? pinnedMessageId;

  /// Member currently typing. Transient; never persisted.
  final String? typingId;

  bool get isAdmin => adminIds.contains(me);
  int get unread => messages.where((m) => m.isUnread).length;
  bool get needsAttention => unread > 0 || isMarkedUnread;

  Message? messageById(String? messageId) {
    for (final m in messages) {
      if (m.id == messageId) return m;
    }
    return null;
  }

  /// Messages that have not expired and are not from [blocked] people.
  List<Message> visible(DateTime now, {bool Function(String id)? blocked}) => [
    for (final m in messages)
      if (!m.isExpired(now) && !(blocked?.call(m.authorId) ?? false)) m,
  ];

  Conversation copyWith({
    List<String>? memberIds,
    String? title,
    String? description,
    List<String>? adminIds,
    List<Message>? messages,
    bool? isPinned,
    bool? isArchived,
    bool? isRequest,
    bool? isMarkedUnread,
    bool? hasLeft,
    String? draft,
    Duration? Function()? disappearAfter,
    String? Function()? pinnedMessageId,
    String? Function()? typingId,
  }) => Conversation(
    id: id,
    memberIds: memberIds ?? this.memberIds,
    title: title ?? this.title,
    description: description ?? this.description,
    adminIds: adminIds ?? this.adminIds,
    messages: messages ?? this.messages,
    isGroup: isGroup,
    isPinned: isPinned ?? this.isPinned,
    isArchived: isArchived ?? this.isArchived,
    isRequest: isRequest ?? this.isRequest,
    isMarkedUnread: isMarkedUnread ?? this.isMarkedUnread,
    hasLeft: hasLeft ?? this.hasLeft,
    draft: draft ?? this.draft,
    disappearAfter: disappearAfter == null
        ? this.disappearAfter
        : disappearAfter(),
    pinnedMessageId: pinnedMessageId == null
        ? this.pinnedMessageId
        : pinnedMessageId(),
    typingId: typingId == null ? this.typingId : typingId(),
  );

  Conversation withMessage(
    String messageId,
    Message Function(Message message) change,
  ) => copyWith(
    messages: [for (final m in messages) m.id == messageId ? change(m) : m],
  );

  Conversation append(Message message) => copyWith(
    messages: [...messages, message],
    isArchived: message.isSystem ? isArchived : false,
  );

  Conversation without(String messageId) => copyWith(
    messages: messages.where((m) => m.id != messageId).toList(),
    pinnedMessageId: pinnedMessageId == messageId ? () => null : null,
  );

  Conversation markRead() => copyWith(
    isMarkedUnread: false,
    messages: [
      for (final m in messages)
        m.isUnread ? m.copyWith(status: ReceiptStatus.read) : m,
    ],
  );

  /// Advances the receipt of every message written by the signed-in user.
  Conversation withReceipts(ReceiptStatus status) => copyWith(
    messages: [
      for (final m in messages)
        m.isMine && m.status.index < status.index
            ? m.copyWith(status: status)
            : m,
    ],
  );

  @override
  List<Object?> get props => [
    id,
    memberIds,
    title,
    description,
    adminIds,
    messages,
    isGroup,
    isPinned,
    isArchived,
    isRequest,
    isMarkedUnread,
    hasLeft,
    draft,
    disappearAfter,
    pinnedMessageId,
    typingId,
  ];
}

/// Membership rules. Each returns the changed group, or null when not allowed.
extension GroupRules on Conversation {
  Conversation? addMembers(Iterable<String> ids) {
    final added = ids.where((id) => !memberIds.contains(id)).toSet();
    if (!isAdmin || added.isEmpty) return null;
    if (memberIds.length + added.length > Conversation.maxMembers - 1) {
      return null;
    }
    return copyWith(memberIds: [...memberIds, ...added]);
  }

  Conversation? removeMember(String id) => !isAdmin || !memberIds.contains(id)
      ? null
      : copyWith(
          memberIds: memberIds.where((m) => m != id).toList(),
          adminIds: adminIds.where((m) => m != id).toList(),
        );

  Conversation? toggleAdmin(String id) {
    if (!isAdmin || !memberIds.contains(id)) return null;
    return copyWith(
      adminIds: adminIds.contains(id)
          ? adminIds.where((m) => m != id).toList()
          : [...adminIds, id],
    );
  }

  /// Leaves the group. The longest-standing member becomes admin when nobody
  /// else is one.
  Conversation leave() {
    final others = adminIds.where((id) => id != me).toList();
    return copyWith(
      hasLeft: true,
      isPinned: false,
      adminIds: others.isEmpty ? memberIds.take(1).toList() : others,
    );
  }
}

/// Pinned first, then most recent activity.
List<Conversation> sortConversations(Iterable<Conversation> items) {
  final epoch = DateTime.fromMillisecondsSinceEpoch(0);
  return [...items]..sort((a, b) {
    if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
    return (b.messages.lastOrNull?.sentAt ?? epoch).compareTo(
      a.messages.lastOrNull?.sentAt ?? epoch,
    );
  });
}
