import 'package:artfolio/core/core.dart';

import 'gallery.dart';

enum AlertKind { comment, remix, newWork, challenge, result, order }

class Alert extends Equatable {
  const Alert({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.targetId,
    required this.at,
  });

  final String id;
  final AlertKind kind;
  final String title;
  final String body;

  /// Artwork, challenge or order the alert opens.
  final String targetId;
  final DateTime at;

  @override
  List<Object?> get props => [id, kind, title, body, targetId, at];
}

/// Activity of the last [days] days that concerns the user, newest first.
List<Alert> alertsFor(
  Gallery gallery, {
  required DateTime now,
  int days = 7,
  Set<String> dismissed = const {},
}) {
  final since = now.subtract(Duration(days: days));
  bool isRecent(DateTime at) => at.isAfter(since) && !at.isAfter(now);
  return [
    for (final comment in gallery.comments)
      if (comment.authorId != meId && isRecent(comment.createdAt))
        if (gallery.artwork(comment.artworkId) case final work?
            when work.isMine)
          Alert(
            id: 'comment-${comment.id}',
            kind: AlertKind.comment,
            title:
                '${gallery.artistName(comment.authorId)} commented on '
                '${work.title}',
            body: comment.text,
            targetId: work.id,
            at: comment.createdAt,
          ),
    for (final work in gallery.published)
      if (!work.isMine && isRecent(work.createdAt))
        if (gallery.artwork(work.parentId) case final parent?
            when parent.isMine)
          Alert(
            id: 'remix-${work.id}',
            kind: AlertKind.remix,
            title:
                '${gallery.artistName(work.artistId)} remixed ${parent.title}',
            body: 'See ${work.title}.',
            targetId: work.id,
            at: work.createdAt,
          )
        else if (gallery.isFollowed(work.artistId))
          Alert(
            id: 'new-${work.id}',
            kind: AlertKind.newWork,
            title: 'New from ${gallery.artistName(work.artistId)}',
            body: work.title,
            targetId: work.id,
            at: work.createdAt,
          ),
    for (final challenge in gallery.challenges)
      if (challenge.isOpen(now) &&
          challenge.endsAt.difference(now) < const Duration(days: 2))
        Alert(
          id: 'ending-${challenge.id}',
          kind: AlertKind.challenge,
          title: '${challenge.title} closes soon',
          body: 'Entries close ${Fmt.weekday(challenge.endsAt)}.',
          targetId: challenge.id,
          at: now,
        )
      else if (isRecent(challenge.endsAt))
        if (gallery.entriesOf(challenge.id) case [final winner, ...])
          Alert(
            id: 'result-${challenge.id}',
            kind: AlertKind.result,
            title: '${challenge.title} has a winner',
            body: '${winner.title} by ${gallery.artistName(winner.artistId)}.',
            targetId: challenge.id,
            at: challenge.endsAt,
          ),
    for (final order in gallery.orders)
      if (!order.isCancelled)
        for (final step in order.timeline.where(
          (s) => s.stage.index >= OrderStage.shipped.index,
        ))
          if (isRecent(step.at) && order.stageAt(now) == step.stage)
            Alert(
              id: 'order-${order.id}-${step.stage.name}',
              kind: AlertKind.order,
              title: step.stage == OrderStage.delivered
                  ? 'Your print was delivered'
                  : 'Your print is on its way',
              body: gallery.artwork(order.artworkId)?.title ?? order.number,
              targetId: order.id,
              at: step.at,
            ),
  ].where((alert) => !dismissed.contains(alert.id)).toList()..sort(
    (a, b) => b.at.compareTo(a.at),
  );
}
