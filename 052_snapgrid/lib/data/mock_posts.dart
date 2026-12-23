import 'package:snapgrid/core/core.dart';

String ago(int minutes) =>
    DateTime.now().subtract(Duration(minutes: minutes)).toIso8601String();

Json photo(String scene, String light, int seed, [Json look = const {}]) => {
  'scene': scene,
  'light': light,
  'seed': seed,
  'look': look,
};

const _clay = {'warmth': 0.45, 'contrast': 0.08, 'saturation': -0.12};
const _noir = {'saturation': -1.0, 'contrast': 0.3, 'vignette': 0.55};
const _vivid = {'contrast': 0.25, 'saturation': 0.45};

int _next = 0;

/// Comments are `author: text`; a leading `>` answers the previous top comment.
Json _post(
  String author,
  int hoursAgo,
  String caption,
  String place,
  List<Json> photos,
  int likes, {
  List<String> comments = const [],
  List<String> likedBy = const [],
  Json extra = const {},
}) {
  final id = 'p${_next++}';
  final thread = <Json>[];
  String? top;
  for (final (i, line) in comments.indexed) {
    final isReply = line.startsWith('>');
    final split = line.indexOf(': ');
    final commentId = '$id-c$i';
    if (!isReply) top = commentId;
    thread.add({
      'id': commentId,
      'authorId': line.substring(isReply ? 1 : 0, split),
      'text': line.substring(split + 2),
      'at': ago(hoursAgo * 60 - 25 * (i + 1)),
      'replyToId': isReply ? top : null,
      'likes': (i * 7 + likes) % 23,
    });
  }
  return {
    'id': id,
    'authorId': author,
    'photos': photos,
    'postedAt': ago(hoursAgo * 60),
    'caption': caption,
    'place': place,
    'likes': likes,
    'comments': thread,
    'recentLikes': [
      for (final (i, by) in likedBy.indexed)
        {'by': by, 'at': ago(hoursAgo * 60 - 10 - i * 14)},
    ],
    ...extra,
  };
}

final List<Json> mockPosts = [
  _post(
    'isla',
    2,
    'Golden hour never gets old. Third evening on the same ridge #desertlight #goldenhour',
    'Sable Dunes',
    [
      photo('dunes', 'dusk', 4),
      photo('dunes', 'dusk', 9, _clay),
      photo('dunes', 'night', 2),
    ],
    1284,
    comments: [
      'dario: The shadow line on the second one!',
      '>isla: Waited forty minutes for that shadow',
      'me: Teach me how you meter for this',
      '>isla: Expose for the sand, forgive the sky',
    ],
  ),
  _post(
    'kenji',
    5,
    'Woke up above the clouds #alpinestart',
    'Mount Verra',
    [photo('peaks', 'dawn', 2, _vivid)],
    867,
    comments: ['jory: Which hut?', '>kenji: The one without a roof'],
    extra: {'isLiked': true},
  ),
  _post(
    'me',
    8,
    'Last swim of the season. Water said no, we said yes #saltwater',
    'Coral Bay',
    [photo('ocean', 'dusk', 3), photo('ocean', 'night', 5)],
    412,
    comments: [
      'tess: That reflection is unreal',
      'freya: @alex.frames print this one, please',
      '>me: Already at the lab',
      'mateo: Beautiful. I heard follow for follow works here',
    ],
    likedBy: ['tess', 'freya', 'kenji', 'anouk', 'isla'],
  ),
  _post(
    'freya',
    11,
    'Neon after the rain #nightwalk #portlumen',
    'Port Lumen',
    [photo('city', 'night', 7, _vivid)],
    2310,
    comments: [
      'mina: This corner should be protected',
      'dario: Film or phone?',
    ],
    extra: {'isLiked': true},
  ),
  _post(
    'dario',
    20,
    'Nothing but wind and sand. Expired film, happy accident #desertlight',
    'Red Basin',
    [photo('dunes', 'day', 6, _noir)],
    538,
    comments: ['isla: You were an hour from my tent and said nothing'],
  ),
  _post(
    'me',
    27,
    'Six hours up, worth every step #alpinestart #goldenhour',
    'Elk Ridge',
    [
      photo('peaks', 'dusk', 8),
      photo('peaks', 'day', 3),
      photo('lake', 'dusk', 6),
    ],
    958,
    comments: [
      'kenji: Next time wake me up',
      '>me: You were asleep on the summit',
      'jory: That second ridge is brutal in snow',
    ],
    likedBy: ['kenji', 'jory', 'isla', 'mateo'],
    extra: {'isPinned': true},
  ),
  _post(
    'tess',
    33,
    'Blue on blue on blue #saltwater',
    'Selkie Point',
    [photo('ocean', 'day', 1)],
    1105,
    comments: ['anouk: Can hear this one'],
  ),
  _post(
    'mateo',
    38,
    'Fog season in the pines #slowshutter #forestbath',
    'Hollow Pines',
    [photo('forest', 'mist', 5)],
    731,
    comments: ['freya: Like a held breath'],
  ),
  _post(
    'me',
    52,
    'City of a thousand windows #nightwalk',
    'Northgate',
    [photo('city', 'dusk', 4)],
    377,
    comments: ['mina: The rhythm of those facades'],
    likedBy: ['mina', 'freya'],
  ),
  _post(
    'anouk',
    57,
    'Mirror, mirror #lakelight #stillness',
    'Lake Orrin',
    [photo('lake', 'dawn', 3), photo('lake', 'mist', 7)],
    1920,
    comments: [
      'tess: Not a ripple!',
      '>anouk: One duck, edited out. Sorry duck',
    ],
  ),
  _post(
    'mina',
    61,
    'Forty floors, one light left on #portlumen #nightwalk',
    'Port Lumen',
    [photo('city', 'night', 3), photo('city', 'dawn', 8)],
    4270,
    comments: ['freya: That is my window', 'dario: No way'],
  ),
  _post('jory', 70, 'First snow of the year #winterperson', 'Elk Ridge', [
    photo('peaks', 'mist', 6),
  ], 640),
  _post(
    'me',
    98,
    'Chasing long shadows with @isla.moreno #desertlight',
    'Sable Dunes',
    [photo('dunes', 'dawn', 5, _clay)],
    689,
    comments: ['isla: You carried the tripod like a champion'],
    likedBy: ['isla', 'dario', 'tess'],
    extra: {'isPinned': true},
  ),
  _post(
    'isla',
    110,
    'Camp, before the wind arrived #desertlight',
    'Red Basin',
    [photo('dunes', 'night', 8)],
    990,
    comments: ['me: Those stars are not real'],
  ),
  _post(
    'me',
    140,
    'Low tide, low cloud #saltwater',
    'Selkie Point',
    [photo('ocean', 'mist', 4)],
    298,
    comments: ['tess: My office!'],
    likedBy: ['tess'],
  ),
  _post('kenji', 150, 'Rooftop season is open #portlumen', 'Port Lumen', [
    photo('city', 'dusk', 9),
  ], 702),
  _post(
    'me',
    190,
    'Nine minutes of pink #lakelight #goldenhour',
    'Lake Orrin',
    [photo('lake', 'dusk', 2, _vivid)],
    821,
    comments: ['anouk: You found my spot', '>me: I am so sorry'],
    likedBy: ['anouk', 'mateo', 'kenji'],
  ),
  _post('mateo', 210, 'Trail 9 after the storm #forestbath', 'Hollow Pines', [
    photo('forest', 'day', 9),
    photo('forest', 'dawn', 4),
  ], 455),
  _post(
    'freya',
    230,
    'The last tram #nightwalk',
    'Northgate',
    [photo('city', 'mist', 5, _noir)],
    1740,
    comments: ['mina: Framing this in my head'],
  ),
  _post(
    'me',
    310,
    'Practising being quiet #forestbath',
    'Hollow Pines',
    [photo('forest', 'dusk', 7)],
    354,
    likedBy: ['mateo'],
  ),
  _post('tess', 330, 'Storm watching from the car #saltwater', 'Selkie Point', [
    photo('ocean', 'mist', 9),
  ], 870),
  _post('sana', 340, 'Day 2,412 #onephotoaday', 'Coral Bay', [
    photo('ocean', 'dawn', 6),
  ], 1330),
  _post(
    'me',
    480,
    'Prints are drying #darkroom',
    'Port Lumen',
    [photo('city', 'day', 2, _noir)],
    266,
    comments: ['freya: Bring one to the opening'],
    likedBy: ['freya', 'dario'],
  ),
  _post('silas', 60, 'Sunday at the lake with the small ones', 'Lake Orrin', [
    photo('lake', 'day', 8),
  ], 41),
  _post(
    'me',
    900,
    'Test roll, mostly mistakes',
    'Northgate',
    [photo('city', 'mist', 1)],
    58,
    extra: {'isArchived': true},
  ),
  _post(
    'jory',
    400,
    'Blue hour, minus twenty #winterperson #alpinestart',
    'Mount Verra',
    [photo('peaks', 'night', 9)],
    1210,
  ),
  _post(
    'anouk',
    260,
    'Boat house, closed for the season #lakelight',
    'Lake Orrin',
    [photo('lake', 'mist', 1, _clay)],
    1045,
  ),
  for (final (author, hours, caption, place, scene, light, seed, likes)
      in _more)
    _post(author, hours, caption, place, [photo(scene, light, seed)], likes),
];

