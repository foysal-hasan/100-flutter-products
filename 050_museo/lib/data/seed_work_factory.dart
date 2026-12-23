import 'package:museo/core/core.dart';

import 'seed_artists.dart';

const _showRooms = {
  'e1': 'r1',
  'e2': 'r2',
  'e3': 'r3',
  'e4': 'r4',
  'e5': 'r5',
  'e6': 'r6',
};

Json seedWork(
  int id,
  int stop,
  String show,
  String title,
  String artist,
  int year,
  String medium,
  String material,
  String size,
  String style,
  int color,
  int seconds,
  String story,
) => {
  'id': 'a$id',
  'stop': stop,
  'exhibitionId': show,
  'roomId': _showRooms[show],
  'title': title,
  'artistId': artist,
  'artist': artistRows.firstWhere((a) => a.$1 == artist).$2,
  'year': year,
  'medium': medium,
  'material': material,
  'size': size,
  'style': style,
  'color': color,
  'audioSeconds': seconds,
  'story': story,
};
