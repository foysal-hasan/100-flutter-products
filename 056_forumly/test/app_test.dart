import 'package:forumly/app.dart';
import 'package:forumly/data/mock_seed.dart';
import 'package:forumly/domain/rules.dart';
import 'package:forumly/presentation/widgets/reply_tile.dart';

import 'support/test_app.dart';

Future<void> _launch(WidgetTester tester) async {
  tester.view
    ..physicalSize = const Size(780, 1688)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await pumpTestApp(
    tester,
    name: 'forumly',
    seed: mockSeed,
    app: (s) => ForumlyApp(services: s),
  );
}

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 6));
}

void main() {
  smokeTest(
    name: 'forumly',
    seed: mockSeed,
    app: (s) => ForumlyApp(services: s),
  );

  test('tapping the same vote clears it', () {
    expect(nextVote(1, 1), 0);
    expect(nextVote(1, -1), -1);
    expect(nextVote(0, 1), 1);
  });

  testWidgets('finds a thread, replies, and deletes with undo', (tester) async {
    await _launch(tester);
    await tester.open(find.byTooltip('Search'));
    await tester.enterText(find.byType(TextField).first, 'spacing click');
    await settle(tester);
    await tester.open(find.text('What finally made spacing click for you?'));
    expect(find.text('Replies (6)'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'Baseline grids.');
    await tester.pump();
    await tester.tap(find.byTooltip('Send reply'));
    await settle(tester);
    expect(find.text('Replies (7)'), findsOneWidget);

    final body = find.text('Baseline grids.', findRichText: true);
    await tester.scrollUntilVisible(
      body,
      200,
      scrollable: find.byType(Scrollable).hitTestable().first,
    );
    await tester.open(
      find.descendant(
        of: find.ancestor(of: body, matching: find.byType(ReplyTile)),
        matching: find.byTooltip('Reply options'),
      ),
    );
    await tester.tap(find.text('Delete'));
    await settle(tester);
    expect(body, findsNothing);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(body, findsOneWidget);
    await _close(tester);
  });

  testWidgets('blocking an author clears them from the feed', (tester) async {
    await _launch(tester);
    const title = 'What finally made spacing click for you?';
    await tester.open(find.text(title));
    await tester.open(find.byTooltip('Thread options'));
    await tester.tap(find.text('Block Mina Okafor'));
    await settle(tester);
    await tester.tap(find.text('Block'));
    await settle(tester);
    await tester.pageBack();
    await settle(tester);
    expect(find.text(title), findsNothing);
    await _close(tester);
  });

  testWidgets('a moderator removes a reported post', (tester) async {
    await _launch(tester);
    await tester.tab(4);
    await tester.open(find.text('Moderation'));
    expect(find.text('To review (2)'), findsOneWidget);
    await tester.tap(find.text('Remove').first);
    await settle(tester);
    expect(find.text('To review (1)'), findsOneWidget);
    expect(find.text('Decided (1)'), findsOneWidget);
    await _close(tester);
  });

  testWidgets('publishing needs a community and opens the new thread', (
    tester,
  ) async {
    await _launch(tester);
    await tester.open(find.text('New thread'));
    await tester.enterText(find.byType(TextFormField).at(0), 'Short');
    await tester.enterText(find.byType(TextFormField).at(1), 'Some detail');
    await tester.open(find.text('Publish'));
    expect(find.text('Use at least 8 characters'), findsOneWidget);
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Lemon trees in winter',
    );
    await tester.open(find.text('Choose a community'));
    await tester.open(find.text('Balcony Growers'));
    await tester.open(find.text('Publish'));
    expect(find.text('Lemon trees in winter'), findsOneWidget);
    expect(find.text('Replies (0)'), findsOneWidget);
    await _close(tester);
  });
}
