import 'package:courseway/core/core.dart';

const _blockKinds = {'p', 'key', 'ex', 'tip', 'code'};

/// Parses the course format described in `content/design_courses.dart` into
/// the JSON the API serves. The right answer moves to a varying position.
({List<Json> lessons, List<Json> quiz}) parseCourse(String id, String text) {
  final lessons = <Json>[];
  final quiz = <Json>[];
  for (final line in text.trim().split('\n')) {
    final mark = line.indexOf(RegExp('[: ]'));
    final head = line.substring(0, mark);
    final body = line.substring(mark + 1);
    switch (head) {
      case '#':
        final [title, minutes] = body.split(' | ');
        lessons.add({
          'id': '$id-${lessons.length + 1}',
          'title': title,
          'minutes': int.parse(minutes),
          'blocks': <Json>[],
        });
      case '?':
        lessons.last['check'] = _question(body, lessons.length);
      case '!':
        quiz.add(_question(body, quiz.length));
      case _ when _blockKinds.contains(head):
        // Code keeps its indentation; everything else is trimmed.
        final value = head == 'code' ? body.replaceFirst(' ', '') : body.trim();
        (lessons.last['blocks'] as List<Json>).add({
          'kind': head,
          'text': value,
        });
      default:
        throw FormatException('Unknown course line', line);
    }
  }
  return (lessons: lessons, quiz: quiz);
}

Json _question(String body, int position) {
  final [question, right, wrong1, wrong2, why] = body
      .trim()
      .split(' | ')
      .map((part) => part.trim())
      .toList();
  final slot = position % 3;
  return {
    'question': question,
    'options': [wrong1, wrong2]..insert(slot, right),
    'answer': slot,
    'why': why,
  };
}
