import 'package:focusdial/core/core.dart';

import 'visuals.dart';

/// Weekdays by two-hour slots; stronger cells mean more focus.
class FocusHeatmap extends StatelessWidget {
  const FocusHeatmap({super.key, required this.minutes});

  /// Seven rows, Monday first, of twelve slots each.
  final List<List<int>> minutes;

  /// Slots shown: six in the morning to midnight, unless earlier ones are used.
  int get _firstSlot {
    for (var slot = 0; slot < 3; slot++) {
      if (minutes.any((row) => row[slot] > 0)) return slot;
    }
    return 3;
  }

  @override
  Widget build(BuildContext context) {
    final most = minutes.expand((r) => r).fold(1, (a, b) => a > b ? a : b);
    final first = _firstSlot;
    final label = context.text.labelSmall?.copyWith(color: context.muted);
    return Semantics(
      label: 'Focus by weekday and time of day',
      excludeSemantics: true,
      child: Column(
        children: [
          for (final (day, row) in minutes.indexed)
            Row(
              children: [
                SizedBox(
                  width: 34,
                  child: Text(
                    Fmt.pattern('E', DateTime(2024, 1, day + 1)),
                    style: label,
                  ),
                ),
                for (final value in row.skip(first))
                  Expanded(
                    child: Container(
                      height: 20,
                      margin: const EdgeInsets.all(1.5),
                      decoration: BoxDecoration(
                        color: value == 0
                            ? context.colors.outlineVariant
                            : context.colors.primary.withValues(
                                alpha: 0.25 + 0.75 * value / most,
                              ),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
              ],
            ),
          const SizedBox(height: 4),
          Row(
            children: [
              const SizedBox(width: 34),
              for (var slot = first; slot < 12; slot++)
                Expanded(
                  child: Text(
                    '${slot * 2}',
                    style: label,
                    textAlign: TextAlign.center,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
