import '../domain/costs.dart';
import '../domain/trip.dart';
import '../domain/vehicle.dart';

/// Vehicle, category, cents, days ago and note.
const seedExpenses = [
  ('v1', CostCategory.wash, 1400, 3, 'Inside and out'),
  ('v1', CostCategory.parking, 1850, 8, 'Airport, one day'),
  ('v1', CostCategory.toll, 640, 11, 'Bridge crossing'),
  ('v1', CostCategory.insurance, 5820, 19, 'Monthly instalment'),
  ('v1', CostCategory.parking, 900, 27, ''),
  ('v1', CostCategory.insurance, 5820, 49, 'Monthly instalment'),
  ('v1', CostCategory.tyres, 31600, 66, 'Two all-season tyres'),
  ('v1', CostCategory.insurance, 5820, 79, 'Monthly instalment'),
  ('v1', CostCategory.tax, 14800, 96, 'Yearly road tax'),
  ('v1', CostCategory.wash, 1400, 118, ''),
  ('v1', CostCategory.other, 3490, 131, 'Phone mount and cable'),
  ('v2', CostCategory.toll, 2280, 6, 'Motorway pass'),
  ('v2', CostCategory.insurance, 8740, 21, 'Monthly instalment'),
  ('v2', CostCategory.parking, 1200, 40, 'Trade market'),
  ('v2', CostCategory.tax, 23500, 110, 'Yearly road tax'),
  ('v3', CostCategory.insurance, 4910, 15, 'Monthly instalment'),
  ('v3', CostCategory.wash, 950, 33, ''),
];

/// Vehicle, title, km interval, month interval and days since done.
const seedTasks = [
  ('s1', 'v1', 'Engine oil and filter', 10000, 12, 228),
  ('s2', 'v1', 'Tyre rotation', 8000, null, 170),
  ('s3', 'v1', 'Brake pads', 40000, null, 210),
  ('s4', 'v1', 'Cabin air filter', 15000, 12, 352),
  ('s5', 'v1', 'Coolant', null, 24, 300),
  ('s6', 'v2', 'Diesel filter', 20000, null, 190),
  ('s7', 'v2', 'Engine oil and filter', 6500, 12, 214),
  ('s8', 'v3', 'Brake fluid', null, 24, 150),
  ('s9', 'v3', 'Tyre rotation', 10000, null, 120),
];

/// Vehicle, reminder, title, cents, days ago, workshop and notes.
const seedRecords = [
  ('v1', 's2', 'Tyre rotation', 4500, 170, 'Kestrel Tyres', ''),
  (
    'v1',
    null,
    'Wiper blades',
    3290,
    88,
    'Done at home',
    'Front pair, 60 and 45 cm.',
  ),
  (
    'v1',
    's3',
    'Brake pads',
    21900,
    210,
    'Northside Motors',
    'Front axle only. Discs at 70 percent.',
  ),
  ('v2', 's6', 'Diesel filter', 9600, 190, 'Dockside Garage', ''),
  (
    'v2',
    's7',
    'Engine oil and filter',
    12400,
    214,
    'Dockside Garage',
    '5W-30, 6.2 litres.',
  ),
  ('v2', null, 'Battery replacement', 18900, 75, 'Dockside Garage', ''),
  ('v3', 's8', 'Brake fluid', 7900, 150, 'Spark Service Hub', ''),
];

/// Vehicle, days ago, km, from, to, purpose and notes.
const seedTrips = [
  ('v1', 1, 34, 'Home', 'Wexford client office', TripPurpose.business, ''),
  ('v1', 2, 26, 'Home', 'Studio', TripPurpose.commute, ''),
  ('v1', 5, 27, 'Studio', 'Home', TripPurpose.commute, ''),
  (
    'v1',
    9,
    38,
    'Home',
    'Lakeside print works',
    TripPurpose.business,
    'Proofs for the spring catalogue',
  ),
  ('v1', 14, 31, 'Home', 'Garden centre', TripPurpose.private, ''),
  ('v1', 20, 40, 'Studio', 'Airport', TripPurpose.business, ''),
  ('v1', 33, 36, 'Home', 'Harrow Bay beach', TripPurpose.private, ''),
  ('v1', 46, 29, 'Studio', 'Wexford client office', TripPurpose.business, ''),
  ('v2', 3, 28, 'Yard', 'Trade market', TripPurpose.business, 'Timber'),
  ('v2', 12, 25, 'Yard', 'Millbrook site', TripPurpose.business, ''),
  ('v2', 25, 22, 'Millbrook site', 'Yard', TripPurpose.business, ''),
  ('v3', 2, 18, 'Home', 'Swimming pool', TripPurpose.private, ''),
];

/// Vehicle, kind, number, issuer and days until expiry.
const seedDocuments = [
  ('v1', DocumentKind.insurance, 'PL-884120', 'Harbour Mutual', 141),
  ('v1', DocumentKind.inspection, 'IN-20931', 'City test centre', 18),
  ('v1', DocumentKind.registration, 'RG-551704', 'Vehicle registry', 620),
  ('v1', DocumentKind.roadside, 'RS-7712', 'Beacon Assist', -6),
  ('v2', DocumentKind.insurance, 'PL-902217', 'Harbour Mutual', 73),
  ('v2', DocumentKind.inspection, 'IN-18804', 'City test centre', 204),
  ('v3', DocumentKind.insurance, 'PL-911003', 'Harbour Mutual', 260),
];
