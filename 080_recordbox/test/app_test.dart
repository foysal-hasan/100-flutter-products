import 'package:recordbox/app.dart';
import 'package:recordbox/data/mappers.dart';
import 'package:recordbox/data/mock_seed.dart';
import 'package:recordbox/domain/alerts.dart';
import 'package:recordbox/domain/crate.dart';
import 'package:recordbox/domain/crate_query.dart';
import 'package:recordbox/presentation/cubits/turntable_cubit.dart';

import 'support/test_app.dart';

final _now = DateTime(2026, 3, 9, 12);

VinylRecord _record(
  String id, {
  String artist = 'The Lathe',
  Grade media = Grade.mint,
  Grade sleeve = Grade.mint,
  DateTime? acquired,
  DateTime? cleaned,
  String? shelf,
  List<Track> tracks = const [
    Track(side: 'A', title: 'One', seconds: 100),
    Track(side: 'A', title: 'Two', seconds: 50),
    Track(side: 'B', title: 'Three', seconds: 80),
  ],
}) => VinylRecord(
  id: id,
  title: 'Album $id',
  artist: artist,
  label: 'Label',
  catalogue: 'CAT 1',
  genre: 'Soul',
  year: 1975,
  format: DiscFormat.lp,
  color: 0xFF000000,
  media: media,
  sleeve: sleeve,
  mintCents: 10000,
  paidCents: 2000,
  acquiredAt: acquired ?? DateTime(2026),
  shelfId: shelf,
  cleanedAt: cleaned,
  tracks: tracks,
);

Spin _spin(String record, DateTime at, {int seconds = 1800}) => Spin(
  id: '$record$at',
  recordId: record,
  at: at,
  sides: const ['A'],
  seconds: seconds,
);

Loan _loan({DateTime? due, DateTime? returned}) => Loan(
  id: 'l',
  recordId: 'a',
  borrower: 'Jo',
  lentAt: DateTime(2026, 3),
  dueAt: due ?? DateTime(2026, 3, 9),
  returnedAt: returned,
);

const _want = Want(
  id: 'w',
  title: 'W',
  artist: 'A',
  genre: 'Jazz',
  year: 1960,
  color: 0,
  maxCents: 5000,
  minimumMedia: Grade.veryGoodPlus,
);

Listing _listing(String id, int price, Grade media) => Listing(
  id: id,
  wantId: 'w',
  seller: 'S',
  priceCents: price,
  shippingCents: 500,
  media: media,
  sleeve: Grade.good,
  listedAt: _now,
);

