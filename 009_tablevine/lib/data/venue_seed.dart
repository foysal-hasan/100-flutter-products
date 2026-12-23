import 'package:tablevine/core/core.dart';

import 'venue_texts.dart';

final List<Json> venueSeed = [
  for (final block in venueTexts.trim().split('\n# '))
    _parse(block.replaceFirst('# ', '').split('\n')),
];

Json _parse(List<String> lines) {
  final c = lines.first.split('|');
  List<List<String>> rows(String marker) => [
    for (final line in lines)
      if (line.startsWith(marker)) line.substring(2).split('|'),
  ];
  return {
    'id': c[0],
    'name': c[1],
    'cuisine': c[2],
    'area': c[3],
    'priceLevel': int.parse(c[4]),
    'rating': double.parse(c[5]),
    'reviewCount': int.parse(c[6]),
    'color': int.parse('FF${c[7]}', radix: 16),
    'scene': c[8],
    'closedWeekdays': [
      for (final day in c[9].split(','))
        if (day.isNotEmpty) int.parse(day),
    ],
    'servesLunch': c[10] == 'y',
    'depositPerGuest': int.parse(c[11]),
    'freeCancelHours': int.parse(c[12]),
    'chef': c[13],
    'dressCode': c[14],
    'about': lines[1],
    'seating': [
      for (final [name, place, tables] in rows('@ '))
        {
          'name': name,
          'isOutdoor': place == 'out',
          'tables': tables.split(',').map(int.parse).toList(),
        },
    ],
    'menu': [
      for (final [course, name, detail, price] in rows('> '))
        {
          'course': course,
          'name': name,
          'detail': detail,
          'price': int.parse(price),
        },
    ],
    'reviews': [
      for (final [author, stars, days, text] in rows('* '))
        {
          'author': author,
          'stars': int.parse(stars),
          'daysAgo': int.parse(days),
          'text': text,
        },
    ],
    'isSaved': const {'v3', 'v11', 'v9', 'v6'}.contains(c[0]),
    'privateNote': c[0] == 'v3'
        ? 'For the big birthday. Book six weeks out.'
        : '',
  };
}
