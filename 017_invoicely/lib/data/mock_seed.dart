import 'package:invoicely/core/core.dart';

import 'seed_documents.dart';
import 'seed_tables.dart';

/// A freelance designer's books: half a year of invoices, payments, estimates,
/// time and expenses, dated relative to today.
final MockSeed mockSeed = _build(DateTime.now());

MockSeed _build(DateTime now) {
  String day(int ago) =>
      DateTime(now.year, now.month, now.day - ago, 10).toIso8601String();

  Json totals(List<SeedLine> lines, {double tax = 10, double discount = 0}) => {
    'items': [
      for (final (description, quantity, rate) in lines)
        {
          'description': description,
          'quantity': quantity,
          'rate': rate,
          'taxable': true,
        },
    ],
    'taxPercent': tax,
    'discountPercent': discount,
  };

  final payments = <Json>[];

  /// [paid] lists (days ago, share of the total); the last payment settles the
  /// rest when the shares add up to one.
  Json invoice(
    int number,
    String client,
    int ago,
    List<SeedLine> lines, {
    int terms = 14,
    List<(int, double)> paid = const [],
    List<int> reminders = const [],
    bool draft = false,
    int? voided,
    double discount = 0,
    String note = '',
    String? estimate,
    String? recurring,
  }) {
    final net = lines.fold<double>(0, (sum, l) => sum + l.$2 * l.$3);
    final total = (net * (1 - discount / 100) * 1.1 * 100).round() / 100;
    for (final (i, (on, share)) in paid.indexed) {
      payments.add({
        'id': 'p$number-$i',
        'invoiceId': 'i$number',
        'amount': (total * share * 100).round() / 100,
        'date': day(on),
        'method': const ['transfer', 'transfer', 'card'][number % 3],
        'reference': 'TRX-${number * 37 % 9000 + 1000}',
      });
    }
    return {
      'id': 'i$number',
      'number': number,
      'clientId': client,
      ...totals(lines, discount: discount),
      'issued': day(ago),
      'due': day(ago - terms),
      'sentOn': draft ? null : day(ago),
      'voidedOn': voided == null ? null : day(voided),
      'reminders': [for (final on in reminders) day(on)],
      'note': note,
      'estimateId': estimate,
      'recurringId': recurring,
    };
  }

  final invoices = [
    invoice(1062, 'c4', 0, [
      ('Prototype sprint', 5, 620),
      ('Usability session', 2, 180),
    ], draft: true),
    invoice(1061, 'c8', 1, [('Festival poster series', 1, 1150)], draft: true),
    invoice(1060, 'c1', 4, [
      ('Landing page design', 24, 85),
      ('Icon set', 1, 340),
    ], note: 'Thank you for the quick feedback rounds.'),
    invoice(1059, 'c3', 7, [('Accessibility audit', 12, 95)], terms: 30),
    invoice(
      1058,
      'c6',
      11,
      [('Packaging concept', 1, 1680), ('Print-ready files', 4, 75)],
      paid: [(3, 0.5)],
    ),
    invoice(1057, 'c2', 24, [('Menu redesign', 1, 780)], reminders: [8, 2]),
    invoice(
      1056,
      'c7',
      47,
      [('Trail map illustration', 1, 940)],
      reminders: [30, 16],
    ),
    invoice(
      1055,
      'c9',
      9,
      [('Care plan, monthly', 1, 320)],
      paid: [(2, 1)],
      recurring: 'r1',
    ),
    invoice(
      1054,
      'c5',
      12,
      [('Catalogue layout', 18, 75), ('Print proofing', 3, 60)],
      paid: [(1, 1)],
    ),
    invoice(
      1053,
      'c10',
      20,
      [('Workshop facilitation', 2, 540)],
      paid: [(6, 1)],
    ),
    invoice(
      1052,
      'c1',
      33,
      [('Brand guidelines', 1, 2400)],
      paid: [(26, 0.4), (18, 0.6)],
      estimate: 'e3',
    ),
    invoice(
      1051,
      'c9',
      39,
      [('Care plan, monthly', 1, 320)],
      paid: [(31, 1)],
      recurring: 'r1',
    ),
    invoice(1050, 'c4', 48, [('Dashboard interface', 30, 90)], paid: [(37, 1)]),
    invoice(1049, 'c7', 55, [('Signage concept', 1, 620)], voided: 50),
    invoice(1048, 'c8', 62, [('Season brochure', 16, 80)], paid: [(41, 1)]),
    invoice(
      1047,
      'c3',
      70,
      [('Patient portal wireframes', 22, 95)],
      terms: 30,
      paid: [(38, 1)],
    ),
    invoice(
      1046,
      'c9',
      70,
      [('Care plan, monthly', 1, 320)],
      paid: [(61, 1)],
      recurring: 'r1',
    ),
    invoice(1045, 'c2', 98, [('Loyalty card design', 10, 75)], paid: [(80, 1)]),
    invoice(1044, 'c6', 104, [('Label refresh', 1, 890)], paid: [(92, 1)]),
    invoice(1043, 'c10', 111, [('Course handbook', 26, 70)], paid: [(97, 1)]),
    invoice(
      1042,
      'c5',
      125,
      [('Web shop theme', 28, 80)],
      paid: [(110, 1)],
      discount: 5,
    ),
    invoice(
      1041,
      'c4',
      139,
      [('Design system audit', 14, 95)],
      paid: [(127, 1)],
    ),
    invoice(1040, 'c1', 158, [('Campaign visuals', 16, 85)], paid: [(146, 1)]),
    invoice(1039, 'c8', 166, [('Ticket design', 1, 480)], paid: [(149, 1)]),
  ];

  return {
    'clients': [
      for (final (id, name, company, city, rate, terms) in seedClients)
        {
          'id': id,
          'name': name,
          'company': company,
          'email':
              '${name.split(' ').first.toLowerCase()}@${company.split(' ').first.toLowerCase()}.example',
          'phone': '555 01${int.parse(id.substring(1)) * 7 + 10}',
          'address': city,
          'hourlyRate': rate,
          'termDays': terms,
        },
    ],
    'invoices': invoices,
    'payments': payments,
    'estimates': seedEstimates(day, totals),
    'recurring': seedRecurring(day, totals, now),
    'time': [
      for (final (i, (client, task, minutes, rate, ago, invoiceId))
          in seedTime.indexed)
        {
          'id': 't$i',
          'clientId': client,
          'task': task,
          'minutes': minutes,
          'rate': rate,
          'date': day(ago),
          'billable': rate > 0,
          'invoiceId': invoiceId,
        },
    ],
    'expenses': [
      for (final (i, (vendor, category, amount, ago, client))
          in seedExpenses.indexed)
        {
          'id': 'x$i',
          'vendor': vendor,
          'category': category,
          'amount': amount,
          'date': day(ago),
          'clientId': client,
          'invoiceId': null,
        },
    ],
    'catalogue': [
      for (final (i, (name, rate, unit)) in const [
        ('Interface design', 90.0, 'hour'),
        ('Illustration', 80.0, 'hour'),
        ('Accessibility audit', 95.0, 'hour'),
        ('Prototype sprint', 620.0, 'day'),
        ('Workshop facilitation', 540.0, 'day'),
        ('Icon set', 340.0, 'set'),
        ('Print proofing', 60.0, 'hour'),
        ('Care plan, monthly', 320.0, 'month'),
      ].indexed)
        {
          'id': 'k$i',
          'name': name,
          'rate': rate,
          'unit': unit,
          'taxable': true,
        },
    ],
  };
}
