import 'package:trailmark/core/core.dart';

import '../../domain/community.dart';
import '../../domain/plan.dart';
import '../../domain/trail.dart';
import '../cubits/settings_cubit.dart';
import '../widgets/landscape.dart';
import 'plan_form_page.dart';
import 'plan_page.dart';

class PlansPage extends StatelessWidget {
  const PlansPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Planned hikes')),
    floatingActionButton: FloatingActionButton.extended(
      heroTag: 'new_plan',
      backgroundColor: context.colors.primary,
      foregroundColor: context.colors.onPrimary,
      onPressed: () => context.push<void>(const PlanFormPage()),
      icon: const Icon(Icons.add_rounded),
      label: const Text('Plan a hike'),
    ),
    body: CollectionView<PlannedHike>(
      empty: const EmptyState(
        icon: Icons.event_outlined,
        title: 'Nothing planned',
        message: 'Plan a hike to get a packing list and a daylight check.',
      ),
      builder: (context, plans) {
        final trails = context.watch<CollectionCubit<Trail>>();
        final now = DateTime.now().dateOnly;
        final sorted = [...plans]..sort((a, b) => a.start.compareTo(b.start));
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
          children: [
            for (final (title, items) in [
              ('Next up', sorted.where((p) => !p.start.isBefore(now)).take(1)),
              ('Later', sorted.where((p) => !p.start.isBefore(now)).skip(1)),
              ('Missed', sorted.where((p) => p.start.isBefore(now))),
            ])
              if (items.isNotEmpty) ...[
                SectionHeader(
                  title,
                  padding: const EdgeInsets.only(top: 12, bottom: 10),
                ),
                for (final p in items)
                  if (trails.byId(p.trailId) case final trail?)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _PlanCard(
                        plan: p,
                        trail: trail,
                        large: title == 'Next up',
                      ),
                    ),
              ],
          ],
        );
      },
    ),
  );
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.plan,
    required this.trail,
    required this.large,
  });

  final PlannedHike plan;
  final Trail trail;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsCubit>().state;
    final risk = plan.lightRisk(trail, settings.pace, settings.margin);
    final report = currentCondition(
      context.watch<CollectionCubit<ConditionReport>>().items,
      trail.id,
      DateTime.now(),
    );
    final items = packingList(trail, plan, settings.pace);
    final packed = items.where((i) => plan.packed.contains(i.name)).length;
    return AppCard(
      padding: EdgeInsets.zero,
      onTap: () => context.push<void>(PlanPage(planId: plan.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (large) SizedBox(height: 120, child: Landscape(trail)),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                _DateBlock(date: plan.start),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        trail.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleLarge,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${Fmt.time(plan.start)} to '
                        '${Fmt.time(plan.finish(trail, settings.pace))}, '
                        '${plan.people} '
                        '${plan.people == 1 ? 'person' : 'people'}',
                        style: context.text.bodyMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          Pill(
                            '$packed of ${items.length} packed',
                            icon: Icons.backpack_outlined,
                          ),
                          if (risk != LightRisk.fine)
                            Pill(
                              risk == LightRisk.dark
                                  ? 'Ends in the dark'
                                  : 'Close to sunset',
                              icon: Icons.wb_twilight_rounded,
                              color: const Color(0xFFD97706),
                            ),
                          if (report != null &&
                              report.status != TrailStatus.clear)
                            Pill(
                              report.status.label,
                              icon: report.status.icon,
                              color: report.status.color,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DateBlock extends StatelessWidget {
  const _DateBlock({required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) => Container(
    width: 58,
    padding: const EdgeInsets.symmetric(vertical: 10),
    decoration: BoxDecoration(
      color: context.colors.primary.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      children: [
        Text(Fmt.pattern('MMM', date), style: context.text.labelMedium),
        Text('${date.day}', style: context.text.headlineSmall),
        Text(Fmt.pattern('EEE', date), style: context.text.labelMedium),
      ],
    ),
  );
}
