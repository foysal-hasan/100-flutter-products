import 'exercise.dart';
import 'lesson.dart';
import 'session.dart';
import 'word.dart';

enum PracticeFocus {
  due('Word review'),
  weak('Weak words'),
  mistakes('Recent mistakes'),
  starred('Starred words');

  const PracticeFocus(this.title);

  final String title;
}

/// Turns vocabulary and memory into sessions.
class StudyPlanner {
  StudyPlanner({
    required this.words,
    required List<WordMemory> memories,
    required this.log,
    this.includeTyping = true,
    this.seed = 0,
  }) : _memories = {for (final m in memories) m.id: m};

  final List<Word> words;
  final List<SessionRecord> log;
  final bool includeTyping;
  final int seed;
  final Map<String, WordMemory> _memories;

  ExerciseBuilder get _builder => ExerciseBuilder(
    vocabulary: words,
    includeTyping: includeTyping,
    seed: seed,
  );

  List<Word> wordsOf(String lessonId) =>
      words.where((w) => w.lessonId == lessonId).toList();

  /// Words picked for [focus], most urgent first.
  List<Word> focusWords(PracticeFocus focus, DateTime now) {
    List<Word> where(bool Function(WordMemory memory) test) => [
      for (final word in words)
        if (_memories[word.id] case final memory? when test(memory)) word,
    ];
    WordMemory of(Word word) => _memories[word.id]!;
    switch (focus) {
      case PracticeFocus.due:
        return where((m) => m.isDue(now))
          ..sort((a, b) => of(a).stage.compareTo(of(b).stage));
      case PracticeFocus.weak:
        return where((m) => m.stage > 0 && (m.stage <= 2 || m.accuracy < 0.8))
          ..sort((a, b) => of(a).accuracy.compareTo(of(b).accuracy));
      case PracticeFocus.starred:
        return where((m) => m.starred);
      case PracticeFocus.mistakes:
        final since = DateTime(now.year, now.month, now.day - 14);
        final missed = {
          for (final record in log)
            if (record.at.isAfter(since))
              for (final mistake in record.mistakes) mistake.wordId,
        };
        return words.where((w) => missed.contains(w.id)).toList();
    }
  }

  SessionPlan lesson(Lesson lesson) => SessionPlan(
    kind: SessionKind.lesson,
    refId: lesson.id,
    title: lesson.title,
    exercises: _builder.lesson(wordsOf(lesson.id)),
  );

  SessionPlan practice(
    PracticeFocus focus,
    DateTime now, {
    required int size,
  }) => practiceWords(focus.title, focusWords(focus, now).take(size).toList());

  SessionPlan practiceWords(String title, List<Word> chosen) => SessionPlan(
    kind: SessionKind.practice,
    refId: '',
    title: title,
    exercises: _builder.practice(chosen, (w) => _memories[w.id]?.stage ?? 0),
  );

  /// Twelve mixed exercises across the unit, without easy recognition tasks.
  SessionPlan checkpoint(CourseUnit unit, List<Lesson> lessons) {
    final builder = _builder;
    final pools = [for (final lesson in lessons) wordsOf(lesson.id)];
    final picks = [
      for (var i = 0; i < 3; i++)
        for (final pool in pools)
          if (i < pool.length) pool[(i * 2 + seed) % pool.length],
    ];
    return SessionPlan(
      kind: SessionKind.checkpoint,
      refId: unit.id,
      title: unit.title,
      exercises: [
        for (final (i, word) in picks.indexed)
          switch (i % 3) {
            0 => builder.gap(word) ?? builder.choice(word, toSpanish: true),
            1 => builder.wordBank(word),
            _ =>
              includeTyping
                  ? builder.typed(word)
                  : builder.choice(word, toSpanish: true),
          },
      ],
    );
  }
}
