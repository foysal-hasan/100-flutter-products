import 'paper.dart';

/// Contents of the sample documents.
abstract final class SeedTexts {
  /// Id, title, folder, days ago, shop, street, items, tags and days until the
  /// warranty ends.
  static const receipts = [
    (
      'dishwasher',
      'Dishwasher receipt',
      'kitchen',
      1,
      'Hearth Appliances',
      '4 Foundry Lane',
      [
        ('Dishwasher S45', 48900),
        ('Delivery', 2500),
        ('Old unit pickup', 1500),
      ],
      ['warranty', 'kitchen'],
      729,
    ),
    (
      'chair',
      'Office chair receipt',
      'tax',
      15,
      'Upright Furniture',
      '61 Mill Road',
      [('Office chair', 23900), ('Assembly', 1900)],
      ['expense', 'warranty'],
      350,
    ),
    (
      'hotel',
      'Hotel receipt',
      'travel',
      24,
      'Hotel Lindenhof',
      '2 Station Square',
      [('Two nights', 21800), ('Breakfast x2', 3000), ('City tax', 640)],
      ['expense', 'travel'],
      null,
    ),
    (
      'train',
      'Train tickets',
      'tax',
      26,
      'Overland Rail',
      'Platform office',
      [('Return ticket', 7450), ('Seat reservation', 900)],
      ['expense', 'travel'],
      null,
    ),
    (
      'kettle',
      'Kettle receipt',
      'kitchen',
      47,
      'Hearth Appliances',
      '4 Foundry Lane',
      [('Kettle, 1.7 l', 4590)],
      ['warranty', 'kitchen'],
      9,
    ),
    (
      'pharmacy',
      'Pharmacy receipt',
      'health',
      52,
      'Greenleaf Pharmacy',
      '33 Hazel Street',
      [('Hay fever tablets', 1180), ('Plasters', 420), ('Sun cream', 1650)],
      ['health'],
      null,
    ),
    (
      'monitor',
      'Monitor receipt',
      'work',
      83,
      'Portside Tech',
      'Unit 6, Dockside Park',
      [('27 inch monitor', 32900), ('Cable', 1290)],
      ['expense', 'warranty'],
      640,
    ),
    (
      'paint',
      'Paint and brushes',
      'home',
      112,
      'Colour Barn',
      '90 Orchard Lane',
      [('Wall paint, 10 l', 6490), ('Brush set', 1520), ('Tape', 380)],
      ['home'],
      null,
    ),
    (
      'boots',
      'Hiking boots',
      'travel',
      140,
      'Summit Supply',
      '7 Gallery Row',
      [('Hiking boots', 15900)],
      ['travel'],
      null,
    ),
  ];

  static List<List<String>> lease(DateTime date) {
    const parties = ['Juniper Homes', 'Alex Morgan, tenant'];
    return [
      Paper.agreement('Lease agreement', parties, date, const [
        'The landlord lets the apartment at 27 Juniper Lane, second floor.',
        'The rent is 1,240.00 a month, due on the first working day.',
        'The deposit equals two monthly rents and is held separately.',
        'Pets need written permission, which is not refused without reason.',
      ]),
      Paper.agreement('Lease agreement', parties, date, const [
        'Either side can end the lease with two months of notice.',
        'Small repairs up to 80.00 are paid by the tenant.',
        'The keys handed over are two front door keys and one cellar key.',
        'Changes to this lease are only valid in writing.',
      ], page: 2),
    ];
  }

  static List<List<String>> consulting(DateTime date) {
    const parties = ['Foxglove Labs', 'Alex Morgan'];
    return [
      Paper.agreement('Consulting agreement', parties, date, const [
        'The consultant designs the customer portal described in annex A.',
        'Work starts within ten days and takes about six weeks.',
        'The fee is 640.00 a day, invoiced at the end of each month.',
        'Both parties keep confidential information to themselves.',
      ]),
      Paper.agreement('Consulting agreement', parties, date, const [
        'Results belong to the client once the invoice is paid.',
        'The consultant may show the finished work in a portfolio.',
        'Either party can end this agreement with 14 days of notice.',
      ], page: 2),
      Paper.note('Annex A', const [
        'Sign-in and account pages',
        'Order history with filters',
        'Support inbox',
        'Component library for the team',
      ]),
    ];
  }

  static final workshop = [
    Paper.note('Workshop, day one', const [
      'What slows people down?',
      'Too many steps before the first result',
      'Search hides behind a menu',
      'Sketch: one box, everything below it',
      'Ask Priya about the old survey',
    ]),
    Paper.note('Workshop, day two', const [
      'Vote: idea 3 wins with nine dots',
      'Test with five people next week',
      'Paper first, no pixels yet',
      'Owner: Leonie. Deadline: end of month',
    ]),
  ];

  static final garden = [
    Paper.note('Garden plan', const [
      'Tomatoes along the south wall',
      'Beans behind them, they climb',
      'Mint only in a pot',
      'Rain barrel next to the shed',
      'Order seeds before March',
    ]),
  ];
}
