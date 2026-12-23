import 'package:chatterbox/core/core.dart';

import 'contact.dart';
import 'poll.dart';
import 'reaction.dart';

enum ReceiptStatus { sent, delivered, read }

enum AttachmentKind { photo, place, contact }

class Attachment extends Equatable {
  const Attachment({required this.kind, required this.label, this.ref = ''});

  final AttachmentKind kind;

  /// Caption, place name or contact name.
  final String label;

  /// Artwork number, address or contact id, depending on [kind].
  final String ref;

  @override
  List<Object?> get props => [kind, label, ref];
}

class Message extends Entity {
  const Message({
    required this.id,
    required this.authorId,
    required this.sentAt,
    this.text = '',
    this.status = ReceiptStatus.read,
    this.reactions = const {},
    this.replyToId,
    this.editedAt,
    this.expiresAt,
    this.attachment,
    this.poll,
    this.isDeleted = false,
    this.isStarred = false,
    this.isForwarded = false,
    this.isSystem = false,
  });

  static const editWindow = Duration(minutes: 15);
  static const unsendWindow = Duration(hours: 1);
  static const maxLength = 1000;

  @override
  final String id;
  final String authorId;
  final String text;
  final DateTime sentAt;
  final ReceiptStatus status;

  /// Reaction of each user id.
  final Map<String, Reaction> reactions;
  final String? replyToId;
  final DateTime? editedAt;

  /// Set on disappearing messages.
  final DateTime? expiresAt;
  final Attachment? attachment;
  final Poll? poll;
  final bool isDeleted;
  final bool isStarred;
  final bool isForwarded;

  /// Group event such as "Maya joined".
  final bool isSystem;

  bool get isMine => authorId == me && !isSystem;
  bool get isUnread => !isMine && !isSystem && status != ReceiptStatus.read;
  bool get canForward => !isDeleted && !isSystem && poll == null;

  bool isExpired(DateTime now) =>
      expiresAt != null && !now.isBefore(expiresAt!);

  bool canEdit(DateTime now) =>
      isMine &&
      !isDeleted &&
      attachment == null &&
      poll == null &&
      now.difference(sentAt) <= editWindow;

  bool canUnsend(DateTime now) =>
      isMine && !isDeleted && now.difference(sentAt) <= unsendWindow;

  String get preview {
    if (isDeleted) return 'Message deleted';
    if (poll case final poll?) return 'Poll: ${poll.question}';
    if (attachment case final file?) {
      return switch (file.kind) {
        AttachmentKind.photo => file.label.isEmpty ? 'Photo' : file.label,
        AttachmentKind.place => 'Place: ${file.label}',
        AttachmentKind.contact => 'Contact: ${file.label}',
      };
    }
    return text;
  }

  /// Applies [reaction] for [userId], or clears it when it is already set.
  Message toggleReaction(String userId, Reaction reaction) {
    final next = {...reactions};
    next[userId] == reaction ? next.remove(userId) : next[userId] = reaction;
    return copyWith(reactions: next);
  }

  /// Replaces the content with a tombstone everyone sees.
  Message unsend() => Message(
    id: id,
    authorId: authorId,
    sentAt: sentAt,
    status: status,
    isDeleted: true,
  );

  Message copyWith({
    String? text,
    ReceiptStatus? status,
    Map<String, Reaction>? reactions,
    DateTime? editedAt,
    Poll? poll,
    bool? isStarred,
  }) => Message(
    id: id,
    authorId: authorId,
    sentAt: sentAt,
    text: text ?? this.text,
    status: status ?? this.status,
    reactions: reactions ?? this.reactions,
    replyToId: replyToId,
    editedAt: editedAt ?? this.editedAt,
    expiresAt: expiresAt,
    attachment: attachment,
    poll: poll ?? this.poll,
    isDeleted: isDeleted,
    isStarred: isStarred ?? this.isStarred,
    isForwarded: isForwarded,
    isSystem: isSystem,
  );

  @override
  List<Object?> get props => [
    id,
    authorId,
    text,
    sentAt,
    status,
    reactions,
    replyToId,
    editedAt,
    expiresAt,
    attachment,
    poll,
    isDeleted,
    isStarred,
    isForwarded,
    isSystem,
  ];
}
