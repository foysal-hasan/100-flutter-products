import 'package:volunteerly/core/core.dart';

import '../../domain/commitment.dart';
import '../../domain/field.dart';
import '../cubits/settings_cubit.dart';
import '../field_scope.dart';
import 'member_page.dart';
import 'opportunity_page.dart';
import 'shift_page.dart';

/// Things to do first, news below. Computed from the user's own data.
class InboxPage extends StatelessWidget {
  const InboxPage({super.key});

  void _open(BuildContext context, Notice n) {
    context.read<SettingsCubit>().markRead([n.id]);
    context.push<void>(
      n.commitmentId != null
          ? ShiftPage(commitmentId: n.commitmentId!)
          : n.opportunityId != null
          ? OpportunityPage(opportunityId: n.opportunityId!)
          : MemberPage(memberId: n.memberId!),
    );
  }

  @override
  Widget build(BuildContext context) {
    final notices = context.watchNotices();
    final field = context.readField();
    final read = context.select((SettingsCubit c) => c.state.readNotices);
    final tasks = notices.where((n) => n.kind.isTask).toList();
    final news = notices.where((n) => !n.kind.isTask).toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inbox'),
        actions: [
          IconButton(
            tooltip: 'Mark news read',
            onPressed: news.every((n) => read.contains(n.id))
                ? null
                : () => context.read<SettingsCubit>().markRead(
                    news.map((n) => n.id),
                  ),
            icon: const Icon(Icons.done_all_rounded),
          ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: CollectionView<Commitment>(
        builder: (context, _) => notices.isEmpty
            ? const EmptyState(
                icon: Icons.notifications_none_rounded,
                title: 'Nothing new',
                message: 'Reminders and news about your shifts land here.',
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                children: [
                  if (tasks.isNotEmpty) ...[
                    const SectionHeader('To do'),
                    for (final n in tasks)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: AppCard(
                          color: context.colors.tertiary.withValues(
                            alpha: 0.14,
                          ),
                          padding: const EdgeInsets.all(14),
                          onTap: () => _open(context, n),
                          child: Row(
                            children: [
                              Icon(n.kind.icon),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      n.kind.label,
                                      style: context.text.titleSmall,
                                    ),
                                    Text(
                                      n.text,
                                      style: context.text.bodyMedium,
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.chevron_right_rounded),
                            ],
                          ),
                        ),
                      ),
                  ],
                  if (news.isNotEmpty) const SectionHeader('News'),
                  for (final n in news)
                    _NewsRow(
                      notice: n,
                      member: n.memberId == null
                          ? null
                          : context.nameOf(field, n.memberId!),
                      isUnread: !read.contains(n.id),
                      onTap: () => _open(context, n),
                    ),
                ],
              ),
      ),
    );
  }
}

class _NewsRow extends StatelessWidget {
  const _NewsRow({
    required this.notice,
    required this.member,
    required this.isUnread,
    required this.onTap,
  });

  final Notice notice;
  final String? member;
  final bool isUnread;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(12),
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (member != null)
            Avatar(member!, size: 40)
          else
            CircleAvatar(
              radius: 20,
              backgroundColor: context.colors.primary.withValues(alpha: 0.12),
              child: Icon(
                notice.kind.icon,
                size: 20,
                color: context.colors.primary,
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
                  style: context.text.titleSmall?.copyWith(
                    fontWeight: isUnread ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
                Text(
                  notice.text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: Gap.sm),
          Text(
            Fmt.ago(notice.at).replaceAll(' ago', ''),
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    ),
  );
}
