import 'package:mindbranch/app.dart';
import 'package:mindbranch/data/mock_seed.dart';
import 'package:mindbranch/domain/mind_map.dart';

import 'support/test_app.dart';

Future<void> _launch(WidgetTester tester) => pumpTestApp(
  tester,
  name: 'mindbranch',
  seed: mockSeed,
  app: (s) => MindBranchApp(services: s),
);

void main() {
  smokeTest(
    name: 'mindbranch',
    seed: mockSeed,
    app: (s) => MindBranchApp(services: s),
  );

  test('toggleLink connects, then disconnects in either direction', () {
    final map = MindMap.withBranches('Root', ['A', 'B']);
    final a = map.nodes[1].id;
    final b = map.nodes[2].id;
    final linked = map.toggleLink(a, b);
    expect(linked.connected(b, a), isTrue);
    expect(linked.toggleLink(b, a).connected(a, b), isFalse);
    expect(map.toggleLink(a, a), map);
  });

  test('removing a node removes its links', () {
    final map = MindMap.withBranches('Root', ['A', 'B']);
    final next = map.removeNode(map.nodes.first.id);
    expect(next.nodes, hasLength(2));
    expect(next.links, isEmpty);
  });

  testWidgets('adds an idea to a map and undoes it', (tester) async {
    await _launch(tester);
    await tester.tap(find.text('Launch a podcast'));
    await settle(tester);
    await tester.drag(find.text('Guests'), const Offset(10, 20));
    await settle(tester);
    await tester.tap(find.byTooltip('Add idea'));
    await settle(tester);
    await tester.enterText(find.byType(TextField).last, 'Sponsors');
    await settle(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Add idea'));
    await settle(tester);
    expect(find.text('Sponsors'), findsOneWidget);
    expect(find.byTooltip('Connect'), findsOneWidget);
    await tester.tap(find.byTooltip('Undo'));
    await settle(tester);
    expect(find.text('Sponsors'), findsNothing);
  });

  testWidgets('completing a task can be undone', (tester) async {
    await _launch(tester);
    await tester.tap(find.text('Tasks').first);
    await settle(tester);
    final row = find.widgetWithText(ListTile, 'Add 2026 studies');
    await tester.tap(find.descendant(of: row, matching: find.byType(Checkbox)));
    await settle(tester);
    expect(row, findsNothing);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(row, findsOneWidget);
  });

  testWidgets('a brainstorm becomes a map', (tester) async {
    await _launch(tester);
    await tester.tap(find.text('New map'));
    await settle(tester);
    await tester.tap(find.text('Brainstorm'));
    await settle(tester);
    await tester.enterText(
      find.byKey(const ValueKey('question')),
      'Sunday opening',
    );
    await settle(tester);
    await tester.tap(find.text('Start'));
    await settle(tester);
    for (final idea in ['Honesty box', 'Rota swap']) {
      await tester.enterText(find.byKey(const ValueKey('idea')), idea);
      await tester.tap(find.byTooltip('Add'));
      await settle(tester);
    }
    await tester.tap(find.text('Turn into a map'));
    await settle(tester);
    expect(find.text('Honesty box'), findsOneWidget);
    expect(find.text('Rota swap'), findsOneWidget);
    expect(find.byTooltip('Arrange'), findsOneWidget);
  });

  testWidgets('a map moved to trash can be restored', (tester) async {
    await _launch(tester);
    await tester.tap(find.byTooltip('Library'));
    await settle(tester);
    await tester.tap(find.text('Trash'));
    await settle(tester);
    expect(find.text('Old pitch deck'), findsOneWidget);
    await tester.tap(find.text('Restore').first);
    await settle(tester);
    expect(find.text('Old pitch deck'), findsNothing);
    await tester.pageBack();
    await settle(tester);
    await tester.enterText(find.byType(TextField).first, 'pitch');
    await settle(tester);
    expect(find.text('Old pitch deck'), findsOneWidget);
  });
}
