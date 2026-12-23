import 'package:posly/core/core.dart';

import 'seed_menu.dart';
import 'seed_sales.dart';

/// Timestamp [days] ago.
String seedAgo(num days) => DateTime.now()
    .subtract(Duration(minutes: (days * 24 * 60).round()))
    .toIso8601String();

Json _audit(num days, String area, String actor, String summary) => {
  'id': 'h$days',
  'area': area,
  'actor': actor,
  'summary': summary,
  'at': seedAgo(days),
};

/// Matches the refunded sale of the seed.
Json _refundAudit() {
  final sale = seedSales().firstWhere(
    (s) => (s['refunds'] as List<Json>).isNotEmpty,
  );
  final refund = (sale['refunds'] as List<Json>).first;
  final amount = ((refund['cents'] as int) / 100).toStringAsFixed(2);
  return {
    'id': 'h-refund',
    'area': 'Sales',
    'actor': refund['staff'],
    'summary': 'Refunded \$$amount on sale ${sale['number']}: wrong order',
    'at': refund['at'],
  };
}

final MockSeed mockSeed = {
  'items': seedItems,
  'option_groups': seedGroups,
  'customers': seedCustomers,
  'sales': seedSales(),
  'shifts': seedShifts(),
  'open_tickets': seedOpenTickets(),
  'audit': [
    _audit(0.1, 'Drawer', 'Alex Morgan', r'Opened the drawer with $150.00'),
    _audit(0.6, 'Drawer', 'Jonas Wirth', r'Closed the drawer, $3.50 short'),
    _refundAudit(),
    _audit(2, 'Items', 'Alex Morgan', 'Restocked Butter croissant to 24'),
    _audit(3, 'Items', 'Alex Morgan', r'Changed Iced latte to $4.50'),
    _audit(4, 'Drawer', 'Jonas Wirth', r'Took out $40.00: milk delivery'),
    _audit(6, 'Items', 'Alex Morgan', 'Added Halloumi wrap'),
    _audit(8, 'Settings', 'Alex Morgan', 'Set the tax rate to 8%'),
    _audit(
      9,
      'Tickets',
      'Mira Solis',
      r'Discarded the open ticket Table 2, $6.70',
    ),
  ],
};
