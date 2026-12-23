import 'package:meetcircle/core/core.dart';

import '../cubits/events_cubit.dart';
import '../safety/report_page.dart';
import '../safety/safety_actions.dart';
import '../safety/safety_cubit.dart';
import '../widgets/cover_art.dart';
import '../widgets/event_tile.dart';
import '../widgets/lookups.dart';
import 'circle_page.dart';

/// Profile of another member, with what you share.
class MemberPage extends StatelessWidget {
  const MemberPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final member = context.select((MembersCubit c) => c.byId(id));
    final safety = context.watch<SafetyCubit>();
    if (member == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.person_off_outlined,
          title: 'This member left',
        ),
      );
    }
    final now = DateTime.now();
    final isHidden = context.watchHidden();
    final events = context.watch<EventsCubit>().items;
    final hosting =
        events
            .where((e) => e.hostId == id && !e.isPast(now) && !isHidden(e))
            .toList()
          ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
    final met = events
        .where((e) => e.isPast(now) && e.isGoing && e.rsvpOf(id) != null)
        .length;
    final shared = context
        .watch<CirclesCubit>()
        .items
        .where((c) => c.isMember && c.memberIds.contains(id))
        .toList();
    final blocked = safety.isBlocked(id);
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        children: [
          Center(child: Avatar(member.name, size: 100)),
          const SizedBox(height: 14),
          Text(
            member.name,
            textAlign: TextAlign.center,
            style: context.text.headlineSmall,
          ),
          Text(
            member.area.label,
            textAlign: TextAlign.center,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          if (member.bio.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              member.bio,
              textAlign: TextAlign.center,
              style: context.text.bodyLarge,
            ),
          ],
          const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            children: [
              for (final c in member.interests)
                Pill(c.label, icon: c.icon, color: c.color),
            ],
          ),
          if (met > 0)
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Text(
                met == 1 ? 'You met once' : 'You met $met times',
                textAlign: TextAlign.center,
                style: context.text.titleSmall?.copyWith(
                  color: context.colors.tertiary,
                ),
              ),
            ),
          if (blocked)
            Padding(
              padding: const EdgeInsets.only(top: 18),
              child: OutlinedButton(
                onPressed: () => safety.unblock(id),
                child: const Text('Unblock'),
              ),
            )
          else ...[
            if (hosting.isNotEmpty) const SectionHeader('Hosting'),
            for (final event in hosting) EventTile(event),
            if (shared.isNotEmpty)
              SettingsSection(
                title: 'Circles you share',
                children: [
                  for (final circle in shared)
                    ListTile(
                      leading: Icon(
                        circle.category.icon,
                        color: circle.category.color,
                      ),
                      title: Text(circle.name),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () =>
                          context.push<void>(CirclePage(id: circle.id)),
                    ),
                ],
              ),
            SettingsSection(
              title: 'Privacy',
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.notifications_off_outlined),
                  title: const Text('Mute'),
                  subtitle: const Text('Keep them out of your inbox'),
                  value: safety.isMuted(id),
                  onChanged: (_) => safety.isMuted(id)
                      ? safety.unmute(id)
                      : showMuteSheet(context, id, member.name),
                ),
                ListTile(
                  leading: const Icon(Icons.block_rounded),
                  title: const Text('Block'),
                  textColor: context.colors.error,
                  iconColor: context.colors.error,
                  onTap: () => confirmBlock(context, id, member.name),
                ),
                ListTile(
                  leading: const Icon(Icons.flag_outlined),
                  title: const Text('Report'),
                  textColor: context.colors.error,
                  iconColor: context.colors.error,
                  onTap: () => context.push<void>(
                    ReportPage(
                      targetId: id,
                      targetName: member.name,
                      blockId: id,
                      blockName: member.name,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
