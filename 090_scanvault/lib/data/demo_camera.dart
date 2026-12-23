import '../domain/geometry.dart';
import 'paper.dart';

/// A sheet lying on the desk in front of the demo camera.
class DeskSheet {
  const DeskSheet({
    required this.name,
    required this.lines,
    required this.quad,
  });

  final String name;
  final List<String> lines;

  /// Where the sheet appears in the picture.
  final Quad quad;
}

/// Sheets the demo camera can photograph.
List<DeskSheet> deskSheets(DateTime now) => [
  DeskSheet(
    name: 'Bike shop receipt',
    lines: Paper.receipt('Pedal Parts', '18 Canal Walk', now, const [
      ('Brake pads', 1850),
      ('Chain oil', 790),
      ('Inner tube x2', 1300),
      ('Fitting', 2500),
    ], footer: 'Two year warranty on parts.'),
    quad: const Quad([
      (x: 0.22, y: 0.13),
      (x: 0.80, y: 0.18),
      (x: 0.86, y: 0.86),
      (x: 0.13, y: 0.80),
    ]),
  ),
  DeskSheet(
    name: 'Electricity invoice',
    lines: Paper.invoice(
      'Brightwater Energy',
      'BW-20418',
      now.subtract(const Duration(days: 4)),
      const [
        ('Electricity, 214 kWh', 6206),
        ('Standing charge', 1240),
        ('Green tariff', 350),
      ],
    ),
    quad: const Quad([
      (x: 0.14, y: 0.20),
      (x: 0.76, y: 0.12),
      (x: 0.88, y: 0.78),
      (x: 0.20, y: 0.88),
    ]),
  ),
  DeskSheet(
    name: 'Library card',
    lines: Paper.card(
      'Library licence',
      'Alex Morgan',
      'LB 40 771 208',
      expires: DateTime(now.year + 1, 6, 30),
    ),
    quad: const Quad([
      (x: 0.18, y: 0.16),
      (x: 0.84, y: 0.16),
      (x: 0.80, y: 0.84),
      (x: 0.22, y: 0.84),
    ]),
  ),
  DeskSheet(
    name: 'School letter',
    lines: Paper.letter(
      'Hazelwood School',
      now.subtract(const Duration(days: 2)),
      'Dear Alex Morgan,',
      const [
        'The spring concert takes place in the main hall. Doors open at half '
            'past five and seats are free.',
        'Please let us know how many of you will come, so we can plan the '
            'chairs and the cake.',
      ],
      'Miriam Oakes, head of music',
    ),
    quad: const Quad([
      (x: 0.20, y: 0.10),
      (x: 0.86, y: 0.20),
      (x: 0.78, y: 0.90),
      (x: 0.12, y: 0.82),
    ]),
  ),
];