void main() {
  smokeTest(
    name: 'recordbox',
    seed: mockSeed,
    app: (s) => RecordboxApp(services: s),
  );

  group('value', () {
    test('weighs the disc over the sleeve', () {
      expect(_record('a').valueCents, 10000);
      expect(_record('a', media: Grade.good).valueCents, 4050);
      expect(_record('a', sleeve: Grade.good).valueCents, 7450);
    });

    test('genre totals add up to the collection', () {
      final crate = Crate(
        records: mockSeed['records']!.map(RecordMapper.fromJson).toList(),
      );
      expect(
        crate.valueByGenre.fold<int>(0, (sum, e) => sum + e.value),
        crate.valueCents,
      );
    });

    test('growth counts a record from the month it was bought', () {
      final crate = Crate(
        records: [_record('a', acquired: DateTime(2026, 2, 28, 23))],
      );
      expect(crate.growth(3, _now).map((g) => g.cents), [0, 10000, 10000]);
    });

    test('profit covers fees and purchase price', () {
      final sale = Sale.of(
        _record('a'),
        id: 's',
        soldCents: 5000,
        feesCents: 700,
        soldAt: _now,
      );
      expect(sale.profitCents, 2300);
    });
  });

  group('loans', () {
    test('a loan is late from the day after it is due', () {
      expect(_loan().isOverdue(DateTime(2026, 3, 9, 23, 59)), isFalse);
      expect(_loan().isOverdue(DateTime(2026, 3, 10)), isTrue);
      expect(_loan(returned: _now).isOverdue(DateTime(2026, 4)), isFalse);
    });

    test('a lent record is not home or suggested', () {
      final crate = Crate(
        records: [_record('a'), _record('b')],
        loans: [_loan()],
      );
      expect(crate.isHome('a'), isFalse);
      expect(crate.neglected.map((r) => r.id), ['b']);
    });
  });

  group('wantlist', () {
    test('shipping counts towards the limit', () {
      expect(_listing('a', 4500, Grade.nearMint).matches(_want), isTrue);
      expect(_listing('a', 4501, Grade.nearMint).matches(_want), isFalse);
      expect(_listing('a', 100, Grade.veryGood).matches(_want), isFalse);
    });

    test('fitting copies come first, then price', () {
      final crate = Crate(
        records: const [],
        wants: const [_want],
        listings: [
          _listing('cheap', 100, Grade.poor),
          _listing('fits', 4000, Grade.mint),
          _listing('best', 3000, Grade.nearMint),
        ],
      );
      expect(crate.listingsFor(_want).map((l) => l.id), [
        'best',
        'fits',
        'cheap',
      ]);
    });

    test('duplicates ignore case and a leading The', () {
      final crate = Crate(records: [_record('a')]);
      expect(crate.duplicateOf('album A', 'lathe'), isNotNull);
      expect(crate.duplicateOf('album A', 'lathe', exceptId: 'a'), isNull);
    });
  });

  group('care', () {
    test('only spins after the last clean count', () {
      final record = _record('a', cleaned: DateTime(2026, 2, 10));
      final crate = Crate(
        records: [record],
        spins: [
          _spin('a', DateTime(2026, 2, 9)),
          _spin('a', DateTime(2026, 2, 11)),
          _spin('a', DateTime(2026, 2, 12)),
        ],
      );
      expect(crate.spinsSinceCleaning(record), 2);
      expect(crate.needsCleaning(record, 2), isTrue);
      expect(crate.needsCleaning(record, 3), isFalse);
    });

    test('stylus hours start when it is fitted', () {
      final stylus = Stylus(
        id: 's',
        name: '',
        fittedAt: DateTime(2026, 2, 10),
        lifeHours: 100,
        priorHours: 89,
      );
      final spins = [
        _spin('a', DateTime(2026, 2, 9), seconds: 36000),
        _spin('a', DateTime(2026, 2, 11), seconds: 3600),
      ];
      expect(stylus.hoursUsed(spins), 90);
      expect(stylus.wear(spins), 0.9);
    });
  });

  group('turntable', () {
    test('finds the track under the needle', () {
      final record = _record('a');
      expect(NeedlePosition.at(record, 'A', 99)?.track.title, 'One');
      expect(NeedlePosition.at(record, 'A', 100)?.track.title, 'Two');
      expect(NeedlePosition.at(record, 'A', 150), isNull);
    });

    test('stops at the end of a side and logs both sides', () async {
      final spins = <Spin>[];
      final deck = TurntableCubit(onSpin: spins.add)
        ..load(_record('a'))
        ..toggle();
      for (var i = 0; i < 150; i++) {
        deck.tick();
      }
      expect(deck.state.isSideOver, isTrue);
      expect(deck.state.isPlaying, isFalse);
      deck.flip();
      expect(deck.state.side, 'B');
      deck.tick();
      expect(deck.takeOff(), isTrue);
      expect(spins.single.sides, ['A', 'B']);
      expect(spins.single.seconds, 151);
      await deck.close();
    });

    test('a sound check is not logged', () async {
      final spins = <Spin>[];
      final deck = TurntableCubit(onSpin: spins.add)
        ..load(_record('a'))
        ..tick();
      expect(deck.takeOff(), isFalse);
      expect(spins, isEmpty);
      await deck.close();
    });
  });

  test('crate search reaches songs and files artists without The', () {
    final crate = Crate(
      records: [
        _record('a'),
        _record('b', artist: 'Mona'),
      ],
      loans: [_loan()],
    );
    expect(const CrateQuery(text: 'three').apply(crate), hasLength(2));
    expect(const CrateQuery().apply(crate).map((r) => r.id), ['a', 'b']);
    expect(const CrateQuery(homeOnly: true).apply(crate).single.id, 'b');
  });

  test('CSV quotes commas and quotes', () {
    final crate = Crate(records: [_record('a', artist: 'Sly, "Jr"')]);
    expect(crate.csv.split('\n').last, startsWith('"Sly, ""Jr""",Album a'));
  });

  test('alerts cover loans, matches and dirty records', () {
    final crate = Crate(
      records: [_record('a'), _record('b')],
      loans: [_loan(due: DateTime(2026, 3, 1))],
      wants: const [_want],
      listings: [_listing('x', 1000, Grade.mint)],
      spins: [_spin('a', _now), _spin('b', _now)],
    );
    List<Alert> alerts([Set<String> dismissed = const {}]) => alertsFor(
      crate,
      now: _now,
      cleanEvery: 1,
      money: (c) => '$c',
      dismissed: dismissed,
    );
    expect(alerts().map((a) => a.kind), [
      AlertKind.loan,
      AlertKind.match,
      AlertKind.clean,
    ]);
    expect(alerts({'match-w-x'}), hasLength(2));
  });

  Future<void> launch(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(800, 1800)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await pumpTestApp(
      tester,
      name: 'recordbox',
      seed: mockSeed,
      app: (s) => RecordboxApp(services: s),
    );
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('add a record to the crate', (tester) async {
    await launch(tester);
    await tester.tap(find.byTooltip('Add record'));
    await settle(tester);
    Finder field(String label) => find.widgetWithText(TextFormField, label);
    for (final (label, text) in [
      ('Title', 'Test Pressing'),
      ('Artist', 'The Lathe'),
      ('Year', '1980'),
      ('Price paid', '10'),
      ('Mint price', '25'),
    ]) {
      await tester.ensureVisible(field(label));
      await tester.enterText(field(label), text);
    }
    await tester.open(find.text('Save record'));
    expect(find.text('Test Pressing'), findsWidgets);
    expect(find.text('Never played'), findsOneWidget);
    await close(tester);
  });

  testWidgets('buying a match moves it from wantlist to crate', (tester) async {
    await launch(tester);
    final context = tester.element(find.byType(AppShell));
    await tester.tab(2);
    await tester.open(find.text('Red Dirt Hymns'));
    await tester.open(find.text('I bought this'));
    final mint = find.widgetWithText(TextFormField, 'Mint price');
    await tester.ensureVisible(mint);
    await tester.enterText(mint, '64');
    await tester.open(find.text('Save record'));
    final crate = context.read<CollectionCubit<VinylRecord>>().items;
    expect(crate.first.title, 'Red Dirt Hymns');
    expect(context.read<CollectionCubit<Want>>().byId('w3'), isNull);
    await close(tester);
  });

  testWidgets('selling removes the record and undo restores it', (
    tester,
  ) async {
    await launch(tester);
    final context = tester.element(find.byType(AppShell));
    int owned() => context.read<CollectionCubit<VinylRecord>>().items.length;
    final before = owned();
    await tester.open(find.text('Sunday Freight').hitTestable());
    await tester.tap(find.byTooltip('More'));
    await settle(tester);
    await tester.tap(find.text('Record a sale'));
    await settle(tester);
    await tester.open(find.text('Save sale'));
    expect(owned(), before - 1);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(owned(), before);
    await close(tester);
  });
}
