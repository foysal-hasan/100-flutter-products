import 'package:petpals/core/core.dart';

import 'mock_seed.dart';

Json _task(
  String id,
  String pet,
  String type,
  String title,
  int due,
  int every,
) => {
  'id': id,
  'petId': pet,
  'type': type,
  'title': title,
  'due': dayAt(due),
  'everyDays': every,
};

final List<Json> seedTasks = [
  _task('k1', 'm2', 'medicine', 'Worming tablet', -3, 90),
  _task('k2', 'm1', 'medicine', 'Flea and tick tablet', 0, 30),
  _task('k3', 'm1', 'vaccine', 'Rabies booster', 5, 365),
  _task('k4', 'm1', 'grooming', 'Brush out the winter coat', 3, 7),
  _task('k5', 'm1', 'food', 'Order dry food, 12 kg', 9, 45),
  _task('k6', 'm2', 'grooming', 'Trim nails', 11, 28),
  _task('k7', 'm2', 'vaccine', 'Core vaccine', 165, 365),
  _task('k8', 'm1', 'checkup', 'Yearly check-up', 245, 365),
];

Json _record(
  String id,
  String pet,
  String type,
  String title,
  int daysAgo,
  num cost, {
  int? valid,
  String note = '',
}) => {
  'id': id,
  'petId': pet,
  'type': type,
  'title': title,
  'date': dayAt(-daysAgo),
  'cost': cost,
  'validUntil': valid == null ? null : dayAt(valid),
  'note': note,
};

final List<Json> seedRecords = [
  _record('v1', 'm1', 'medicine', 'Flea and tick tablet', 30, 18.5),
  _record('v2', 'm1', 'food', 'Dry food, 12 kg', 36, 64.9),
  _record('v3', 'm2', 'food', 'Wet food, 48 pouches', 21, 38.4),
  _record('v4', 'm1', 'grooming', 'Nail trim and wash', 52, 45),
  _record(
    'v5',
    'm2',
    'checkup',
    'Dental cleaning',
    90,
    210,
    note: 'One small tooth removed. Soft food for a week.',
  ),
  _record('v6', 'm2', 'medicine', 'Worming tablet', 93, 9.9),
  _record(
    'v7',
    'm1',
    'checkup',
    'Yearly check-up',
    120,
    78,
    note: 'All clear. Watch the weight a little.',
  ),
  _record('v8', 'm1', 'food', 'Dry food, 12 kg', 82, 62.5),
  _record('v9', 'm2', 'vaccine', 'Core vaccine', 200, 52, valid: 165),
  _record('v10', 'm1', 'vaccine', 'Rabies booster', 360, 48, valid: 5),
  _record('v11', 'm1', 'vaccine', 'Core vaccine', 150, 55, valid: 215),
  _record('v12', 'm1', 'other', 'New harness', 66, 34),
  _record('v13', 'm2', 'food', 'Wet food, 48 pouches', 70, 37.8),
];

Json _weight(String id, String pet, int daysAgo, double kilos) => {
  'id': id,
  'petId': pet,
  'kilos': kilos,
  'date': dayAt(-daysAgo),
};

final List<Json> seedWeights = [
  _weight('w1', 'm1', 210, 11.9),
  _weight('w2', 'm1', 170, 12.0),
  _weight('w3', 'm1', 120, 12.3),
  _weight('w4', 'm1', 80, 12.4),
  _weight('w5', 'm1', 42, 12.6),
  _weight('w6', 'm1', 6, 13.1),
  _weight('w7', 'm2', 200, 4.0),
  _weight('w8', 'm2', 90, 4.1),
  _weight('w9', 'm2', 20, 4.2),
];
