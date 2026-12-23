import 'dart:math' as math;

import 'package:medimate/core/core.dart';

import 'seed_medications.dart';

/// Days of dose history in the demo data.
const _history = 45;

final MockSeed mockSeed = {
  'people': [
    {'id': 'me', 'name': 'Me', 'relation': 'Myself', 'color': 0xFF0891B2},
    {
      'id': 'george',
      'name': 'George',
      'relation': 'Father',
      'color': 0xFF7C5CD6,
    },
    {'id': 'mia', 'name': 'Mia', 'relation': 'Daughter', 'color': 0xFFDB5A8B},
  ],
  'medications': seedMedications,
  'doses': [
    for (final (i, med) in seedMedications.indexed)
      if (med['repeat'] != 'asNeeded')
        for (var ago = 1; ago <= _history; ago++)
          if (_occurs(med, ago))
            for (final minutes in med['times'] as List<int>)
              if (_outcome(ago, i, minutes) case final outcome when outcome > 0)
                _dose(med, ago, minutes, outcome),
    _asNeeded('painrelief', 0, 1, 1250, 'Headache after a long drive'),
    _asNeeded('painrelief', 1, 6, 1130, ''),
    _asNeeded('painrelief', 2, 13, 960, 'Sore back'),
    _asNeeded('painrelief', 3, 13, 1310, ''),
    _asNeeded('inhaler', 4, 4, 1015, 'Before football'),
    _asNeeded('inhaler', 5, 11, 1005, 'Before football'),
  ],
  'refills': [
    _refill(1, 'cardivex', 18, 30, 12.4),
    _refill(2, 'cardivex', 46, 30, 12.4),
    _refill(3, 'glucoran', 26, 60, 9.9),
    _refill(4, 'omelia', 24, 28, 14.5),
    _refill(5, 'vitamind', 40, 90, 11),
    _refill(6, 'lipanor', 12, 30, 8.75),
    _refill(7, 'amlodex', 20, 28, 10.2),
    _refill(8, 'painrelief', 33, 24, 4.2),
  ],
  'contacts': [
    {
      'id': 'rao',
      'kind': 'doctor',
      'name': 'Dr. Anika Rao',
      'specialty': 'General practice',
      'phone': '555 0142',
      'address': '18 Willow Street, Millbrook',
    },
    {
      'id': 'lind',
      'kind': 'doctor',
      'name': 'Dr. Erik Lindqvist',
      'specialty': 'Cardiology',
      'phone': '555 0178',
      'address': 'Harbour Clinic, 2nd floor',
    },
    {
      'id': 'bello',
      'kind': 'doctor',
      'name': 'Dr. Zuri Bello',
      'specialty': 'Paediatrics',
      'phone': '555 0119',
      'address': '7 Fern Road, Millbrook',
    },
    {
      'id': 'greenleaf',
      'kind': 'pharmacy',
      'name': 'Greenleaf Pharmacy',
      'specialty': 'Open until 21:00',
      'phone': '555 0106',
      'address': '3 Market Square, Millbrook',
    },
  ],
  'visits': [
    _visit(1, 'me', 'lind', 2, 10, 30, 'Cardiology check-up', '''
Bring the home blood pressure readings.
Ask whether the evening tablet can move to the morning.'''),
    _visit(2, 'mia', 'bello', 9, 15, 15, 'Asthma review', ''),
    _visit(3, 'george', 'rao', 16, 9, 0, 'Medication review', ''),
    _visit(
      4,
      'me',
      'rao',
      -31,
      8,
      45,
      'Annual check',
      'Blood test repeated in six months.',
    ),
    _visit(5, 'george', 'lind', -52, 11, 0, 'Follow-up', ''),
  ],
  'measurements': [
    for (var i = 0; i < 14; i++)
      _measure(
        'bp$i',
        'me',
        'bloodPressure',
        1 + i * 3,
        124 + (6 * math.sin(i * 1.3)).round() + i ~/ 2,
        second: 79 + (4 * math.cos(i * 1.1)).round() + i ~/ 4,
      ),
    for (var i = 0; i < 12; i++)
      _measure(
        'gl$i',
        'me',
        'glucose',
        1 + i * 2,
        5.8 + ((math.sin(i * 0.9) * 8).round() + i) / 10,
        note: i.isEven ? 'Before breakfast' : '',
      ),
    for (var i = 0; i < 9; i++)
      _measure('we$i', 'me', 'weight', i * 5 + 2, 74.2 + i * 0.3),
    for (var i = 0; i < 8; i++)
      _measure(
        'hr$i',
        'me',
        'heartRate',
        i * 4 + 1,
        66 + (5 * math.sin(i * 2)).round(),
      ),
    for (var i = 0; i < 6; i++)
      _measure(
        'gbp$i',
        'george',
        'bloodPressure',
        2 + i * 5,
        136 + (5 * math.sin(i * 1.7)).round(),
        second: 84 + i % 3,
      ),
    _measure('mt1', 'mia', 'temperature', 15, 37.9, note: 'Evening'),
    _measure('mt2', 'mia', 'temperature', 14, 37.1),
  ],
};

