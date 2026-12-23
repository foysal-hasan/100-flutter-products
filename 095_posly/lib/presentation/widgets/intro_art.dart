import 'dart:math' as math;

import 'package:posly/core/core.dart';

import 'ticket_parts.dart';

/// Register tiles with a receipt printing over them.
class RegisterArt extends StatelessWidget {
  const RegisterArt({super.key});

  static const _tiles = [
    ('Coffee', Icons.coffee_rounded),
    ('Bakery', Icons.bakery_dining_rounded),
    ('Tea', Icons.emoji_food_beverage_rounded),
    ('Lunch', Icons.lunch_dining_rounded),
    ('Tea', Icons.local_drink_rounded),
    ('Coffee', Icons.coffee_maker_rounded),
    ('Bakery', Icons.cookie_rounded),
    ('Lunch', Icons.ramen_dining_rounded),
    ('Bakery', Icons.cake_rounded),
  ];

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(24),
    child: ColoredBox(
      color: const Color(0xFF064E3B),
      child: LayoutBuilder(
        builder: (context, box) {
          final compact = box.maxHeight < 260;
          final rows = compact ? 1 : 3;
          final side = math.min(
            (box.maxWidth - 72) / 3,
            (box.maxHeight - 40) / (rows + (compact ? 0.4 : 1.6)),
          );
          return Stack(
            children: [
              Positioned(
                left: (box.maxWidth - side * 3 - 24) / 2,
                top: compact ? 20 : 28,
                child: Column(
                  spacing: 12,
                  children: [
                    for (var r = 0; r < rows; r++)
                      Row(
                        spacing: 12,
                        children: [
                          for (final (category, icon)
                              in _tiles.skip(r * 3).take(3))
                            Container(
                              width: side,
                              height: side,
                              decoration: BoxDecoration(
                                color: itemColor(category),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Icon(
                                icon,
                                color: Colors.white,
                                size: side * 0.46,
                              ),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
              Positioned(
                left: box.maxWidth * 0.2,
                right: box.maxWidth * 0.2,
                bottom: 0,
                height: compact ? 54 : side * 1.75,
                child: _Paper(lines: compact ? 0 : 4),
              ),
            ],
          );
        },
      ),
    ),
  );
}

class _Paper extends StatelessWidget {
  const _Paper({required this.lines});

  final int lines;

  static const _widths = [0.62, 0.45, 0.7, 0.5];

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(18, 16, 18, 10),
    decoration: const BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
    ),
    child: SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        spacing: 13,
        children: [
          for (final width in _widths.take(lines))
            Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: width,
                      child: const _Bar(Color(0xFFCBD5E1)),
                    ),
                  ),
                ),
                const SizedBox(width: 34, child: _Bar(Color(0xFF94A3B8))),
              ],
            ),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Total',
                  style: context.text.titleMedium?.copyWith(
                    color: const Color(0xFF064E3B),
                  ),
                ),
              ),
              Text(
                r'$18.40',
                style: context.text.titleMedium?.copyWith(
                  color: const Color(0xFF064E3B),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _Bar extends StatelessWidget {
  const _Bar(this.color);

  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    height: 9,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(5),
    ),
  );
}