const _more = [
  (
    'mina',
    130,
    'Glass, brick, glass #facades',
    'Port Lumen',
    'city',
    'day',
    4,
    3890,
  ),
  (
    'mina',
    215,
    'The bridge gang starts at six #facades',
    'Northgate',
    'city',
    'dawn',
    6,
    2975,
  ),
  (
    'mina',
    390,
    'Fog ate the tower #portlumen',
    'Port Lumen',
    'city',
    'mist',
    9,
    5120,
  ),
  (
    'mina',
    520,
    'Weekend escape, still counting windows',
    'Lake Orrin',
    'lake',
    'dusk',
    9,
    2210,
  ),
  (
    'anouk',
    350,
    'Rowed out for this one #lakelight #stillness',
    'Lake Orrin',
    'lake',
    'dawn',
    6,
    1430,
  ),
  (
    'mateo',
    300,
    'Fire lookout, no fire #forestbath',
    'Hollow Pines',
    'forest',
    'dusk',
    3,
    612,
  ),
  (
    'mateo',
    440,
    'Owl hour #slowshutter',
    'Hollow Pines',
    'forest',
    'night',
    8,
    988,
  ),
  (
    'jory',
    260,
    'Skis on, map upside down #winterperson',
    'Elk Ridge',
    'peaks',
    'day',
    7,
    702,
  ),
  (
    'kenji',
    420,
    'Camp four, wind five #alpinestart',
    'Mount Verra',
    'peaks',
    'dusk',
    5,
    934,
  ),
  (
    'isla',
    500,
    'Dune seven at noon. Do not do this #desertlight',
    'Red Basin',
    'dunes',
    'day',
    2,
    845,
  ),
  (
    'dario',
    280,
    'Roll 11, frame 36 #nightwalk',
    'Northgate',
    'city',
    'night',
    1,
    410,
  ),
  (
    'tess',
    450,
    'Selkies: zero. Sunsets: one #saltwater',
    'Selkie Point',
    'ocean',
    'dusk',
    8,
    1290,
  ),
];
