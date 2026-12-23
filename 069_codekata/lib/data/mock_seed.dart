import 'package:codekata/core/core.dart';

import 'seed_challenges_a.dart';
import 'seed_challenges_b.dart';
import 'seed_challenges_c.dart';
import 'seed_concepts.dart';
import 'seed_progress.dart';
import 'seed_questions_a.dart';
import 'seed_questions_b.dart';

final MockSeed mockSeed = {
  'challenges': [...seedChallengesA, ...seedChallengesB, ...seedChallengesC],
  'questions': [...seedQuestionsA, ...seedQuestionsB],
  'concepts': seedConcepts,
  'recalls': seedRecalls,
  'attempts': seedAttempts,
  'days': seedDays(),
  'snippets': seedSnippets,
  'sprints': seedSprints,
};
