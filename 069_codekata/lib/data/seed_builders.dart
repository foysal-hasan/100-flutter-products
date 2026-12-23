import 'package:codekata/core/core.dart';

/// [tests] holds pairs of arguments and expected value. All but the first two
/// stay hidden until they fail or pass.
Json challenge({
  required String id,
  required String title,
  required String topic,
  required String difficulty,
  required String functionName,
  required String description,
  required String starter,
  required List<List<Object?>> tests,
  required List<String> hints,
  required String solution,
  required String lesson,
}) => {
  'id': id,
  'title': title,
  'topic': topic,
  'difficulty': difficulty,
  'functionName': functionName,
  'description': description,
  'starter': starter,
  'tests': [
    for (final (i, t) in tests.indexed)
      {'arguments': t[0], 'expected': t[1], 'isHidden': i >= 2},
  ],
  'hints': hints,
  'solution': solution,
  'lesson': lesson,
};

/// A multiple-choice question. The first of [options] is the right answer; the
/// app shuffles them.
Json question(
  String id,
  String track,
  String topic,
  String prompt,
  String code,
  List<String> options,
  String explanation,
) => {
  'id': id,
  'track': track,
  'topic': topic,
  'prompt': prompt,
  'code': code,
  'options': options,
  'explanation': explanation,
};
