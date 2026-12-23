import 'package:amora/core/core.dart';

import '../../domain/date_plan.dart';
import '../cubits/dates_cubit.dart';
import '../cubits/people_cubit.dart';
import '../safety/safety_cubit.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/portrait_view.dart';

/// Dates waiting for an answer, coming up, to look back on, and past.
class DatesPage extends StatelessWidget {
  const DatesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final people = context.watch<PeopleCubit>();
    final safety = context.watch<SafetyCubit>();
    final now = DateTime.now();
    final plans =
        context
            .watch<DatesCubit>()
            .items
            .where(
              (p) =>
                  people.byId(p.profileId) != null &&
                  !safety.isBlocked(p.profileId),
            )
            .toList()
          ..sort((a, b) => a.at.compareTo(b.at));
    final groups = <(String, List<DatePlan>)>[
      ('How did it go?', plans.where((p) => p.canReflect(now)).toList()),
      ('Coming up', plans.where((p) => p.isUpcoming(now)).toList()),
      (
        'Before',
        plans
            .where((p) => !p.isUpcoming(now) && !p.canReflect(now))
            .toList()
            .reversed
            .toList(),
      ),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Dates')),
      body: plans.isEmpty
          ? const EmptyState(
              icon: Icons.event_outlined,
              title: 'No dates yet',
              message: 'Open a chat and tap the calendar to suggest something.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
              children: [
                for (final (title, group) in groups)
                  if (group.isNotEmpty) ...[
                    SectionHeader(
                      title,
                      padding: const EdgeInsets.only(top: 12, bottom: 10),
                    ),
                    for (final plan in group)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: _PlanRow(plan),
                      ),
                  ],
              ],
            ),
    );
  }
}

class _PlanRow extends StatelessWidget {
  const _PlanRow(this.plan);

  final DatePlan plan;

  @override
  Widget build(BuildContext context) {
    final person = context.read<PeopleCubit>().byId(plan.profileId)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          spacing: 10,
          children: [
            PortraitAvatar(person.portrait, size: 30),
            Expanded(
              child: Text(
                'With ${person.firstName}',
                style: context.text.titleSmall,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        DateCard(plan, person: person),
      ],
    );
  }
}
