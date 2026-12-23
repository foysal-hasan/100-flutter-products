import 'package:volunteerly/core/core.dart';

import '../../domain/field.dart';
import '../../domain/people.dart';
import '../field_actions.dart';
import '../field_scope.dart';
import '../widgets/update_card.dart';
import 'member_page.dart';

class CrewPage extends StatelessWidget {
  const CrewPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Crew'),
      actions: [
        if (context.watchField().myCrew case final crew?)
          TextButton(
            onPressed: () => context.joinCrew(crew),
            child: const Text('Leave'),
          ),
        const SizedBox(width: Gap.sm),
      ],
    ),
    body: CollectionView<Crew>(
      builder: (context, crews) {
        final field = context.watchField();
        final crew = field.myCrew;
        final others = crews.where((c) => !c.joined).toList();
        final updates = crew == null
            ? const <CrewUpdate>[]
            : field.updatesOf(crew);
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          children: [
            if (crew == null)
              const EmptyState(
                icon: Icons.groups_rounded,
                title: 'Better together',
                message:
                    'A crew shares a monthly target and cheers for each other.',
              )
            else ...[
              _CrewCard(crew: crew, field: field),
              const SectionHeader('Lately'),
              if (updates.isEmpty)
                const Text('Finished shifts of your crew appear here.'),
              for (final u in updates)
                UpdateCard(key: ValueKey(u.id), update: u, field: field),
            ],
            if (others.isNotEmpty)
              SectionHeader(crew == null ? 'Join a crew' : 'Other crews'),
            for (final c in others) _OtherCrew(crew: c),
          ],
        );
      },
    ),
  );
}

/// Shared target with the standings of the month.
class _CrewCard extends StatelessWidget {
  const _CrewCard({required this.crew, required this.field});

  final Crew crew;
  final Field field;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final standings = field.standings(crew, now);
    final total = standings.fold<double>(0, (sum, s) => sum + s.hours);
    final best = standings.firstOrNull?.hours ?? 0;
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ProgressRing(
                value: total / crew.monthlyGoal,
                size: 84,
                thickness: 9,
                color: context.colors.tertiary,
                child: Text(
                  hoursText(total),
                  style: context.text.headlineSmall,
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(crew.name, style: context.text.titleLarge),
                    Text(crew.motto, style: context.text.bodyMedium),
                    const SizedBox(height: 6),
                    Text(
                      total >= crew.monthlyGoal
                          ? '${Fmt.pattern('MMMM', now)} target reached'
                          : '${hoursText(crew.monthlyGoal - total)} h to the ${Fmt.pattern('MMMM', now)} target',
                      style: context.text.labelLarge?.copyWith(
                        color: context.colors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.lg),
          for (final (i, s) in standings.indexed)
            InkWell(
              onTap: s.memberId == field.meId
                  ? null
                  : () => context.push<void>(MemberPage(memberId: s.memberId)),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Row(
                  children: [
                    SizedBox(
                      width: 22,
                      child: Text(
                        '${i + 1}',
                        style: context.text.labelLarge?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Avatar(context.nameOf(field, s.memberId), size: 30),
                    const SizedBox(width: Gap.md),
                    Expanded(
                      flex: 3,
                      child: Text(
                        s.memberId == field.meId
                            ? 'You'
                            : context.nameOf(field, s.memberId),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleSmall,
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          minHeight: 7,
                          value: best == 0 ? 0 : s.hours / best,
                          backgroundColor: Colors.transparent,
                          color: s.memberId == field.meId
                              ? context.colors.tertiary
                              : context.colors.primary,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 48,
                      child: Text(
                        '${hoursText(s.hours)} h',
                        textAlign: TextAlign.end,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _OtherCrew extends StatelessWidget {
  const _OtherCrew({required this.crew});

  final Crew crew;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: const CircleAvatar(child: Icon(Icons.groups_rounded)),
    title: Text(crew.name),
    subtitle: Text(
      '${crew.motto}. ${crew.memberIds.length} people, ${crew.monthlyGoal} h a month',
    ),
    trailing: TextButton(
      onPressed: () => context.joinCrew(crew),
      child: const Text('Join'),
    ),
  );
}
