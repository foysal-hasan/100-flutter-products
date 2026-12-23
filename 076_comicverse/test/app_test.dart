import 'package:comicverse/app.dart';
import 'package:comicverse/data/mappers.dart';
import 'package:comicverse/data/mock_seed.dart';
import 'package:comicverse/domain/alerts.dart';
import 'package:comicverse/domain/browse_query.dart';
import 'package:comicverse/domain/copy_query.dart';
import 'package:comicverse/domain/library.dart';

import 'support/test_app.dart';

Series _series({
  String id = 's',
  int issues = 5,
  DateTime? next,
  int cadence = 14,
  bool pull = true,
}) => Series(
  id: id,
  title: 'Series $id',
  writer: 'W',
  artist: 'A',
  publisher: 'P',
  genre: 'Hero',
  synopsis: '',
  color: 0xFF000000,
  issueCount: issues,
  priceCents: 400,
  nextRelease: next ?? DateTime(2026, 3, 18),
  cadenceDays: cadence,
  keyIssues: const {3: 'Key'},
  onPullList: pull,
);

Copy _copy(int issue, {String? box, String id = ''}) => Copy(
  id: 'c$issue$id',
  ref: IssueRef('s', issue),
  grade: Grade.nearMint,
  paidCents: 100,
  acquired: DateTime(2026),
  boxId: box,
);

ReadingRecord _read(int issue, DateTime at, {int rating = 0}) => ReadingRecord(
  ref: IssueRef('s', issue),
  page: pagesPerIssue - 1,
  updatedAt: at,
  finishedAt: at,
  rating: rating,
);

