import 'package:museo/core/core.dart';

import 'seed_artists.dart';
import 'seed_building.dart';
import 'seed_visits.dart';
import 'seed_works.dart';

Json _show(
  String id,
  String title,
  String room,
  int opens,
  int closes,
  String curator,
  String intro,
  String essay, {
  bool ticketed = false,
}) => {
  'id': id,
  'title': title,
  'roomId': room,
  'opens': seedDay(opens).toIso8601String(),
  'closes': seedDay(closes).toIso8601String(),
  'curator': curator,
  'intro': intro,
  'essay': essay,
  'ticketed': ticketed,
};

final MockSeed mockSeed = {
  'exhibitions': [
    _show(
      'e1',
      'The Weight of Light',
      'r1',
      -40,
      46,
      'Dr Oona Falk',
      'Painters who treated daylight as a solid material.',
      'Around 1900 a handful of painters stopped describing what light falls on and began describing light itself. They worked fast, outdoors, and often repeated a single motif for months. This room follows three of them from first sketch to final reduction.',
      ticketed: true,
    ),
    _show(
      'e2',
      'Quiet Machines',
      'r2',
      -90,
      81,
      'Matteo Ruiz',
      'Sculpture that borrows the language of the workshop.',
      'These machines spin, balance and wait, but produce nothing. Their makers were engineers, shipyard daughters and draughtsmen. What happens to a tool when its job is taken away?',
    ),
    _show(
      'e3',
      'Salt and Indigo',
      'r3',
      -120,
      12,
      'Leila Amrani',
      'Dyed cloth, trade routes and the memory of the sea.',
      'Indigo travelled the same roads as salt. The works in this room were soaked, dragged, sailed and dried. Nothing here was ever meant to stay the same colour.',
      ticketed: true,
    ),
    _show(
      'e4',
      'Rooms Without People',
      'r4',
      -20,
      120,
      'Dr Oona Falk',
      'Interiors where absence becomes the subject.',
      'An empty room is never only empty. Greta Holm and Leon Marsh never met, yet they spent their lives on the same question: how long does a person stay in a room after leaving it?',
    ),
    _show(
      'e5',
      'The Collection, Rehung',
      'r5',
      -300,
      400,
      'Matteo Ruiz',
      'Old favourites in new company.',
      'Once a year the curators may move anything they like. This time they paired works by the hour of day they show, starting with breakfast by the door.',
    ),
    _show(
      'e6',
      'Please Do Touch',
      'r6',
      -60,
      75,
      'Ada Sorensen',
      'Works made to be leaned on, pressed and sat upon.',
      'Hands know things that eyes do not. Everything in this room was made for contact, and the wear you can see is part of the work.',
    ),
    _show(
      'e7',
      'Weather Reports',
      'r8',
      16,
      140,
      'Leila Amrani',
      'A hundred years of artists looking up.',
      'Clouds, fronts, floods and fog. Opening in the west gallery with thirty works, half of them never shown before.',
      ticketed: true,
    ),
  ],
  'artists': artistSeed,
  'artworks': artworkSeed,
  'rooms': roomSeed,
  'tours': tourSeed,
  'events': eventSeed,
  'slot_sales': slotSeed,
  'tickets': ticketSeed,
  'albums': [
    {
      'id': 'saved',
      'name': 'Saved',
      'works': ['a1', 'a9', 'a12', 'a15', 'a5'],
    },
    {
      'id': 'al1',
      'name': 'For the living room wall',
      'works': ['a18', 'a12', 'a17'],
    },
    {
      'id': 'al2',
      'name': 'Empty rooms',
      'works': ['a13', 'a14', 'a15', 'a16'],
    },
  ],
  'notes': [
    {
      'id': 'a15',
      'text': 'Stood here for ten minutes. The door is open just enough.',
      'date': seedDay(-34, 12).toIso8601String(),
    },
    {
      'id': 'a7',
      'text': 'I say the left one is hollow. Sam says right.',
      'date': seedDay(-128, 15).toIso8601String(),
    },
    {
      'id': 'a2',
      'text': 'Look for the shell in the white.',
      'date': seedDay(-34, 11, 20).toIso8601String(),
    },
  ],
  'seen': [
    for (final (id, days) in [
      ('a1', -34),
      ('a2', -34),
      ('a3', -34),
      ('a13', -34),
      ('a15', -34),
      ('a14', -34),
      ('a5', -128),
      ('a6', -128),
      ('a7', -128),
      ('a17', -128),
    ])
      {'id': id, 'date': seedDay(days, 12).toIso8601String()},
  ],
};
