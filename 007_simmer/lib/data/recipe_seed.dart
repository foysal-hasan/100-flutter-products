import 'package:simmer/core/core.dart';

import 'recipe_texts.dart';

/// Parses [recipeTexts]. Each recipe starts with
/// `# id|title|category|minutes|servings|difficulty|colour|art|tags|flags`
/// (flags: s saved, m written by the user), then a summary line,
/// `- name|amount|unit|aisle` ingredients and `* text|minutes` steps.
final List<Json> recipeSeed = [
  for (final block in recipeTexts.trim().split('\n# '))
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
    'title': c[1],
    'category': c[2],
    'minutes': int.parse(c[3]),
    'servings': int.parse(c[4]),
    'difficulty': c[5],
    'color': int.parse('FF${c[6]}', radix: 16),
    'art': c[7],
    'tags': c[8].isEmpty ? const <String>[] : c[8].split(', '),
    'favourite': c[9].contains('s'),
    'isMine': c[9].contains('m'),
    'summary': lines[1],
    'notes': c[0] == '2' ? 'Use the wide pan. Double it and freeze half.' : '',
    'ingredients': [
      for (final [name, amount, unit, aisle] in rows('- '))
        {
          'name': name,
          'amount': double.parse(amount),
          'unit': unit,
          'aisle': aisle,
        },
    ],
    'steps': [
      for (final [text, minutes] in rows('* '))
        {'text': text, 'minutes': int.parse(minutes)},
    ],
  };
}