void main() {
  smokeTest(
    name: 'comicverse',
    seed: mockSeed,
    app: (s) => ComicverseApp(services: s),
  );

  final now = DateTime(2026, 3, 10, 15);

  group('catalogue', () {
    test('release dates follow the cadence', () {
      final s = _series();
      expect(s.releaseDate(6), DateTime(2026, 3, 18));
      expect(s.releaseDate(5), DateTime(2026, 3, 4));
      expect(s.releaseDate(7), DateTime(2026, 4));
    });

    test('issues appear on release day, not before', () {
      final s = _series();
      expect(s.issuesOut(DateTime(2026, 3, 17, 23, 59)), 5);
      expect(s.issuesOut(DateTime(2026, 3, 18)), 6);
      expect(s.issuesOut(DateTime(2026, 4, 1, 8)), 7);
    });

    test('issue keys survive ids containing dashes', () {
      const ref = IssueRef('a-b', 12);
      expect(IssueRef.parse(ref.key), ref);
    });

    test('browse filters combine and sort', () {
      final library = Library(
        series: [
          _series(id: 'b', issues: 9),
          _series(id: 'a'),
        ],
      );
      expect(const BrowseQuery().apply(library, now).map((s) => s.id), [
        'a',
        'b',
      ]);
      expect(
        const BrowseQuery(
          sort: SeriesSort.longest,
        ).apply(library, now).first.id,
        'b',
      );
      expect(
        const BrowseQuery(publisher: 'Other').apply(library, now),
        isEmpty,
      );
    });
  });

  group('longbox', () {
    test('guide value rewards keys, grade, edition and signature', () {
      final s = _series();
      final plain = guideValueCents(s, 5, Grade.nearMint);
      expect(plain, 400);
      expect(guideValueCents(s, 5, Grade.good), 60);
      expect(guideValueCents(s, 3, Grade.nearMint), 2544);
      expect(
        guideValueCents(s, 5, Grade.nearMint, variant: 'Foil', isSigned: true),
        1080,
      );
    });

    test('gaps exist only in started runs', () {
      final library = Library(
        series: [_series()],
        copies: [_copy(1), _copy(4)],
      );
      expect(library.missingIssues(library.series.first, now), [2, 3, 5]);
      expect(
        Library(series: [_series()]).missingIssues(_series(), now),
        isEmpty,
      );
    });

    test('a box is full at capacity', () {
      const box = StorageBox(id: 'b', name: 'B', location: '', capacity: 2);
      final one = Library(
        series: const [],
        copies: [_copy(1, box: 'b')],
      );
      final two = Library(
        series: const [],
        copies: [
          _copy(1, box: 'b'),
          _copy(2, box: 'b'),
        ],
      );
      expect(one.isBoxFull(box), isFalse);
      expect(two.isBoxFull(box), isTrue);
    });

    test('copies filter by key and unfiled', () {
      final library = Library(
        series: [_series()],
        copies: [
          _copy(3, box: 'gone'),
          _copy(5),
        ],
      );
      expect(
        const CopyQuery(onlyKeys: true).apply(library).single.ref.issue,
        3,
      );
      expect(const CopyQuery(onlyUnfiled: true).apply(library), hasLength(2));
      expect(const CopyQuery(text: '#5').apply(library), hasLength(1));
    });
  });

  group('pull list', () {
    test('lists only subscribed series inside the window', () {
      final releases = releasesBetween(
        [_series(), _series(id: 'x', pull: false)],
        const [],
        DateTime(2026, 3),
        DateTime(2026, 4),
      );
      expect(releases.map((r) => r.issue), [5, 6]);
    });

    test('skipped issues do not count towards the month', () {
      PullOrder order({required bool picked}) => PullOrder(
        ref: const IssueRef('s', 5),
        isPickedUp: picked,
        resolvedAt: now,
      );
      expect(monthlySpendCents([_series()], const [], now), 800);
      expect(monthlySpendCents([_series()], [order(picked: true)], now), 800);
      expect(monthlySpendCents([_series()], [order(picked: false)], now), 400);
    });

    test('status changes on release day', () {
      final release = Release(_series(), 6, DateTime(2026, 3, 18), null);
      expect(release.statusAt(DateTime(2026, 3, 17)), PullStatus.upcoming);
      expect(release.statusAt(DateTime(2026, 3, 18, 1)), PullStatus.ready);
    });
  });

  group('reading', () {
    test('reaching the last page finishes once', () {
      final start = ReadingRecord(
        ref: const IssueRef('s', 1),
        page: 0,
        updatedAt: now,
      );
      expect(start.turnTo(2, now).isFinished, isFalse);
      final done = start.turnTo(pagesPerIssue - 1, now);
      expect(done.finishedAt, now);
      final later = now.add(const Duration(days: 3));
      expect(done.turnTo(0, later).finishedAt, now);
    });

    test('weekly counts split on Monday', () {
      final library = Library(
        series: [_series()],
        records: [
          _read(1, DateTime(2026, 3, 9)),
          _read(2, DateTime(2026, 3, 8, 23)),
          _read(3, DateTime(2026, 3, 10)),
        ],
      );
      expect(library.readPerWeek(3, now), [0, 1, 2]);
    });

    test('lists reorder and never hold duplicates', () {
      const a = IssueRef('s', 1);
      const b = IssueRef('s', 2);
      const list = ReadingList(
        id: 'l',
        name: 'L',
        description: '',
        issues: [a, b],
      );
      expect(list.move(0, 1).issues, [b, a]);
      expect(list.toggle(a).issues, [b]);
      expect(list.toggle(a).toggle(a).issues, [b, a]);
    });

    test('a list skips unpublished issues', () {
      const list = ReadingList(
        id: 'l',
        name: 'L',
        description: '',
        issues: [IssueRef('s', 9), IssueRef('s', 2)],
      );
      final library = Library(series: [_series()]);
      expect(library.nextInList(list, now), const IssueRef('s', 2));
    });
  });

  test('alerts cover new, overdue and budget, and respect dismissal', () {
    final library = Library(series: [_series()]);
    final alerts = alertsFor(library, now: now, budgetCents: 500);
    expect(alerts.map((a) => a.kind), [
      AlertKind.overdue,
      AlertKind.overdue,
      AlertKind.release,
      AlertKind.budget,
    ]);
    expect(
      alertsFor(library, now: now, budgetCents: 0, dismissed: {'release-s-5'}),
      hasLength(2),
    );
  });

  test('seed references resolve', () {
    final library = Library(
      series: mockSeed['series']!.map(SeriesMapper.fromJson).toList(),
      copies: mockSeed['copies']!.map(CopyMapper.fromJson).toList(),
      boxes: mockSeed['boxes']!.map(BoxMapper.fromJson).toList(),
    );
    for (final copy in library.copies) {
      expect(library.seriesOf(copy.ref.seriesId), isNotNull);
      expect(copy.boxId == null || library.boxOf(copy.boxId) != null, isTrue);
    }
  });

  Future<void> launch(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(800, 1800)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await pumpTestApp(
      tester,
      name: 'comicverse',
      seed: mockSeed,
      app: (s) => ComicverseApp(services: s),
    );
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('picking up an issue adds a copy, undo reverts it', (
    tester,
  ) async {
    await launch(tester);
    final context = tester.element(find.byType(AppShell));
    int copies() => context.read<CollectionCubit<Copy>>().items.length;
    final before = copies();
    await tester.tab(3);
    await tester.open(find.text('Picked up'));
    expect(copies(), before + 1);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(copies(), before);
    await close(tester);
  });

  testWidgets('reading to the end marks the issue read', (tester) async {
    await launch(tester);
    final context = tester.element(find.byType(AppShell));
    await tester.open(find.text('Continue reading'));
    await tester.tap(find.text('End'));
    await settle(tester);
    expect(find.text('The end'), findsOneWidget);
    expect(
      context.read<CollectionCubit<ReadingRecord>>().byId('s1-5')!.isFinished,
      isTrue,
    );
    await close(tester);
  });

  testWidgets('a copy form rejects a missing price', (tester) async {
    await launch(tester);
    await tester.tab(1);
    await tester.open(find.text('Grindstone'));
    await tester.open(find.text('Issue #16'));
    await tester.open(find.text('Add copy'));
    await tester.open(find.text('Save copy'));
    expect(find.text('Enter a number'), findsOneWidget);
    await close(tester);
  });
}
