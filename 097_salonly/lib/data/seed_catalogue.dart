import '../domain/catalogue.dart';

const _gloss = AddOn('Gloss treatment', 15, 2500);
const _mask = AddOn('Repair mask', 15, 1800);
const _scalp = AddOn('Scalp massage', 15, 1500);
const _removal = AddOn('Gel removal', 15, 1000);
const _paraffin = AddOn('Paraffin dip', 15, 1400);
const _lashes = AddOn('Strip lashes', 15, 1600);
const _led = AddOn('LED light therapy', 15, 3000);

const seedServices = [
  SalonService(
    id: 's1',
    name: 'Signature Cut',
    category: Category.hair,
    minutes: 60,
    cents: 6800,
    description:
        'A long consultation, a slow wash, then a precise cut finished with a '
        'soft blow-dry.',
    aftercare:
        'Wait a day before washing. A trim every eight weeks keeps the '
        'line.',
    addOns: [_gloss, _mask, _scalp],
  ),
  SalonService(
    id: 's2',
    name: 'Balayage',
    category: Category.hair,
    minutes: 150,
    cents: 18500,
    description:
        'Hand-painted lightness that grows out without a line. Toner and gloss '
        'included.',
    aftercare:
        'Use a sulphate-free shampoo and come back for toner after '
        'ten weeks.',
    addOns: [_mask, _scalp],
  ),
  SalonService(
    id: 's3',
    name: 'Silk Blowout',
    category: Category.hair,
    minutes: 30,
    cents: 4800,
    description: 'Smooth volume that lasts three days, with heat protection.',
    aftercare: 'Sleep on silk and refresh with dry shampoo at the root.',
    addOns: [_mask, _scalp],
  ),
  SalonService(
    id: 's4',
    name: 'Root Colour',
    category: Category.hair,
    minutes: 90,
    cents: 9200,
    description: 'Seamless cover for regrowth, matched to your lengths.',
    aftercare: 'Rinse cool for the first three washes.',
    addOns: [_gloss, _mask],
  ),
  SalonService(
    id: 's5',
    name: 'Gel Manicure',
    category: Category.nails,
    minutes: 45,
    cents: 4250,
    description: 'Shape, cuticle care and two weeks of high-shine gel.',
    aftercare: 'Cuticle oil every night. Never peel the gel.',
    addOns: [_removal, _paraffin],
  ),
  SalonService(
    id: 's6',
    name: 'Spa Pedicure',
    category: Category.nails,
    minutes: 60,
    cents: 5500,
    description: 'Warm soak, sea-salt scrub, massage and polish.',
    aftercare: 'Wear open shoes for two hours after polish.',
    addOns: [_removal, _paraffin],
  ),
  SalonService(
    id: 's7',
    name: 'Nail Art Set',
    category: Category.nails,
    minutes: 90,
    cents: 7800,
    description: 'Ten hand-painted designs from a sketch or a photo.',
    aftercare: 'Wear gloves for housework to protect the artwork.',
    addOns: [_removal],
  ),
  SalonService(
    id: 's8',
    name: 'Glow Facial',
    category: Category.skin,
    minutes: 60,
    cents: 9500,
    description: 'Cleanse, enzyme peel, mask and lymphatic massage.',
    aftercare: 'No make-up today. Wear sunscreen for a week.',
    addOns: [_led],
  ),
  SalonService(
    id: 's9',
    name: 'Brow Sculpt',
    category: Category.skin,
    minutes: 30,
    cents: 3200,
    description: 'Mapped to your face, waxed and tinted.',
    aftercare: 'Keep brows dry for twelve hours.',
  ),
  SalonService(
    id: 's10',
    name: 'Bridal Makeup',
    category: Category.makeup,
    minutes: 120,
    cents: 16000,
    description: 'A full trial look with lashes, tested in daylight.',
    aftercare: 'Take photos in the light of your venue.',
    addOns: [_lashes],
  ),
  SalonService(
    id: 's11',
    name: 'Evening Makeup',
    category: Category.makeup,
    minutes: 60,
    cents: 7500,
    description: 'A camera-ready finish that lasts past midnight.',
    aftercare: 'Remove with an oil cleanser before sleep.',
    addOns: [_lashes],
  ),
  SalonService(
    id: 's12',
    name: 'Deep Calm Facial',
    category: Category.skin,
    minutes: 90,
    cents: 12800,
    description: 'For sensitive skin: cool stones, oat mask and quiet.',
    aftercare: 'Skip active serums for three days.',
    addOns: [_led],
  ),
];

