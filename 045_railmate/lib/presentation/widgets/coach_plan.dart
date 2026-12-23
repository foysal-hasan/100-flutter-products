import 'package:railmate/core/core.dart';

import '../../domain/seats.dart';

/// Coach from above: two seats either side of the aisle, tables in the middle.
class CoachPlan extends StatelessWidget {
  const CoachPlan({
    super.key,
    required this.isTaken,
    required this.selected,
    required this.onSelected,
  });

  final bool Function(int seat) isTaken;
  final List<int> selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => Container(
    width: 280,
    padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
    decoration: BoxDecoration(
      color: context.colors.surfaceContainerLow,
      border: Border.all(color: context.colors.outlineVariant, width: 2),
      borderRadius: BorderRadius.circular(22),
    ),
    child: Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final icon in const [Icons.wc_rounded, Icons.luggage_rounded])
              Icon(icon, color: context.colors.onSurfaceVariant),
          ],
        ),
        const SizedBox(height: 10),
        for (var row = 0; row < SeatPlan.seatsPerCoach ~/ 4; row++) ...[
          if (row == 4)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  for (var side = 0; side < 2; side++) ...[
                    if (side == 1) const SizedBox(width: 44),
                    Expanded(
                      child: Container(
                        height: 20,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: context.colors.outlineVariant,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text('Table', style: context.text.labelSmall),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          Row(
            children: [
              for (var n = row * 4 + 1; n <= row * 4 + 4; n++) ...[
                if (n % 4 == 3) const SizedBox(width: 44),
                Expanded(
                  child: _Seat(
                    number: n,
                    // Seats face the tables in the middle of the coach.
                    facesDown: row < 4,
                    isTaken: isTaken(n),
                    isSelected: selected.contains(n),
                    onTap: () => onSelected(n),
                  ),
                ),
              ],
            ],
          ),
        ],
      ],
    ),
  );
}

class _Seat extends StatelessWidget {
  const _Seat({
    required this.number,
    required this.facesDown,
    required this.isTaken,
    required this.isSelected,
    required this.onTap,
  });

  final int number;
  final bool facesDown;
  final bool isTaken;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const back = Radius.circular(11);
    const front = Radius.circular(4);
    final tone = context.colors.primary;
    return Semantics(
      button: !isTaken,
      selected: isSelected,
      label: 'Seat $number${isTaken ? ', taken' : ''}',
      excludeSemantics: true,
      child: GestureDetector(
        key: ValueKey(isTaken ? 'taken_$number' : 'seat_$number'),
        onTap: isTaken ? null : onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          height: 42,
          margin: const EdgeInsets.all(3),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected
                ? tone
                : isTaken
                ? context.colors.outlineVariant.withValues(alpha: 0.7)
                : tone.withValues(alpha: 0.10),
            border: isSelected || isTaken
                ? null
                : Border.all(color: tone.withValues(alpha: 0.45)),
            borderRadius: BorderRadius.vertical(
              top: facesDown ? back : front,
              bottom: facesDown ? front : back,
            ),
          ),
          child: isTaken
              ? Icon(
                  Icons.person_rounded,
                  size: 18,
                  color: context.colors.onSurfaceVariant.withValues(alpha: 0.6),
                )
              : Text(
                  '$number',
                  style: context.text.labelLarge?.copyWith(
                    color: isSelected ? context.colors.onPrimary : null,
                  ),
                ),
        ),
      ),
    );
  }
}
