import 'dart:math' as math;

import 'package:scanvault/core/core.dart';

import '../domain/document.dart';
import '../domain/folder.dart';
import '../domain/signature.dart';
import 'mappers.dart';
import 'paper.dart';
import 'seed_texts.dart';

const _folders = [
  Folder(id: 'home', name: 'Home', colorValue: 0xFF0F766E),
  Folder(
    id: 'kitchen',
    name: 'Kitchen',
    colorValue: 0xFF0F766E,
    parentId: 'home',
  ),
  Folder(id: 'work', name: 'Work', colorValue: 0xFF4338CA),
  Folder(
    id: 'clients',
    name: 'Clients',
    colorValue: 0xFF4338CA,
    parentId: 'work',
  ),
  Folder(id: 'tax', name: 'Taxes', colorValue: 0xFFB45309),
  Folder(id: 'travel', name: 'Travel', colorValue: 0xFFBE185D),
  Folder(id: 'health', name: 'Health', colorValue: 0xFF2563EB),
];

/// A looping scribble for the sample signature.
final _signature = Signature(
  id: 'sig1',
  name: 'Full signature',
  strokes: fitStrokes([
    [
      for (var i = 0; i <= 60; i++)
        (
          x: 0.1 + i / 60 * 0.7 + 0.05 * math.sin(i * 0.62),
          y: 0.5 - 0.28 * math.cos(i * 0.62) * (1 - i / 80),
        ),
    ],
    const [(x: 0.12, y: 0.82), (x: 0.5, y: 0.76), (x: 0.9, y: 0.79)],
  ]),
);

DateTime _ago(int days, [int hour = 10]) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day - days, hour, days * 7 % 60);
}

ScanDocument _doc(
  String id,
  String title,
  String folderId,
  DocumentKind kind,
  int daysAgo,
  List<List<String>> pages, {
  List<String> tags = const [],
  int? amount,
  int? expiresIn,
  bool isStarred = false,
  bool isLocked = false,
  int? deletedDaysAgo,
  PageFilter filter = PageFilter.enhanced,
}) => ScanDocument(
  id: id,
  title: title,
  folderId: folderId,
  kind: kind,
  pages: [for (final lines in pages) DocPage(lines: lines, filter: filter)],
  tags: tags,
  createdAt: _ago(daysAgo),
  amountCents: amount,
  expiresOn: expiresIn == null ? null : _ago(-expiresIn, 0).dateOnly,
  isStarred: isStarred,
  isLocked: isLocked,
  deletedAt: deletedDaysAgo == null ? null : _ago(deletedDaysAgo, 9),
);

