/// Compact tables expanded by `mock_seed.dart`.
library;

/// id, contact, company, address, hourly rate, terms
const seedClients = [
  (
    'c1',
    'Mira Solberg',
    'Northlight Studio',
    '14 Quay Street, Brindle',
    85,
    14,
  ),
  ('c2', 'Tomas Reyes', 'Harbour Coffee Co', '3 Pier Road, Brindle', 75, 14),
  ('c3', 'Anika Rao', 'Fernway Health', '88 Orchard Way, Eastmere', 95, 30),
  (
    'c4',
    'Jonas Weber',
    'Kitebridge Labs',
    '210 Foundry Lane, Eastmere',
    90,
    14,
  ),
  ('c5', 'Lena Okafor', 'Papermoon Books', '7 Lantern Row, Brindle', 75, 14),
  ('c6', 'Sofia Marsh', 'Saltmeadow Foods', 'Unit 5, Mill Park, Tarn', 80, 14),
  ('c7', 'Henrik Dahl', 'Alder Trails', '1 Summit Road, Tarn', 80, 14),
  ('c8', 'Priya Menon', 'Lantern Theatre', '40 Garnet Square, Brindle', 80, 21),
  (
    'c9',
    'Oscar Lind',
    'Greenline Dental',
    '19 Willow Street, Eastmere',
    85,
    14,
  ),
  (
    'c10',
    'Ruth Adeyemi',
    'Openfield Learning',
    '62 College Hill, Eastmere',
    70,
    14,
  ),
];

/// client, task, minutes, rate, days ago, invoice
const seedTime = <(String, String, int, double, int, String?)>[
  ('c4', 'Component library', 135, 90, 0, null),
  ('c3', 'Portal research', 90, 95, 0, null),
  ('c1', 'Email templates', 160, 85, 1, null),
  ('c4', 'Component library', 210, 90, 1, null),
  ('c7', 'Map corrections', 75, 80, 2, null),
  ('c1', 'Email templates', 120, 85, 2, null),
  ('c9', 'Site updates', 40, 0, 2, null),
  ('c3', 'Portal research', 185, 95, 3, null),
  ('c4', 'Design review', 60, 90, 4, null),
  ('c10', 'Slide template drafts', 145, 70, 4, null),
  ('c1', 'Landing page design', 380, 85, 6, 'i1060'),
  ('c1', 'Landing page design', 420, 85, 7, 'i1060'),
  ('c3', 'Accessibility audit', 360, 95, 8, 'i1059'),
  ('c3', 'Accessibility audit', 360, 95, 9, 'i1059'),
  ('c5', 'Catalogue layout', 430, 75, 13, 'i1054'),
  ('c5', 'Catalogue layout', 410, 75, 14, 'i1054'),
  ('c1', 'Landing page design', 400, 85, 8, 'i1060'),
];

/// vendor, category, amount, days ago, client
const seedExpenses = <(String, String, double, int, String?)>[
  ('Regional rail', 'travel', 38.40, 1, 'c3'),
  ('Type Foundry Nine', 'materials', 120.00, 3, 'c1'),
  ('Pixelboard Pro', 'software', 24.00, 6, null),
  ('Desk at The Loft', 'office', 180.00, 12, null),
  ('Proofs by Inkwell', 'materials', 64.50, 5, 'c6'),
  ('Cloudnest storage', 'software', 11.99, 14, null),
  ('Ana Ferreira, copywriter', 'subcontractor', 450.00, 22, null),
  ('Desk at The Loft', 'office', 180.00, 43, null),
  ('Pixelboard Pro', 'software', 24.00, 37, null),
  ('Conference train', 'travel', 96.20, 51, null),
  ('Marek Novak, developer', 'subcontractor', 720.00, 66, null),
  ('Desk at The Loft', 'office', 180.00, 74, null),
  ('Paper samples', 'materials', 42.80, 83, null),
  ('Desk at The Loft', 'office', 180.00, 104, null),
  ('Tablet pen', 'office', 89.00, 118, null),
  ('Desk at The Loft', 'office', 180.00, 135, null),
  ('Pixelboard Pro', 'software', 24.00, 128, null),
];
