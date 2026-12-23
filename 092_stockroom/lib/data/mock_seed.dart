import 'package:stockroom/core/core.dart';

import 'seed_counts.dart';
import 'seed_orders.dart';
import 'seed_products.dart';

/// Timestamp [days] ago (negative for the future).
String seedDate(num days) => DateTime.now()
    .subtract(Duration(minutes: (days * 24 * 60).round()))
    .toIso8601String();

/// Product name by id.
String seedName(String id) =>
    seedProducts.firstWhere((p) => p['id'] == id)['name'] as String;

final MockSeed mockSeed = {
  'locations': [
    {'id': 'l1', 'name': 'Main warehouse', 'kind': 'warehouse'},
    {'id': 'l2', 'name': 'Trade counter', 'kind': 'shop'},
    {'id': 'l3', 'name': 'Service van 2', 'kind': 'vehicle'},
  ],
  'products': seedProducts,
  'movements': seedMovements,
  'suppliers': seedSuppliers,
  'orders': seedOrders,
  'counts': seedCounts,
  'audit': seedAudit,
};
