import 'package:snapgrid/app.dart';
import 'package:snapgrid/data/mock_seed.dart';
import 'package:snapgrid/presentation/cubits/posts_cubit.dart';

import 'support/test_app.dart';

Future<void> launch(WidgetTester tester) async {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await pumpTestApp(
    tester,
    name: 'snapgrid',
    seed: mockSeed,
    app: (s) => SnapgridApp(services: s),
  );
}

Future<void> finish(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

PostsCubit postsOf(WidgetTester tester) =>
    tester.element(find.byType(Scaffold).last).read<PostsCubit>();

void main() {
  smokeTest(
    name: 'snapgrid',
    seed: mockSeed,
    app: (s) => SnapgridApp(services: s),
  );

  testWidgets('comments can be added and deleted with undo', (tester) async {
    await launch(tester);
    await tester.tab(3);
    await tester.open(
      find.bySemanticsLabel('Photo of ocean at Coral Bay').hitTestable(),
    );
    await tester.enterText(find.byType(TextField).last, 'Beautiful light');
    await tester.tap(find.byTooltip('Post comment'));
    await settle(tester);
    final posts = postsOf(tester);
    expect(posts.byId('p2')!.comments.last.text, 'Beautiful light');
    await tester.scrollUntilVisible(
      find.text('1 comment hidden by your word filter'),
      200,
      scrollable: find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .hitTestable()
          .first,
    );
    expect(find.textContaining('follow for follow'), findsNothing);
    final count = posts.byId('p2')!.comments.length;
    await tester.open(find.text('Delete').last);
    expect(posts.byId('p2')!.comments.length, lessThan(count));
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(posts.byId('p2')!.comments.length, count);
    await finish(tester);
  });

  testWidgets('a photo is picked, edited and shared', (tester) async {
    await launch(tester);
    await tester.open(find.byTooltip('Create post'));
    await tester.open(find.bySemanticsLabel('Lake, dawn'));
    await tester.open(find.text('Looks'));
    await tester.open(find.text('Clay'));
    await tester.open(find.text('Next'));
    await tester.enterText(find.byType(TextField).first, 'First light #calm');
    await tester.open(find.text('Share'));
    final post = postsOf(tester).items.first;
    expect(post.caption, 'First light #calm');
    expect(post.photos.single.look.warmth, 0.45);
    expect(find.text('First light #calm', findRichText: true), findsOneWidget);
    await finish(tester);
  });

  testWidgets('blocking removes someone from the feed', (tester) async {
    await launch(tester);
    expect(find.text('Isla Moreno'), findsOneWidget);
    await tester.open(find.byTooltip('Post options'));
    await tester.open(find.text('Block Isla Moreno'));
    await tester.tap(find.widgetWithText(FilledButton, 'Block'));
    await settle(tester);
    expect(find.text('Isla Moreno'), findsNothing);
    await tester.pump(const Duration(seconds: 5));
    await finish(tester);
  });
}
