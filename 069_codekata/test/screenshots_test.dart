import 'package:codekata/app.dart';
import 'package:codekata/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _challenge(WidgetTester t, String title) async {
  await t.tab(1);
  await t.open(find.text(title));
}

void main() => screenTour(
  name: 'codekata',
  seed: mockSeed,
  app: (services) => CodekataApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('start', (t) async {}),
    Shot('challenges', (t) => t.tab(1)),
    Shot('task', (t) => _challenge(t, 'Word counter')),
    Shot('editor', (t) async {
      await _challenge(t, 'Word counter');
      await t.open(find.text('Code'));
    }),
    Shot('tests_failed', (t) async {
      await _challenge(t, 'Word counter');
      await t.open(find.text('Run tests'));
    }),
    Shot('tests_passed', (t) async {
      await _challenge(t, 'FizzBuzz');
      await t.open(find.text('Run tests'));
    }),
    Shot('solution', (t) async {
      await _challenge(t, 'Palindrome');
      await t.open(find.byTooltip('Solution'));
    }),
    Shot('quizzes', (t) => t.tab(2)),
    Shot('track', (t) async {
      await t.tab(2);
      await t.open(find.text('JavaScript'));
    }),
    Shot('question', (t) async {
      await t.tab(2);
      await t.open(find.text('Python'));
      await t.open(find.text('def add(x, items=[]):'));
      await t.open(find.byKey(const ValueKey('answer')));
    }),
    Shot('sprint', (t) => t.open(find.text('Sprint'))),
    Shot('library', (t) => t.tab(3)),
    Shot('concept', (t) async {
      await t.tab(3);
      await t.open(find.text('Arrays'));
    }),
    Shot('playground', (t) async {
      await t.tab(3);
      await t.open(find.text('Primes below 50'));
      await t.open(find.text('Run'));
    }),
    Shot('progress', (t) => t.tab(4)),
    Shot('settings', (t) => t.open(find.byTooltip('Settings'))),
    Shot('start_light', (t) async {}, mode: ThemeMode.light),
  ],
);
