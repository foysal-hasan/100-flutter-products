import 'package:invoicely/core/core.dart';

/// Description, quantity, rate.
typedef SeedLine = (String, double, double);

List<Json> seedEstimates(
  String Function(int ago) day,
  Json Function(List<SeedLine> lines) totals,
) {
  Json estimate(
    String id,
    int number,
    String client,
    String title,
    int ago,
    String answer,
    List<SeedLine> lines, {
    int? answered,
    String? invoiceId,
  }) => {
    'id': id,
    'number': number,
    'clientId': client,
    'title': title,
    ...totals(lines),
    'issued': day(ago),
    'validUntil': day(ago - 21),
    'answer': answer,
    'answeredOn': answered == null ? null : day(answered),
    'invoiceId': invoiceId,
    'note': '',
  };

  return [
    estimate('e7', 2027, 'c3', 'Patient app, phase two', 1, 'draft', const [
      ('Research interviews', 6, 95),
      ('Interface design', 40, 95),
    ]),
    estimate('e6', 2026, 'c2', 'Autumn menu and window art', 5, 'sent', const [
      ('Menu design', 1, 820),
      ('Window illustration', 1, 460),
    ]),
    estimate(
      'e5',
      2025,
      'c10',
      'Workshop slide templates',
      9,
      'accepted',
      const [('Template system', 1, 980), ('Icon library', 1, 260)],
      answered: 2,
    ),
    estimate('e4', 2024, 'c7', 'Visitor guide', 31, 'sent', const [
      ('Editorial layout', 24, 80),
    ]),
    estimate(
      'e3',
      2023,
      'c1',
      'Brand guidelines',
      44,
      'accepted',
      const [('Brand guidelines', 1, 2400)],
      answered: 36,
      invoiceId: 'i1052',
    ),
    estimate(
      'e2',
      2022,
      'c6',
      'Product photography direction',
      52,
      'declined',
      const [('Art direction', 3, 640)],
      answered: 40,
    ),
    estimate(
      'e1',
      2021,
      'c4',
      'Dashboard interface',
      60,
      'accepted',
      const [('Dashboard interface', 30, 90)],
      answered: 51,
      invoiceId: 'i1050',
    ),
  ];
}

List<Json> seedRecurring(
  String Function(int ago) day,
  Json Function(List<SeedLine> lines) totals,
  DateTime now,
) => [
  for (final (id, title, client, name, rate, cadence, ahead, paused) in const [
    (
      'r1',
      'Website care plan',
      'c9',
      'Care plan, monthly',
      320.0,
      'monthly',
      21,
      false,
    ),
    (
      'r2',
      'Newsletter design',
      'c5',
      'Newsletter issue',
      290.0,
      'monthly',
      -1,
      false,
    ),
    (
      'r3',
      'Quarterly brand review',
      'c1',
      'Brand review day',
      680.0,
      'quarterly',
      38,
      false,
    ),
    (
      'r4',
      'Social templates',
      'c8',
      'Template pack',
      210.0,
      'monthly',
      12,
      true,
    ),
  ])
    {
      'id': id,
      'title': title,
      'clientId': client,
      ...totals([(name, 1, rate)]),
      'cadence': cadence,
      'nextOn': day(-ahead),
      'anchorDay': DateTime(now.year, now.month, now.day + ahead).day,
      'termDays': 14,
      'paused': paused,
    },
];
