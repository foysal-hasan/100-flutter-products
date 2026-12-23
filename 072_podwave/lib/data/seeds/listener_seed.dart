import 'package:podwave/core/core.dart';

String _daysAgo(int days, [int hour = 8]) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day - days, hour).toIso8601String();
}

Json _state(
  String id, {
  int minutes = 0,
  bool played = false,
  bool starred = false,
  bool downloaded = false,
  int? daysAgo,
}) => {
  'id': id,
  'position': minutes * 60,
  'isPlayed': played,
  'isStarred': starred,
  'isDownloaded': downloaded,
  'isArchived': false,
  'lastPlayedAt': daysAgo == null ? null : _daysAgo(daysAgo, 7 + daysAgo % 12),
};

final List<Json> episodeStateSeed = [
  _state('s4e0', minutes: 18, downloaded: true, daysAgo: 1),
  _state('s2e1', minutes: 9, starred: true, daysAgo: 2),
  _state('s7e1', minutes: 26, daysAgo: 4),
  _state('s1e1', played: true, starred: true, downloaded: true, daysAgo: 3),
  _state('s1e2', played: true, starred: true, daysAgo: 6),
  _state('s2e2', played: true, daysAgo: 5),
  _state('s4e1', played: true, daysAgo: 9),
  _state('s4e2', played: true, starred: true, downloaded: true, daysAgo: 8),
  _state('s5e2', played: true, daysAgo: 11),
  _state('s7e2', played: true, daysAgo: 7),
  _state('s1e3', played: true, daysAgo: 13),
  _state('s5e1', downloaded: true),
];

Json _session(String episode, int daysAgo, int minutes, [double speed = 1]) {
  final now = DateTime.now();
  final day = DateTime(now.year, now.month, now.day - daysAgo);
  return {
    'id': '${episode}_${day.year}-${day.month}-${day.day}',
    'episodeId': episode,
    'day': day.toIso8601String(),
    'listened': minutes * 60,
    'covered': (minutes * 60 * speed).round(),
  };
}

final List<Json> sessionSeed = [
  _session('s4e0', 1, 18),
  _session('s2e1', 2, 7, 1.25),
  _session('s1e1', 3, 25, 1.25),
  _session('s7e1', 4, 17, 1.5),
  _session('s2e2', 5, 22, 1.5),
  _session('s1e2', 6, 44),
  _session('s7e2', 8, 23, 1.5),
  _session('s4e2', 8, 45),
  _session('s4e1', 9, 42),
  _session('s5e2', 11, 22, 1.25),
  _session('s1e3', 13, 22, 1.25),
];

final List<Json> bookmarkSeed = [
  {
    'id': 'b1',
    'episodeId': 's1e2',
    'position': 1262,
    'note': 'The reply to the child. Play this for Mum.',
    'createdAt': _daysAgo(6),
  },
  {
    'id': 'b2',
    'episodeId': 's4e0',
    'position': 942,
    'note': 'The crossed-out name starts with an M!',
    'createdAt': _daysAgo(1),
  },
  {
    'id': 'b3',
    'episodeId': 's7e2',
    'position': 1505,
    'note': 'Template for our incident review',
    'createdAt': _daysAgo(8),
  },
  {
    'id': 'b4',
    'episodeId': 's5e2',
    'position': 1340,
    'note': '',
    'createdAt': _daysAgo(11),
  },
];

final List<Json> playlistSeed = [
  {
    'id': 'p1',
    'name': 'Morning commute',
    'unplayedOnly': true,
    'maxMinutes': 35,
    'withinDays': 30,
    'showIds': <String>[],
    'sort': 'newest',
  },
  {
    'id': 'p2',
    'name': 'Favourites to replay',
    'unplayedOnly': false,
    'starredOnly': true,
    'showIds': <String>[],
    'sort': 'newest',
  },
  {
    'id': 'p3',
    'name': 'Falling asleep',
    'unplayedOnly': false,
    'showIds': ['s8', 's10'],
    'sort': 'shortest',
  },
];

final List<Json> showSettingsSeed = [
  {
    'id': 's7',
    'speed': 1.5,
    'introSkip': 30,
    'outroSkip': 0,
    'autoQueue': false,
  },
  {
    'id': 's1',
    'speed': null,
    'introSkip': 0,
    'outroSkip': 0,
    'autoQueue': true,
  },
];
