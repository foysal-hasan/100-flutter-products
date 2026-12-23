import 'package:volunteerly/core/core.dart';

import '../../domain/impact.dart';
import '../../domain/opportunity.dart';
import '../field_scope.dart';
import '../widgets/opportunity_card.dart';

class OrganisationPage extends StatelessWidget {
  const OrganisationPage({super.key, required this.organisationId});

  final String organisationId;

  @override
  Widget build(BuildContext context) {
    final field = context.watchField();
    final group = field.organisation(organisationId);
    if (group == null) return const Scaffold();
    final now = DateTime.now();
    final open = field.visibleOpportunities
        .where(
          (o) => o.organisationId == group.id && o.upcoming(now).isNotEmpty,
        )
        .toList();
    final mine = totalHours(
      field.commitments.where((c) => c.group == group.name),
    );
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          Row(
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: group.cause.color,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Icon(group.cause.icon, size: 38, color: Colors.white),
              ),
              const SizedBox(width: Gap.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(group.name, style: context.text.headlineSmall),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(
                          group.isVerified
                              ? Icons.verified_rounded
                              : Icons.info_outline_rounded,
                          size: 17,
                          color: group.isVerified
                              ? context.colors.primary
                              : context.colors.onSurfaceVariant,
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            group.isVerified
                                ? 'Verified, since ${group.since}'
                                : 'Not verified yet, since ${group.since}',
                            style: context.text.bodyMedium?.copyWith(
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.lg),
          Text(
            group.about,
            style: context.text.bodyLarge?.copyWith(height: 1.55),
          ),
          const SizedBox(height: Gap.lg),
          _FollowButton(group),
          const SizedBox(height: Gap.lg),
          Row(
            spacing: Gap.sm,
            children: [
              Expanded(
                child: StatTile(
                  label: 'Followers',
                  value: Fmt.number(group.followers),
                ),
              ),
              Expanded(
                child: StatTile(label: 'Your hours', value: hoursText(mine)),
              ),
            ],
          ),
          const SizedBox(height: Gap.sm),
          AppCard(
            child: Row(
              children: [
                Avatar(group.coordinator, size: 42),
                const SizedBox(width: Gap.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(group.coordinator, style: context.text.titleMedium),
                      Text('Coordinator, ${group.place}'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SectionHeader('Where they need you'),
          if (open.isEmpty) const Text('Nothing planned at the moment.'),
          for (final o in open) OpportunityCard(opportunity: o, field: field),
        ],
      ),
    );
  }
}

class _FollowButton extends StatelessWidget {
  const _FollowButton(this.group);

  final Organisation group;

  @override
  Widget build(BuildContext context) {
    void toggle() => context.read<CollectionCubit<Organisation>>().update(
      group.toggleFollow(),
    );
    return group.followed
        ? OutlinedButton.icon(
            onPressed: toggle,
            icon: const Icon(Icons.check_rounded),
            label: const Text('Following'),
          )
        : FilledButton.icon(
            onPressed: toggle,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Follow for new shifts'),
          );
  }
}
