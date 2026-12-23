import 'package:artfolio/app.dart';
import 'package:artfolio/data/mappers.dart';
import 'package:artfolio/data/mock_seed.dart';
import 'package:artfolio/domain/alerts.dart';
import 'package:artfolio/domain/feed_query.dart';
import 'package:artfolio/domain/gallery.dart';
import 'package:artfolio/presentation/cubits/studio_cubit.dart';

import 'support/test_app.dart';

final _now = DateTime(2026, 3, 9, 12);

Artwork _work(
  String id, {
  String artist = 'x',
  String? parent,
  String? challenge,
  int likes = 0,
  bool draft = false,
  double hue = 210,
  DateTime? at,
}) => Artwork(
  id: id,
  title: 'Work $id',
  artistId: artist,
  recipe: ArtRecipe(hue: hue),
  createdAt: at ?? _now.subtract(const Duration(days: 1)),
  likes: likes,
  isDraft: draft,
  parentId: parent,
  challengeId: challenge,
);

PrintOrder _order({PrintFrame frame = PrintFrame.oak}) => PrintOrder(
  id: 'abc',
  artworkId: 'a',
  size: PrintSize.small,
  paper: PrintPaper.matte,
  frame: frame,
  quantity: 1,
  totalCents: 1,
  placedAt: _now,
  recipient: '',
  address: '',
);

