import 'package:pollster/core/core.dart';

import '../domain/people.dart';
import '../domain/poll.dart';

List<int> _ints(Object? value) => [
  for (final n in value as List<dynamic>? ?? const []) (n as num).toInt(),
];

Poll pollFromJson(Json j) => Poll(
  id: j['id'] as String,
  category: PollCategory.values.byName(j['category'] as String),
  question: j['question'] as String,
  options: [
    for (final o in (j['options'] as List<dynamic>).cast<Json>())
      PollOption(o['label'] as String, _ints(o['votesByAge'])),
  ],
  authorId: j['authorId'] as String,
  createdAt: DateTime.parse(j['createdAt'] as String),
  endsAt: DateTime.parse(j['endsAt'] as String),
  type: PollType.values.byName(j['type'] as String? ?? 'single'),
  reveal: Reveal.values.byName(j['reveal'] as String? ?? 'afterVote'),
  maxPicks: (j['maxPicks'] as num? ?? 1).toInt(),
  ballots: [
    for (final b in (j['ballots'] as List<dynamic>? ?? []).cast<Json>())
      RankedBallot(_ints(b['order']), (b['count'] as num).toInt()),
  ],
  otherVoters: (j['voters'] as num? ?? 0).toInt(),
  myPicks: _ints(j['myPicks']),
  myAge: AgeBand.values.asNameMap()[j['myAge']],
  votedAt: j['votedAt'] == null ? null : DateTime.parse(j['votedAt'] as String),
  myGuess: (j['myGuess'] as num?)?.toInt(),
  guessLocked: j['guessLocked'] as bool? ?? false,
  saved: j['saved'] as bool? ?? false,
);

Json pollToJson(Poll p) => {
  'id': p.id,
  'category': p.category.name,
  'question': p.question,
  'options': [
    for (final o in p.options) {'label': o.label, 'votesByAge': o.votesByAge},
  ],
  'authorId': p.authorId,
  'createdAt': p.createdAt.toIso8601String(),
  'endsAt': p.endsAt.toIso8601String(),
  'type': p.type.name,
  'reveal': p.reveal.name,
  'maxPicks': p.maxPicks,
  'ballots': [
    for (final b in p.ballots) {'order': b.order, 'count': b.count},
  ],
  'voters': p.otherVoters,
  'myPicks': p.myPicks,
  'myAge': p.myAge?.name,
  'votedAt': p.votedAt?.toIso8601String(),
  'myGuess': p.myGuess,
  'guessLocked': p.guessLocked,
  'saved': p.saved,
};

PollComment commentFromJson(Json j) => PollComment(
  id: j['id'] as String,
  pollId: j['pollId'] as String,
  authorId: j['authorId'] as String,
  body: j['body'] as String,
  createdAt: DateTime.parse(j['createdAt'] as String),
  side: (j['side'] as num?)?.toInt(),
  otherLikes: (j['likes'] as num? ?? 0).toInt(),
  liked: j['liked'] as bool? ?? false,
);

Json commentToJson(PollComment c) => {
  'id': c.id,
  'pollId': c.pollId,
  'authorId': c.authorId,
  'body': c.body,
  'createdAt': c.createdAt.toIso8601String(),
  'side': c.side,
  'likes': c.otherLikes,
  'liked': c.liked,
};

Member memberFromJson(Json j) => Member(
  id: j['id'] as String,
  name: j['name'] as String,
  handle: j['handle'] as String,
  bio: j['bio'] as String,
  joinedAt: DateTime.parse(j['joinedAt'] as String),
);

Json memberToJson(Member m) => {
  'id': m.id,
  'name': m.name,
  'handle': m.handle,
  'bio': m.bio,
  'joinedAt': m.joinedAt.toIso8601String(),
};

Bond bondFromJson(Json j) => Bond(
  memberId: j['memberId'] as String,
  kind: BondKind.values.byName(j['kind'] as String),
  since: DateTime.parse(j['since'] as String),
);

Json bondToJson(Bond b) => {
  'id': b.id,
  'memberId': b.memberId,
  'kind': b.kind.name,
  'since': b.since.toIso8601String(),
};

Report reportFromJson(Json j) => Report(
  id: j['id'] as String,
  target: ReportTarget.values.byName(j['target'] as String),
  targetId: j['targetId'] as String,
  reason: ReportReason.values.byName(j['reason'] as String),
  note: j['note'] as String? ?? '',
  createdAt: DateTime.parse(j['createdAt'] as String),
);

Json reportToJson(Report r) => {
  'id': r.id,
  'target': r.target.name,
  'targetId': r.targetId,
  'reason': r.reason.name,
  'note': r.note,
  'createdAt': r.createdAt.toIso8601String(),
};
