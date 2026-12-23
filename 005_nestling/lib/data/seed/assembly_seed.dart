import 'package:nestling/core/core.dart';

Json _part(String code, String name, int count) => {
  'code': code,
  'name': name,
  'count': count,
};

Json _step(String title, String detail) => {'title': title, 'detail': detail};

/// Parts and steps shared by pieces that are built the same way.
final Map<String, (List<Json>, List<Json>)> assemblyByKind = {
  'sofa': (
    [
      _part('L1', 'Oak leg', 4),
      _part('B8', 'M8 bolt', 8),
      _part('W8', 'Washer', 8),
      _part('K1', 'Hex key', 1),
    ],
    [
      _step(
        'Lay the base on its back',
        'Use the packing felt so the fabric stays clean.',
      ),
      _step(
        'Fix the legs',
        'Two bolts and washers per leg. Tighten by hand first, then a quarter turn.',
      ),
      _step(
        'Hook in the backrest',
        'Slide both brackets down until they click.',
      ),
      _step(
        'Place the cushions',
        'Zips to the back. Give them a day to recover their shape.',
      ),
    ],
  ),
  'table': (
    [
      _part('L4', 'Table leg', 4),
      _part('B6', 'M6 bolt', 12),
      _part('K1', 'Hex key', 1),
      _part('F1', 'Felt pad', 4),
    ],
    [
      _step('Lay the top face down', 'On a blanket, with space on all sides.'),
      _step(
        'Bolt on the legs',
        'Three bolts per leg. Leave them loose until all four are on.',
      ),
      _step('Tighten in a cross', 'Front left, back right, then the others.'),
      _step('Add the felt pads', 'Clean the feet first so they stick.'),
      _step('Turn it over together', 'Lift by the frame, never by the legs.'),
    ],
  ),
  'storage': (
    [
      _part('S1', 'Shelf', 5),
      _part('P5', 'Shelf pin', 20),
      _part('D8', 'Wooden dowel', 16),
      _part('C3', 'Cam lock', 12),
      _part('A2', 'Wall anchor', 2),
    ],
    [
      _step(
        'Push the dowels into the sides',
        'Half of each dowel should stay visible.',
      ),
      _step(
        'Join top and bottom',
        'Turn the cam locks until they stop, not further.',
      ),
      _step(
        'Slide in the back panel',
        'It squares the frame. Check both diagonals are equal.',
      ),
      _step(
        'Stand it up and fix it to the wall',
        'Use both anchors. Tall furniture can tip over.',
      ),
      _step('Insert pins and shelves', 'Heaviest things go at the bottom.'),
    ],
  ),
  'bed': (
    [
      _part('R2', 'Side rail', 2),
      _part('H1', 'Headboard', 1),
      _part('B8', 'M8 bolt', 12),
      _part('T14', 'Slat', 14),
      _part('K1', 'Hex key', 1),
    ],
    [
      _step(
        'Lay out the frame',
        'Rails between headboard and footboard, labels up.',
      ),
      _step('Bolt the corners', 'Three bolts per corner, finger tight.'),
      _step(
        'Add the centre beam',
        'The adjustable foot should touch the floor.',
      ),
      _step('Tighten all bolts', 'Work around the bed twice.'),
      _step('Roll out the slats', 'The curve points up.'),
    ],
  ),
  'lamp': (
    [
      _part('N1', 'Base', 1),
      _part('N2', 'Stem section', 3),
      _part('N3', 'Shade', 1),
    ],
    [
      _step('Screw the stem together', 'Feed the cable through as you go.'),
      _step('Fix the stem to the base', 'Keep the lamp unplugged.'),
      _step('Attach the shade and the bulb', 'E27, up to 11 W LED.'),
    ],
  ),
  'none': (const [], const []),
};