void main() {
  smokeTest(
    name: 'artfolio',
    seed: mockSeed,
    app: (s) => ArtfolioApp(services: s),
  );

  group('recipes', () {
    test('are deterministic and bounded', () {
      const recipe = ArtRecipe(seed: 9);
      expect(recipe.palette, recipe.palette);
      expect(recipe.variations(), recipe.variations());
      expect(recipe.variations(), hasLength(8));
      expect(const ArtRecipe(density: 5).complexity, 18);
    });

    test('codes survive a round trip', () {
      const recipe = ArtRecipe(
        style: ArtStyle.truchet,
        seed: 512,
        hue: 28,
        density: 0.55,
        contrast: 0.15,
        inks: [0xFFFFFFFF, 0xFF000000, 0xFF00FF00, 0xFFFF0000, 0xFF0000FF],
      );
      expect(ArtRecipe.parse(recipe.code), recipe);
      expect(ArtRecipe.parse(' ${const ArtRecipe().code} '), const ArtRecipe());
    });

    test('bad codes are rejected', () {
      for (final code in [
        '',
        'AF2-waves-1-2-3-4',
        'AF1-circles-1-2-3-4',
        'AF1-waves-1-360-3-4',
        'AF1-waves-1-2-101-4',
        'AF1-waves-1-2-3-4-zzzzzz-000000-000000-000000-000000',
        'AF1-waves-1-2-3-4-ffffff',
      ]) {
        expect(ArtRecipe.parse(code), isNull, reason: code);
      }
    });
  });

  group('studio', () {
    test('a slider drag is one undo step', () {
      final cubit = StudioCubit();
      final start = cubit.state.recipe;
      cubit
        ..preview(start.copyWith(hue: 100))
        ..preview(start.copyWith(hue: 120))
        ..apply(start.copyWith(hue: 130));
      expect(cubit.state.past, [start]);
      cubit.undo();
      expect(cubit.state.recipe, start);
      cubit.redo();
      expect(cubit.state.recipe.hue, 130);
    });

    test('a new change clears redo', () {
      final cubit = StudioCubit();
      final start = cubit.state.recipe;
      cubit
        ..apply(start.copyWith(seed: 1))
        ..undo()
        ..apply(start.copyWith(seed: 2));
      expect(cubit.state.canRedo, isFalse);
      cubit.apply(cubit.state.recipe);
      expect(cubit.state.past, hasLength(1));
    });
  });

  group('challenges', () {
    test('hue ranges may cross 360', () {
      final challenge = Challenge(
        id: 'c',
        title: '',
        brief: '',
        endsAt: _now,
        hueFrom: 340,
        hueTo: 20,
      );
      expect(challenge.problem(const ArtRecipe(hue: 350)), isNull);
      expect(challenge.problem(const ArtRecipe(hue: 20)), isNull);
      expect(challenge.problem(const ArtRecipe(hue: 21)), isNotNull);
      expect(
        challenge.problem(const ArtRecipe(hue: 0, inks: [1, 2, 3, 4, 5])),
        contains('palette'),
      );
    });

    test('ranking breaks ties by entry time', () {
      final gallery = Gallery(
        artworks: [
          _work('late', challenge: 'c', likes: 5, at: _now),
          _work('early', challenge: 'c', likes: 4),
          _work('draft', challenge: 'c', likes: 99, draft: true),
        ],
        likes: const [Like(id: 'early')],
      );
      expect(gallery.entriesOf('c').map((a) => a.id), ['early', 'late']);
    });

    test('seeded entries follow their briefs', () {
      final challenges = {
        for (final c in mockSeed['challenges']!.map(ChallengeMapper.fromJson))
          c.id: c,
      };
      for (final work in mockSeed['artworks']!.map(ArtworkMapper.fromJson)) {
        final challenge = challenges[work.challengeId];
        expect(challenge?.problem(work.recipe), isNull, reason: work.title);
      }
    });
  });

  group('gallery', () {
    test('lineage stops at cycles and deleted works', () {
      final gallery = Gallery(
        artworks: [
          _work('a', parent: 'b'),
          _work('b', parent: 'a'),
          _work('c', parent: 'gone'),
        ],
      );
      expect(gallery.lineageOf(gallery.artwork('a')!).map((w) => w.id), ['b']);
      expect(gallery.lineageOf(gallery.artwork('c')!), isEmpty);
    });

    test('drafts stay private', () {
      final gallery = Gallery(artworks: [_work('a', draft: true)]);
      expect(const FeedQuery().apply(gallery), isEmpty);
      expect(gallery.worksBy('x', includeDrafts: true), hasLength(1));
    });

    test('red wraps around the colour wheel', () {
      expect(Tone.red.contains(350), isTrue);
      expect(Tone.red.contains(10), isTrue);
      expect(Tone.red.contains(20), isFalse);
      expect(Tone.values.where((t) => t.contains(20)), [Tone.amber]);
    });
  });

  group('prints', () {
    test('discount applies before free shipping', () {
      PrintQuote quote(int quantity) => PrintQuote(
        size: PrintSize.medium,
        paper: PrintPaper.matte,
        frame: PrintFrame.none,
        quantity: quantity,
      );
      expect(quote(1).totalCents, 6500 + 1200);
      expect(quote(2).shippingCents, 1200);
      expect(quote(3).discountCents, 1950);
      expect(quote(3).shippingCents, 0);
    });

    test('unframed prints skip a stage', () {
      expect(_order().timeline, hasLength(5));
      expect(_order(frame: PrintFrame.none).timeline, hasLength(4));
    });

    test('cancelling ends when printing starts', () {
      final order = _order();
      expect(order.canCancel(_now.add(const Duration(hours: 11))), isTrue);
      expect(order.canCancel(_now.add(const Duration(hours: 12))), isFalse);
      expect(order.cancel(_now).canCancel(_now), isFalse);
      expect(
        order.stageAt(_now.add(const Duration(days: 30))),
        OrderStage.delivered,
      );
    });
  });

  test('exhibitions need three works and sane dates', () {
    String? check(int works, DateTime closes) => exhibitionProblem(
      artworkIds: List.filled(works, 'a'),
      opensAt: _now,
      closesAt: closes,
    );
    final later = _now.add(const Duration(days: 1));
    expect(check(2, later), contains('3'));
    expect(check(13, later), contains('12'));
    expect(check(3, _now), contains('close'));
    expect(check(3, later), isNull);
  });

  test('alerts cover activity on my works and followed artists', () {
    final gallery = Gallery(
      artworks: [
        _work('mine', artist: meId),
        _work('remix', parent: 'mine'),
        _work('new', artist: 'f'),
        _work('stranger'),
      ],
      follows: const [Follow(id: 'f')],
      comments: [
        Comment(
          id: 'c',
          artworkId: 'mine',
          authorId: 'x',
          text: 'Hi',
          createdAt: _now,
        ),
      ],
    );
    final alerts = alertsFor(gallery, now: _now);
    expect(alerts.map((a) => a.kind).toSet(), {
      AlertKind.comment,
      AlertKind.remix,
      AlertKind.newWork,
    });
    expect(
      alertsFor(gallery, now: _now.add(const Duration(days: 20))),
      isEmpty,
    );
  });

  Future<void> launch(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(800, 1800)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await pumpTestApp(
      tester,
      name: 'artfolio',
      seed: mockSeed,
      app: (s) => ArtfolioApp(services: s),
    );
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('create and publish an artwork', (tester) async {
    await launch(tester);
    await tester.tab(2);
    await tester.tap(find.text('Waves'));
    await settle(tester);
    await tester.tap(find.text('Next'));
    await settle(tester);
    await tester.open(find.text('Publish'));
    expect(find.text('Required'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'First light');
    await tester.open(find.text('Publish'));
    expect(find.text('First light'), findsOneWidget);
    await tester.pageBack();
    await settle(tester);
    await tester.tab(4);
    expect(find.text('Published (5)'), findsOneWidget);
    await close(tester);
  });

  testWidgets('order a framed print and cancel it', (tester) async {
    await launch(tester);
    await tester.open(find.text('Switchyard'));
    await tester.open(find.text('Order a print'));
    await tester.tap(find.textContaining('Continue, '));
    await settle(tester);
    await tester.tap(find.textContaining('Place order'));
    await settle(tester);
    expect(find.text('Order received'), findsWidgets);
    await tester.open(find.text('Cancel order'));
    await tester.tap(find.text('Cancel order').last);
    await settle(tester);
    expect(find.textContaining('Cancelled '), findsOneWidget);
    await close(tester);
  });
}
