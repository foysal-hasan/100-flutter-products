import 'package:flutter/services.dart';
import 'package:unitly/core/core.dart';

import '../../domain/units.dart';

/// Editable value with a unit picker.
class UnitField extends StatelessWidget {
  const UnitField({
    super.key,
    required this.fieldKey,
    required this.controller,
    required this.units,
    required this.unit,
    required this.onChanged,
    required this.onUnitChanged,
  });

  final Key fieldKey;
  final TextEditingController controller;
  final List<Unit> units;
  final Unit unit;
  final VoidCallback onChanged;
  final ValueChanged<Unit> onUnitChanged;

  Future<void> _pick(BuildContext context) async {
    final picked = await context.sheet<Unit>(
      (_) => UnitPicker(units: units, selected: unit),
    );
    if (picked != null) onUnitChanged(picked);
  }

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.fromLTRB(16, 6, 8, 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => _pick(context),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    unit.name,
                    style: context.text.titleSmall?.copyWith(
                      color: context.colors.primary,
                    ),
                  ),
                ),
                Icon(
                  Icons.unfold_more_rounded,
                  size: 20,
                  color: context.colors.primary,
                  semanticLabel: 'Change unit',
                ),
                const SizedBox(width: 4),
              ],
            ),
          ),
        ),
        TextField(
          key: fieldKey,
          controller: controller,
          onChanged: (_) => onChanged(),
          keyboardType: const TextInputType.numberWithOptions(
            decimal: true,
            signed: true,
          ),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[\d.\-e+]')),
            LengthLimitingTextInputFormatter(18),
          ],
          style: context.text.headlineMedium,
          decoration: InputDecoration(
            hintText: '0',
            suffixText: unit.symbol,
            suffixStyle: context.text.titleMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
            filled: false,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ],
    ),
  );
}

/// Sheet listing [units]; pops the chosen one.
class UnitPicker extends StatelessWidget {
  const UnitPicker({super.key, required this.units, required this.selected});

  final List<Unit> units;
  final Unit selected;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Choose a unit', style: context.text.titleLarge),
      const SizedBox(height: 8),
      for (final unit in units)
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(unit.name),
          leading: SizedBox(
            width: 76,
            child: Text(unit.symbol, style: context.text.titleMedium),
          ),
          trailing: unit.symbol == selected.symbol
              ? Icon(Icons.check_rounded, color: context.colors.primary)
              : null,
          onTap: () => context.pop(unit),
        ),
    ],
  );
}
