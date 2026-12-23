import 'dart:math' as math;

import 'package:clinicly/core/core.dart';

/// Midnight [offset] days from today, plus [minutes].
DateTime seedDay(int offset, [int minutes = 0]) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day + offset, 0, minutes);
}

const _clinics = [
  (
    'fernhill',
    'Fernhill Practice',
    '12 Orchard Lane, Fernhill',
    'Step-free entrance on the garden side. Bus 14 stops outside.',
  ),
  (
    'northgate',
    'Northgate Medical Centre',
    '80 Northgate Avenue',
    'Lift to all floors. Two hours of free parking behind the building.',
  ),
  (
    'lumen',
    'Lumen Skin Clinic',
    '5 Glasshouse Yard',
    'First floor, lift by reception. Street parking until 18:00.',
  ),
  (
    'oaks',
    'Little Oaks Clinic',
    '27 Acorn Road, Fernhill',
    'Buggy parking and a play corner on the ground floor.',
  ),
  (
    'brightwater',
    'Brightwater Dental',
    '3 Quay Street, Old Harbour',
    'Ring the bell at the blue door. Bike racks across the street.',
  ),
  (
    'riverside',
    'Riverside Health',
    '41 Mill Road, Riverside',
    'Tram 3 to Mill Road, then two minutes on foot.',
  ),
];

final List<Json> seedClinics = [
  for (final (i, (id, name, address, access)) in _clinics.indexed)
    {
      'id': id,
      'name': name,
      'address': address,
      'phone': '555 02${10 + i * 7}',
      'access': access,
    },
];

enum _Hours { everyDay, weekdays, early, threeDays }

typedef _Row = ({
  String name,
  String specialty,
  String clinic,
  double rating,
  int reviews,
  int years,
  int fee,
  _Hours hours,
  String languages,
  String plans,
  bool video,
  String bio,
});

_Row _row(
  String name,
  String specialty,
  String clinic,
  double rating,
  int reviews,
  int years,
  int fee,
  _Hours hours,
  String languages,
  String plans,
  String bio, {
  bool video = false,
}) => (
  name: name,
  specialty: specialty,
  clinic: clinic,
  rating: rating,
  reviews: reviews,
  years: years,
  fee: fee,
  hours: hours,
  languages: languages,
  plans: plans,
  video: video,
  bio: bio,
);

final _doctors = [
  _row(
    'Amara Lindqvist',
    'general',
    'fernhill',
    4.9,
    214,
    14,
    60,
    _Hours.everyDay,
    'English,Swedish',
    'evergreen,bluepeak,unity',
    'Family doctor who takes time to listen and explains the plan in plain words.',
    video: true,
  ),
  _row(
    'Tomas Okafor',
    'cardiology',
    'northgate',
    4.8,
    167,
    21,
    140,
    _Hours.weekdays,
    'English,French',
    'bluepeak',
    'Heart specialist with a focus on blood pressure and rhythm. Runs a walking group on Saturdays.',
  ),
  _row(
    'Priya Valcourt',
    'dermatology',
    'lumen',
    4.7,
    98,
    9,
    95,
    _Hours.weekdays,
    'English,Hindi',
    'bluepeak,unity',
    'Treats eczema, acne and moles. Sends photos and notes after every visit.',
    video: true,
  ),
  _row(
    'Jonas Merriweather',
    'pediatrics',
    'oaks',
    4.9,
    301,
    12,
    75,
    _Hours.early,
    'English',
    'evergreen,bluepeak,unity',
    'Children leave with a sticker and parents with a written plan.',
    video: true,
  ),
  _row(
    'Selin Arcadia',
    'dentistry',
    'brightwater',
    4.6,
    122,
    8,
    80,
    _Hours.weekdays,
    'English,Turkish',
    'unity',
    'Gentle with nervous patients. Always says what comes next before it happens.',
  ),
  _row(
    'Rafael Winterbourne',
    'neurology',
    'northgate',
    4.8,
    76,
    25,
    180,
    _Hours.threeDays,
    'English,Spanish',
    'bluepeak',
    'Headache and sleep specialist who asks for a diary and really reads it.',
    video: true,
  ),
  _row(
    'Hana Castellane',
    'general',
    'riverside',
    4.5,
    88,
    6,
    50,
    _Hours.early,
    'English,Italian',
    'evergreen',
    'Early appointments for people who work. Keeps to time.',
    video: true,
  ),
  _row(
    'Mateo Harrowgate',
    'cardiology',
    'riverside',
    4.6,
    91,
    16,
    120,
    _Hours.threeDays,
    'English,Spanish',
    'evergreen,bluepeak',
    'Works with patients on changes that last. Explains every reading.',
  ),
  _row(
    'Ingrid Solano',
    'pediatrics',
    'fernhill',
    4.7,
    143,
    10,
    70,
    _Hours.weekdays,
    'English,Spanish',
    'evergreen,unity',
    'Newborns, allergies and school-age worries. Calm in every situation.',
  ),
  _row(
    'Kwame Ashdown',
    'dentistry',
    'brightwater',
    4.9,
    188,
    18,
    90,
    _Hours.weekdays,
    'English',
    'bluepeak,unity',
    'Known for painless fillings and honest advice on what can wait.',
  ),
  _row(
    'Noor Bellweather',
    'dermatology',
    'lumen',
    4.8,
    134,
    13,
    110,
    _Hours.threeDays,
    'English,Arabic',
    'evergreen,bluepeak',
    'Skin checks and minor surgery in the same visit when possible.',
  ),
  _row(
    'Elio Granger',
    'neurology',
    'northgate',
    4.4,
    41,
    7,
    130,
    _Hours.weekdays,
    'English,Italian',
    'unity',
    'Dizziness, nerve pain and second opinions.',
    video: true,
  ),
  _row(
    'Beatrix Holloway',
    'general',
    'northgate',
    4.7,
    156,
    19,
    65,
    _Hours.weekdays,
    'English,German',
    'evergreen,bluepeak',
    'Long-term conditions and travel health. Coordinates with your specialists.',
  ),
  _row(
    'Idris Fairweather',
    'dentistry',
    'riverside',
    4.5,
    63,
    5,
    70,
    _Hours.early,
    'English,Arabic',
    'evergreen',
    'Check-ups from seven in the morning, cleaning included.',
  ),
];

