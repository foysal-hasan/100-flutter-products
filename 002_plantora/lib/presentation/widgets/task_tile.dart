import 'package:plantora/core/core.dart';

import '../../domain/care_schedule.dart';
import '../../domain/garden.dart';
import '../garden_desk.dart';
import '../pages/garden_plant_page.dart';
import 'plant_art.dart';

IconData careIcon(CareKind kind) => switch (kind) {
  CareKind.water => Icons.water_drop_rounded,
  CareKind.feed => Icons.science_rounded,
  CareKind.mist => Icons.air_rounded,
  CareKind.repot => Icons.yard_rounded,
};

Color careColor(CareKind kind) => switch (kind) {
  CareKind.water => const Color(0xFF2F7FB5),
  CareKind.feed => const Color(0xFF4F8A3C),
  CareKind.mist => const Color(0xFF4C9A9A),
  CareKind.repot => const Color(0xFFB0683A),
};

/// Tone for overdue care, readable in both themes.
Color lateColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? const Color(0xFFF2A673)
    : const Color(0xFFB84E14);

String dueLabel(int days) => switch (days) {
  0 => 'Today',
  1 => 'Tomorrow',
  -1 => '1 day late',
  < 0 => '${-days} days late',
  _ => 'In $days days',
};

/// One due task with a button to complete it. Swipe to postpone.
class TaskTile extends StatelessWidget {
  const TaskTile(this.task, {super.key, required this.place});

  final CareTask task;
  final String? place;

  @override
  Widget build(BuildContext context) {
    final days = task.daysLeft(DateTime.now());
    final color = careColor(task.kind);
    return Dismissible(
      key: ValueKey('${task.plant.id}-${task.kind.name}'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        await GardenDesk.of(context).snooze(task);
        return false;
      },
      background: Padding(
        padding: const EdgeInsets.only(right: 20),
        child: Align(
          alignment: Alignment.centerRight,
          child: Text('Wait 2 days', style: context.text.titleSmall),
        ),
      ),
      child: AppCard(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        onTap: () =>
            context.push<void>(GardenPlantPage(plantId: task.plant.id)),
        child: Row(
          spacing: Gap.md,
          children: [
            SizedBox(width: 46, height: 58, child: PlantArt(task.species)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${task.kind.label} ${task.plant.nickname}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleMedium,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    [dueLabel(days), ?place].join(', '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall?.copyWith(
                      color: days < 0
                          ? lateColor(context)
                          : context.colors.onSurfaceVariant,
                      fontWeight: days < 0 ? FontWeight.w700 : null,
                    ),
                  ),
                ],
              ),
            ),
            IconButton.filled(
              tooltip: '${task.kind.done} ${task.plant.nickname}',
              style: IconButton.styleFrom(
                backgroundColor: color.withValues(alpha: 0.14),
                foregroundColor: color,
              ),
              onPressed: () =>
                  GardenDesk.of(context).log([task.plant], task.kind),
              icon: Icon(careIcon(task.kind)),
            ),
          ],
        ),
      ),
    );
  }
}
