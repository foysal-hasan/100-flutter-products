import 'package:tablevine/core/core.dart';

import '../../domain/availability.dart';

/// Tappable arrival times.
class SlotChips extends StatelessWidget {
  const SlotChips({
    super.key,
    required this.slots,
    required this.onSelected,
    this.selected,
  });

  final List<TableSlot> slots;
  final DateTime? selected;
  final ValueChanged<TableSlot> onSelected;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final slot in slots)
        _SlotChip(
          label: Fmt.time(slot.time),
          selected: slot.time == selected,
          onTap: () => onSelected(slot),
        ),
    ],
  );
}

class _SlotChip extends StatelessWidget {
  const _SlotChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: Material(
      color: selected
          ? context.colors.primary
          : context.colors.primary.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
          child: Text(
            label,
            style: context.text.labelLarge?.copyWith(
              color: selected
                  ? context.colors.onPrimary
                  : context.colors.primary,
            ),
          ),
        ),
      ),
    ),
  );
}
