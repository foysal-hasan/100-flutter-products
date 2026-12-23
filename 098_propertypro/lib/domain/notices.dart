import 'package:propertypro/core/core.dart';

import 'offer.dart';
import 'property.dart';
import 'search.dart';
import 'viewing.dart';

enum NoticeKind {
  priceDrop(Icons.trending_down_rounded, Color(0xFF15803D)),
  match(Icons.manage_search_rounded, Color(0xFF1E40AF)),
  offer(Icons.handshake_outlined, Color(0xFF7C3AED)),
  viewing(Icons.event_outlined, Color(0xFFB45309)),
  feedback(Icons.rate_review_outlined, Color(0xFF0F766E));

  const NoticeKind(this.icon, this.color);

  final IconData icon;
  final Color color;
}

class Notice extends Equatable {
  const Notice(
    this.kind,
    this.id,
    this.title,
    this.body,
    this.at, {
    this.targetId = '',
  });

  final NoticeKind kind;
  final String id;
  final String title;
  final String body;
  final DateTime at;

  /// Property, offer or viewing to open, depending on [kind].
  final String targetId;

  @override
  List<Object?> get props => [kind, id];
}

/// Updates for the buyer from the last month, newest first.
List<Notice> buyerNotices({
  required List<Property> homes,
  required List<SavedHome> saved,
  required List<SavedSearch> searches,
  required List<Offer> offers,
  required List<Viewing> viewings,
  required DateTime now,
}) {
  final byId = {for (final h in homes) h.id: h};
  final notices = [
    for (final s in saved)
      if (byId[s.id] case final home?
          when home.lastDrop > 0 && home.prices.last.at.isAfter(s.savedAt))
        Notice(
          NoticeKind.priceDrop,
          'drop-${home.id}-${home.price}',
          '${home.title} is ${dollars(home.lastDrop)} cheaper',
          'Now ${dollars(home.price)}',
          home.prices.last.at,
          targetId: home.id,
        ),
    for (final s in searches)
      for (final home in s.newMatches(homes))
        Notice(
          NoticeKind.match,
          'match-${s.id}-${home.id}',
          'New in "${s.name}"',
          '${home.title}, ${home.area} for ${dollars(home.price)}',
          home.listedAt,
          targetId: home.id,
        ),
    for (final o in offers.where((o) => o.isMine))
      if (switch (o.savedStatus) {
            OfferStatus.countered => 'The seller asks ${dollars(o.counter)}',
            OfferStatus.accepted => 'Accepted at ${dollars(o.amount)}',
            OfferStatus.declined => 'The seller declined',
            _ => null,
          }
          case final text?)
        Notice(
          NoticeKind.offer,
          'offer-${o.id}-${o.events.length}',
          byId[o.propertyId]?.title ?? 'Your offer',
          text,
          o.events.isEmpty ? now : o.events.last.at,
          targetId: o.id,
        ),
    for (final v in viewings.where((v) => v.isMine)) ...[
      if (v.isUpcoming(now) && v.at.difference(now).inHours < 48)
        Notice(
          NoticeKind.viewing,
          'viewing-${v.id}-${v.at.toIso8601String()}',
          'Viewing ${v.at.isSameDay(now) ? 'today' : 'on ${Fmt.weekday(v.at)}'} '
              'at ${Fmt.time(v.at)}',
          byId[v.propertyId]?.title ?? 'A home',
          v.at.subtract(const Duration(hours: 48)),
          targetId: v.id,
        ),
      if (v.wantsFeedback(now))
        Notice(
          NoticeKind.feedback,
          'feedback-${v.id}',
          'How was ${byId[v.propertyId]?.title ?? 'the home'}?',
          'Rate it while you remember',
          v.at,
          targetId: v.id,
        ),
    ],
  ];
  return notices.where((n) => now.difference(n.at).inDays <= 30).toList()
    ..sort((a, b) => b.at.compareTo(a.at));
}