bool _occurs(Json med, int ago) {
  if (seedDay(-ago).isBefore(DateTime.parse(med['startDate'] as String))) {
    return false;
  }
  return switch (med['repeat']) {
    'weekdays' => (med['weekdays'] as List<int>).contains(
      seedDay(-ago).weekday,
    ),
    'interval' => ago.isEven,
    _ => true,
  };
}

/// 0 leaves the dose unrecorded, 1 skips it, 2 takes it late, 3 on time.
int _outcome(int ago, int med, int minutes) {
  final roll = (ago * 17 + med * 29 + minutes ~/ 30 * 7) % 41;
  if (ago <= 4) return roll == 3 ? 0 : 3;
  return switch (roll) {
    0 => 0,
    1 => 1,
    2 || 3 => 2,
    _ => 3,
  };
}

Json _dose(Json med, int ago, int minutes, int outcome) => {
  'id': 'dose-${med['id']}-$ago-$minutes',
  'medicationId': med['id'],
  'day': seedDay(-ago).toIso8601String(),
  'minutes': minutes,
  'status': outcome == 1 ? 'skipped' : 'taken',
  'at': seedDay(
    -ago,
    minutes + (outcome == 2 ? 105 : (ago * 7 + minutes) % 23 - 4),
  ).toIso8601String(),
  'quantity': med['quantity'],
  'note': outcome == 1
      ? const ['Felt unwell', 'Travelling', 'Forgot to pack it'][ago % 3]
      : '',
};

Json _asNeeded(String med, int n, int ago, int minutes, String note) {
  final at = seedDay(-ago, minutes);
  return {
    'id': 'extra$n',
    'medicationId': med,
    'day': seedDay(-ago).toIso8601String(),
    'minutes': at.hour * 60 + at.minute,
    'status': 'taken',
    'at': at.toIso8601String(),
    'quantity': med == 'inhaler' ? 2 : 1,
    'note': note,
  };
}

Json _refill(int n, String med, int ago, num quantity, double cost) => {
  'id': 'refill$n',
  'medicationId': med,
  'at': seedDay(-ago, 1020).toIso8601String(),
  'quantity': quantity,
  'cost': cost,
};

Json _visit(
  int n,
  String person,
  String contact,
  int offset,
  int hour,
  int minute,
  String purpose,
  String notes,
) => {
  'id': 'visit$n',
  'personId': person,
  'contactId': contact,
  'at': seedDay(offset, hour * 60 + minute).toIso8601String(),
  'purpose': purpose,
  'notes': notes,
};

Json _measure(
  String id,
  String person,
  String kind,
  int ago,
  num value, {
  num? second,
  String note = '',
}) => {
  'id': id,
  'personId': person,
  'kind': kind,
  'value': value,
  'secondValue': second,
  'at': seedDay(-ago, 465 + ago * 3 % 40).toIso8601String(),
  'note': note,
};
