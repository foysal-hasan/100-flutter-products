import 'package:petpals/core/core.dart';

import '../../domain/pet.dart';
import '../../domain/pet_view.dart';
import '../cubits/settings_cubit.dart';
import '../pet_scope.dart';
import '../widgets/pet_portrait.dart';
import 'alert_page.dart';
import 'application_page.dart';
import 'care_page.dart';

/// Care reminders, shelter answers and neighbourhood news.
class InboxPage extends StatelessWidget {
  const InboxPage({super.key});

  void _open(BuildContext context, Notice n) {
    context.read<SettingsCubit>().markRead([n.id]);
    context.push<void>(
      n.applicationId != null
          ? ApplicationPage(applicationId: n.applicationId!)
          : n.alertId != null
          ? AlertPage(alertId: n.alertId!)
          : CarePage(petId: n.petId!),
    );
  }

  @override
  Widget build(BuildContext context) {
    final notices = context.watchNotices();
    final view = context.readPets();
    final read = context.select((SettingsCubit c) => c.state.readNotices);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inbox'),
        actions: [
          IconButton(
            tooltip: 'Mark all read',
            onPressed: notices.every((n) => read.contains(n.id))
                ? null
                : () => context.read<SettingsCubit>().markRead(
                    notices.map((n) => n.id),
                  ),
            icon: const Icon(Icons.done_all_rounded),
          ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: CollectionView<Pet>(
        builder: (context, _) => notices.isEmpty
            ? const EmptyState(
                icon: Icons.notifications_none_rounded,
                title: 'Nothing new',
                message: 'Reminders and shelter news land here.',
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                children: [
                  for (final n in notices)
                    _NoticeCard(
                      notice: n,
                      pet: view.pet(
                        n.petId ??
                            view.applications
                                .where((a) => a.id == n.applicationId)
                                .firstOrNull
                                ?.petId,
                      ),
                      member: n.memberId == null
                          ? null
                          : context.nameOf(view, n.memberId!),
                      isUnread: !read.contains(n.id),
                      onTap: () => _open(context, n),
                    ),
                ],
              ),
      ),
    );
  }
}

class _NoticeCard extends StatelessWidget {
  const _NoticeCard({
    required this.notice,
    required this.pet,
    required this.member,
    required this.isUnread,
    required this.onTap,
  });

  final Notice notice;
  final Pet? pet;
  final String? member;
  final bool isUnread;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tone = switch (notice.kind) {
      NoticeKind.overdue || NoticeKind.nearbyAlert => context.colors.error,
      NoticeKind.approved || NoticeKind.birthday => context.colors.tertiary,
      _ => context.colors.primary,
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        color: isUnread ? null : Colors.transparent,
        padding: const EdgeInsets.all(12),
        onTap: onTap,
        child: Row(
          children: [
            SizedBox.square(
              dimension: 52,
              child: pet != null
                  ? PetPortrait(pet: pet!, radius: 18)
                  : member != null
                  ? Avatar(member!, size: 52)
                  : DecoratedBox(
                      decoration: BoxDecoration(
                        color: tone.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Icon(notice.kind.icon, color: tone),
                    ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    member == null
                        ? notice.kind.label
                        : '$member ${notice.kind.label}',
                    style: context.text.labelLarge?.copyWith(color: tone),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    notice.text,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodyMedium,
                  ),
                ],
              ),
            ),
            if (isUnread)
              Padding(
                padding: const EdgeInsets.only(left: 10),
                child: CircleAvatar(
                  radius: 4.5,
                  backgroundColor: context.colors.primary,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
