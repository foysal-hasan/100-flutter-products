import 'package:chatterbox/core/core.dart';

import 'contact.dart';
import 'conversation.dart';
import 'message.dart';
import 'reaction.dart';

/// A message together with the chat that contains it.
class MessageHit extends Equatable {
  const MessageHit(this.chat, this.message);

  final Conversation chat;
  final Message message;

  @override
  List<Object?> get props => [chat.id, message];
}

enum SearchFilter {
  all('All'),
  mine('Sent by me'),
  photos('Photos'),
  places('Places'),
  polls('Polls'),
  starred('Starred');

  const SearchFilter(this.label);

  final String label;

  bool accepts(Message m) => switch (this) {
    SearchFilter.all => true,
    SearchFilter.mine => m.isMine,
    SearchFilter.photos => m.attachment?.kind == AttachmentKind.photo,
    SearchFilter.places => m.attachment?.kind == AttachmentKind.place,
    SearchFilter.polls => m.poll != null,
    SearchFilter.starred => m.isStarred,
  };
}

/// Messages containing every word of [query], newest first. Message requests,
/// expired, deleted and blocked content is left out.
List<MessageHit> searchMessages(
  Iterable<Conversation> chats, {
  required DateTime now,
  String query = '',
  SearchFilter filter = SearchFilter.all,
  bool Function(String id)? blocked,
}) {
  final words = query.toLowerCase().split(RegExp(r'\s+'))
    ..removeWhere((w) => w.isEmpty);
  return [
    for (final chat in chats)
      if (!chat.isRequest)
        for (final m in chat.visible(now, blocked: blocked))
          if (!m.isDeleted &&
              !m.isSystem &&
              filter.accepts(m) &&
              words.every(m.preview.toLowerCase().contains))
            MessageHit(chat, m),
  ]..sort((a, b) => b.message.sentAt.compareTo(a.message.sentAt));
}

enum ActivityKind { mention, reply, reaction }

class ActivityItem extends Equatable {
  const ActivityItem({
    required this.kind,
    required this.hit,
    required this.actorId,
    this.reaction,
  });

  final ActivityKind kind;
  final MessageHit hit;
  final String actorId;
  final Reaction? reaction;

  @override
  List<Object?> get props => [kind, hit, actorId, reaction];
}

/// Whether [text] addresses [firstName] or everybody.
bool mentions(String text, String firstName) => RegExp(
  '@(all|${RegExp.escape(firstName)})(?![A-Za-z])',
  caseSensitive: false,
).hasMatch(text);

/// Mentions of, replies to and reactions on the signed-in user, newest first.
List<ActivityItem> buildActivity(
  Iterable<Conversation> chats, {
  required String firstName,
  required DateTime now,
  bool Function(String id)? blocked,
}) {
  final items = <ActivityItem>[];
  for (final chat in chats.where((c) => !c.isRequest)) {
    for (final m in chat.visible(now, blocked: blocked)) {
      if (m.isDeleted || m.isSystem) continue;
      final hit = MessageHit(chat, m);
      if (m.isMine) {
        for (final MapEntry(key: actor, value: reaction)
            in m.reactions.entries) {
          if (actor == me || (blocked?.call(actor) ?? false)) continue;
          items.add(
            ActivityItem(
              kind: ActivityKind.reaction,
              hit: hit,
              actorId: actor,
              reaction: reaction,
            ),
          );
        }
      } else if (chat.isGroup && mentions(m.text, firstName)) {
        items.add(
          ActivityItem(
            kind: ActivityKind.mention,
            hit: hit,
            actorId: m.authorId,
          ),
        );
      } else if (chat.messageById(m.replyToId)?.isMine ?? false) {
        items.add(
          ActivityItem(kind: ActivityKind.reply, hit: hit, actorId: m.authorId),
        );
      }
    }
  }
  return items
    ..sort((a, b) => b.hit.message.sentAt.compareTo(a.hit.message.sentAt));
}

/// Messages per day for the week ending today, oldest first.
List<int> messagesPerDay(Iterable<Conversation> chats, DateTime now) {
  final counts = List.filled(7, 0);
  final today = DateTime.utc(now.year, now.month, now.day);
  for (final chat in chats) {
    for (final m in chat.messages) {
      if (m.isSystem) continue;
      final at = m.sentAt;
      final age = today
          .difference(DateTime.utc(at.year, at.month, at.day))
          .inDays;
      if (age >= 0 && age < 7) counts[6 - age]++;
    }
  }
  return counts;
}
