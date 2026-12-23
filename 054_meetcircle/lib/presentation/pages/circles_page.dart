import 'package:meetcircle/core/core.dart';

import '../../domain/circle.dart';
import '../cubits/events_cubit.dart';
import '../safety/safety_cubit.dart';
import '../widgets/cover_art.dart';
import '../widgets/events_view.dart';
import '../widgets/lookups.dart';
import 'circle_form_page.dart';
import 'circle_page.dart';

class CirclesPage extends StatefulWidget {
  const CirclesPage({super.key});

  @override
  State<CirclesPage> createState() => _CirclesPageState();
}

class _CirclesPageState extends State<CirclesPage> {
  var _query = '';

  @override
  Widget build(BuildContext context) {
    final safety = context.watch<SafetyCubit>();
    context.watch<MembersCubit>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Circles'),
        actions: [
          IconButton(
            tooltip: 'New circle',
            onPressed: () => context.push<void>(const CircleFormPage()),
            icon: const Icon(Icons.add_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: CollectionView<Circle>(
        builder: (context, all) {
          final found = all
              .where((c) => !safety.isBlocked(c.organizerId))
              .where(
                (c) => '${c.name} ${c.category.label} ${c.area.label}'
                    .toLowerCase()
                    .contains(_query.trim().toLowerCase()),
              )
              .toList();
          final mine = found.where((c) => c.isMember).toList();
          final others = found.where((c) => !c.isMember).toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
            children: [
              SearchField(
                hint: 'Name, topic or neighbourhood',
                onChanged: (v) => setState(() => _query = v),
              ),
              if (found.isEmpty)
                const EmptyState(
                  icon: Icons.groups_2_outlined,
                  title: 'No circles found',
                  message: 'Try another word, or start one.',
                ),
              if (mine.isNotEmpty) const SectionHeader('Yours'),
              for (final circle in mine) _CircleCard(circle),
              if (others.isNotEmpty) const SectionHeader('Meet new people'),
              for (final circle in others) _CircleCard(circle),
            ],
          );
        },
      ),
    );
  }
}

class _CircleCard extends StatelessWidget {
  const _CircleCard(this.circle);

  final Circle circle;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final canSee = !circle.isPrivate || circle.isMember;
    final next = !canSee
        ? null
        : (context
                  .watch<EventsCubit>()
                  .items
                  .where(
                    (e) =>
                        e.circleId == circle.id &&
                        !e.isCancelled &&
                        e.startsAt.isAfter(now),
                  )
                  .toList()
                ..sort((a, b) => a.startsAt.compareTo(b.startsAt)))
              .firstOrNull;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        padding: const EdgeInsets.all(14),
        onTap: () => context.push<void>(CirclePage(id: circle.id)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SizedBox.square(
                  dimension: 58,
                  child: CoverArt(
                    category: circle.category,
                    seed: circle.name.length * 13,
                    radius: 18,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        spacing: 6,
                        children: [
                          Flexible(
                            child: Text(
                              circle.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.text.titleMedium,
                            ),
                          ),
                          if (circle.isPrivate)
                            const Icon(
                              Icons.lock_outline_rounded,
                              semanticLabel: 'Private',
                              size: 15,
                            ),
                        ],
                      ),
                      Text(
                        '${circle.area.label}  ·  '
                        '${circle.memberIds.length} members',
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (circle.isOrganizer)
                  circle.requests.isEmpty
                      ? const Pill('Organiser')
                      : Pill('${circle.requests.length} waiting')
                else if (circle.isRequested)
                  const Pill('Requested', color: Color(0xFFB45309)),
              ],
            ),
            const SizedBox(height: 12),
            Text(circle.about, style: context.text.bodyMedium),
            const SizedBox(height: 12),
            Row(
              children: [
                AvatarStack(
                  [for (final id in circle.memberIds) context.nameOf(id)],
                  size: 26,
                  limit: 4,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    next == null
                        ? canSee
                              ? 'Nothing planned'
                              : 'Events for members'
                        : 'Next: ${dayLabel(next.startsAt)}',
                    textAlign: TextAlign.end,
                    style: context.text.labelMedium?.copyWith(
                      color: next == null
                          ? context.colors.onSurfaceVariant
                          : context.colors.tertiary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
