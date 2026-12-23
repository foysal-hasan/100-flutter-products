import 'package:moodlight/core/core.dart';

import '../../domain/activity.dart';
import '../widgets/fields.dart';
import '../widgets/mood_context.dart';
import 'activity_page.dart';
import 'activity_sheet.dart';

class ActivitiesPage extends StatelessWidget {
  const ActivitiesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final counts = <String, int>{};
    for (final entry in context.entries) {
      for (final id in entry.activities) {
        counts[id] = (counts[id] ?? 0) + 1;
      }
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Activities')),
      bottomNavigationBar: BottomAction(
        label: 'New activity',
        icon: Icons.add_rounded,
        onPressed: () => context.sheet<void>((_) => const ActivitySheet()),
      ),
      body: CollectionView<Activity>(
        builder: (context, all) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          children: [
            for (final group in ActivityGroup.values)
              ..._section(
                context,
                group.label,
                all.where((a) => a.group == group && !a.isArchived).toList(),
                counts,
              ),
            ..._section(
              context,
              'Hidden',
              all.where((a) => a.isArchived).toList(),
              counts,
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _section(
    BuildContext context,
    String title,
    List<Activity> activities,
    Map<String, int> counts,
  ) => [
    if (activities.isNotEmpty) ...[
      SectionHeader(title, padding: const EdgeInsets.only(top: 14, bottom: 10)),
      Card(
        child: Column(
          children: [
            for (final (i, activity) in activities.indexed) ...[
              if (i > 0) const Divider(indent: 56),
              ListTile(
                leading: Icon(
                  activityIcon(activity),
                  color: context.colors.tertiary,
                ),
                title: Text(activity.name),
                subtitle: Text('${counts[activity.id] ?? 0} check-ins'),
                trailing: IconButton(
                  tooltip: 'Edit ${activity.name}',
                  onPressed: () => context.sheet<void>(
                    (_) => ActivitySheet(activity: activity),
                  ),
                  icon: const Icon(Icons.edit_outlined, size: 20),
                ),
                onTap: () =>
                    context.push<void>(ActivityPage(activityId: activity.id)),
              ),
            ],
          ],
        ),
      ),
    ],
  ];
}
