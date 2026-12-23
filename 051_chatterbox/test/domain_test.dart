import 'package:chatterbox/domain/contact.dart';
import 'package:chatterbox/domain/conversation.dart';
import 'package:chatterbox/domain/inbox.dart';
import 'package:chatterbox/domain/message.dart';
import 'package:chatterbox/domain/poll.dart';
import 'package:chatterbox/domain/reaction.dart';
import 'package:chatterbox/domain/safety.dart';
import 'package:chatterbox/domain/scheduled_message.dart';

import 'support/test_app.dart';

final now = DateTime(2026, 5, 20, 12);

Message message(
  String id, {
  String author = 'ann',
  String text = 'Hi',
  Duration age = Duration.zero,
  ReceiptStatus status = ReceiptStatus.read,
  Map<String, Reaction> reactions = const {},
  String? replyToId,
  DateTime? expiresAt,
  bool isStarred = false,
}) => Message(
  id: id,
  authorId: author,
  text: text,
  sentAt: now.subtract(age),
  status: status,
  reactions: reactions,
  replyToId: replyToId,
  expiresAt: expiresAt,
  isStarred: isStarred,
);

const crew = Conversation(
  id: 'g',
  isGroup: true,
  title: 'Crew',
  memberIds: ['ann', 'bo'],
  adminIds: [me],
);

