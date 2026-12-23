import 'package:bookclub/core/core.dart';

import '../domain/book.dart';
import '../domain/club.dart';
import '../domain/meeting.dart';

int _int(Object? value) => (value as num? ?? 0).toInt();

DateTime _date(Object? value) => DateTime.parse(value as String);

List<String> _strings(Object? value) => [
  ...(value as List<dynamic>? ?? const []).cast<String>(),
];

Book bookFromJson(Json j) => Book(
  id: j['id'] as String,
  title: j['title'] as String,
  author: j['author'] as String,
  pages: _int(j['pages']),
  genre: j['genre'] as String,
  color: Color(_int(j['color'])),
  year: _int(j['year']),
  blurb: j['blurb'] as String? ?? '',
  ratingSum: _int(j['ratingSum']),
  ratingCount: _int(j['ratingCount']),
);

Json bookToJson(Book b) => {
  'id': b.id,
  'title': b.title,
  'author': b.author,
  'pages': b.pages,
  'genre': b.genre,
  'color': b.color.toARGB32(),
  'year': b.year,
  'blurb': b.blurb,
  'ratingSum': b.ratingSum,
  'ratingCount': b.ratingCount,
};

ShelfEntry shelfFromJson(Json j) => ShelfEntry(
  bookId: j['bookId'] as String,
  status: ShelfStatus.values.byName(j['status'] as String),
  addedAt: _date(j['addedAt']),
  page: _int(j['page']),
  rating: _int(j['rating']),
  review: j['review'] as String? ?? '',
  finishedAt: j['finishedAt'] == null ? null : _date(j['finishedAt']),
);

Json shelfToJson(ShelfEntry e) => {
  'id': e.id,
  'bookId': e.bookId,
  'status': e.status.name,
  'addedAt': e.addedAt.toIso8601String(),
  'page': e.page,
  'rating': e.rating,
  'review': e.review,
  'finishedAt': e.finishedAt?.toIso8601String(),
};

ReadingSession sessionFromJson(Json j) => ReadingSession(
  id: j['id'] as String,
  bookId: j['bookId'] as String,
  fromPage: _int(j['fromPage']),
  toPage: _int(j['toPage']),
  minutes: _int(j['minutes']),
  at: _date(j['at']),
);

Json sessionToJson(ReadingSession s) => {
  'id': s.id,
  'bookId': s.bookId,
  'fromPage': s.fromPage,
  'toPage': s.toPage,
  'minutes': s.minutes,
  'at': s.at.toIso8601String(),
};

Note noteFromJson(Json j) => Note(
  id: j['id'] as String,
  bookId: j['bookId'] as String,
  text: j['text'] as String,
  page: _int(j['page']),
  createdAt: _date(j['createdAt']),
  isQuote: j['isQuote'] as bool? ?? false,
);

Json noteToJson(Note n) => {
  'id': n.id,
  'bookId': n.bookId,
  'text': n.text,
  'page': n.page,
  'createdAt': n.createdAt.toIso8601String(),
  'isQuote': n.isQuote,
};

Club clubFromJson(Json j) => Club(
  id: j['id'] as String,
  name: j['name'] as String,
  about: j['about'] as String,
  genre: j['genre'] as String,
  color: Color(_int(j['color'])),
  bookId: j['bookId'] as String,
  hostId: j['hostId'] as String,
  memberIds: _strings(j['memberIds']),
  otherMembers: _int(j['otherMembers']),
  joined: j['joined'] as bool? ?? false,
  plan: [
    for (final m in (j['plan'] as List<dynamic>? ?? const []).cast<Json>())
      Milestone(_int(m['page']), _date(m['due'])),
  ],
  pastBookIds: _strings(j['pastBookIds']),
);

Json clubToJson(Club c) => {
  'id': c.id,
  'name': c.name,
  'about': c.about,
  'genre': c.genre,
  'color': c.color.toARGB32(),
  'bookId': c.bookId,
  'hostId': c.hostId,
  'memberIds': c.memberIds,
  'otherMembers': c.otherMembers,
  'joined': c.joined,
  'plan': [
    for (final m in c.plan) {'page': m.page, 'due': m.due.toIso8601String()},
  ],
  'pastBookIds': c.pastBookIds,
};

ClubPost postFromJson(Json j) => ClubPost(
  id: j['id'] as String,
  clubId: j['clubId'] as String,
  bookId: j['bookId'] as String,
  authorId: j['authorId'] as String,
  body: j['body'] as String,
  page: _int(j['page']),
  createdAt: _date(j['createdAt']),
  parentId: j['parentId'] as String?,
  otherLikes: _int(j['likes']),
  liked: j['liked'] as bool? ?? false,
);

Json postToJson(ClubPost p) => {
  'id': p.id,
  'clubId': p.clubId,
  'bookId': p.bookId,
  'authorId': p.authorId,
  'body': p.body,
  'page': p.page,
  'createdAt': p.createdAt.toIso8601String(),
  'parentId': p.parentId,
  'likes': p.otherLikes,
  'liked': p.liked,
};

Nomination nominationFromJson(Json j) => Nomination(
  id: j['id'] as String,
  clubId: j['clubId'] as String,
  bookId: j['bookId'] as String,
  byId: j['byId'] as String,
  pitch: j['pitch'] as String? ?? '',
  createdAt: _date(j['createdAt']),
  otherVotes: _int(j['votes']),
  voted: j['voted'] as bool? ?? false,
);

Json nominationToJson(Nomination n) => {
  'id': n.id,
  'clubId': n.clubId,
  'bookId': n.bookId,
  'byId': n.byId,
  'pitch': n.pitch,
  'createdAt': n.createdAt.toIso8601String(),
  'votes': n.otherVotes,
  'voted': n.voted,
};

Meeting meetingFromJson(Json j) => Meeting(
  id: j['id'] as String,
  clubId: j['clubId'] as String,
  title: j['title'] as String,
  place: j['place'] as String,
  startsAt: _date(j['startsAt']),
  createdById: j['createdById'] as String,
  minutes: (j['minutes'] as num? ?? 90).toInt(),
  agenda: _strings(j['agenda']),
  guestIds: _strings(j['guestIds']),
  otherGoing: _int(j['otherGoing']),
  going: j['going'] as bool? ?? false,
  cancelled: j['cancelled'] as bool? ?? false,
  readTo: (j['readTo'] as num?)?.toInt(),
);

Json meetingToJson(Meeting m) => {
  'id': m.id,
  'clubId': m.clubId,
  'title': m.title,
  'place': m.place,
  'startsAt': m.startsAt.toIso8601String(),
  'createdById': m.createdById,
  'minutes': m.minutes,
  'agenda': m.agenda,
  'guestIds': m.guestIds,
  'otherGoing': m.otherGoing,
  'going': m.going,
  'cancelled': m.cancelled,
  'readTo': m.readTo,
};
