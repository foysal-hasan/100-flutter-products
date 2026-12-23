import 'package:parkspot/core/core.dart';

import '../../domain/lot.dart';
import 'lot_map.dart';

/// Bay plan with a level switch and a legend.
class LevelPlan extends StatefulWidget {
  const LevelPlan({
    super.key,
    required this.lot,
    this.selected,
    this.mine,
    this.onSelected,
  });

  final ParkingLot lot;
  final int? selected;
  final int? mine;
  final ValueChanged<int>? onSelected;

  @override
  State<LevelPlan> createState() => _LevelPlanState();
}

class _LevelPlanState extends State<LevelPlan> {
  late int _level =
      (widget.selected ?? widget.mine ?? 0) ~/ ParkingLot.baysPerLevel;

  int _freeOn(int level) => [
    for (var i = 0; i < ParkingLot.baysPerLevel; i++)
      if (!widget.lot.occupied.contains(level * ParkingLot.baysPerLevel + i)) i,
  ].length;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (widget.lot.levels > 1) ...[
        SegmentedButton<int>(
          showSelectedIcon: false,
          segments: [
            for (var i = 0; i < widget.lot.levels; i++)
              ButtonSegment(
                value: i,
                label: Text('Level ${i + 1}, ${_freeOn(i)} free'),
              ),
          ],
          style: SegmentedButton.styleFrom(
            textStyle: context.text.labelMedium,
            padding: const EdgeInsets.symmetric(horizontal: 4),
          ),
          selected: {_level},
          onSelectionChanged: (value) => setState(() => _level = value.first),
        ),
        const SizedBox(height: 10),
      ],
      LotMap(
        lot: widget.lot,
        level: _level,
        selected: widget.selected,
        mine: widget.mine,
        onSelected: widget.onSelected,
      ),
      const SizedBox(height: 10),
      Wrap(
        spacing: 16,
        runSpacing: 4,
        children: [
          if (widget.lot.evBays.isNotEmpty)
            const _Legend(Icons.bolt_rounded, 'EV charging'),
          if (widget.lot.accessibleBays.isNotEmpty)
            const _Legend(Icons.accessible_rounded, 'Badge holders'),
          const _Legend(Icons.directions_car_rounded, 'Taken'),
        ],
      ),
    ],
  );
}

class _Legend extends StatelessWidget {
  const _Legend(this.icon, this.label);

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 4,
    children: [
      Icon(icon, size: 16, color: context.colors.onSurfaceVariant),
      Text(
        label,
        style: context.text.bodySmall?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
    ],
  );
}
