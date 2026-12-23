import 'package:meetcircle/core/core.dart';

import '../../domain/circle.dart';
import '../../domain/meetup.dart';
import '../../domain/member.dart';
import '../cubits/events_cubit.dart';
import '../safety/report_page.dart';
import '../safety/safety_actions.dart';
import '../safety/safety_cubit.dart';
import '../safety/undo_toast.dart';
import '../widgets/cover_art.dart';
import '../widgets/event_tile.dart';
import '../widgets/join_sheet.dart';
import '../widgets/lookups.dart';
import 'circle_form_page.dart';
import 'event_form_page.dart';
import 'member_page.dart';

class CirclePage extends StatelessWidget {
  const CirclePage({super.key, required this.id});

  final String id;

  void _leave(BuildContext context, Circle circle) {
    final cubit = context.read<CirclesCubit>();
    cubit.update(circle.leave(me));
    showUndo(
      ScaffoldMessenger.of(context),
      circle.isRequested ? 'Request withdrawn' : 'You left ${circle.name}',
      () => cubit.update(circle),
    );
  }

  @override
  Widget build(BuildContext context) {
    final circle = context.select((CirclesCubit c) => c.byId(id));
    context.watch<MembersCubit>();
    if (circle == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.groups_2_outlined,
          title: 'This circle was closed',
        ),
      );
    }
    final now = DateTime.now();
    final canSee = !circle.isPrivate || circle.isMember;
    final events =
        context
            .watch<EventsCubit>()
            .items
            .where((e) => e.circleId == id && !e.isPast(now))
            .toList()
          ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
    return Scaffold(
      appBar: AppBar(
        actions: [
          if (circle.isOrganizer)
            IconButton(
              tooltip: 'Edit circle',
              onPressed: () =>
                  context.push<void>(CircleFormPage(circle: circle)),
              icon: const Icon(Icons.edit_outlined),
            )
          else
            IconButton(
              tooltip: 'Report circle',
              onPressed: () => context.push<void>(
                ReportPage(
                  targetId: circle.id,
                  targetName: circle.name,
                  quote: circle.about,
                  blockId: circle.organizerId,
                  blockName: context.nameOf(circle.organizerId),
                ),
              ),
              icon: const Icon(Icons.flag_outlined),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        children: [
          SizedBox(
            height: 150,
            child: CoverArt(
              category: circle.category,
              seed: circle.name.length * 13,
              radius: 28,
            ),
          ),
          const SizedBox(height: 16),
          Text(circle.name, style: context.text.headlineMedium),
          const SizedBox(height: 4),
          Text(
            '${circle.category.label} in ${circle.area.label}  ·  '
            '${circle.isPrivate ? 'Private' : 'Open to everyone'}',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          Text(circle.about, style: context.text.bodyLarge),
          const SizedBox(height: 16),
          if (circle.isOrganizer || circle.isMember)
            Row(
              spacing: 10,
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: () =>
                        context.push<void>(EventFormPage(circleId: circle.id)),
                    child: const Text('Plan an event'),
                  ),
                ),
                if (!circle.isOrganizer)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _leave(context, circle),
                      child: const Text('Leave'),
                    ),
                  ),
              ],
            )
          else if (circle.isRequested)
            OutlinedButton(
              onPressed: () => _leave(context, circle),
              child: const Text('Withdraw request'),
            )
          else
            FilledButton(
              onPressed: () => joinCircle(context, circle),
              child: Text(circle.isPrivate ? 'Ask to join' : 'Join circle'),
            ),
          if (circle.isOrganizer && circle.requests.isNotEmpty) ...[
            const SectionHeader('Wants to join'),
            for (final request in circle.requests)
              _RequestCard(circle: circle, request: request),
          ],
          const SectionHeader('Next events'),
          if (!canSee)
            const Text('Members see what this circle is planning.')
          else if (events.isEmpty)
            const Text('Nothing planned yet.')
          else
            for (final Meetup event in events) EventTile(event),
          if (circle.isMember) ...[
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Mute this circle'),
              subtitle: const Text('No inbox updates about its events'),
              value: context.watch<SafetyCubit>().isMuted(circle.id),
              onChanged: (_) {
                final safety = context.read<SafetyCubit>();
                safety.isMuted(circle.id)
                    ? safety.unmute(circle.id)
                    : showMuteSheet(context, circle.id, circle.name);
              },
            ),
          ],
          SectionHeader('Members (${circle.memberIds.length})'),
          for (final memberId in circle.memberIds)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Avatar(context.nameOf(memberId)),
              title: Text(memberId == me ? 'You' : context.nameOf(memberId)),
              subtitle: Text(
                context.memberOf(memberId)?.bio ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: memberId == circle.organizerId
                  ? const Pill('Organiser')
                  : circle.isOrganizer
                  ? IconButton(
                      tooltip: 'Remove member',
                      onPressed: () {
                        final cubit = context.read<CirclesCubit>();
                        cubit.update(circle.leave(memberId));
                        showUndo(
                          ScaffoldMessenger.of(context),
                          '${context.nameOf(memberId)} removed',
                          () => cubit.update(circle),
                        );
                      },
                      icon: const Icon(Icons.person_remove_outlined),
                    )
                  : null,
              onTap: memberId == me
                  ? null
                  : () => context.push<void>(MemberPage(id: memberId)),
            ),
        ],
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({required this.circle, required this.request});

  final Circle circle;
  final JoinRequest request;

  void _decide(BuildContext context, {required bool isAccepted}) => context
      .read<CirclesCubit>()
      .update(circle.decide(request.memberId, isAccepted: isAccepted));

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => context.push<void>(MemberPage(id: request.memberId)),
            child: Row(
              children: [
                Avatar(context.nameOf(request.memberId), size: 38),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    context.nameOf(request.memberId),
                    style: context.text.titleSmall,
                  ),
                ),
                Text(Fmt.ago(request.at), style: context.text.bodySmall),
              ],
            ),
          ),
          if (request.note.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(circle.question, style: context.text.bodySmall),
            Text(request.note, style: context.text.bodyLarge),
          ],
          const SizedBox(height: 12),
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _decide(context, isAccepted: false),
                  child: const Text('Decline'),
                ),
              ),
              Expanded(
                child: FilledButton(
                  onPressed: () => _decide(context, isAccepted: true),
                  child: const Text('Accept'),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
