import 'package:habitloop/core/core.dart';

import 'loop_ring.dart';

/// Onboarding illustration: a loop about to close.
class LoopArt extends StatelessWidget {
  const LoopArt({super.key});

  static const _icons = [
    (Icons.water_drop_rounded, Color(0xFF38BDF8)),
    (Icons.directions_run_rounded, Color(0xFFFB923C)),
    (Icons.menu_book_rounded, Color(0xFFC4B5FD)),
    (Icons.self_improvement_rounded, Color(0xFF5EEAD4)),
    (Icons.music_note_rounded, Color(0xFFF9A8D4)),
  ];

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(28),
    child: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF166534), Color(0xFF052E16)],
        ),
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final side = box.biggest.shortestSide * 0.8;
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LoopRing(
                  size: side,
                  thickness: side * 0.115,
                  segments: [
                    for (final (i, (_, color)) in _icons.indexed)
                      (color: color, progress: i == 4 ? 0.45 : 1),
                  ],
                  child: Text(
                    '4/5',
                    style: context.text.displayMedium?.copyWith(
                      color: Colors.white,
                      fontSize: side * 0.24,
                    ),
                  ),
                ),
                if (box.maxHeight > side + 100) ...[
                  const SizedBox(height: 28),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 18,
                    children: [
                      for (final (icon, color) in _icons)
                        Icon(icon, color: color, size: 28),
                    ],
                  ),
                ],
              ],
            ),
          );
        },
      ),
    ),
  );
}
