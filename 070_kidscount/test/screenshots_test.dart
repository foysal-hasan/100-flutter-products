import 'package:kidscount/app.dart';
import 'package:kidscount/data/mock_seed.dart';
import 'package:kidscount/presentation/pages/break_page.dart';
import 'package:kidscount/presentation/widgets/kid_bar.dart';

import 'support/test_app.dart';

Future<void> _mia(WidgetTester t) => t.open(find.text('Mia'));

Future<void> _game(WidgetTester t, String label) async {
  await _mia(t);
  await t.tab(1);
  await t.open(find.text(label));
}

Future<void> _parents(WidgetTester t) async {
  await _mia(t);
  await t.open(find.byTooltip('For parents'));
  final task = t
      .widgetList<Text>(find.textContaining(' x '))
      .first
      .data!
      .split(' x ')
      .map(int.parse);
  for (final digit in '${task.first * task.last}'.split('')) {
    await t.open(find.widgetWithText(OutlinedButton, digit));
  }
  await t.open(find.text('OK'));
}

void main() => screenTour(
  name: 'kidscount',
  seed: mockSeed,
  app: (services) => KidscountApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('who_is_playing', (t) async {}),
    Shot('map', _mia),
    Shot('games', (t) async {
      await _mia(t);
      await t.tab(1);
    }),
    Shot('counting', (t) => _game(t, 'Count')),
    Shot('writing', (t) => _game(t, 'Write')),
    Shot('comparing', (t) => _game(t, 'More')),
    Shot('adding', (t) => _game(t, 'Add')),
    Shot('patterns', (t) => _game(t, 'Patterns')),
    Shot('pairs', (t) async {
      await _game(t, 'Pairs');
      await t.tap(find.bySemanticsLabel('Hidden card').first);
      await settle(t);
    }),
    Shot('result', (t) async {
      await _game(t, 'Shapes');
      for (var i = 0; i < 5; i++) {
        await t.tap(find.byKey(const ValueKey('answer')));
        await t.pump(const Duration(milliseconds: 1200));
        await settle(t);
      }
    }),
    Shot('stickers', (t) async {
      await _mia(t);
      await t.tab(2);
    }),
    Shot('sticker_shop', (t) async {
      await _mia(t);
      await t.tab(2);
      await t.open(find.text('Sticker shop'));
    }),
    Shot('parental_gate', (t) async {
      await _mia(t);
      await t.open(find.byTooltip('For parents'));
    }),
    Shot('parents', _parents),
    Shot('skill_report', (t) async {
      await _parents(t);
      await t.open(find.text('Order of numbers'));
    }),
    Shot('history', (t) async {
      await _parents(t);
      await t.open(find.textContaining(RegExp(r'^All \d+ games')));
    }),
    Shot('edit_child', (t) async {
      await _parents(t);
      await t.open(find.textContaining('5 years'));
    }),
    Shot('settings', (t) async {
      await t.open(find.text('Skip'));
      await _parents(t);
      await t.open(find.byTooltip('Settings'));
    }, signedIn: false),
    Shot('break_time', (t) async {
      await _mia(t);
      t
          .element(find.byType(KidBar).hitTestable().first)
          .push<void>(const BreakPage());
      await settle(t);
    }),
    Shot('games_dark', (t) async {
      await _mia(t);
      await t.tab(1);
    }, mode: ThemeMode.dark),
  ],
);
