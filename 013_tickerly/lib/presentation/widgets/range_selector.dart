import 'package:tickerly/core/core.dart';

import '../../domain/market.dart';

/// Evenly spaced time ranges under a chart.
class RangeSelector extends StatelessWidget {
  const RangeSelector({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final ChartRange selected;
  final ValueChanged<ChartRange> onSelected;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final range in ChartRange.values)
        Expanded(
          child: Semantics(
            button: true,
            selected: range == selected,
            child: InkWell(
              onTap: () => onSelected(range),
              borderRadius: BorderRadius.circular(8),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: range == selected
                      ? context.colors.primary.withValues(alpha: 0.16)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  range.label,
                  style: context.text.labelLarge?.copyWith(
                    color: range == selected
                        ? context.colors.primary
                        : context.colors.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
        ),
    ],
  );
}
