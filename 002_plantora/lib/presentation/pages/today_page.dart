import 'package:plantora/core/core.dart';

import '../../domain/care_schedule.dart';
import '../../domain/garden.dart';
import '../cubits/preferences_cubit.dart';
import '../garden_desk.dart';
import '../widgets/account_actions.dart';
import '../widgets/task_tile.dart';
import 'doctor_page.dart';
import 'holiday_page.dart';
import 'insights_page.dart';

/// Care that is due, and what comes next.
class TodayPage extends StatelessWidget {
  const TodayPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      titleSpacing: 20,
      title: const Text('Plantora'),
      actions: const [AccountActions()],
    ),
    body: CollectionView<GardenPlant>(
      empty: EmptyState(
        icon: Icons.yard_outlined,
        title: 'Your garden is empty',
        message: 'Buy a plant or add one you own to get a care schedule.',
        actionLabel: 'Open garden',
        onAction: () => AppShell.goTo(context, 1),
      ),
      builder: (context, plants) {
        final now = DateTime.now();
        final schedule = watchSchedule(context);
        final ahead = context.watch<PreferencesCubit>().state.lookAheadDays;
        final tasks = schedule.tasks(plants);
        final due = tasks.where((t) => t.daysLeft(now) <= 0).toList();
        final next = tasks
            .where((t) => t.daysLeft(now) > 0 && t.daysLeft(now) <= ahead)
            .toList();
        final thirsty = [
          for (final task in due)
            if (task.kind == CareKind.water) task.plant,
        ];
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            _Greeting(dueCount: due.length, plantCount: plants.length),
            const SizedBox(height: Gap.lg),
            const _Tools(),
            SectionHeader(
              due.isEmpty ? 'Nothing due today' : 'To do',
              actionLabel: thirsty.length > 1
                  ? 'Water all ${thirsty.length}'
                  : null,
              onAction: () =>
                  GardenDesk.of(context).log(thirsty, CareKind.water),
            ),
            if (due.isEmpty)
              Text(
                'Everyone is watered. Enjoy the leaves.',
                style: context.text.bodyLarge,
              ),
            for (final task in due) _entry(schedule, task),
            if (next.isNotEmpty) SectionHeader('Next $ahead days'),
            for (final task in next) _Upcoming(task),
          ],
        );
      },
    ),
  );

  static Widget _entry(CareSchedule schedule, CareTask task) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: TaskTile(task, place: schedule.spaceOf(task.plant)?.name),
  );
}

class _Greeting extends StatelessWidget {
  const _Greeting({required this.dueCount, required this.plantCount});

  final int dueCount;
  final int plantCount;

  @override
  Widget build(BuildContext context) {
    final name = context
        .select((AccountCubit c) => c.state.user?.name ?? 'there')
        .split(' ')
        .first;
    final season = seasonOf(
      DateTime.now(),
      isSouthern: context.watch<PreferencesCubit>().state.isSouthern,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          dueCount == 0
              ? 'All good, $name'
              : '$dueCount ${dueCount == 1 ? 'thing' : 'things'} to do, $name',
          style: context.text.headlineSmall,
        ),
        const SizedBox(height: 4),
        Text(
          switch (season) {
            Season.winter => 'Winter rest: plants drink less and need no food.',
            Season.spring => 'Spring growth: a good time to feed and repot.',
            Season.summer => 'Summer heat: soil dries faster than usual.',
            Season.autumn => 'Autumn: growth slows, let soil dry a bit longer.',
          },
          style: context.text.bodyLarge?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _Tools extends StatelessWidget {
  const _Tools();

  @override
  Widget build(BuildContext context) => Row(
    spacing: 10,
    children: [
      for (final (icon, label, page) in const [
        (Icons.healing_outlined, 'Doctor', DoctorPage()),
        (Icons.luggage_outlined, 'Holiday', HolidayPage()),
        (Icons.insights_rounded, 'Care log', InsightsPage()),
      ])
        Expanded(
          child: AppCard(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
            onTap: () => context.push<void>(page),
            child: Column(
              spacing: 6,
              children: [
                Icon(icon, color: context.colors.primary),
                Text(label, maxLines: 1, style: context.text.labelLarge),
              ],
            ),
          ),
        ),
    ],
  );
}

class _Upcoming extends StatelessWidget {
  const _Upcoming(this.task);

  final CareTask task;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 9),
    child: Row(
      spacing: Gap.md,
      children: [
        Icon(careIcon(task.kind), color: careColor(task.kind), size: 20),
        Expanded(
          child: Text(
            '${task.kind.label} ${task.plant.nickname}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.bodyLarge,
          ),
        ),
        Text(
          Fmt.weekday(task.dueOn),
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );
}
