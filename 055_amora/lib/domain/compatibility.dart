import 'package:amora/core/core.dart';

import 'own_profile.dart';
import 'profile.dart';

class QuizQuestion {
  const QuizQuestion(this.id, this.text, this.options, this.agreement);

  final String id;
  final String text;

  /// Ordered along a scale, so neighbours are half a match.
  final List<String> options;

  /// Completes "You both ..." when the answers are equal.
  final String agreement;
}

const quizQuestions = [
  QuizQuestion('rhythm', 'When are you most yourself?', [
    'Early morning',
    'Somewhere in between',
    'Late at night',
  ], 'run on the same clock'),
  QuizQuestion('weekend', 'Your ideal free weekend', [
    'Planned to the hour',
    'One plan, then we see',
    'No plan at all',
  ], 'plan weekends alike'),
  QuizQuestion('social', 'After a long week you want', [
    'A full table of friends',
    'One or two people',
    'A quiet flat',
  ], 'recharge the same way'),
  QuizQuestion('conflict', 'When something bothers you', [
    'I say it right away',
    'I sleep on it first',
    'I need a few days',
  ], 'handle friction alike'),
  QuizQuestion('money', 'Spare money goes to', [
    'Savings',
    'A bit of both',
    'Experiences',
  ], 'treat money the same way'),
  QuizQuestion('home', 'Home should be', [
    'Spotless',
    'Tidy enough',
    'Creatively chaotic',
  ], 'agree on tidy'),
  QuizQuestion('family', 'Children, one day?', [
    'Yes',
    'Not sure yet',
    'No',
  ], 'feel the same about children'),
  QuizQuestion('contact', 'Between dates', [
    'Talk every day',
    'A few messages',
    'Mostly in person',
  ], 'keep in touch alike'),
];

class Compatibility extends Equatable {
  const Compatibility({required this.score, required this.reasons});

  /// From 0 to 100.
  final int score;

  /// Strongest first.
  final List<String> reasons;

  @override
  List<Object?> get props => [score, reasons];
}

/// Seventy points come from the quiz and thirty from shared interests. Null
/// until both sides answered at least four of the same questions.
Compatibility? compatibility(OwnProfile me, Profile other) {
  final shared = quizQuestions
      .where((q) => me.quiz.containsKey(q.id) && other.quiz.containsKey(q.id))
      .toList();
  if (shared.length < 4) return null;
  var points = 0.0;
  final reasons = <String>[];
  final interests = me.interests.where(other.interests.contains).toList();
  if (interests.isNotEmpty) reasons.add('You share ${joinWords(interests)}');
  if (me.intention == other.intention) {
    reasons.add('You are looking for the same thing');
  }
  for (final question in shared) {
    final gap = (me.quiz[question.id]! - other.quiz[question.id]!).abs();
    points += switch (gap) {
      0 => 1.0,
      1 => 0.5,
      _ => 0.0,
    };
    if (gap == 0) reasons.add('You both ${question.agreement}');
  }
  final score = points / shared.length * 70 + interests.length.clamp(0, 3) * 10;
  return Compatibility(score: score.round(), reasons: reasons);
}

/// `a`, `a and b`, `a, b and c`, in lower case.
String joinWords(List<String> words) {
  final lower = [for (final w in words) w.toLowerCase()];
  return lower.length < 2
      ? lower.join()
      : '${lower.sublist(0, lower.length - 1).join(', ')} and ${lower.last}';
}

/// First messages built from what both people wrote.
List<String> openers(OwnProfile me, Profile other) {
  final shared = me.interests.where(other.interests.contains);
  final prompt = other.prompts.firstOrNull;
  return [
    if (shared.isNotEmpty) 'What got you into ${shared.first.toLowerCase()}?',
    if (prompt != null) 'Tell me more about "${prompt.question.toLowerCase()}"',
    'What are you looking forward to this week?',
  ];
}
