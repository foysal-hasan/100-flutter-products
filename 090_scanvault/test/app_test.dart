import 'package:scanvault/app.dart';
import 'package:scanvault/data/mock_seed.dart';
import 'package:scanvault/domain/analysis.dart';
import 'package:scanvault/domain/document.dart';
import 'package:scanvault/domain/folder.dart';
import 'package:scanvault/domain/geometry.dart';
import 'package:scanvault/domain/notice.dart';
import 'package:scanvault/domain/pin.dart';
import 'package:scanvault/domain/search.dart';
import 'package:scanvault/domain/signature.dart';
import 'package:scanvault/domain/tags.dart';

import 'support/test_app.dart';

ScanDocument _doc(
  String id, {
  String title = 'Apartment lease',
  List<String> tags = const ['rent', 'signed'],
  List<List<String>> pages = const [
    ['# Lease', 'The rent is due on Monday'],
  ],
  DateTime? expiresOn,
  DateTime? deletedAt,
  bool isLocked = false,
}) => ScanDocument(
  id: id,
  title: title,
  folderId: 'home',
  kind: DocumentKind.contract,
  pages: [for (final lines in pages) DocPage(lines: lines)],
  tags: tags,
  createdAt: DateTime(2026),
  expiresOn: expiresOn,
  deletedAt: deletedAt,
  isLocked: isLocked,
);

