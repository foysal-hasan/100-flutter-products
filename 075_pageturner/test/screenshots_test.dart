import 'package:pageturner/app.dart';
import 'package:pageturner/data/mock_seed.dart';
import 'package:pageturner/presentation/reader/page_view_text.dart';

import 'support/test_app.dart';

Future<void> _read(WidgetTester t) => t.open(find.text('Continue'));

void main() => screenTour(
  name: 'pageturner',
  seed: mockSeed,
  app: (services) => PageturnerApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot(
      'onboarding_highlights',
      (t) => t.open(find.text('Continue')),
      signedIn: false,
    ),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('reading_now', (t) async {}),
    Shot('library', (t) => t.tab(1)),
    Shot('shelf', (t) async {
      await t.tab(1);
      await t.open(find.text('Gentle magic'));
    }),
    Shot('discover', (t) => t.tab(2)),
    Shot('book', (t) async {
      await t.tab(2);
      await t.open(find.text('Winter Orchard'));
    }),
    Shot('reader', _read),
    Shot('reader_chapter', (t) async {
      await _read(t);
      await t.open(find.byTooltip('Contents'));
      await t.open(find.text('The Lamp Nobody Lit').hitTestable());
    }),
    Shot('look_up_and_highlight', (t) async {
      await t.tab(2);
      await t.open(find.text('Salt and Thunder'));
      await t.open(find.text('Start reading'));
      await t.longPressAt(
        t.getTopLeft(find.byType(PageText).first) + const Offset(50, 208),
      );
    }),
    Shot('page_style', (t) async {
      await _read(t);
      await t.open(find.byTooltip('Page style'));
      await t.open(find.text('Night'));
    }),
    Shot('contents', (t) async {
      await _read(t);
      await t.open(find.byTooltip('Contents'));
    }),
    Shot('search_in_book', (t) async {
      await _read(t);
      await t.open(find.byTooltip('Search in book'));
      await t.enterText(find.byType(TextField).hitTestable(), 'water');
    }),
    Shot('the_end', (t) async {
      await _read(t);
      await t.tapAt(t.getCenter(find.byType(Slider)));
      final slider = t.getRect(find.byType(Slider));
      await t.tapAt(slider.centerRight - const Offset(24, 0));
      await settle(t);
      await t.fling(find.byType(PageView), const Offset(-300, 0), 1500);
    }),
    Shot('notebook', (t) => t.tab(3)),
    Shot('words', (t) async {
      await t.tab(3);
      await t.open(find.text('Words'));
    }),
    Shot('practice', (t) async {
      await t.tab(3);
      await t.open(find.text('Words'));
      await t.open(find.textContaining('Practise '));
      await t.open(find.text('Show meaning'));
    }),
    Shot('insights', (t) => t.tab(4)),
    Shot('settings', (t) => t.open(find.byTooltip('Settings'))),
    Shot('reading_now_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
