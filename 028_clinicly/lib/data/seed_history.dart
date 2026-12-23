import 'package:clinicly/core/core.dart';

import 'seed_directory.dart';

final List<Json> seedPatients = [
  {
    'id': 'me',
    'name': 'Me',
    'relation': 'Myself',
    'birthDate': '1989-04-12T00:00:00.000',
    'plan': 'bluepeak',
    'memberId': 'BP-4471-902',
    'allergies': 'Penicillin',
    'conditions': 'High blood pressure',
  },
  {
    'id': 'nora',
    'name': 'Nora',
    'relation': 'Daughter',
    'birthDate': '2018-09-03T00:00:00.000',
    'plan': 'unity',
    'memberId': 'UF-1180-334',
    'allergies': 'Peanuts',
    'conditions': '',
  },
  {
    'id': 'walter',
    'name': 'Walter',
    'relation': 'Father',
    'birthDate': '1954-01-27T00:00:00.000',
    'plan': 'evergreen',
    'memberId': 'EG-7765-018',
    'allergies': '',
    'conditions': 'Type 2 diabetes, knee replacement in 2021',
  },
];

/// First weekday at least [from] days ahead.
int _weekday(int from) {
  var offset = from;
  while (seedDay(offset).weekday > DateTime.friday) {
    offset++;
  }
  return offset;
}

final List<Json> seedAppointments = [
  _visit(1, 0, 'me', 1, 600, 'Annual check-up'),
  _visit(2, 4, 'me', _weekday(8), 870, 'Cleaning', wantsEarlier: true),
  _visit(
    3,
    3,
    'nora',
    _weekday(5),
    480,
    'School vaccination',
    type: 'followUp',
  ),
  _visit(
    4,
    12,
    'walter',
    _weekday(13),
    630,
    'Diabetes review',
    type: 'extended',
  ),
  _visit(5, 2, 'me', -6, 660, 'Itchy patch on the elbow'),
  _visit(6, 1, 'me', -20, 570, 'Blood pressure follow-up'),
  _visit(7, 3, 'nora', -33, 510, 'Ear pain', mode: 'video'),
  _visit(8, 0, 'me', -47, 900, 'Tired for several weeks'),
  _visit(9, 4, 'me', -96, 840, 'Sensitive tooth'),
  _visit(10, 12, 'walter', -58, 600, 'Diabetes review', type: 'extended'),
  _visit(11, 5, 'me', -120, 660, 'Headaches', cancelled: true),
  _visit(12, 0, 'me', -182, 570, 'Travel vaccination', type: 'followUp'),
];

Json _visit(
  int n,
  int doctor,
  String patient,
  int offset,
  int minutes,
  String reason, {
  String type = 'consultation',
  String mode = 'clinic',
  bool cancelled = false,
  bool wantsEarlier = false,
}) => {
  'id': 'visit$n',
  'doctorId': 'doc$doctor',
  'patientId': patient,
  'start': seedDay(offset, minutes).toIso8601String(),
  'type': type,
  'mode': mode,
  'reason': reason,
  'isCancelled': cancelled,
  'wantsEarlier': wantsEarlier,
};

final List<Json> seedBills = [
  _bill(1, 5, 'Consultation, Dr. Valcourt', 95, 76, 5),
  _bill(2, 6, 'Consultation, Dr. Okafor', 140, 112, 19, paid: true),
  _bill(3, 7, 'Video consultation, Dr. Merriweather', 75, 52.5, 32),
  _bill(4, 8, 'Consultation, Dr. Lindqvist', 60, 48, 46, paid: true),
  _bill(5, 10, 'Extended visit, Dr. Holloway', 110.5, 66.3, 57, paid: true),
  _bill(6, 9, 'Consultation, Dr. Arcadia', 80, 0, 95, paid: true),
  _bill(7, 11, 'Late cancellation, Dr. Winterbourne', 90, 0, 120, paid: true),
];

Json _bill(
  int n,
  int visit,
  String title,
  double total,
  double covered,
  int daysAgo, {
  bool paid = false,
}) => {
  'id': 'bill$n',
  'appointmentId': 'visit$visit',
  'title': title,
  'total': total,
  'covered': covered,
  'issuedAt': seedDay(-daysAgo, 1000).toIso8601String(),
  'paidAt': paid ? seedDay(-daysAgo + 4, 1130).toIso8601String() : null,
  'method': paid ? 'Card ending 4417' : null,
};

