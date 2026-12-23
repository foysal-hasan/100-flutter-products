import 'package:trailmark/core/core.dart';

import 'community.dart';
import 'hike.dart';
import 'plan.dart';
import 'trail.dart';

enum InboxKind { plan, condition, challenge, trophy, review }

class InboxItem extends Equatable {
  const InboxItem({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.at,
    this.targetId = '',
  });

  final String id;
  final InboxKind kind;
  final String title;
  final String body;
  final DateTime at;
  final String targetId;

  @override
  List<Object?> get props => [id, kind, title, body, at, targetId];
}

/// Derives notifications from plans, reports, challenges and the log.
List<InboxItem> buildInbox({
  required Iterable<Trail> trails,
  required Iterable<PlannedHike> plans,
  required Iterable<ConditionReport> reports,
  required Iterable<Challenge> challenges,
  required List<Hike> hikes,
  required Iterable<Review> reviews,
  required DateTime now,
}) {
  final byId = {for (final t in trails) t.id: t};
  final stats = HikeStats(hikes, now);
  final hiked = hikes.map((h) => h.trailId);
  final latest = ([...hikes]..sort((a, b) => b.date.compareTo(a.date)))
      .where((h) => now.difference(h.date).inDays < 14)
      .take(3);
  return [
    for (final p in plans)
      if (p.start.isAfter(now) && byId[p.trailId] != null) ...[
        if (p.start.difference(now) < const Duration(days: 3))
          InboxItem(
            id: 'plan-${p.id}-${p.start.toIso8601String()}',
            kind: InboxKind.plan,
            title: '${byId[p.trailId]!.name} is coming up',
            body:
                '${Fmt.weekday(p.start)} at ${Fmt.time(p.start)}. '
                'Check your packing list.',
            at: now,
            targetId: p.id,
          ),
        if (currentCondition(reports, p.trailId, now) case final report?
            when report.status != TrailStatus.clear)
          InboxItem(
            id: 'report-${report.id}',
            kind: InboxKind.condition,
            title: '${byId[p.trailId]!.name}: ${report.status.label}',
            body: report.note,
            at: report.date,
            targetId: p.trailId,
          ),
      ],
    for (final c in challenges)
      if (c.joined && c.isDone(hikes))
        InboxItem(
          id: 'done-${c.id}',
          kind: InboxKind.challenge,
          title: 'Challenge complete',
          body: 'You finished ${c.title}.',
          at: now.dateOnly,
        )
      else if (c.joined && !c.isOver(now) && c.daysLeft(now) <= 7)
        InboxItem(
          id: 'ending-${c.id}',
          kind: InboxKind.challenge,
          title: '${c.title} ends in ${c.daysLeft(now)} days',
          body:
              '${Fmt.number(c.value(hikes), decimals: 1)} of '
              '${Fmt.number(c.target)} ${c.kind.unit} so far.',
          at: now.dateOnly,
        ),
    for (final t in Trophy.values)
      if (!t.earned(stats) && t.progress(stats) >= 0.8)
        InboxItem(
          id: 'near-${t.name}',
          kind: InboxKind.trophy,
          title: 'Almost there: ${t.title}',
          body: '${t.goal}. You are at ${Fmt.percent(t.progress(stats))}.',
          at: now.dateOnly,
        ),
    for (final h in latest)
      if (reviewBlocker(h.trailId, reviews, hiked) == null)
        InboxItem(
          id: 'review-${h.trailId}',
          kind: InboxKind.review,
          title: 'How was ${h.trailName}?',
          body: 'Your review helps the next hiker.',
          at: h.date,
          targetId: h.trailId,
        ),
  ]..sort((a, b) => b.at.compareTo(a.at));
}