void main() {
  group('messages', () {
    test('reading clears unread and the manual mark', () {
      final chat = Conversation(
        id: 'c',
        memberIds: const ['ann'],
        isMarkedUnread: true,
        messages: [message('1', status: ReceiptStatus.delivered)],
      );
      expect(chat.unread, 1);
      expect(chat.markRead().needsAttention, isFalse);
    });

    test('one reaction per person, same one twice clears it', () {
      final once = message('1').toggleReaction(me, Reaction.love);
      expect(once.toggleReaction(me, Reaction.sad).reactions, {
        me: Reaction.sad,
      });
      expect(once.toggleReaction(me, Reaction.love).reactions, isEmpty);
    });

    test('editing closes after 15 minutes, unsending after an hour', () {
      final fresh = message('1', author: me, age: Message.editWindow);
      expect(fresh.canEdit(now), isTrue);
      expect(fresh.canEdit(now.add(const Duration(seconds: 1))), isFalse);
      expect(
        message('2', author: me, age: Message.unsendWindow).canUnsend(now),
        isTrue,
      );
      expect(message('3').canEdit(now), isFalse, reason: 'not my message');
    });

    test('unsending removes the content', () {
      final gone = message('1', author: me, text: 'secret').unsend();
      expect(gone.text, isEmpty);
      expect(gone.preview, 'Message deleted');
      expect(gone.canEdit(now), isFalse);
    });

    test('expired and blocked messages are hidden', () {
      final chat = crew.copyWith(
        messages: [
          message('1', expiresAt: now),
          message('2', expiresAt: now.add(const Duration(seconds: 1))),
          message('3', author: 'bo'),
        ],
      );
      final shown = chat.visible(now, blocked: (id) => id == 'bo');
      expect(shown.map((m) => m.id), ['2']);
    });

    test('removing the pinned message unpins it', () {
      final chat = crew.copyWith(
        messages: [message('1')],
        pinnedMessageId: () => '1',
      );
      expect(chat.without('1').pinnedMessageId, isNull);
    });
  });

  group('polls', () {
    const poll = Poll(
      question: 'When?',
      options: [
        PollOption('Now', ['ann']),
        PollOption('Later'),
      ],
    );

    test('a single-choice vote moves', () {
      final moved = poll.vote('ann', 1);
      expect(moved.options[0].voters, isEmpty);
      expect(moved.options[1].voters, ['ann']);
      expect(moved.vote('ann', 1).voters, isEmpty);
    });

    test('several answers count one voter', () {
      const multiple = Poll(
        question: 'Which?',
        allowsMultiple: true,
        options: [PollOption('A'), PollOption('B')],
      );
      final voted = multiple.vote('ann', 0).vote('ann', 1).vote('bo', 1);
      expect(voted.voters, {'ann', 'bo'});
      expect(voted.share(0), 0.5);
      expect(voted.share(1), 1);
    });

    test('closed polls ignore votes', () {
      expect(poll.close().vote('bo', 0), poll.close());
    });

    test('needs a question and two different options', () {
      expect(validatePoll('', ['a', 'b']), isNotNull);
      expect(validatePoll('q', ['a', ' ']), isNotNull);
      expect(validatePoll('q', ['a', 'A ']), isNotNull);
      expect(validatePoll('q', ['a', 'b', '']), isNull);
    });
  });

  group('groups', () {
    test('only admins change membership', () {
      final member = crew.copyWith(adminIds: ['ann']);
      expect(member.addMembers(['cy']), isNull);
      expect(member.removeMember('bo'), isNull);
      expect(crew.addMembers(['cy'])!.memberIds, ['ann', 'bo', 'cy']);
      expect(crew.addMembers(['ann']), isNull, reason: 'already a member');
    });

    test('member limit includes the signed-in user', () {
      final ids = [for (var i = 0; i < 29; i++) 'n$i'];
      expect(crew.addMembers(ids)!.memberIds.length, 31);
      expect(crew.addMembers([...ids, 'extra']), isNull);
    });

    test('a removed admin loses the role', () {
      final chat = crew.toggleAdmin('bo')!.removeMember('bo')!;
      expect(chat.adminIds, [me]);
    });

    test('the oldest member inherits a group without admins', () {
      expect(crew.leave().adminIds, ['ann']);
      expect(crew.toggleAdmin('bo')!.leave().adminIds, ['bo']);
    });
  });

  group('search and activity', () {
    final chat = crew.copyWith(
      messages: [
        message(
          '1',
          author: me,
          text: 'Hill on Sunday',
          reactions: {'bo': Reaction.like},
        ),
        message('2', text: 'Sunday works', replyToId: '1'),
        message('3', author: 'bo', text: '@Alex bring snacks', isStarred: true),
        message('4', author: 'bo', text: '@Alexander hello'),
      ],
    );

    test('every word must match, in any case', () {
      expect(
        searchMessages(
          [chat],
          now: now,
          query: 'SUNDAY hill',
        ).single.message.id,
        '1',
      );
      expect(
        searchMessages([chat], now: now, filter: SearchFilter.starred).length,
        1,
      );
    });

    test('requests are not searched', () {
      expect(
        searchMessages([chat.copyWith(isRequest: true)], now: now),
        isEmpty,
      );
    });

    test('collects mentions, replies and reactions', () {
      final items = buildActivity([chat], firstName: 'Alex', now: now);
      expect(items.map((i) => i.kind).toSet(), ActivityKind.values.toSet());
      expect(items.length, 3, reason: '@Alexander is somebody else');
      expect(
        buildActivity(
          [chat],
          firstName: 'Alex',
          now: now,
          blocked: (id) => id == 'bo',
        ).single.kind,
        ActivityKind.reply,
      );
    });

    test('counts by calendar day, not by 24 hours', () {
      final days = messagesPerDay([
        crew.copyWith(
          messages: [
            message('1'),
            message('2', age: const Duration(hours: 13)),
            message('3', age: const Duration(days: 8)),
          ],
        ),
      ], now);
      expect(days, [0, 0, 0, 0, 0, 1, 1]);
    });
  });

  group('scheduling', () {
    test('needs a minute of lead and at most a year', () {
      expect(validateSchedule(now, now), isNotNull);
      expect(
        validateSchedule(now.add(const Duration(minutes: 1)), now),
        isNull,
      );
      expect(
        validateSchedule(now.add(const Duration(days: 366)), now),
        isNotNull,
      );
    });

    test('presets are always in the future', () {
      for (final day in [18, 20, 24]) {
        for (final hour in [0, 12, 18, 23]) {
          final at = DateTime(2026, 5, day, hour, 30);
          for (final (label, preset) in schedulePresets(at)) {
            expect(validateSchedule(preset, at), isNull, reason: label);
          }
        }
      }
    });
  });

  group('contacts and safety', () {
    test('usernames are normalised and unique', () {
      const known = [Contact(id: '1', name: 'Ann', handle: 'ann.b')];
      expect(validateHandle('@Ann.B', known), 'You already have this contact');
      expect(validateHandle('no spaces', known), isNotNull);
      expect(validateHandle('@bo_1', known), isNull);
    });

    test('a timed mute ends, a block does not', () {
      SafetyRecord record(SafetyKind kind, DateTime? until) => SafetyRecord(
        id: '1',
        kind: kind,
        targetId: 'ann',
        targetName: 'Ann',
        createdAt: now,
        until: until,
      );
      final muted = [record(SafetyKind.mute, now)];
      expect(
        muted.isMuted('ann', now.subtract(const Duration(hours: 1))),
        true,
      );
      expect(muted.isMuted('ann', now), isFalse);
      expect([record(SafetyKind.block, null)].isBlocked('ann'), isTrue);
    });

    test('other reports need an explanation', () {
      expect(validateReport(null, ''), isNotNull);
      expect(validateReport(ReportReason.other, 'short'), isNotNull);
      expect(validateReport(ReportReason.spam, ''), isNull);
    });
  });
}