const seedArtists = [
  Artist(
    id: 't1',
    name: 'Camille Arden',
    role: 'Creative director',
    bio:
        'Colour specialist. Trained in Lyon, known for soft balayage that '
        'still looks right in month four.',
    categories: [Category.hair],
    workdays: [2, 3, 4, 5, 6],
    opens: 10,
    lunch: 14,
    years: 14,
  ),
  Artist(
    id: 't2',
    name: 'Yuki Tanabe',
    role: 'Senior stylist',
    bio: 'Layers, fringes and curls. Will tell you when not to cut.',
    categories: [Category.hair, Category.makeup],
    workdays: [1, 2, 4, 5, 6, 7],
    years: 9,
  ),
  Artist(
    id: 't3',
    name: 'Rosa Villar',
    role: 'Nail artist',
    bio: 'Fine-line art and healthy natural nails. Paints from your sketches.',
    categories: [Category.nails],
    workdays: [1, 3, 4, 5, 6, 7],
    years: 7,
  ),
  Artist(
    id: 't4',
    name: 'Amara Osei',
    role: 'Skin therapist',
    bio: 'Gentle facials that show results. Quiet room, warm hands.',
    categories: [Category.skin, Category.makeup],
    workdays: [1, 2, 3, 5, 6, 7],
    closes: 17,
    years: 11,
  ),
  Artist(
    id: 't5',
    name: 'Elise Fontaine',
    role: 'Makeup and nails',
    bio: 'Editorial looks made wearable for dinners, weddings and Mondays.',
    categories: [Category.makeup, Category.nails],
    workdays: [1, 2, 3, 4, 6, 7],
    opens: 11,
    closes: 19,
    lunch: 15,
    years: 6,
  ),
];

const seedClients = [
  Client(
    id: meId,
    name: 'Alex Morgan',
    phone: '+1 555 0100',
    note: 'Sensitive to strong fragrance.',
  ),
  Client(
    id: 'c1',
    name: 'Nadia Belmont',
    phone: '+1 555 0111',
    note: 'Allergic to PPD. Patch test before colour.',
  ),
  Client(id: 'c2', name: 'Greta Lindholm', phone: '+1 555 0112'),
  Client(
    id: 'c3',
    name: 'Imani Cole',
    phone: '+1 555 0113',
    note: 'Prefers quiet appointments.',
  ),
  Client(id: 'c4', name: 'Sofia Reyes', phone: '+1 555 0114'),
  Client(id: 'c5', name: 'Hazel Whitlock', phone: '+1 555 0115'),
  Client(
    id: 'c6',
    name: 'Mei Laurent',
    phone: '+1 555 0116',
    note: 'Wedding on the 14th of next month.',
  ),
  Client(id: 'c7', name: 'Zara Quill', phone: '+1 555 0117'),
  Client(id: 'c8', name: 'Freya Oduya', phone: '+1 555 0118'),
  Client(id: 'c9', name: 'Paloma Finch', phone: '+1 555 0119'),
  Client(id: 'c10', name: 'Ingrid Vale', phone: '+1 555 0120'),
  Client(id: 'c11', name: 'Beatriz Moon', phone: '+1 555 0121'),
  Client(id: 'c12', name: 'Clara Hobbs', phone: '+1 555 0122'),
  Client(id: 'c13', name: 'Ruby Santana', phone: '+1 555 0123'),
  Client(id: 'c14', name: 'Odette Marsh', phone: '+1 555 0124'),
  Client(id: 'c15', name: 'Leila Farrow', phone: '+1 555 0125'),
  Client(id: 'c16', name: 'Anya Petrov', phone: '+1 555 0126'),
  Client(id: 'c17', name: 'Tessa Bloom', phone: '+1 555 0127'),
  Client(id: 'c18', name: 'Harper Dune', phone: '+1 555 0128'),
  Client(id: 'c19', name: 'Noor Aziz', phone: '+1 555 0129'),
  Client(id: 'c20', name: 'Vera Kingsley', phone: '+1 555 0130'),
  Client(id: 'c21', name: 'Juno Hart', phone: '+1 555 0131'),
  Client(id: 'c22', name: 'Esme Calloway', phone: '+1 555 0132'),
  Client(id: 'c23', name: 'Priya Raman', phone: '+1 555 0133'),
  Client(id: 'c24', name: 'Wren Abbott', phone: '+1 555 0134'),
];

/// `(artist, client, service, stars, text, days ago)`.
const seedReviews = [
  ('t1', 'c1', 'Balayage', 5, 'Four months on and it still looks fresh.', 9),
  ('t1', 'c4', 'Signature Cut', 5, 'Listened first, cut second. Rare.', 16),
  ('t1', 'c7', 'Root Colour', 4, 'Perfect match. Ran ten minutes late.', 31),
  ('t2', 'c2', 'Silk Blowout', 5, 'Three days of good hair, as promised.', 5),
  ('t2', 'c5', 'Signature Cut', 5, 'She talked me out of a fringe. Bless.', 22),
  ('t2', 'c8', 'Evening Makeup', 4, 'Lovely glow, lasted all night.', 40),
  ('t3', 'c3', 'Nail Art Set', 5, 'Tiny lemons on every nail. Obsessed.', 3),
  ('t3', 'c6', 'Gel Manicure', 5, 'Not one chip in two weeks.', 18),
  ('t3', 'c1', 'Spa Pedicure', 5, 'I fell asleep. Highest praise.', 27),
  ('t4', 'c5', 'Glow Facial', 5, 'My skin has never been calmer.', 7),
  ('t4', 'c2', 'Brow Sculpt', 4, 'Great shape, tint a little dark.', 25),
  ('t5', 'c6', 'Bridal Makeup', 5, 'The trial made me cry happily.', 12),
  ('t5', 'c4', 'Gel Manicure', 4, 'Neat work and good company.', 34),
];
