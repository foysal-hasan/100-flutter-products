import 'package:skybound/core/core.dart';

import '../../domain/fares.dart';
import '../../domain/seats.dart';

/// The cabin seen from above.
class SeatGrid extends StatelessWidget {
  const SeatGrid({
    super.key,
    required this.cabin,
    required this.isTaken,
    required this.labelOf,
    required this.onSelected,
  });

  final CabinClass cabin;
  final bool Function(String seat) isTaken;

  /// Initials of the passenger who holds the seat, or null.
  final String? Function(String seat) labelOf;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final (first, last) = SeatMap.rowsOf(cabin);
    return Container(
      width: 316,
      padding: EdgeInsets.fromLTRB(14, first == 1 ? 90 : 24, 14, 24),
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerLow,
        border: Border.all(color: context.colors.outlineVariant, width: 2),
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(first == 1 ? 150 : 28),
          bottom: const Radius.circular(28),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final (i, column) in SeatMap.columns.indexed) ...[
                if (i == 3) const SizedBox(width: 28),
                SizedBox(
                  width: 40,
                  child: Text(
                    column,
                    textAlign: TextAlign.center,
                    style: context.text.labelSmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          for (var row = first; row <= last; row++) ...[
            if (row == 12)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  'Exit rows, more legroom',
                  style: context.text.labelSmall?.copyWith(
                    color: const Color(0xFFD97706),
                  ),
                ),
              ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final (i, column) in SeatMap.columns.indexed) ...[
                  if (i == 3)
                    SizedBox(
                      width: 28,
                      child: Text(
                        '$row',
                        textAlign: TextAlign.center,
                        style: context.text.labelSmall,
                      ),
                    ),
                  if (SeatMap.exists(row, column))
                    _Seat(
                      id: '$row$column',
                      isPaid: SeatMap.surcharge('$row$column') > 0,
                      isTaken: isTaken('$row$column'),
                      label: labelOf('$row$column'),
                      onTap: () => onSelected('$row$column'),
                    )
                  else
                    const SizedBox(width: 40),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Seat extends StatelessWidget {
  const _Seat({
    required this.id,
    required this.isPaid,
    required this.isTaken,
    required this.label,
    required this.onTap,
  });

  final String id;
  final bool isPaid;
  final bool isTaken;
  final String? label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tone = isPaid ? context.colors.tertiary : context.colors.primary;
    final isMine = label != null;
    return Semantics(
      button: !isTaken,
      selected: isMine,
      label: 'Seat $id${isTaken ? ', taken' : ''}',
      excludeSemantics: true,
      child: GestureDetector(
        key: ValueKey(isTaken ? 'taken_$id' : 'seat_$id'),
        onTap: isTaken ? null : onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: 34,
          height: 36,
          margin: const EdgeInsets.all(3),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isMine
                ? context.colors.primary
                : isTaken
                ? context.colors.outlineVariant.withValues(alpha: 0.6)
                : tone.withValues(alpha: 0.13),
            border: isMine || isTaken
                ? null
                : Border.all(color: tone.withValues(alpha: 0.5)),
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(10),
              bottom: Radius.circular(4),
            ),
          ),
          child: isMine
              ? Text(
                  label!,
                  style: context.text.labelMedium?.copyWith(
                    color: context.colors.onPrimary,
                  ),
                )
              : isTaken
              ? Icon(
                  Icons.close_rounded,
                  size: 14,
                  color: context.colors.onSurfaceVariant.withValues(alpha: 0.6),
                )
              : null,
        ),
      ),
    );
  }
}

class SeatLegend extends StatelessWidget {
  const SeatLegend({super.key, required this.family});

  final FareFamily family;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 16,
    runSpacing: 6,
    children: [
      for (final (color, label) in [
        (context.colors.primary, 'Free'),
        (
          context.colors.tertiary,
          family.freeSeats ? 'Extra, included' : r'Extra, $18 to $30',
        ),
        (context.colors.outlineVariant, 'Taken'),
      ])
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.35),
                border: Border.all(color: color),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Text(label, style: context.text.bodySmall),
          ],
        ),
    ],
  );
}