final List<Json> seedRecords = [
  _record(
    1,
    'summary',
    'Contact dermatitis',
    5,
    2,
    'me',
    6,
    'Red, dry patch on the left elbow, most likely a reaction to a new detergent. '
        'Use the cream as written on the prescription and avoid the detergent. '
        'Come back if it spreads or is still there in four weeks.',
  ),
  _record(
    2,
    'prescription',
    'Dermacalm cream',
    5,
    2,
    'me',
    6,
    'Issued electronically to Greenleaf Pharmacy, valid for 90 days.',
    lines: [('Dermacalm 0.1% cream', '30 g', 'As directed by Dr. Valcourt')],
  ),
  _record(
    3,
    'lab',
    'Cholesterol and kidney panel',
    6,
    1,
    'me',
    17,
    'Reviewed by Dr. Okafor: no action needed, repeat in six months.',
    lines: [
      ('Total cholesterol', '4.8 mmol/L', 'Lab range up to 5.0'),
      ('HDL', '1.4 mmol/L', 'Lab range above 1.0'),
      ('LDL', '2.9 mmol/L', 'Lab range up to 3.0'),
      ('Creatinine', '78 umol/L', 'Lab range 60 to 110'),
      ('Potassium', '4.3 mmol/L', 'Lab range 3.5 to 5.1'),
    ],
  ),
  _record(
    4,
    'summary',
    'Blood pressure review',
    6,
    1,
    'me',
    20,
    'Home readings look steady. No change to treatment. '
        'Keep the diary and book a follow-up in six months.',
  ),
  _record(
    5,
    'summary',
    'Middle ear infection',
    7,
    3,
    'nora',
    33,
    'Mild infection on the right side, no fever. '
        'Rest and fluids; message the clinic if pain returns.',
  ),
  _record(
    6,
    'referral',
    'Referral to a sleep specialist',
    8,
    0,
    'me',
    47,
    'Tiredness for several weeks with normal blood results. '
        'Please assess sleep quality.',
    referTo: 'neurology',
  ),
  _record(
    7,
    'lab',
    'Full blood count',
    8,
    0,
    'me',
    45,
    'All values inside the ranges given by the laboratory.',
    lines: [
      ('Haemoglobin', '139 g/L', 'Lab range 120 to 160'),
      ('White cells', '6.1 x10^9/L', 'Lab range 4.0 to 11.0'),
      ('Platelets', '248 x10^9/L', 'Lab range 150 to 400'),
      ('Ferritin', '54 ug/L', 'Lab range 15 to 200'),
    ],
  ),
  _record(
    8,
    'summary',
    'Diabetes review',
    10,
    12,
    'walter',
    58,
    'Feet and eyes checked. Next extended review in ten weeks.',
  ),
  _record(
    9,
    'summary',
    'Sensitive upper molar',
    9,
    4,
    'me',
    96,
    'No decay on the X-ray. Sensitivity comes from a receding gum line.',
  ),
];

Json _record(
  int n,
  String kind,
  String title,
  int visit,
  int doctor,
  String patient,
  int daysAgo,
  String body, {
  List<(String, String, String)> lines = const [],
  String? referTo,
}) => {
  'id': 'record$n',
  'kind': kind,
  'title': title,
  'patientId': patient,
  'doctorId': 'doc$doctor',
  'appointmentId': 'visit$visit',
  'at': seedDay(-daysAgo, 1050).toIso8601String(),
  'body': body,
  'lines': [
    for (final (label, value, note) in lines)
      {'label': label, 'value': value, 'note': note},
  ],
  'referTo': referTo,
};

final List<Json> seedMessages = [
  _message(1, 2, -5, 640, true, 'Can I swim while using the cream?'),
  _message(
    2,
    2,
    -5,
    905,
    false,
    'Yes, just put it on after swimming rather than before.',
  ),
  _message(3, 2, -1, 1012, false, 'How is the elbow doing now?', read: false),
  _message(4, 1, -16, 700, false, 'Your lab results are in your records.'),
  _message(5, 1, -16, 760, true, 'Thank you. Same time in six months?'),
  _message(6, 1, -15, 545, false, 'That is right. Bring the diary along.'),
  _message(7, 3, -32, 530, true, 'Nora slept well and has no more pain.'),
  _message(8, 3, -32, 610, false, 'Great news. No need to come in.'),
  _message(
    9,
    0,
    -1,
    870,
    false,
    'See you tomorrow. Please check in online to save time.',
    read: false,
  ),
];

Json _message(
  int n,
  int doctor,
  int offset,
  int minutes,
  bool mine,
  String text, {
  bool read = true,
}) => {
  'id': 'message$n',
  'doctorId': 'doc$doctor',
  'text': text,
  'at': seedDay(offset, minutes).toIso8601String(),
  'isMine': mine,
  'isRead': read,
};
