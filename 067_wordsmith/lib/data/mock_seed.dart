import 'package:wordsmith/core/core.dart';

import 'seed_progress.dart';
import 'seed_roots.dart';
import 'seed_words_a.dart';
import 'seed_words_b.dart';

final MockSeed mockSeed = {
  'words': [...seedWordsA, ...seedWordsB],
  'roots': seedRoots,
  'lists': seedLists,
  'reviews': seedReviews,
  'days': seedDays(),
  'sentences': seedSentences,
  'quizzes': seedQuizzes,
};
