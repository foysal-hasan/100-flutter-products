import 'package:plantora/core/core.dart';

import '../../domain/notice.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/account_actions.dart';
import 'garden_plant_page.dart';
import 'order_detail_page.dart';

class InboxPage extends StatefulWidget {
  const InboxPage({super.key});

  @override
  State<InboxPage> createState() => _InboxPageState();
}

class _InboxPageState extends State<InboxPage> {
  NoticeKind? _kind;

  void _open(Notice notice) {
    context.read<PreferencesCubit>().markRead([notice.id]);
    context.push<void>(switch (notice.kind) {
      NoticeKind.care => GardenPlantPage(plantId: notice.targetId),
      NoticeKind.order => OrderDetailPage(orderId: notice.targetId),
    });
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final all = watchInbox(context);
    final read = context.watch<PreferencesCubit>().state.read;
    final shown = _kind == null
        ? all
        : all.where((n) => n.kind == _kind).toList();
    final hasUnread = all.any((n) => isUnread(n, read, now));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inbox'),
        actions: [
          TextButton(
            onPressed: hasUnread
                ? () => context.read<PreferencesCubit>().markRead(
                    all.map((n) => n.id),
                  )
                : null,
            child: const Text('Mark all read'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          ChoiceChips<NoticeKind?>(
            values: const [null, ...NoticeKind.values],
            selected: _kind,
            labelOf: (kind) => kind?.label ?? 'All',
            onSelected: (kind) => setState(() => _kind = kind),
          ),
          const SizedBox(height: Gap.sm),
          if (shown.isEmpty)
            const EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'All quiet',
              message: 'Late care, deliveries and guarantees show up here.',
            ),
          for (final notice in shown)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _NoticeCard(
                notice,
                isUnread: isUnread(notice, read, now),
                onTap: () => _open(notice),
              ),
            ),
        ],
      ),
    );
  }
}

class _NoticeCard extends StatelessWidget {
  const _NoticeCard(this.notice, {required this.isUnread, required this.onTap});

  final Notice notice;
  final bool isUnread;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(14),
    onTap: onTap,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Gap.md,
      children: [
        Icon(
          notice.kind == NoticeKind.care
              ? Icons.water_drop_outlined
              : Icons.local_shipping_outlined,
          color: isUnread
              ? context.colors.primary
              : context.colors.onSurfaceVariant,
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                notice.title,
                style: context.text.titleSmall?.copyWith(
                  fontWeight: isUnread ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
              Text(
                notice.body,
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        Text(Fmt.ago(notice.at), style: context.text.labelSmall),
      ],
    ),
  );
}