Future<void> _launch(WidgetTester tester) async {
  tester.view
    ..physicalSize = const Size(390 * 2, 844 * 2)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await pumpTestApp(
    tester,
    name: 'scanvault',
    seed: mockSeed,
    app: (s) => ScanVaultApp(services: s),
  );
}

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  smokeTest(
    name: 'scanvault',
    seed: mockSeed,
    app: (s) => ScanVaultApp(services: s),
  );

  group('cropping', () {
    const paper = Quad([
      (x: 0.2, y: 0.1),
      (x: 0.8, y: 0.2),
      (x: 0.9, y: 0.9),
      (x: 0.1, y: 0.8),
    ]);

    test('a homography maps the unit square onto the corners and back', () {
      final map = Homography.toQuad(paper);
      for (final (i, corner) in Quad.full.corners.indexed) {
        final there = map.apply(corner);
        expect(there.x, closeTo(paper.corners[i].x, 1e-9));
        expect(there.y, closeTo(paper.corners[i].y, 1e-9));
        final back = map.inverse.apply(there);
        expect(back.x, closeTo(corner.x, 1e-9));
        expect(back.y, closeTo(corner.y, 1e-9));
      }
    });

    test('an exact crop shows the full sheet', () {
      expect(cropOnPaper(paper: paper, crop: paper), Quad.full);
    });

    test('crossed or tiny selections are refused', () {
      expect(paper.isUsable, isTrue);
      expect(paper.withCorner(0, (x: 0.95, y: 0.95)).isUsable, isFalse);
      const tiny = Quad([
        (x: 0.1, y: 0.1),
        (x: 0.2, y: 0.1),
        (x: 0.2, y: 0.2),
        (x: 0.1, y: 0.2),
      ]);
      expect(tiny.isConvex, isTrue);
      expect(tiny.isUsable, isFalse);
    });

    test('corners stay inside the picture', () {
      expect(paper.withCorner(1, (x: 1.4, y: -1)).corners[1], (x: 1, y: 0));
    });
  });

  group('reading text', () {
    test('a receipt gives title, amount and tags', () {
      final found = analyseText(
        'Pedal Parts\nReceipt, 12 Mar 2026\nBrake pads 18.50\n'
        'Subtotal 1,018.50\nTOTAL 1,018.50\nTwo year warranty',
      );
      expect(found.kind, DocumentKind.receipt);
      expect(found.title, 'Pedal Parts receipt 12 Mar');
      expect(found.amountCents, 101850);
      expect(found.date, DateTime(2026, 3, 12));
      expect(found.tags, ['warranty']);
    });

    test('expiry and birth dates are told apart', () {
      final found = analyseText(
        'Passport\nDate of birth 14 May 1991\nExpires 2030-02-28',
      );
      expect(found.kind, DocumentKind.identity);
      expect(found.expiresOn, DateTime(2030, 2, 28));
      expect(found.date, isNull);
    });

    test('dates are read day first and must exist', () {
      expect(findDate('on 05/03/2026'), DateTime(2026, 3, 5));
      expect(findDate('31 February 2026'), isNull);
      expect(findDate('no date'), isNull);
    });

    test('without a total the largest amount counts', () {
      expect(findTotalCents(['Tea 3.20', 'Cake 14.90', 'Tip 1.00']), 1490);
      expect(findTotalCents(['Total 9.99', 'Card 50.00']), 999);
      expect(findTotalCents(['nothing here']), isNull);
    });
  });

  group('search', () {
    final lease = _doc('1');
    final other = _doc(
      '2',
      title: 'Garden plan',
      tags: ['ideas'],
      pages: [
        ['Pay the rent first'],
      ],
    );

    test('needs every word and ranks titles first', () {
      final hits = search([other, lease], const SearchQuery(text: 'rent'));
      expect(hits.map((h) => h.document.id), ['1', '2']);
      expect(hits.last.snippet, 'Pay the rent first');
      expect(search([lease], const SearchQuery(text: 'lease garden')), isEmpty);
    });

    test('locked and deleted papers stay hidden', () {
      final hits = search([
        _doc('a', isLocked: true),
        _doc('b', deletedAt: DateTime(2026)),
      ], const SearchQuery(text: 'lease'));
      expect(hits, isEmpty);
    });

    test('filters combine', () {
      final query = const SearchQuery().copyWith(
        kinds: {DocumentKind.contract},
        tags: {'rent', 'signed'},
      );
      expect(search([lease, other], query).single.document, lease);
      expect(query.filterCount, 3);
    });

    test('matches are highlighted with their own case', () {
      expect(highlight('The Rent is due', ['rent']), [
        (text: 'The ', isMatch: false),
        (text: 'Rent', isMatch: true),
        (text: ' is due', isMatch: false),
      ]);
    });
  });

  group('folders', () {
    final tree = FolderTree(const [
      Folder(id: 'a', name: 'A', colorValue: 0),
      Folder(id: 'b', name: 'B', colorValue: 0, parentId: 'a'),
      Folder(id: 'c', name: 'C', colorValue: 0, parentId: 'b'),
      Folder(id: 'lost', name: 'Lost', colorValue: 0, parentId: 'gone'),
    ]);

    test('a folder cannot move into itself or its children', () {
      expect(tree.canMove('a', 'c'), isFalse);
      expect(tree.canMove('a', 'a'), isFalse);
      expect(tree.canMove('c', 'a'), isTrue);
      expect(tree.canMove('c', null), isTrue);
    });

    test('orphans appear at the top level', () {
      expect(tree.childrenOf(null).map((f) => f.id), ['a', 'lost']);
      expect(tree.pathOf('c').map((f) => f.id), ['a', 'b', 'c']);
    });

    test('names are unique per level, ignoring case', () {
      expect(tree.isNameTaken(' a ', null), isTrue);
      expect(tree.isNameTaken('A', 'a'), isFalse);
      expect(tree.isNameTaken('A', null, exceptId: 'a'), isFalse);
    });
  });

  group('documents', () {
    test('splitting and merging keep every page', () {
      final document = _doc(
        '1',
        pages: [
          ['one'],
          ['two'],
          ['three'],
        ],
      );
      final (first, second) = splitDocument(
        document,
        1,
        newId: '2',
        now: DateTime(2026, 2),
      );
      expect(first.pages, hasLength(1));
      expect(second.text, 'two\nthree');
      expect(mergeDocuments(first, [second]).pages, document.pages);
    });

    test('renaming to an existing tag merges both', () {
      final changed = retag([_doc('1')], 'rent', 'signed');
      expect(changed.single.tags, ['signed']);
      expect(retag([_doc('1')], 'rent', null).single.tags, ['signed']);
      expect(cleanTag('  Two   Words '), 'two words');
    });

    test('reminders cover expiry dates and the bin', () {
      final now = DateTime(2026, 5, 10, 12);
      final notices = buildNotices(
        documents: [
          _doc('ok', expiresOn: DateTime(2026, 9)),
          _doc('soon', expiresOn: DateTime(2026, 5, 10)),
          _doc('over', expiresOn: DateTime(2026, 5, 9)),
          _doc('bin', deletedAt: DateTime(2026, 4, 12)),
        ],
        now: now,
        warnDays: 30,
        retentionDays: 30,
      );
      expect(notices.map((n) => (n.kind, n.days)), [
        (NoticeKind.expired, -1),
        (NoticeKind.expiring, 0),
        (NoticeKind.bin, 2),
      ]);
    });

    test('signatures fill their box without being stretched', () {
      List<double> spans(Point end) {
        final [a, b] = fitStrokes([
          [(x: 0.4, y: 0.4), end],
        ]).single;
        return [b.x - a.x, b.y - a.y];
      }

      final wide = spans((x: 0.5, y: 0.5));
      expect(wide[0], closeTo(0.92, 1e-9));
      expect(wide[1], closeTo(0.92, 1e-9));
      // As wide as it is tall, so it takes half of the 2 to 1 box.
      final square = spans((x: 0.45, y: 0.5));
      expect(square[0], closeTo(0.46, 1e-9));
      expect(square[1], closeTo(0.92, 1e-9));
    });
  });

  group('vault', () {
    final now = DateTime(2026, 5, 10, 12);

    test('easy PINs are refused', () {
      for (final pin in ['1111', '1234', '9876', '12a4', '123']) {
        expect(pinProblem(pin), isNotNull);
      }
      expect(pinProblem('2580'), isNull);
    });

    test('five wrong attempts block the keypad for a while', () {
      var lock = const PinLock().choose('2580', now).close();
      for (var i = 0; i < 5; i++) {
        lock = lock.attempt('0000', now);
      }
      expect(lock.isBlockedAt(now), isTrue);
      expect(lock.attempt('2580', now).isOpenAt(now, 1), isFalse);
      final later = now.add(PinLock.blockFor);
      expect(lock.attempt('2580', later).isOpenAt(later, 1), isTrue);
    });

    test('closes by itself', () {
      final lock = const PinLock().choose('2580', now);
      expect(lock.isOpenAt(now.add(const Duration(seconds: 59)), 1), isTrue);
      expect(lock.isOpenAt(now.add(const Duration(seconds: 60)), 1), isFalse);
    });
  });

  testWidgets('scans, crops and files a page', (tester) async {
    await _launch(tester);
    await tester.tap(find.text('Scan').first);
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('shutter')));
    await settle(tester);
    await tester.drag(
      find.byKey(const ValueKey('corner_0')),
      const Offset(20, 20),
    );
    await settle(tester);
    await tester.tap(find.text('Flatten'));
    await settle(tester);
    await tester.tap(find.text('Keep page'));
    await settle(tester);
    expect(find.text('1 scanned'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await settle(tester);
    expect(find.textContaining('Pedal Parts receipt'), findsOneWidget);
    expect(find.text('64.40'), findsOneWidget);
    await tester.tap(find.text('Save 1 page'));
    await settle(tester);
    expect(find.text('Page 1 of 1'), findsOneWidget);
    await _close(tester);
  });

  testWidgets('bins a document and brings it back', (tester) async {
    await _launch(tester);
    await tester.open(find.text('Dishwasher receipt'));
    await tester.tap(find.byTooltip('More actions'));
    await settle(tester);
    await tester.tap(find.text('Move to bin'));
    await settle(tester);
    expect(find.text('Dishwasher receipt'), findsNothing);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(find.text('Dishwasher receipt'), findsOneWidget);
    await _close(tester);
  });

  testWidgets('the vault opens after choosing a PIN twice', (tester) async {
    await _launch(tester);
    await tester.tab(1);
    await tester.open(find.text('Vault'));
    for (var round = 0; round < 2; round++) {
      for (final digit in ['2', '5', '8', '0']) {
        await tester.tap(find.text(digit));
        await tester.pump(const Duration(milliseconds: 50));
      }
      await settle(tester);
    }
    expect(find.text('Salary statement'), findsOneWidget);
    await tester.tap(find.byTooltip('Lock now'));
    await settle(tester);
    expect(find.text('Enter your PIN'), findsOneWidget);
    await _close(tester);
  });
}
