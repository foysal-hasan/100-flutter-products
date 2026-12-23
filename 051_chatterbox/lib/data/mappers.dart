import 'package:chatterbox/core/core.dart';

import '../domain/contact.dart';
import '../domain/conversation.dart';
import '../domain/message.dart';
import '../domain/poll.dart';
import '../domain/reaction.dart';
import '../domain/scheduled_message.dart';

DateTime? _date(Object? value) =>
    value == null ? null : DateTime.parse(value as String);

List<String> _strings(Object? value) =>
    (value as List<dynamic>? ?? const []).cast<String>();

Contact contactFromJson(Json json) => Contact(
  id: json['id'] as String,
  name: json['name'] as String,
  handle: json['handle'] as String? ?? '',
  about: json['about'] as String? ?? '',
  nickname: json['nickname'] as String? ?? '',
  note: json['note'] as String? ?? '',
  isOnline: json['isOnline'] as bool? ?? false,
  lastSeen: _date(json['lastSeen']),
  isFavorite: json['isFavorite'] as bool? ?? false,
  isSaved: json['isSaved'] as bool? ?? true,
);

Json contactToJson(Contact c) => {
  'id': c.id,
  'name': c.name,
  'handle': c.handle,
  'about': c.about,
  'nickname': c.nickname,
  'note': c.note,
  'isOnline': c.isOnline,
  'lastSeen': c.lastSeen?.toIso8601String(),
  'isFavorite': c.isFavorite,
  'isSaved': c.isSaved,
};

Attachment _attachmentFromJson(Json json) => Attachment(
  kind: AttachmentKind.values.byName(json['kind'] as String),
  label: json['label'] as String,
  ref: json['ref'] as String? ?? '',
);

Poll _pollFromJson(Json json) => Poll(
  question: json['question'] as String,
  options: [
    for (final option in (json['options'] as List<dynamic>).cast<Json>())
      PollOption(option['label'] as String, _strings(option['voters'])),
  ],
  allowsMultiple: json['allowsMultiple'] as bool? ?? false,
  isClosed: json['isClosed'] as bool? ?? false,
);

Message messageFromJson(Json json) => Message(
  id: json['id'] as String,
  authorId: json['authorId'] as String,
  sentAt: DateTime.parse(json['sentAt'] as String),
  text: json['text'] as String? ?? '',
  status: ReceiptStatus.values.byName(json['status'] as String),
  reactions: {
    for (final MapEntry(:key, :value)
        in (json['reactions'] as Json? ?? const {}).entries)
      key: Reaction.values.byName(value as String),
  },
  replyToId: json['replyToId'] as String?,
  editedAt: _date(json['editedAt']),
  expiresAt: _date(json['expiresAt']),
  attachment: json['attachment'] == null
      ? null
      : _attachmentFromJson(json['attachment'] as Json),
  poll: json['poll'] == null ? null : _pollFromJson(json['poll'] as Json),
  isDeleted: json['isDeleted'] as bool? ?? false,
  isStarred: json['isStarred'] as bool? ?? false,
  isForwarded: json['isForwarded'] as bool? ?? false,
  isSystem: json['isSystem'] as bool? ?? false,
);

Json messageToJson(Message m) => {
  'id': m.id,
  'authorId': m.authorId,
  'sentAt': m.sentAt.toIso8601String(),
  'text': m.text,
  'status': m.status.name,
  'reactions': {
    for (final MapEntry(:key, :value) in m.reactions.entries) key: value.name,
  },
  'replyToId': m.replyToId,
  'editedAt': m.editedAt?.toIso8601String(),
  'expiresAt': m.expiresAt?.toIso8601String(),
  'attachment': switch (m.attachment) {
    null => null,
    final a => {'kind': a.kind.name, 'label': a.label, 'ref': a.ref},
  },
  'poll': switch (m.poll) {
    null => null,
    final p => {
      'question': p.question,
      'options': [
        for (final option in p.options)
          {'label': option.label, 'voters': option.voters},
      ],
      'allowsMultiple': p.allowsMultiple,
      'isClosed': p.isClosed,
    },
  },
  'isDeleted': m.isDeleted,
  'isStarred': m.isStarred,
  'isForwarded': m.isForwarded,
  'isSystem': m.isSystem,
};

Conversation conversationFromJson(Json json) => Conversation(
  id: json['id'] as String,
  memberIds: _strings(json['memberIds']),
  title: json['title'] as String? ?? '',
  description: json['description'] as String? ?? '',
  adminIds: _strings(json['adminIds']),
  messages: (json['messages'] as List<dynamic>)
      .cast<Json>()
      .map(messageFromJson)
      .toList(),
  isGroup: json['isGroup'] as bool? ?? false,
  isPinned: json['isPinned'] as bool? ?? false,
  isArchived: json['isArchived'] as bool? ?? false,
  isRequest: json['isRequest'] as bool? ?? false,
  isMarkedUnread: json['isMarkedUnread'] as bool? ?? false,
  hasLeft: json['hasLeft'] as bool? ?? false,
  draft: json['draft'] as String? ?? '',
  disappearAfter: json['disappearAfterMinutes'] == null
      ? null
      : Duration(minutes: json['disappearAfterMinutes'] as int),
  pinnedMessageId: json['pinnedMessageId'] as String?,
);

Json conversationToJson(Conversation c) => {
  'id': c.id,
  'memberIds': c.memberIds,
  'title': c.title,
  'description': c.description,
  'adminIds': c.adminIds,
  'messages': c.messages.map(messageToJson).toList(),
  'isGroup': c.isGroup,
  'isPinned': c.isPinned,
  'isArchived': c.isArchived,
  'isRequest': c.isRequest,
  'isMarkedUnread': c.isMarkedUnread,
  'hasLeft': c.hasLeft,
  'draft': c.draft,
  'disappearAfterMinutes': c.disappearAfter?.inMinutes,
  'pinnedMessageId': c.pinnedMessageId,
};

ScheduledMessage scheduledFromJson(Json json) => ScheduledMessage(
  id: json['id'] as String,
  chatId: json['chatId'] as String,
  text: json['text'] as String,
  sendAt: DateTime.parse(json['sendAt'] as String),
);

Json scheduledToJson(ScheduledMessage s) => {
  'id': s.id,
  'chatId': s.chatId,
  'text': s.text,
  'sendAt': s.sendAt.toIso8601String(),
};
