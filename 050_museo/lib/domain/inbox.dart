import 'package:museo/core/core.dart';

import 'museum.dart';
import 'tour.dart';
import 'visit.dart';

enum InboxKind { ticket, event, closing, opening, passport }

class InboxItem extends Equatable {
  const InboxItem({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    this.targetId = '',
  });

  final String id;
  final InboxKind kind;
  final String title;
  final String body;
  final String targetId;

  @override
  List<Object?> get props => [id, kind, title, body, targetId];
}

/// Derives reminders from tickets, events, shows, albums and the passport.
List<InboxItem> buildInbox({
  required Iterable<Ticket> tickets,
  required Iterable<MuseumEvent> events,
  required Iterable<Exhibition> shows,
  required Iterable<Artwork> works,
  required Iterable<Album> albums,
  required Set<String> seen,
  required Map<String, String> roomNames,
  required DateTime now,
}) {
  final saved = {for (final a in albums) ...a.works};
  return [
    for (final t in tickets)
      if (t.isUpcoming(now) && t.at.difference(now).inDays < 7)
        InboxItem(
          id: 'ticket-${t.id}',
          kind: InboxKind.ticket,
          title: 'Your visit on ${Fmt.weekday(t.at)}',
          body: 'Entry at ${Fmt.time(t.at)} for ${t.party.label}.',
          targetId: t.id,
        ),
    for (final e in events)
      if (e.going && e.start.isAfter(now) && e.start.difference(now).inDays < 7)
        InboxItem(
          id: 'event-${e.id}',
          kind: InboxKind.event,
          title: e.title,
          body: '${Fmt.weekday(e.start)} at ${Fmt.time(e.start)}, ${e.place}.',
          targetId: e.id,
        ),
    for (final s in shows)
      if (s.status(now) == ShowStatus.closingSoon) ...[
        InboxItem(
          id: 'closing-${s.id}',
          kind: InboxKind.closing,
          title: '${s.title} closes in ${s.daysLeft(now)} days',
          body: switch (works
              .where((w) => w.exhibitionId == s.id && saved.contains(w.id))
              .length) {
            0 => 'Last chance to see it.',
            1 => 'You saved one work from this show.',
            final n => 'You saved $n works from this show.',
          },
          targetId: s.id,
        ),
      ] else if (s.status(now) == ShowStatus.upcoming &&
          s.opens.difference(now).inDays < 30)
        InboxItem(
          id: 'opening-${s.id}',
          kind: InboxKind.opening,
          title: '${s.title} opens ${Fmt.dayMonth(s.opens)}',
          body: s.intro,
          targetId: s.id,
        ),
    for (final MapEntry(:key, :value) in passport(works, seen).entries)
      if (value.$1 > 0 && value.$2 - value.$1 == 1)
        InboxItem(
          id: 'passport-$key-${value.$1}',
          kind: InboxKind.passport,
          title: 'One work left in ${roomNames[key] ?? 'this room'}',
          body: 'See it to complete the room in your passport.',
          targetId: key,
        ),
  ];
}
