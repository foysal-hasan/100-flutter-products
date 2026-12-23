import 'package:brewhouse/core/core.dart';

import '../../domain/drink_config.dart';
import '../../domain/menu_item.dart';
import '../formatting.dart';

/// Size, milk, syrup, sugar, shots and decaf.
class ConfigControls extends StatelessWidget {
  const ConfigControls({
    super.key,
    required this.item,
    required this.config,
    required this.onChanged,
  });

  final MenuItem item;
  final DrinkConfig config;
  final ValueChanged<DrinkConfig> onChanged;

  static String _priced(String label, int extra) =>
      extra == 0 ? label : '$label +${usd(extra)}';

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const _Label('Size'),
      Row(
        spacing: Gap.sm,
        children: [
          for (final size in CupSize.values)
            Expanded(
              child: _SizeTile(
                size: size,
                selected: size == config.size,
                onTap: () => onChanged(config.copyWith(size: size)),
              ),
            ),
        ],
      ),
      if (item.takesMilk) ...[
        const _Label('Milk'),
        ChoiceChips<Milk>(
          values: Milk.values,
          selected: config.milk,
          labelOf: (v) => _priced(v.label, v.extra),
          onSelected: (v) => onChanged(config.copyWith(milk: v)),
        ),
      ],
      const _Label('Syrup'),
      ChoiceChips<Syrup>(
        values: Syrup.values,
        selected: config.syrup,
        labelOf: (v) => _priced(v.label, v.extra),
        onSelected: (v) => onChanged(config.copyWith(syrup: v)),
      ),
      const SizedBox(height: Gap.lg),
      Card(
        child: Column(
          children: [
            _StepperRow(
              title: 'Sugar',
              detail: 'Teaspoons',
              value: config.sugar,
              max: DrinkConfig.maxSugar,
              onChanged: (v) => onChanged(config.copyWith(sugar: v)),
            ),
            if (item.caffeine > 0) ...[
              const Divider(indent: 16),
              _StepperRow(
                title: 'Extra shots',
                detail: '+${usd(DrinkConfig.shotPrice)} each',
                value: config.extraShots,
                max: DrinkConfig.maxShots,
                onChanged: (v) => onChanged(config.copyWith(extraShots: v)),
              ),
              const Divider(indent: 16),
              SwitchListTile(
                title: const Text('Decaf'),
                subtitle: const Text('Same beans, 97% less caffeine'),
                value: config.decaf,
                onChanged: (v) => onChanged(config.copyWith(decaf: v)),
              ),
            ],
          ],
        ),
      ),
    ],
  );
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 22, bottom: 10),
    child: Text(text, style: context.text.titleMedium),
  );
}

class _StepperRow extends StatelessWidget {
  const _StepperRow({
    required this.title,
    required this.detail,
    required this.value,
    required this.max,
    required this.onChanged,
  });

  final String title;
  final String detail;
  final int value;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(title),
    subtitle: Text(detail),
    trailing: QuantityStepper(
      value: value,
      min: 0,
      max: max,
      onChanged: onChanged,
    ),
  );
}

class _SizeTile extends StatelessWidget {
  const _SizeTile({
    required this.size,
    required this.selected,
    required this.onTap,
  });

  final CupSize size;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tone = selected
        ? context.colors.primary
        : context.colors.onSurfaceVariant;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 96,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: selected
                ? tone.withValues(alpha: 0.1)
                : context.colors.surfaceContainerLow,
            border: Border.all(
              width: selected ? 1.8 : 1,
              color: selected ? tone : context.colors.outlineVariant,
            ),
          ),
          child: Column(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Icon(
                    Icons.coffee_rounded,
                    size: 22.0 + size.index * 7,
                    color: tone,
                  ),
                ),
              ),
              Text(
                size.label,
                style: context.text.labelLarge?.copyWith(color: tone),
              ),
              Text(
                size.extra == 0 ? 'Base' : '+${usd(size.extra)}',
                style: context.text.labelSmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