List<Json> _hours(_Hours hours) => [
  for (final day in switch (hours) {
    _Hours.everyDay => const [1, 2, 3, 4, 5, 6, 7],
    _Hours.threeDays => const [1, 3, 5],
    _ => const [1, 2, 3, 4, 5],
  })
    for (final (from, to) in switch (hours) {
      _Hours.early => const [(420, 720), (750, 870)],
      _Hours.threeDays => const [(600, 780), (840, 1080)],
      _ => const [(540, 720), (780, 1020)],
    })
      {'weekday': day, 'from': from, 'to': to},
];

final List<Json> seedDoctors = [
  for (final (i, doctor) in _doctors.indexed)
    {
      'id': 'doc$i',
      'name': 'Dr. ${doctor.name}',
      'specialty': doctor.specialty,
      'clinicId': doctor.clinic,
      'rating': doctor.rating,
      'reviewCount': doctor.reviews,
      'years': doctor.years,
      'fee': doctor.fee,
      'bio': doctor.bio,
      'hours': _hours(doctor.hours),
      'languages': doctor.languages.split(','),
      'plans': doctor.plans.split(','),
      'offersVideo': doctor.video,
      'isSaved': i == 0 || i == 4 || i == 3,
    },
];

/// Other patients' bookings: dense this week, lighter later on.
final List<Json> seedBusy = [
  for (final (i, doctor) in seedDoctors.indexed)
    for (var offset = 0; offset <= 21; offset++) ..._busyDay(i, doctor, offset),
];

List<Json> _busyDay(int doctor, Json record, int offset) {
  final random = math.Random(doctor * 131 + offset);
  final share = offset < 5 ? 0.6 : 0.4;
  return [
    for (final block in (record['hours'] as List<dynamic>).cast<Json>())
      if (block['weekday'] == seedDay(offset).weekday)
        for (
          var minute = block['from'] as int;
          minute < (block['to'] as int);
          minute += 30
        )
          if (random.nextDouble() < share)
            {
              'id': 'busy-$doctor-$offset-$minute',
              'doctorId': record['id'],
              'start': seedDay(offset, minute).toIso8601String(),
              'minutes': 30,
            },
  ];
}

const _reviews = [
  (
    0,
    'Marta K.',
    5,
    'Never felt rushed. She called the next day to check on me.',
  ),
  (0, 'Devon P.', 5, 'Clear advice and on time.'),
  (0, 'Lucia R.', 4, 'Excellent doctor, small waiting room.'),
  (1, 'Harold B.', 5, 'Explained the scan picture by picture.'),
  (1, 'Yuki T.', 4, 'Thorough. Bring your list of medicines.'),
  (2, 'Owen S.', 5, 'Skin is clear for the first time in years.'),
  (2, 'Nadia F.', 4, 'Quick video visit, prescription ready in an hour.'),
  (3, 'Chloe W.', 5, 'My son asks when we can go back.'),
  (3, 'Peter A.', 5, 'Patient and funny. Great with needles.'),
  (4, 'Rosa M.', 5, 'I was terrified, she was wonderful.'),
  (4, 'Ivan D.', 4, 'Good work, slightly behind schedule.'),
  (5, 'Helena J.', 5, 'Finally someone took my migraines seriously.'),
  (6, 'Sam O.', 4, 'In and out before work.'),
  (7, 'Greta L.', 5, 'Kind and very precise.'),
  (8, 'Amir N.', 5, 'Handled a tough night with our baby calmly.'),
  (9, 'Joan C.', 5, 'Did not feel a thing.'),
  (10, 'Theo V.', 5, 'Mole removed in the same visit.'),
  (11, 'Lina G.', 4, 'Helpful second opinion.'),
  (12, 'Boris E.', 5, 'Keeps all my specialists talking to each other.'),
  (13, 'Ana Z.', 4, 'Seven in the morning and still cheerful.'),
  (0, 'Tomas H.', 5, 'Reads your notes before you walk in.'),
  (0, 'Imani W.', 5, 'Took my tiredness seriously and found the cause.'),
  (0, 'Colin F.', 3, 'Good doctor, but I waited forty minutes.'),
];

final List<Json> seedReviews = [
  for (final (i, (doctor, author, rating, text)) in _reviews.indexed)
    {
      'id': 'review$i',
      'doctorId': 'doc$doctor',
      'author': author,
      'rating': rating,
      'text': text,
      'at': seedDay(-6 - i * 9, 1000).toIso8601String(),
    },
];
