import 'package:railmate/core/core.dart';

import 'journey.dart';
import 'live.dart';
import 'network.dart';
import 'pass.dart';
import 'ticket.dart';

enum NoticeKind { delay, today, claim, commute, pass }

class Notice extends Equatable {
  const Notice({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    this.ticketId,
    this.trainId,
  });

  final String id;
  final NoticeKind kind;
  final String title;
  final String body;
  final String? ticketId;
  final String? trainId;

  @override
  List<Object?> get props => [id, kind, title, body, ticketId, trainId];
}

/// Everything worth knowing today, most urgent kind first.
List<Notice> noticesFor({
  required List<RailTicket> tickets,
  required List<Train> trains,
  required List<Station> stations,
  required List<RailPass> passes,
  required List<SavedRoute> routes,
  required DateTime now,
  int minTransfer = 7,
}) {
  final byId = {for (final t in trains) t.id: t};
  final names = {for (final s in stations) s.id: s.name};
  final day = '${now.year}-${now.month}-${now.day}';
  final notices = <Notice>[];
  for (final ticket in tickets) {
    final journey = ticket.journey((id) => byId[id]);
    if (journey == null || ticket.isRefunded) continue;
    final route = '${names[ticket.from]} to ${names[ticket.to]}';
    final phase = ticket.phase(journey, now);
    if (ticket.date.isSameDay(now) && phase == TicketPhase.upcoming) {
      final late = journey.legs
          .where((l) => LiveTrain.delayOf(l.train, now) > 0)
          .firstOrNull;
      notices.add(
        Notice(
          id: 'today-${ticket.id}-${late == null ? 0 : 1}',
          kind: late == null ? NoticeKind.today : NoticeKind.delay,
          title: late == null
              ? 'Today, ${clockOf(journey.departs)}'
              : '${late.train.name} runs '
                    '${LiveTrain.delayOf(late.train, now)} minutes late',
          body: '$route, platform ${journey.legs.first.stops.first.platform}.',
          ticketId: ticket.id,
        ),
      );
    }
    final claim = ticket.claimable(journey, trains, now);
    if (claim > 0) {
      notices.add(
        Notice(
          id: 'claim-${ticket.id}',
          kind: NoticeKind.claim,
          title: 'You are owed ${Fmt.money(claim / 100)}',
          body:
              '$route on ${Fmt.dayMonth(ticket.date)} arrived '
              '${arrivalDelay(journey, ticket.date, trains)} minutes late.',
          ticketId: ticket.id,
        ),
      );
    }
  }
  final minute = now.hour * 60 + now.minute;
  for (final route in routes.where((r) => r.isOn(now))) {
    if (route.minutes < minute) continue;
    final journey = planJourneys(
      trains,
      from: route.from,
      to: route.to,
      date: now,
      after: route.minutes,
      minTransfer: minTransfer,
      limit: 1,
    ).firstOrNull;
    if (journey == null) continue;
    final late = journey.legs
        .where((l) => LiveTrain.delayOf(l.train, now) > 0)
        .firstOrNull;
    if (late == null) continue;
    notices.add(
      Notice(
        id: 'commute-${route.id}-$day',
        kind: NoticeKind.commute,
        title: '${route.name}: ${LiveTrain.delayOf(late.train, now)} min late',
        body:
            'The ${clockOf(journey.departs)} to ${names[route.to]} is behind.',
        trainId: late.train.id,
      ),
    );
  }
  for (final pass in passes) {
    final left = pass.daysLeft(now);
    if (left < 0 || left > 3) continue;
    final isRenewed = passes.any(
      (p) => p.connects(pass.from, pass.to) && p.start.isAfter(pass.start),
    );
    if (isRenewed) continue;
    notices.add(
      Notice(
        id: 'pass-${pass.id}',
        kind: NoticeKind.pass,
        title: left == 0
            ? 'Your pass ends today'
            : 'Your pass ends in $left ${left == 1 ? 'day' : 'days'}',
        body: '${names[pass.from]} and ${names[pass.to]}. Renew without a gap.',
      ),
    );
  }
  return notices..sort((a, b) => a.kind.index.compareTo(b.kind.index));
}
