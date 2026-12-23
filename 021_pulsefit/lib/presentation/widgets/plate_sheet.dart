import 'package:pulsefit/core/core.dart';

import '../../domain/units.dart';

const _plateColors = [
  Color(0xFFE5383B),
  Color(0xFF1C7ED6),
  Color(0xFFF2B705),
  Color(0xFF2B8A3E),
  Color(0xFFB8BCC6),
  Color(0xFF7048E8),
  Color(0xFF8A8D98),
];

/// Shows which plates to load on each side of the bar.
class PlateSheet extends StatefulWidget {
  const PlateSheet({super.key, required this.weight, required this.unit});

  /// Kilograms.
  final double weight;
  final WeightUnit unit;

  @override
  State<PlateSheet> createState() => _PlateSheetState();
}

class _PlateSheetState extends State<PlateSheet> {
  late double _bar = widget.unit.bars.first;

  @override
  Widget build(BuildContext context) {
    final unit = widget.unit;
    final total = unit.fromKg(widget.weight);
    final load = loadBar(total, _bar, unit.plates);
    String label(double v) => Fmt.number(
      v,
      decimals: v % 1 == 0
          ? 0
          : (v * 10) % 1 == 0
          ? 1
          : 2,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Load ${unit.format(widget.weight)}',
          style: context.text.titleLarge,
        ),
        const SizedBox(height: Gap.md),
        ChoiceChips<double>(
          values: unit.bars,
          selected: _bar,
          labelOf: (bar) => '${label(bar)} ${unit.label} bar',
          onSelected: (bar) => setState(() => _bar = bar),
        ),
        const SizedBox(height: Gap.xl),
        SizedBox(
          height: 128,
          width: double.infinity,
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              Container(
                height: 12,
                decoration: BoxDecoration(
                  color: context.colors.outlineVariant,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  children: [
                    Container(
                      width: 14,
                      height: 40,
                      margin: const EdgeInsets.only(left: 36, right: 4),
                      color: context.colors.onSurfaceVariant,
                    ),
                    for (final plate in load?.perSide ?? const <double>[])
                      Container(
                        width: 34,
                        height: 56 + 68 * plate / unit.plates.first,
                        margin: const EdgeInsets.only(right: 4),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _plateColors[unit.plates.indexOf(plate)],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: RotatedBox(
                          quarterTurns: 3,
                          child: Text(
                            label(plate),
                            style: context.text.labelLarge?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: Gap.lg),
        Text(
          load == null
              ? 'The bar alone is heavier than this set.'
              : load.perSide.isEmpty
              ? 'Just the bar.'
              : 'Each side: ${load.perSide.map(label).join(' + ')} ${unit.label}',
          style: context.text.titleMedium,
        ),
        if (load != null && load.missing > 0)
          Text(
            '${label(load.missing)} ${unit.label} cannot be made with standard plates.',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.tertiary,
            ),
          ),
      ],
    );
  }
}