List<ScanDocument> _documents() {
  List<String> card(String title, String number, int expiresIn) => Paper.card(
    title,
    'Alex Morgan',
    number,
    expires: _ago(-expiresIn, 0).dateOnly,
  );
  final lease = SeedTexts.lease(_ago(400));
  return [
    for (final (id, title, folder, days, shop, street, items, tags, warranty)
        in SeedTexts.receipts)
      _doc(
        id,
        title,
        folder,
        DocumentKind.receipt,
        days,
        [Paper.receipt(shop, street, _ago(days), items)],
        tags: tags,
        amount: items.fold<int>(0, (sum, item) => sum + item.$2),
        expiresIn: warranty,
      ),
    _doc(
      'lease',
      'Apartment lease',
      'home',
      DocumentKind.contract,
      34,
      lease,
      tags: const ['rent', 'signed'],
      expiresIn: 52,
      isStarred: true,
    ),
    _doc(
      'passport',
      'Passport copy',
      'travel',
      DocumentKind.identity,
      12,
      [card('Passport', 'P 7719 2048', 23)],
      tags: const ['id'],
      expiresIn: 23,
      isStarred: true,
    ),
    _doc(
      'licence',
      'Driving licence',
      'travel',
      DocumentKind.identity,
      61,
      [card('Driving licence', 'MORG 910514', 940)],
      tags: const ['id'],
      expiresIn: 940,
    ),
    _doc(
      'gym',
      'Climbing gym card',
      'health',
      DocumentKind.identity,
      88,
      [card('Gym licence', 'CG 1182', -4)],
      tags: const ['id'],
      expiresIn: -4,
    ),
    _doc(
      'consulting',
      'Consulting agreement',
      'clients',
      DocumentKind.contract,
      5,
      SeedTexts.consulting(_ago(6)),
      tags: const ['client', 'signed'],
      isStarred: true,
    ),
    _doc(
      'invoice1',
      'Website design invoice',
      'clients',
      DocumentKind.invoice,
      3,
      [
        Paper.invoice('Alex Morgan Studio', 'AM-0117', _ago(3), const [
          ('Homepage design', 98000),
          ('Icon set', 24000),
        ]),
      ],
      tags: const ['client'],
      amount: 122000,
    ),
    _doc(
      'invoice2',
      'Water bill',
      'home',
      DocumentKind.invoice,
      27,
      [
        Paper.invoice('Clearwell Water', 'CW-88120', _ago(29), const [
          ('Water, 21 m3', 4830),
          ('Waste water', 2990),
        ]),
      ],
      tags: const ['bills'],
      amount: 7820,
    ),
    _doc(
      'workshop',
      'Design workshop notes',
      'work',
      DocumentKind.note,
      8,
      SeedTexts.workshop,
      tags: const ['ideas'],
      filter: PageFilter.original,
    ),
    _doc(
      'garden',
      'Garden plan',
      'home',
      DocumentKind.note,
      45,
      SeedTexts.garden,
      tags: const ['ideas'],
      filter: PageFilter.original,
    ),
    _doc(
      'taxreturn',
      'Tax return summary',
      'tax',
      DocumentKind.letter,
      70,
      [
        Paper.letter('Revenue Office', _ago(74), 'Dear Alex Morgan,', const [
          'We have finished checking your tax return. A refund of 412.60 will '
              'be paid to your bank account within three weeks.',
          'Keep this letter with your records for six years.',
        ], 'Assessment team 4'),
      ],
      tags: const ['tax'],
    ),
    _doc(
      'dentist',
      'Dentist letter',
      'health',
      DocumentKind.letter,
      18,
      [
        Paper.letter('Smile Practice', _ago(20), 'Dear Alex Morgan,', const [
          'Your check-up showed healthy teeth. Please book the next visit in '
              'six months.',
          'Bring your insurance card, since the number has changed.',
        ], 'Dr. Petra Lind'),
      ],
      tags: const ['insurance'],
    ),
    _doc(
      'salary',
      'Salary statement',
      'work',
      DocumentKind.letter,
      21,
      [
        Paper.letter('Foxglove Labs', _ago(22), 'Dear Alex Morgan,', const [
          'Your salary changes from the first of next month. The details are '
              'on the second page of your contract.',
        ], 'People team'),
      ],
      tags: const ['private'],
      isLocked: true,
    ),
    _doc(
      'will',
      'Letter to my sister',
      'home',
      DocumentKind.letter,
      130,
      [
        Paper.letter('Alex Morgan', _ago(131), 'Dear Robin,', const [
          'The spare keys are with Ines at number 29. The plants need water '
              'on Sundays.',
        ], 'Alex'),
      ],
      tags: const ['private'],
      isLocked: true,
    ),
    _doc('menu', 'Old takeaway menu', 'kitchen', DocumentKind.note, 60, [
      Paper.note('Takeaway menu', const ['Noodles 8.50', 'Soup 5.00']),
    ], deletedDaysAgo: 27),
    _doc(
      'parking',
      'Parking ticket',
      'travel',
      DocumentKind.receipt,
      16,
      [
        Paper.receipt('Harbor Yard', 'Bay A5', _ago(16), const [
          ('Two hours', 800),
        ]),
      ],
      amount: 800,
      deletedDaysAgo: 6,
    ),
  ];
}

final MockSeed mockSeed = {
  'folders': _folders.map(folderToJson).toList(),
  'documents': _documents().map(documentToJson).toList(),
  'signatures': [signatureToJson(_signature)],
};
