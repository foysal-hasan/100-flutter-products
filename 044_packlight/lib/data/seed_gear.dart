import 'package:packlight/core/core.dart';

import '../domain/gear.dart';
import '../domain/generator.dart';
import 'mappers.dart';

// Tabular seed data reads better one record per line.
// dart format off
/// (name, category, grams, millilitres, restriction, note)
const _gear = <(String, String, int, int, String, String)>[
  ('Down jacket', 'clothing', 410, 0, 'none', 'Packs into its own pocket'),
  ('Rain shell', 'clothing', 285, 0, 'none', 'Reproofed in spring'),
  ('Trail boots', 'clothing', 1080, 0, 'none', 'Wear them on the plane'),
  ('Running shoes', 'clothing', 520, 0, 'none', ''),
  ('Fleece', 'clothing', 340, 0, 'none', 'Grey, half zip'),
  ('Linen shirt', 'clothing', 190, 0, 'none', 'Dries overnight'),
  ('Blazer', 'clothing', 780, 0, 'none', 'Unlined, folds flat'),
  ('Swimwear', 'clothing', 120, 0, 'none', ''),
  ('Laptop and charger', 'tech', 1480, 0, 'cabinOnly', 'Small charger, 65 W'),
  ('Power bank', 'tech', 210, 0, 'cabinOnly', '10,000 mAh, under the airline limit'),
  ('Camera', 'tech', 540, 0, 'cabinOnly', 'With the 35 mm lens'),
  ('Noise-cancelling headphones', 'tech', 250, 0, 'cabinOnly', ''),
  ('E-reader', 'tech', 180, 0, 'cabinOnly', 'Replaces three books'),
  ('Travel adapter', 'tech', 130, 0, 'none', 'Covers four regions'),
  ('Shampoo', 'toiletries', 98, 90, 'none', 'Refill bottle'),
  ('Sunscreen', 'toiletries', 118, 100, 'none', 'Decanted, factor 50'),
  ('Solid soap', 'toiletries', 60, 0, 'none', 'No liquid limits'),
  ('First aid kit', 'health', 190, 0, 'none', 'Checked in September'),
  ('Medication', 'health', 60, 0, 'cabinOnly', ''),
  ('Head torch', 'gear', 78, 0, 'none', 'Rechargeable'),
  ('Pocket knife', 'gear', 86, 0, 'holdOnly', 'Hold luggage only'),
  ('Day bag', 'gear', 145, 0, 'none', 'Folds to a fist'),
  ('Packing cubes', 'gear', 160, 0, 'none', 'Set of three'),
  ('Water bottle', 'gear', 95, 0, 'none', 'Collapsible'),
  ('Trekking poles', 'gear', 430, 0, 'holdOnly', 'Pair, carbon'),
];
// dart format on

final List<Json> seedGear = [
  for (final (i, (name, category, grams, ml, restriction, note))
      in _gear.indexed)
    {
      'id': 'gear$i',
      'name': name,
      'category': category,
      'grams': grams,
      'millilitres': ml,
      'restriction': restriction,
      'note': note,
    },
];

final List<Json> seedTemplates = [
  for (final (name, type, summary, nights, low, high) in const [
    ('Beach week', 'Beach', 'Light layers and sun protection', 6, 22, 30),
    ('One-bag weekend', 'City break', 'Fits under the seat', 2, 12, 20),
    ('Client visit', 'Business', 'Sharp outfits and a work setup', 2, 8, 16),
    ('Hut tour', 'Hiking', 'Trail safety and weatherproof kit', 5, 3, 15),
    ('Snow days', 'Winter', 'Warmth for sub-zero days', 5, -8, 1),
    ('Long city stay', 'City break', 'Two weeks with one wash', 14, 10, 21),
  ])
    templateToJson(
      PackTemplate(
        id: 'tpl-${name.toLowerCase().replaceAll(' ', '-')}',
        name: name,
        type: type,
        summary: summary,
        items: generateItems(
          TripPlan(type: type, nights: nights, low: low, high: high),
          luggage: const [],
        ),
      ),
    ),
];
