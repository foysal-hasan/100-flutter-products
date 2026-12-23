import 'package:volunteerly/core/core.dart';

import '../../domain/commitment.dart';
import '../../domain/impact.dart';
import '../../domain/matching.dart';
import '../cubits/settings_cubit.dart';
import '../field_scope.dart';
import '../widgets/impact_tree.dart';
import '../widgets/opportunity_card.dart';
import 'badges_page.dart';
import 'hours_page.dart';
import 'log_hours_page.dart';
import 'profile_page.dart';
import 'settings_page.dart';

class ImpactPage extends StatelessWidget {
  const ImpactPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: CollectionView<Commitment>(
      builder: (context, items) {
        final now = DateTime.now();
        final field = context.watchField();
        final goal = goalPace(
          items,
          context.select((SettingsCubit c) => c.state.yearGoal),
          now,
        );
        final suggestions = sortOpportunities(
          field.visibleOpportunities.where(
            (o) =>
                o.hostId != field.meId &&
                o.upcoming(now).any((s) => s.free > 0) &&
                !items.any((c) => c.opportunityId == o.id && !c.isDone),
          ),
          OpportunitySort.match,
          field.profile,
          now,
        ).take(2).toList();
        return ListView(
          padding: EdgeInsets.zero,
          children: [
            _TreeHeader(hours: totalHours(items)),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _GoalCard(goal: goal, year: now.year),
                  SectionHeader(
                    'What it added up to',
                    actionLabel: 'All hours',
                    onAction: () => context.push<void>(const HoursPage()),
                  ),
                  _Outcomes(items: items),
                  SectionHeader(
                    'Badges',
                    actionLabel: 'See all',
                    onAction: () => context.push<void>(const BadgesPage()),
                  ),
                  _BadgeStrip(items: items),
                  SectionHeader(
                    'Good for you',
                    actionLabel: 'Improve',
                    onAction: () => context.push<void>(const ProfilePage()),
                  ),
                  if (suggestions.isEmpty)
                    const Text(
                      'You have seen everything that fits. Thank you!',
                    ),
                  for (final o in suggestions)
                    OpportunityCard(opportunity: o, field: field),
                ],
              ),
            ),
          ],
        );
      },
    ),
  );
}

class _TreeHeader extends StatelessWidget {
  const _TreeHeader({required this.hours});

  final double hours;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
    child: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF15803D), Color(0xFF166534)],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 8, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Hello ${context.watch<AccountCubit>().state.user?.name.split(' ').first ?? ''}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleLarge?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Log hours',
                    color: Colors.white,
                    onPressed: () => context.push<void>(const LogHoursPage()),
                    icon: const Icon(Icons.more_time_rounded),
                  ),
                  IconButton(
                    tooltip: 'Settings',
                    color: Colors.white,
                    onPressed: () =>
                        context.push<void>(const VolunteerSettingsPage()),
                    icon: const Icon(Icons.settings_outlined),
                  ),
                ],
              ),
            ),
            Text(
              hoursText(hours),
              style: context.text.displayLarge?.copyWith(
                color: Colors.white,
                height: 1.1,
              ),
            ),
            const Text(
              'hours given, one leaf each',
              style: TextStyle(color: Colors.white),
            ),
            ImpactTree(hours: hours),
          ],
        ),
      ),
    ),
  );
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({required this.goal, required this.year});

  final GoalPace goal;
  final int year;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text('Goal for $year', style: context.text.titleMedium),
            ),
            Text(
              '${hoursText(goal.done)} of ${goal.goal} h',
              style: context.text.titleSmall,
            ),
          ],
        ),
        const SizedBox(height: Gap.md),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: goal.progress,
            minHeight: 10,
            color: context.colors.tertiary,
            backgroundColor: context.colors.tertiary.withValues(alpha: 0.18),
          ),
        ),
        const SizedBox(height: Gap.sm),
        Text(
          goal.progress >= 1
              ? 'Goal reached. Everything from here is a bonus.'
              : '${hoursText((goal.perMonth * 4).ceil() / 4)} hours ${DateTime.now().month == 12 ? 'this month' : 'a month from here'} gets you there',
          style: context.text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );
}

class _Outcomes extends StatelessWidget {
  const _Outcomes({required this.items});

  final List<Commitment> items;

  @override
  Widget build(BuildContext context) {
    final totals = outcomes(items);
    if (totals.isEmpty) {
      return const Text('Finish a shift to see what your time achieves.');
    }
    return SizedBox(
      height: 118,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: totals.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (_, i) => Container(
          width: 124,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: totals[i].cause.color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                totals[i].cause.icon,
                size: 20,
                color: totals[i].cause.color,
              ),
              const Spacer(),
              Text(
                Fmt.number(totals[i].amount),
                style: context.text.headlineSmall,
              ),
              Text(
                totals[i].unit,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BadgeStrip extends StatelessWidget {
  const _BadgeStrip({required this.items});

  final List<Commitment> items;

  @override
  Widget build(BuildContext context) {
    final next = impactBadges.where((b) => !b.isEarned(items)).toList()
      ..sort((a, b) => b.progress(items).compareTo(a.progress(items)));
    final earned = impactBadges.length - next.length;
    final badge = next.firstOrNull;
    return AppCard(
      onTap: () => context.push<void>(const BadgesPage()),
      child: Row(
        children: [
          ProgressRing(
            value: badge?.progress(items) ?? 1,
            size: 58,
            thickness: 6,
            color: context.colors.tertiary,
            child: Icon(badge?.icon ?? Icons.workspace_premium_rounded),
          ),
          const SizedBox(width: Gap.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  badge == null ? 'All badges earned' : 'Next: ${badge.title}',
                  style: context.text.titleMedium,
                ),
                Text(
                  badge == null
                      ? 'A full wall. Remarkable.'
                      : '${badge.goal}. $earned of ${impactBadges.length} earned.',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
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
