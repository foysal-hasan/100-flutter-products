import 'dart:math';

import 'package:mathsprint/core/core.dart';

import 'skill.dart';

/// A saved mix of skills. Either [seconds] or [count] ends the run.
class Preset extends Entity {
  const Preset({
    required this.id,
    required this.name,
    required this.skills,
    required this.level,
    this.seconds = 0,
    this.count = 0,
  });

  @override
  final String id;
  final String name;
  final Set<Skill> skills;
  final int level;
  final int seconds;
  final int count;

  bool get isTimed => seconds > 0;

  String get summary =>
      'Level $level, ${isTimed ? '$seconds seconds' : '$count problems'}';

  Problem next(ProblemFactory factory, Random random) =>
      factory.next(skills.elementAt(random.nextInt(skills.length)), level);

  @override
  List<Object?> get props => [id, name, skills, level, seconds, count];
}

/// Problems on paper: numbered, in two columns, with an answer key.
String worksheetText(String title, List<Problem> problems) {
  String line(int i) =>
      '${'${i + 1}'.padLeft(2)}.  ${problems[i].text.contains('?') ? problems[i].text : '${problems[i].text} = ____'}';
  final half = (problems.length / 2).ceil();
  final out = StringBuffer(
    '$title\n\nName: ______________  Date: ________\n\n',
  );
  for (var i = 0; i < half; i++) {
    final right = i + half < problems.length ? line(i + half) : '';
    out.writeln('${line(i).padRight(30)}$right'.trimRight());
  }
  out.write('\nAnswers: ');
  out.write(
    [for (final (i, p) in problems.indexed) '${i + 1}) ${p.answer}'].join('  '),
  );
  return out.toString();
}
