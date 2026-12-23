import 'package:railmate/core/core.dart';

import '../../domain/journey.dart';
import '../../domain/live.dart';
import '../rail_context.dart';

const lateColor = Color(0xFFD97706);
const onTimeColor = Color(0xFF15803D);

Color delayColor(BuildContext context, int delay) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  if (delay == 0) return isDark ? const Color(0xFF4ADE80) : onTimeColor;
  if (delay < 15) return isDark ? const Color(0xFFFBBF24) : lateColor;
  return isDark ? const Color(0xFFF87171) : const Color(0xFFDC2626);
}

/// Label left, value right.
class ValueRow extends StatelessWidget {
  const ValueRow(this.label, this.value, {super.key, this.isStrong = false});

  final String label;
  final String value;
  final bool isStrong;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: isStrong
              ? context.text.titleMedium
              : context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: isStrong
                ? context.text.titleMedium
                : context.text.titleSmall,
          ),
        ),
      ],
    ),
  );
}

/// Tappable field that opens a picker.
class PickerTile extends StatelessWidget {
  const PickerTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(8),
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 9),
      child: Row(
        children: [
          Icon(icon, size: 22, color: context.colors.primary),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: context.text.labelSmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

/// Coloured bars, one per train, in proportion to their ride time.
class JourneyBar extends StatelessWidget {
  const JourneyBar(this.journey, {super.key});

  final Journey journey;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final (i, leg) in journey.legs.indexed) ...[
        if (i > 0)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Icon(
              Icons.directions_walk_rounded,
              size: 14,
              color: context.colors.onSurfaceVariant,
            ),
          ),
        Expanded(
          flex: leg.arrives - leg.departs,
          child: Container(
            height: 6,
            decoration: BoxDecoration(
              color: context.lineColor(leg.train.lineId),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ),
      ],
    ],
  );
}

/// Three figures filled by how busy the train usually is.
class BusyLevel extends StatelessWidget {
  const BusyLevel(this.level, {super.key});

  final int level;

  static const _labels = ['Quiet', 'Some seats taken', 'Busy'];

  @override
  Widget build(BuildContext context) => Semantics(
    label: _labels[level],
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 3; i++)
          Icon(
            Icons.person_rounded,
            size: 16,
            color: i <= level
                ? context.colors.onSurface
                : context.colors.onSurface.withValues(alpha: 0.2),
          ),
      ],
    ),
  );
}

class DelayPill extends StatelessWidget {
  const DelayPill(this.live, {super.key});

  final LiveTrain live;

  @override
  Widget build(BuildContext context) =>
      Pill(live.label, color: delayColor(context, live.delay));
}
