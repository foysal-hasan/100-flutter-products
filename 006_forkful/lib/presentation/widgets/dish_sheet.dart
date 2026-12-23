import 'package:forkful/core/core.dart';

import '../../domain/cart.dart';
import '../../domain/restaurant.dart';
import '../formatting.dart';
import 'food_art.dart';

/// Configures a dish and pops with the resulting [CartLine].
class DishSheet extends StatefulWidget {
  const DishSheet({
    super.key,
    required this.dish,
    required this.color,
    this.initial,
  });

  final Dish dish;
  final Color color;

  /// Set when editing a line that is already in the cart.
  final CartLine? initial;

  @override
  State<DishSheet> createState() => _DishSheetState();
}

class _DishSheetState extends State<DishSheet> {
  late CartLine _line = widget.initial ?? CartLine(dish: widget.dish);
  late final _note = TextEditingController(text: _line.note);

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dish = widget.dish;
    final missing = _line.missingGroup;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 168,
          child: FoodArt(dish.art, color: widget.color, radius: 24, scale: 0.9),
        ),
        const SizedBox(height: Gap.lg),
        Text(dish.name, style: context.text.headlineSmall),
        const SizedBox(height: 4),
        Text(
          dish.description,
          style: context.text.bodyLarge?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: Gap.md),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            Pill(
              '${dish.kcal} kcal',
              icon: Icons.local_fire_department_rounded,
            ),
            for (final diet in dish.diets)
              Pill(diet.label, color: const Color(0xFF3C8D40)),
          ],
        ),
        for (final group in dish.groups) ...[
          Padding(
            padding: const EdgeInsets.only(top: 20, bottom: 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(group.name, style: context.text.titleMedium),
                ),
                Pill(
                  group.isRequired ? 'Required' : 'Up to ${group.max}',
                  color: group.isRequired && missing == group
                      ? context.colors.primary
                      : context.colors.onSurfaceVariant,
                ),
              ],
            ),
          ),
          for (final option in group.options)
            _OptionTile(
              option: option,
              single: group.max == 1,
              selected: _line.options.contains(option),
              onTap: () => setState(() => _line = _line.toggle(group, option)),
            ),
        ],
        const SizedBox(height: Gap.lg),
        TextField(
          controller: _note,
          maxLength: 120,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Note for the kitchen',
            hintText: 'No onions, sauce on the side',
            counterText: '',
          ),
        ),
        const SizedBox(height: Gap.lg),
        Row(
          spacing: Gap.md,
          children: [
            QuantityStepper(
              value: _line.quantity,
              max: Cart.maxPerLine,
              onChanged: (v) =>
                  setState(() => _line = _line.copyWith(quantity: v)),
            ),
            Expanded(
              child: FilledButton(
                onPressed: missing == null
                    ? () => context.pop(_line.copyWith(note: _note.text.trim()))
                    : null,
                child: FittedBox(
                  child: Text(
                    missing == null
                        ? '${widget.initial == null ? 'Add' : 'Update'}  '
                              '${usd(_line.total)}'
                        : missing.name,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.option,
    required this.single,
    required this.selected,
    required this.onTap,
  });

  final DishOption option;
  final bool single;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    checked: selected,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          spacing: Gap.md,
          children: [
            Icon(
              switch ((single, selected)) {
                (true, true) => Icons.radio_button_checked_rounded,
                (true, false) => Icons.radio_button_off_rounded,
                (false, true) => Icons.check_box_rounded,
                (false, false) => Icons.check_box_outline_blank_rounded,
              },
              color: selected
                  ? context.colors.primary
                  : context.colors.onSurfaceVariant,
            ),
            Expanded(child: Text(option.name, style: context.text.bodyLarge)),
            if (option.price > 0)
              Text(
                '+${usd(option.price)}',
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
