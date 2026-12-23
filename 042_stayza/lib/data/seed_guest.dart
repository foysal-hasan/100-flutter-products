import 'package:stayza/core/core.dart';

import 'seed_listings.dart';

final List<Json> seedBookings = [
  _booking('b1', '9', 21, 3, 2, 510.4, 'LAKE-7Q2', bookedAgo: 18),
  _booking('b6', '6', 1, 3, 2, 584.4, 'TREE-3HK', bookedAgo: 30),
  _booking(
    'b2',
    '12',
    46,
    7,
    4,
    1376.53,
    'VINE-81C',
    bookedAgo: 6,
    paidCents: 68827,
  ),
  _booking('b3', '5', -9, 4, 2, 379.44, 'PORT-5XM', bookedAgo: 40),
  _booking('b4', '8', -112, 3, 1, 436.48, 'LOFT-29A', bookedAgo: 150),
  _booking('b5', '13', -200, 4, 2, 800.56, 'BOAT-66T', bookedAgo: 260),
  _booking('b7', '10', -330, 5, 2, 567.6, 'MOSS-10P', bookedAgo: 380),
  _booking(
    'b8',
    '2',
    -30,
    2,
    2,
    354.8,
    'SAIL-44R',
    bookedAgo: 70,
    refundCents: 35480,
  ),
];

Json _booking(
  String id,
  String listing,
  int inDays,
  int nights,
  int guests,
  double total,
  String code, {
  required int bookedAgo,
  int? paidCents,
  int? refundCents,
}) => {
  'id': id,
  'listingId': listing,
  'checkIn': seedDay(inDays, 15).toIso8601String(),
  'checkOut': seedDay(inDays + nights, 11).toIso8601String(),
  'guests': guests,
  'total': total,
  'code': code,
  'bookedAt': seedDay(-bookedAgo, 18).toIso8601String(),
  'paidCents': paidCents,
  'refundCents': refundCents,
};

const List<Json> seedWishlists = [
  {
    'id': 'w1',
    'name': 'Water views',
    'listingIds': ['1', '3', '7', '13'],
  },
  {
    'id': 'w2',
    'name': 'Weekend escapes',
    'listingIds': ['6', '2'],
  },
  {
    'id': 'w3',
    'name': 'With the whole family',
    'listingIds': ['12', '4', '14'],
  },
];

final List<Json> seedConversations = [
  _conversation('6', 1, [
    (
      true,
      -30,
      'Welcome! The rope bridge wobbles a little, but it holds a piano. We checked.',
    ),
    (false, -30, 'Amazing. Can we use the wood-fired tub in the evening?'),
    (true, -29, 'Of course. I will leave dry wood next to it.'),
    (
      true,
      0,
      'All set for tomorrow. It may rain, so I put two umbrellas by the gate.',
    ),
  ]),
  _conversation('9', 0, [
    (false, -17, 'Hi Matej, is the rowing boat free to use?'),
    (true, -17, 'Yes. Life vests are in the green box on the jetty.'),
    (false, -16, 'Perfect, thank you.'),
  ]),
  _conversation('12', 1, [
    (false, -5, 'Hello Elodie, is there a cot for a baby?'),
    (
      true,
      -1,
      'We have two cots and a high chair. I will set them up for you.',
    ),
  ]),
  _conversation('5', 0, [
    (
      true,
      -5,
      'Thank you for leaving the studio so tidy. You are welcome any time.',
    ),
    (false, -5, 'We loved it. The balcony was our favourite place in Porto.'),
  ]),
];

Json _conversation(
  String listing,
  int unread,
  List<(bool, int, String)> messages,
) => {
  'id': 'c$listing',
  'listingId': listing,
  'unread': unread,
  'messages': [
    for (final (i, (fromHost, day, text)) in messages.indexed)
      {
        'id': 'c$listing-$i',
        'text': text,
        'at': DateTime.now()
            .subtract(Duration(days: -day, minutes: (messages.length - i) * 9))
            .toIso8601String(),
        'fromHost': fromHost,
      },
  ],
};
