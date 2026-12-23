import 'package:moodlight/core/core.dart';

import '../../domain/activity.dart';
import 'mood_context.dart';

/// Active activities by group. Archived ones appear only when already chosen.
class ActivityGrid extends StatelessWidget {
  const ActivityGrid({
    super.key,
    required this.selected,
    required this.onToggle,
  });

  final Set<String> selected;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final shown = context.activities
        .where((a) => !a.isArchived || selected.contains(a.id))
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final group in ActivityGroup.values)
          if (shown.where((a) => a.group == group).toList() case final list
              when list.isNotEmpty) ...[
            Text(
              group.label,
              style: context.text.labelMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            GridView(
              shrinkWrap: true,
              padding: const EdgeInsets.only(bottom: 14),
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisExtent: 82,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
              ),
              children: [
                for (final activity in list)
                  _ActivityTile(
                    activity: activity,
                    isOn: selected.contains(activity.id),
                    onTap: () => onToggle(activity.id),
                  ),
              ],
            ),
          ],
      ],
    );
  }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({
    required this.activity,
    required this.isOn,
    required this.onTap,
  });

  final Activity activity;
  final bool isOn;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isOn ? context.colors.onTertiary : context.colors.onSurface;
    return Semantics(
      selected: isOn,
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: isOn
                ? context.colors.tertiary
                : context.colors.surfaceContainerLow,
            border: Border.all(color: context.colors.outlineVariant),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 6,
            children: [
              Icon(activityIcon(activity), color: color, size: 26),
              Text(
                activity.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.labelMedium?.copyWith(color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class EnergyBar extends StatelessWidget {
  const EnergyBar({super.key, required this.value, required this.onChanged});

  final int? value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 6,
    children: [
      Icon(Icons.battery_1_bar_rounded, color: context.colors.onSurfaceVariant),
      for (var i = 1; i <= 5; i++)
        Expanded(
          child: Semantics(
            button: true,
            label: 'Energy $i of 5',
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => onChanged(i),
              child: Ink(
                height: 34,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: i <= (value ?? 0)
                      ? context.colors.primary.withValues(alpha: 0.3 + i * 0.14)
                      : context.colors.onSurface.withValues(alpha: 0.07),
                ),
              ),
            ),
          ),
        ),
      Icon(Icons.battery_full_rounded, color: context.colors.onSurfaceVariant),
    ],
  );
}
