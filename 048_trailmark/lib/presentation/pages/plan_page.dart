import 'package:trailmark/core/core.dart';

import '../../domain/community.dart';
import '../../domain/plan.dart';
import '../../domain/trail.dart';
import '../cubits/settings_cubit.dart';
import '../cubits/walk_cubit.dart';
import '../widgets/bits.dart';
import '../widgets/community_sections.dart';
import '../widgets/daylight_card.dart';
import '../widgets/trail_card.dart';
import 'plan_form_page.dart';
import 'walk_page.dart';

/// A planned hike with its daylight check, conditions and packing list.
class PlanPage extends StatelessWidget {
  const PlanPage({super.key, required this.planId});

  final String planId;

  void _delete(BuildContext context, PlannedHike plan) {
    final cubit = context.read<CollectionCubit<PlannedHike>>()..remove(plan.id);
    showUndo(context, 'Plan removed', () => cubit.add(plan));
    context.pop<void>();
  }

  void _start(BuildContext context, PlannedHike plan, Trail trail) {
    final walk = context.read<WalkCubit>();
    if (walk.state.isActive) return context.toast('Finish your current hike');
    walk.start(
      trail,
      context.read<SettingsCubit>().state.pace,
      planId: plan.id,
    );
    Navigator.of(context).pushReplacement<void, void>(
      MaterialPageRoute(builder: (_) => const WalkPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final plan = context.watch<CollectionCubit<PlannedHike>>().byId(planId);
    final trail = plan == null
        ? null
        : context.watch<CollectionCubit<Trail>>().byId(plan.trailId);
    if (plan == null || trail == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.event_busy_rounded,
          title: 'This plan is gone',
        ),
      );
    }
    final settings = context.watch<SettingsCubit>().state;
    final items = packingList(trail, plan, settings.pace);
    final report = currentCondition(
      context.watch<CollectionCubit<ConditionReport>>().items,
      trail.id,
      DateTime.now(),
    );
    final packed = items.where((i) => plan.packed.contains(i.name)).length;
    return Scaffold(
      appBar: AppBar(
        title: Text(Fmt.weekday(plan.start)),
        actions: [
          IconButton(
            tooltip: 'Edit plan',
            onPressed: () => context.push<void>(PlanFormPage(existing: plan)),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete plan',
            onPressed: () => _delete(context, plan),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: FilledButton.icon(
            onPressed: () => _start(context, plan, trail),
            icon: const Icon(Icons.navigation_rounded, size: 20),
            label: const Text('Start hike'),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        children: [
          TrailRow(trail, trailing: const Icon(Icons.chevron_right_rounded)),
          if (plan.note.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(plan.note, style: context.text.bodyLarge),
            ),
          const SizedBox(height: Gap.md),
          DaylightCard(
            trail: trail,
            start: plan.start,
            pace: settings.pace,
            margin: settings.margin,
          ),
          if (report != null) ...[
            const SizedBox(height: Gap.md),
            AppCard(
              color: report.status == TrailStatus.clear
                  ? null
                  : report.status.color.withValues(alpha: 0.1),
              child: ConditionBody(report: report),
            ),
          ],
          SectionHeader('Packing, $packed of ${items.length}'),
          Card(
            child: Column(
              children: [
                for (final (i, item) in items.indexed) ...[
                  if (i > 0) const Divider(indent: 16),
                  CheckboxListTile(
                    title: Text(item.name),
                    subtitle: Text(item.reason),
                    value: plan.packed.contains(item.name),
                    onChanged: (on) =>
                        context.read<CollectionCubit<PlannedHike>>().update(
                          plan.copyWith(
                            packed: on!
                                ? [...plan.packed, item.name]
                                : plan.packed
                                      .where((n) => n != item.name)
                                      .toList(),
                          ),
                        ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
